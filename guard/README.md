# Seven Hours Guard

The optional companion to [Seven Hours](../README.md). Seven Hours itself is three skills, which are text files. This adds two small shell scripts that run as hooks, for people who want something other than instructions watching the night.

- [`keep-going.sh`](scripts/keep-going.sh) runs when Claude is about to stop. If a night is active in that session and there is no morning report yet, it asks Claude to continue with the checklist. It lets go as soon as the report exists, or after three nudges in a row without progress. When the time you said you would be back has passed, it asks once for the report and then lets go. It tells Claude that stopping at a login or an approval is correct.
- [`ledger.sh`](scripts/ledger.sh) writes one line per command, web request, file edit and connector call to `night/ledger.tsv` in your project. The report skill checks its claims against it. It is a cross-check, and an empty ledger proves nothing.

Both scripts do nothing unless the top of `night/brief.md` in your project says `status: active`. Nothing is sent anywhere, and no permission checks are switched off. The ledger holds the start of each command. Some common secret formats are masked, which is a courtesy and no guarantee, so treat the file as private.

Install, next to the main plugin:

```
claude plugin install seven-hours-guard --marketplace seven-hours-hq/seven-hours
```

The scripts need `sh` (macOS and Linux have it; on Windows use Git Bash). They pass 39 tests against sample hook input: `sh tests/hooks.sh` from the repository root.
