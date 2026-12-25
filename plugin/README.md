# Seven Hours

Hand Claude a job before bed and wake up to finished work, or to the exact reason it isn't finished.

- `/bedtime` runs a two-minute pre-flight: it tests every login, tool and permission tonight's job needs while you can still fix them, and asks what Claude may spend, send and publish.
- `/night` is the protocol for the unattended hours: no waiting, blockers become detours, nothing counts as done without proof, nothing is invented.
- `/night-report` writes one page: what you have, what needs you, what did not get done, money spent and earned, and everything touched outside your folder.

This plugin is three skills, which are text files. It holds no scripts and no hooks, sends nothing anywhere, and switches off no permission checks.

Install:

```
/plugin install seven-hours --marketplace seven-hours-hq/seven-hours
```

Setup: none. Type `/bedtime` followed by what you want to wake up to.

An optional companion, Seven Hours Guard, adds two small shell hooks that nudge Claude to keep going and keep a local ledger of the night. It lives in the same repository: github.com/seven-hours-hq/seven-hours
