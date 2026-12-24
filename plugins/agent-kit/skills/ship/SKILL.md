---
name: ship
description: 'Commit, push, and open Bitbucket PRs with reviewers by name; optionally post the links to Slack. E.g. "/ship draft to Dien and Dung, then send slack message to code-review: @enablement please review".'
version: 1.1.0
providers:
  claude:
    model: sonnet
    effort: low
    disable-model-invocation: true
  codex:
    policy:
      allow_implicit_invocation: false
---

# Ship

**Request:** $ARGUMENTS

## Voice

Write for a tired teammate. Short sentences, plain words, answer first. Bullets over paragraphs. No filler, no self-praise, no restating the request.

## Read the request

| Phrase                                         | Meaning                                               |
| ---------------------------------------------- | ----------------------------------------------------- |
| `to Dien and Dung`                             | Reviewers, by name.                                   |
| `draft`                                        | Draft PRs.                                            |
| `then send slack message to <channel>: <text>` | Post to `<channel>` after the PRs. Absent → no Slack. |

**Repos:** the current repo if it has changes; if the cwd is not a repo, each immediate child repo with changes. One commit and one PR per repo. Skip clean repos silently.

## Pipeline

Steps 1–2 touch nothing remote, so a stop there leaves nothing pushed or posted.

### 1. Resolve everything first

Collect every question here and ask once, before writing anything.

- **Reviewers** — `kit_find_bitbucket_reviewers(names, workspace)`, workspace from `git remote get-url origin`. One call per workspace.
- **Source branch** — `git branch --show-current`. Long-lived = `main`, `master`, `develop`, `staging`, `release/*`, or the repo default (`git symbolic-ref --short refs/remotes/origin/HEAD`).
  - Work branch → ship from it as-is.
  - Long-lived → plan a new branch `<prefix>/<TICKET>-<slug>`, e.g. `feature/YR-501-guest-notes`, `hotfix/YR-612-fix-checkout-total`:
    - `<prefix>`: `hotfix/` for a `fix` on the production branch (`master`, else `main`); `feature/` otherwise. If the repo uses other prefixes (`git branch -r --format='%(refname:lstrip=3)' | cut -s -d/ -f1 | sort | uniq -c`), follow the repo.
    - `<TICKET>`: uppercase Jira key from the request or conversation. Not found → ask. User says none → `<prefix>/<slug>`.
    - `<slug>`: 2–5 lowercase kebab-case words.
    - Name exists locally or on `origin` → ask.
  - Detached HEAD → ask.
- **Destination branch** — source is long-lived → that branch. Otherwise the branch it was cut from, not the repo default: after `git fetch origin`, for each long-lived remote branch count ahead (`git rev-list --count origin/<b>..HEAD`) and behind (`HEAD..origin/<b>`). Fewest ahead wins; tie → fewest behind. Don't use `git branch --contains` or merge history; back-merges mislead them.
  - Confirm `git log --oneline origin/<dest>..HEAD` shows only this branch's commits. Unrelated commits or no clear winner → ask, with the counts.
- **Slack channel** (if posting) — `slack_search_channels`; exact, non-archived match.
- **Slack mentions** (if posting) — plain `@name` notifies no one. Person → `slack_search_users`, one match → `<@U…>`. Group → `slack_search_public` for an earlier mention; render `<!subteam^S…>`. Not found → keep plain text and flag.

Ambiguous or missing names (except Slack mentions) → ask once, listing candidates. Commit nothing until answered.

### 2. Branch and stage

- On a long-lived branch: `git switch -c <name>` (uncommitted changes come along). Unpushed commits on the base (`git rev-list --count origin/<base>..HEAD` > 0) move too → flag. Never commit to or push a long-lived branch.
- Stage only the change's files. Leave out secrets (`.env*`, keys, credentials), personal notes, unrelated churn (e.g. a stray lockfile). List what was left out.
- Never amend, squash, or reset existing commits. Flag a non-conforming unpushed commit; don't rewrite it.

### 3. Commit

One commit per repo, **subject line only** — no body, trailer, or second `-m`.

- `type(scope): subject`, per the repo's commitlint (`scope-enum`, `header-max-length`) and recent `git log` style.
- Imperative, lowercase, no trailing period, ≤ 72 chars. What changed, not how.

```bash
git commit -m "feat(notes): add guest notes endpoint"
```

Never `--no-verify`. Mechanical hook failure (unused import, formatting) → fix, re-stage, retry, report the fix. Judgment call → stop that repo and report the hook output. Max 2 attempts per failure.

### 4. Push

`git push -u origin <branch>`. Never force-push.

### 5. Create the PR

`kit_create_bitbucket_pr` per repo:

- `title` — the commit subject, verbatim.
- `description` — 2–5 bullets: what and why, the ticket key, related PRs from this ship.
- `destinationBranch` — from step 1. Always pass it.
- `reviewers` — from step 1.
- `draft: true` only if asked. Omit `closeSourceBranch` unless asked.

The branch already has an open PR (the push output links to it) → don't create another. Update its title or description with `kit_update_bitbucket_pr` when they no longer match the change. It replaces the whole description, so read the PR first and keep what a person wrote.

One repo fails → finish the others, report it.

### 6. Post to Slack (only if asked)

After all repos finish, `slack_send_message`: the user's text verbatim (mentions converted), then one created PR URL per line. Nothing else. No PR created → don't post.

```
@enablement please help me to review
https://bitbucket.org/yourrentals/calendar/pull-requests/437
https://bitbucket.org/yourrentals/image/pull-requests/192
```

## Final message

- One line per PR: URL, `source → destination`, reviewers, draft if so.
- Slack message link, if posted.
- Flags: new branch and its base (checkout is now on it), moved unpushed commits, files left out, hook fixes, plain-text mentions, failed repos, you dropped as reviewer.
