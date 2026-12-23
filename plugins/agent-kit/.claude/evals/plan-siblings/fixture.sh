#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name Eval
mkdir -p src test
cat > package.json <<'E'
{ "name": "shop", "type": "module", "private": true, "scripts": { "test": "node --test" } }
E
mkdir -p "$(dirname src/channels.js)"
cat > src/channels.js <<'E'
export const CHANNELS = { AIRBNB: 'AIRBNB', VRBO: 'VRBO', BOOKING: 'BOOKING' };

// Per-channel behavior lives here. Shared code reads it.
export const CHANNEL_RULES = {
  [CHANNELS.AIRBNB]: { sendsCancelEmail: true },
  [CHANNELS.VRBO]: { sendsCancelEmail: false },
  [CHANNELS.BOOKING]: { sendsCancelEmail: false },
};
E
mkdir -p "$(dirname src/cancel.js)"
cat > src/cancel.js <<'E'
import { CHANNEL_RULES } from './channels.js';
import { sendEmail } from './email.js';

export function cancelBooking(booking) {
  booking.status = 'CANCELLED';
  if (CHANNEL_RULES[booking.channel].sendsCancelEmail) sendEmail(booking.guestEmail, 'Booking cancelled');
  return booking;
}
E
mkdir -p "$(dirname src/email.js)"
cat > src/email.js <<'E'
export const sent = [];
export const sendEmail = (to, subject) => { sent.push({ to, subject }); };
E
git add -A
git commit -qm "init"
