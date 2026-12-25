# Seven Hours

**Hand Claude a job before bed. Wake up to finished work, or to the exact reason it isn't finished.**

Seven Hours is a small plugin for [Claude Code](https://code.claude.com) (desktop app or terminal), for people who leave Claude working while they sleep. It is three skills, plain text, and it does three things.

| When | Command | What happens |
|---|---|---|
| Before bed, two minutes | `/bedtime` | Claude tests every login, tool and permission tonight's job needs while you can still fix them, and asks what it may spend, send and publish. You get one card. |
| During the night | `/night` | It works the checklist and does not wait for you. A blocker becomes a detour. Nothing counts as done without proof. |
| In the morning | `/night-report` | One page: what you have, what needs you, what did not get done, money spent and earned, and everything it touched outside your folder. |

## Why it exists

Just after midnight a founder said to Claude: "I'm going to sleep. In seven hours you will have earned me twenty euros." Then went to bed.

Within minutes the night was decided. Nobody was signed in to GitHub, so nothing could be published. There was no checkout, so nothing could be sold. The one person who could fix either was asleep.

Nothing was wrong with the building. What was missing was two minutes of checking while a human was still awake. This plugin is those two minutes, and it was written that same night. Earned by morning: €0.

This is the card the pre-flight would have shown:

```
PRE-FLIGHT  ·  earn €20 by morning
You wake up to: a product page with a working buy button

FIX BEFORE YOU SLEEP
✗ GitHub: nobody is signed in  →  sign in  (1 min)
✗ Checkout: none. An email address is not a checkout  →  create a payment link  (3 min)

READY
✓ Web access
✓ git installed
✓ 178 GB free

SLIP   spend €0 · send nothing · publish nothing

Without the fixes you would wake up to: a finished product on this computer, €0, and a to-do list.
```

## Install

With a terminal:

```
claude plugin install seven-hours --marketplace seven-hours-hq/seven-hours
```

Or, inside a session: `/plugin install seven-hours --marketplace seven-hours-hq/seven-hours`

Without a terminal, say this to Claude:

> Install the Seven Hours skills from github.com/seven-hours-hq/seven-hours. Follow the INSTALL.md in that repository.

Start a new session afterwards. If another plugin already uses one of the command names, use the long form, such as `/seven-hours:bedtime`. Then, before you go to bed:

```
/bedtime have the landing page for my spring offer finished and tested by morning
```

### Optional: the guard

The plugin is text only: three skills, no scripts. If you also want two small shell scripts watching the night, install the guard next to it:

```
claude plugin install seven-hours-guard --marketplace seven-hours-hq/seven-hours
```

One script asks Claude to keep going until the morning report exists. The other keeps a local ledger of what ran. The skills work without them.

## The slip

Three things can hurt while you sleep, so the pre-flight asks about each. Anything you did not say yes to is a no.

- **Spend.** Default: nothing.
- **Send.** Default: drafts only.
- **Publish.** Default: prepare everything, publish nothing.

Claude is also told to delete nothing outside the work folder and to create no accounts, unless you say so in your own words. The slip is a set of instructions to the agent. It is not a lock: Claude Code's own permission checks stay in charge of what can actually run.

Seven Hours does not switch off any of Claude's own permission checks, and it never suggests that you do.

## What it puts on your computer

The plugin is three skills, which are text files: [`bedtime`](plugin/skills/bedtime/SKILL.md), [`night`](plugin/skills/night/SKILL.md) and [`night-report`](plugin/skills/night-report/SKILL.md). Nothing else: no scripts, no hooks.

The optional guard, only if you install it, adds two small shell scripts that run as hooks:

- [`keep-going.sh`](guard/scripts/keep-going.sh) runs when Claude is about to stop. If a night is active in that session and there is no morning report yet, it asks Claude to continue with the checklist. It lets go as soon as the report exists, or after three nudges in a row without progress. When the time you said you would be back has passed, it asks once for the report and then lets go. It tells Claude that stopping at a login or an approval is correct.
- [`ledger.sh`](guard/scripts/ledger.sh) writes one line per command, web request, file edit and connector call to `night/ledger.tsv` in your project. The report skill tells Claude to check its claims against it. It is a cross-check, and an empty ledger proves nothing.

Both scripts do nothing unless the top of `night/brief.md` in your project says `status: active`. Nothing is sent anywhere. The ledger holds the start of each command. Some common secret formats are masked, which is a courtesy and no guarantee, so treat the file as private: the `night` folder gets its own `.gitignore` so it is never committed.

## Briefs

A brief is a ready-made job for a night: a few blanks to fill in, a method, the rules that stop the usual 3am mistakes, and a definition of done. Three are free in [`briefs/`](briefs/):

- [01 · Landing page for one offer](briefs/01-landing-page.md)
- [04 · Competitor teardown](briefs/04-competitor-teardown.md)
- [14 · Inbox to drafts](briefs/14-inbox-to-drafts.md)

Paste [`HOUSE-RULES.md`](briefs/HOUSE-RULES.md) under a brief if you use it without the plugin.

## Status and limits

Version 0.2. Be aware of what has and has not been checked:

- The guard's two scripts pass 39 tests against sample hook input (`sh tests/hooks.sh`), and both plugins pass `claude plugin validate`.
- The skills, the scripts and the briefs (the three here and the 21 in the paid set) were read cold by fresh Claude agents with no context, and the problems they found were fixed. The skills, the scripts and the eight most sensitive briefs went through a second round.
- The plugin was written during one night and has not yet been through many real nights. If something breaks, open an issue with what you saw.
- The skills need nothing but Claude Code. The guard's scripts need `sh`, which macOS and Linux have. On Windows they need Git Bash.
- Your computer has to stay awake: plugged in, lid open, sleep prevented.
- A usage limit or a dropped connection ends the night, and nothing restarts it. That happened on the night this was built.
- A brief makes a good night likelier. It does not make an AI incapable of mistakes. Read what it made before you use it, and read every draft before it goes out under your name.

## License

MIT. See [LICENSE](LICENSE).

Seven Hours is not affiliated with Anthropic. Claude is a trademark of Anthropic, PBC.
