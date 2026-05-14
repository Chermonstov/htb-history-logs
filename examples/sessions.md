# Example session metadata

This file shows the kind of session metadata generated automatically inside a target/project `historylogs/` directory.

```md
## Session 20260514-182100
- Machine: keeper
- Base dir: /home/kali/labs/keeper
- Log dir: /home/kali/labs/keeper/historylogs
- Started at: 2026-05-14 18:21:00 -0400
- Address: 10.10.11.227
- Description: HTB Keeper - enumeration and exploitation
- Stopped at: 2026-05-14 20:10:35 -0400
```

Generated files may look like:

```text
keeper_1.log
keeper_1.readable.log
keeper_2.log
keeper_2.readable.log
sessions.md
```

Recommended reading command:

```bash
less -R keeper_1.readable.log
```