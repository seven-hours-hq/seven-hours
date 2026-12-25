# Installing Seven Hours (instructions for Claude)

The user asked you to install Seven Hours. Do the first option that works, and nothing more.

## Option 1: the `claude` command exists

Check with `claude --version`. If it prints a version, run:

```
claude plugin install seven-hours --marketplace seven-hours-hq/seven-hours
```

If that form is not accepted (older versions), run these two instead:

```
claude plugin marketplace add seven-hours-hq/seven-hours
claude plugin install seven-hours@seven-hours
```

This installs the three skills. They are text files: no scripts and no hooks.

Only if the user asks for the guard as well, also run:

```
claude plugin install seven-hours-guard --marketplace seven-hours-hq/seven-hours
```

The guard adds two small shell hooks. Tell the user what they do before you install it: one asks Claude to keep going until the morning report exists, the other keeps a local ledger of what ran.

## Option 2: no `claude` command

Copy the three skills into the user's personal skills folder. Create the folders if they do not exist.

| Save to | From |
|---|---|
| `~/.claude/skills/bedtime/SKILL.md` | `https://raw.githubusercontent.com/seven-hours-hq/seven-hours/main/plugin/skills/bedtime/SKILL.md` |
| `~/.claude/skills/night/SKILL.md` | `https://raw.githubusercontent.com/seven-hours-hq/seven-hours/main/plugin/skills/night/SKILL.md` |
| `~/.claude/skills/night-report/SKILL.md` | `https://raw.githubusercontent.com/seven-hours-hq/seven-hours/main/plugin/skills/night-report/SKILL.md` |

If a file with that name already exists, stop and ask the user before overwriting it.

This installs `/bedtime`, `/night` and `/night-report`, which is the whole plugin. The optional guard (two shell hooks) cannot be installed this way. The skills work without it.

## Afterwards

1. Tell the user which files you wrote or which commands you ran.
2. Tell them to start a new session and type `/bedtime` followed by what they want to wake up to.

Do not edit the user's settings files, do not change the permission mode, and do not install anything else.
