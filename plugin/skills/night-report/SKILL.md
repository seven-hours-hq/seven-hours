---
name: night-report
description: "Writes the morning report after a night of unattended work, or reads it back. Use at the end of a night run, or when the project has a night/brief.md and the user returns and asks what happened (\"what did you do last night?\", \"what do I have?\"), or types /night-report. Leads with what is true now, proves what is done, and lists what only the human can do, shortest first."
---

# The morning report: what is true now

The reader just woke up. They have thirty seconds of attention and a phone in their hand. They want three things, in this order: what do I have, what do you need from me, and did anything happen that I should know about. Give them that, in plain words.

Build the report from `night/log.md`, the checklist in `night/brief.md`, and `night/ledger.tsv` if it exists. The ledger is written by the optional guard, when it is installed: one line per command, web request, file edit and connector call that ran, with the time in UTC. Use it to check your own claims and to fill "Outside this folder". It is a cross-check and no proof of absence: an empty or missing ledger does not show that nothing happened. Without a ledger, build "Outside this folder" from the log and from what you remember doing, and say under "Not verified" that there was no ledger to check against.

If a report already exists and the user is asking what happened, summarize it in five lines and offer the details.

Write `night/report.md`:

```markdown
# Morning report · <date>

**In one line:** <the single most important true thing>

## You have
- <finished thing> · <where it is and how to open it> · proof: <how it was checked>

## Needs you
1. <action> (<time>) · <what it unlocks>
2. <…>

## Not done
- <item> · <why, in one line>

## Money
Spent: <amount>   Earned: <amount, or "not checked">

## Outside this folder
<everything sent, published, pushed, created or changed elsewhere, with where and when. Or: "Nothing.">

## Decisions I made for you
- <decision> · <reason> · <how to undo it>

## Not verified
- <what you could not check, and what checking it takes>
```

## Rules for the report

- **Lead with the truth.** If the goal was not reached, the one-liner says so. Zero is a number, so when it is zero, write zero.
- **Money is read, not assumed.** Write an amount under "Earned" only if you read it from the payment account, or if there was no way for anyone to pay. Otherwise write "not checked" and where to look. The same goes for "Spent".
- **No spin.** Do not call something done that is prepared, staged, drafted or "ready to". Say prepared. Describe results, not effort.
- **"Needs you" is the most valuable section.** Order it by what unlocks the most. Each item is one action that fits in two minutes, written so it can be done without reading anything else: the exact link, the exact button, the exact sentence to say back to you.
- **Everything outside the folder is listed,** even the harmless things. The human should never learn from somewhere else that something was sent or published.
- **Short.** The top three sections fit on one phone screen. Detail goes below them or stays in the log.
- **Their language.** Write the report in the language the user speaks to you in.

When the report is written, set `status: done` in `night/brief.md` if every item is ticked or logged as blocked. If the user interrupted the night and items remain, leave it on `paused`. Then tell the user what it says in two or three lines, starting with the one-liner.
