import * as os from 'node:os';
import * as path from 'node:path';
/** Programs that change every path they are given. */
const WRITERS = new Set('rm rmdir mv mkdir touch truncate tee chmod chown'.split(' '));
/** Programs that read their operands and write the last one. */
const COPIERS = new Set(['cp', 'ln']);
/** Programs whose arguments are text, never paths. */
const PRINTERS = new Set(['echo', 'printf']);
/** Words that can come before the program name. */
const PREFIX = /^(?:[{!]|then|do|else|sudo|env|command|exec|time|nohup|xargs|\w+=.*)$/s;
const HEREDOC_BODY = /((?<!<)<<-?[ \t]*(["']?)([\w-]+)\2[^\n]*\n).*?^\t*\3$/gms;
const TOKEN = new RegExp([
    /(?<=^|\s)#[^\n]*/, // comment
    /(?<redirect>(?:\d*|&)>[>|&]?|<[<>&]{0,2})/,
    /(?<separator>[\n;|&()`]+)/,
    /(?<word>(?:\\.|"(?:\\.|[^"\\])*"|'[^']*'|[^\s"'\\;|&()<>`])+)/,
]
    .map((part) => part.source)
    .join('|'), 'gs');
function unquote(word) {
    return word.replace(/'([^']*)'|"((?:\\.|[^"\\])*)"|\\(.)/gs, (_, single, double, escaped) => single ?? double?.replace(/\\([$`"\\])/g, '$1') ?? escaped ?? '');
}
function expand(word) {
    return word
        .replace(/^~(?=$|\/)/, os.homedir())
        .replace(/\$(?:\{(\w+)\}|(\w+))/g, (match, braced, bare) => process.env[braced ?? bare] ?? match);
}
/** A sentence such as a commit message: has spaces and does not start like a path. */
function isProse(word) {
    return /\s/.test(word) && !/^[~/.$]/.test(word);
}
/**
 * Lists the files a shell command names. Every word counts as a possible read,
 * whatever the program, so there is no list of readers to maintain. Only
 * redirects and the programs above count as writes.
 */
export function shellAccesses(command, startDir) {
    const accesses = [];
    let cwd = startDir;
    let words = [];
    let redirect = null;
    const add = (word, mode) => accesses.push({ path: path.resolve(cwd, expand(word)), mode });
    function endCommand() {
        const start = words.findIndex((word) => !PREFIX.test(word));
        const [program, ...args] = start < 0 ? [''] : words.slice(start);
        words = [];
        redirect = null;
        const name = path.basename(program);
        if (PRINTERS.has(name))
            return;
        const operands = args.filter((arg) => !arg.startsWith('-'));
        const written = WRITERS.has(name) ? operands : COPIERS.has(name) ? operands.slice(-1) : [];
        for (const word of written)
            add(word, 'write');
        for (const word of [program, ...args]) {
            // `--env-file=.env`, `if=.env` and `@.env` name a file too.
            if (!written.includes(word) && !isProse(word))
                add(word.replace(/^(?:[\w-]+=)?@?/, ''), 'read');
        }
        if (name === 'cd')
            cwd = path.resolve(cwd, expand(operands[0] ?? '~'));
    }
    const source = command.replace(HEREDOC_BODY, '$1').replace(/\\\n/g, ' ');
    for (const { groups = {} } of source.matchAll(TOKEN)) {
        if (groups.separator)
            endCommand();
        else if (groups.redirect)
            redirect = groups.redirect.includes('>') ? 'write' : 'read';
        else if (groups.word) {
            const word = unquote(groups.word);
            if (redirect)
                add(word, redirect);
            else
                words.push(word);
            redirect = null;
        }
    }
    endCommand();
    return accesses;
}
