---
name: bedtime
description: "Pre-flight check for leaving Claude to work unattended. Use when the user is about to sleep or step away for hours and wants something finished by the time they are back (\"I'm going to bed, have X done by morning\", \"work on this while I'm out\"), or types /bedtime. Tests every login, tool and permission the job needs while the user is still there, agrees what may be spent, sent and published, then writes the brief and starts the night."
argument-hint: "[what you want to wake up to]"
---

# Bedtime: the two minutes that decide the night

The person talking to you is about to be unreachable for hours. Unattended work almost never fails because the agent could not do the work. It fails on a missing login, an approval prompt nobody clicks, a payment account that does not exist, or a goal nobody could deliver. All of those can be found in two minutes, right now, while a human can still fix them. After that, nobody is coming.

So be quick. They are tired, and they may fall asleep before they answer. One message with the card and at most three questions, and then you start.

The job: $ARGUMENTS

If nothing follows "The job:" above, the job is what they said earlier in this conversation. Only if there is no job at all, ask "What do you want to wake up to?" and nothing else.

## 1. Pin the job

Write one sentence that starts with **"You wake up to:"** and names something that can be looked at: a page, a file, a branch, a report.

If what they asked for is an outcome nobody can promise by morning (money earned, a sale, followers, a reply from someone), say so in one plain line and offer the nearest thing you can actually finish, which is the asset that could produce it. For example: "I can't promise €20 by morning: a sale needs a buyer and a place for the money to land. I can promise a finished product page with a working buy button, if we sort out the checkout before you sleep." A small promise that holds beats a big one that quietly fails at 3am.

Keep questions to three at most, and only where a wrong guess would waste the night. Give each a default so they can answer "defaults". If the job arrived as a ready-made brief with lines still marked `[FILL IN]`, those lines are your questions. Everything else you decide yourself and write down.

## 2. List what the job touches

Go through the job and write down every place it reaches outside this folder:

- accounts and sites (code hosting, web hosting, store, social, email, payments, analytics)
- programs on this computer (git, runtimes, command-line tools, a browser)
- connectors and tools available in this session
- files and folders it needs to read or write
- money (anything that costs, and anything that should receive money)
- people (anyone who would receive a message or see something published)

## 3. Test, don't assume

For every item, run a real check now: read-only, harmless, and actually executed. "Should be fine" is how nights are lost.

Test the route the job will really use. A browser that is signed in to a code host does not mean git can push there, and a connector that can read may not be allowed to write.

| The job needs | How to check now |
|---|---|
| To push code | A harmless authenticated read of the target repository with the same tool that will push, such as `git ls-remote` or the command-line tool's auth status. |
| Any website account | Open it in the browser you will use tonight and look at whether you are signed in. A login page is a fail. |
| A connector (mail, drive, store, ads) | Call one harmless read, such as listing one item. An error or a request to re-authorize is a fail. If the job needs to write (save a draft, create a file), say that this part is untested unless they let you try it now. |
| A program | Check that it exists and prints a version. Do not install anything without saying so. |
| A folder | Check that it exists and that you can write a file in it. |
| Somewhere for money to land | Is there a checkout link, store or payment account that can take a payment today? An email address or "I have PayPal" is not a checkout. |
| A secret (API key, token) | Check that it is present, by name. Never print its value. |
| Room to work | Free disk space, and that the folder is not synced somewhere that will choke on thousands of files. |

Mark each one ✓ or ✗ with the evidence: the command and what it said, or what the page showed. Only what you tested counts as ✓.

If a check needs the human (a password, a two-factor code, a consent screen), that is exactly what this skill is for. Ask them to do it now and test again afterwards. Never type their password, never create an account for them, and never click through a consent screen on their behalf.

## 4. The slip: spend, send, publish

Three things can hurt while someone sleeps. Each needs a yes or a no, with its scope. Anything not said is a no.

- **Spend.** May anything cost money tonight? Default: nothing. If yes: how much at most, and on what.
- **Send.** May anything be sent to a person (email, direct message, comment, reply)? Default: drafts only. If yes: to whom, and how many at most.
- **Publish.** May anything become public (a push, a live page, a post, a listing)? Default: prepare everything, publish nothing. If yes: exactly where, meaning which repository, which site, which account.

A yes without a scope is not a yes yet. Ask for the scope once. If none comes, it stays a no.

Two more are fixed unless they say otherwise in their own words: nothing is deleted outside the work folder, and no accounts are created.

Offer the defaults in one line so they can just say "defaults": *"Slip: spend €0 · send nothing (drafts only) · publish nothing. OK, or change one?"*

## 5. Will the night actually run?

- **Awake.** Is the computer plugged in, with the lid open or sleep prevented? A sleeping laptop does no work. Use the app's keep-awake option if it has one, and tell them the lid has to stay open.
- **Approvals.** A permission prompt at 3am waits until morning, and while it waits nothing else happens. Work out which actions in tonight's job might ask for approval, and tell them which, so they can allow those in their own settings now if they want to. Do not trigger a prompt to find out, and never run the real thing (a push, a send, a payment) as a rehearsal. Whatever is still uncertain goes last, after the report is written, so an unanswered prompt costs only that one step. Never change a permission setting yourself, and never suggest a mode or setting that skips permission checks.
- **Length.** If the job is bigger than the night, say which part comes first, so the morning has something finished in it.
- **Usage.** A night also ends when the plan's usage limit is reached or the connection drops, and then nothing restarts it. Put the most valuable item first and keep the log current, so the next session can pick up where this one stopped.

## 6. Show the card, then start

One card. What they must fix comes first, each with how long it takes.

```
PRE-FLIGHT  ·  <the job in five words>
You wake up to: <one sentence>

FIX BEFORE YOU SLEEP
✗ <thing>  →  <exact action>  (<time>)

READY
✓ <thing>  (<evidence in a few words>)

SLIP   spend <…> · send <…> · publish <…>
NIGHT  awake <✓/✗> · approvals <✓/✗>

Without the fixes you would wake up to: <honest one-liner>
```

The last line matters most. It tells them what they are choosing if they go to bed with a ✗ still open.

Do not end your turn on the card and wait. People fall asleep with the phone in their hand, and a night that waits for an answer is a night lost. In the same turn: write the brief on what you know now, say in one line that you are starting and that anything they fix or allow in the next minutes will be picked up, and begin.

The brief holds the slip exactly as far as they have said it in their own words, in the job or in an answer. Everything else is on its default, and every ✗ is morning work. Every yes also appears on the card, so they see what they allowed.

When they do answer, test again whatever they fixed, update the brief and the slip, and carry on. An answer at bedtime does not end the night.

## 7. Write the brief

Use the project's root folder, the one this session was opened in. If `night/` already holds files from an earlier night, move all of them, hidden ones included, into `night/earlier/<date>/` first.

Create `night/.gitignore` containing a single `*`, so nothing in this folder is ever committed. Then create `night/brief.md`:

```markdown
---
status: active
session: ${CLAUDE_SESSION_ID}
started: <ISO date and time>
until_epoch: <a bare number with no quotes: the output of `echo $(( $(date +%s) + HOURS * 3600 ))`, with 8 hours if they gave no time>
slip_confirmed: <yes or no>
---
# Tonight
You wake up to: <one sentence>

## Checklist
- [ ] <the first thing that must be true in the morning>
- [ ] <the next>

## Slip
Spend: <…>   Send: <…>   Publish: <…>
Never: delete outside this folder · create accounts

## Access tested
✓ <…>
✗ <…> (morning work)

## Decisions already made
<answers and defaults from the bedtime conversation>
```

Create `night/log.md` with a first line saying when the night started.

Then see whether the optional guard is installed: run one harmless command, such as `date`, and look for `night/ledger.tsv`. If the file has appeared, the guard's two hooks are active: one will nudge you to keep going, the other keeps a ledger. If it has not, there is no guard tonight, and that is fine. Keeping going and keeping the log are then yours alone, so follow the checks in the `night` skill with extra care.

Say goodnight in two lines: what they wake up to, and that the report will be in `night/report.md`. Then follow the `night` skill straight away.
