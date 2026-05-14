# Pentest History Logger

A lightweight terminal activity logger for penetration testing labs, CTFs, Hack The Box machines, internal assessments, and general security research workflows.

The goal is simple: start a logging session before working on a target, open as many terminals as needed, and automatically save what happened in each terminal for later review, evidence collection, and report writing.

This project keeps two versions of every terminal session:

- a raw `.log` file with full terminal output captured by `script`;
- a readable `.readable.log` file organized by executed command, timestamp, working directory, output, and exit status.

> Built for authorized security testing and learning environments.

---

## Why this exists

When solving a box or performing a pentest, it is common to jump between multiple terminals:

- one terminal for enumeration;
- one for web fuzzing;
- one for SMB/LDAP/RPC;
- one for reverse shells;
- one for notes and quick tests.

Later, when writing a report or walkthrough, it is easy to forget exactly what command worked, what output was important, or which terminal had the useful evidence.

Pentest History Logger helps preserve that workflow automatically.

---

## Features

- Start/stop logging manually.
- Automatically logs new zsh terminals while a session is active.
- Creates one log per terminal.
- Continues numbering logs if you resume the same project another day.
- Saves full raw terminal output using `script`.
- Generates readable logs with command markers.
- Captures:
  - command timestamp;
  - current working directory;
  - command executed;
  - command output;
  - exit status;
  - session metadata.
- Supports custom:
  - output directory;
  - target IP/address;
  - description;
  - timestamp;
  - machine/project name.
- Keeps logs local and out of Git by default.

---

## Requirements

Tested on Kali Linux with zsh.

Required tools:

- `zsh`
- `bash`
- `python3`
- `script`
- `flock`
- `base64`
- `sed`
- `perl`

On Debian/Kali, these are usually already available. If needed:

```bash
sudo apt update
sudo apt install zsh util-linux python3 coreutils perl
```

---

## Installation

Clone the repository:

```bash
git clone git@github.com:YOUR_USERNAME/pentest-history-logger.git
cd pentest-history-logger
```

Run the installer:

```bash
./install.sh
source ~/.zshrc
```

The installer will:

- copy scripts into `~/bin`;
- copy the zsh integration into `~/.config/htb-history/htb-history.zsh`;
- add a managed source block to `~/.zshrc`;
- back up your previous `~/.zshrc`.

---

## Usage

Create or enter your target/project directory:

```bash
mkdir -p ~/labs/keeper
```

Start logging:

```bash
htb-history-start -o "$HOME/labs/keeper" -a "10.10.11.227" -d "HTB Keeper - enumeration and exploitation"
```

Open new terminals and work normally.

Each new terminal will automatically create logs under:

```text
~/labs/keeper/historylogs/
```

Example output:

```text
keeper_1.log
keeper_1.readable.log
keeper_2.log
keeper_2.readable.log
sessions.md
```

When you are done with a terminal, type:

```bash
exit
```

This ends the terminal recording and automatically renders the readable log.

When you are done with the whole project/session:

```bash
htb-history-stop
```

---

## Commands

### Start a session

```bash
htb-history-start -o "/path/to/project" -a "TARGET_IP" -d "description"
```

Options:

```text
-o, --output       Base project directory
-a, --address      Target IP, hostname, or address
-d, --description  Short project/session note
-t, --timestamp    Custom timestamp
-n, --name         Custom machine/project name
```

Example:

```bash
htb-history-start -o "$HOME/labs/acme-pentest" -a "192.168.56.10" -d "Internal lab assessment"
```

### Stop a session

```bash
htb-history-stop
```

This stops new terminals from being logged. Terminals already recording should be closed with:

```bash
exit
```

### Check status

```bash
htb-history-status
```

### Render one log manually

```bash
htb-history-render ~/labs/keeper/historylogs/keeper_1.log
```

Read it with:

```bash
less -R ~/labs/keeper/historylogs/keeper_1.readable.log
```

### Render all logs in a directory

```bash
htb-history-render-all ~/labs/keeper/historylogs
```

---

## Recommended workflow

```bash
mkdir -p ~/labs/target-name

htb-history-start \
  -o "$HOME/labs/target-name" \
  -a "10.10.10.10" \
  -d "Authorized pentest lab"

# Open multiple terminals and work.

htb-history-status

# Close each recording terminal with:
exit

# Stop session:
htb-history-stop

# Review readable logs:
less -R ~/labs/target-name/historylogs/target-name_1.readable.log
```

---

## Output structure

For a project located at:

```text
~/labs/keeper
```

The logger creates:

```text
~/labs/keeper/historylogs/
├── keeper_1.log
├── keeper_1.readable.log
├── keeper_2.log
├── keeper_2.readable.log
└── sessions.md
```

### Raw log

The `.log` file contains raw terminal output from `script`.

This is useful for:

- evidence preservation;
- raw terminal replay/review;
- debugging rendering issues;
- keeping the original unmodified record.

### Readable log

The `.readable.log` file is optimized for review and documentation.

It groups activity by command:

```text
[1] 2026-05-14 18:10:22 -0400
PWD: /home/kali/labs/keeper
$ nmap -sV -sC 10.10.11.227
--------------------------------------------------------------------------------
Nmap scan report...
[exit_status=0 finished_at=...]
```

Read with:

```bash
less -R file.readable.log
```

---

## Notes and limitations

This logger captures terminal workflows, but full-screen terminal applications can still produce noisy raw output.

Examples:

- `nano`
- `vim`
- `less`
- `man`
- `top`
- `htop`

The readable renderer improves reviewability, but for clean documentation it is still better to print final file contents with:

```bash
cat file
sed -n '1,160p' file
```

---

## Security and privacy

Do not commit real pentest logs, credentials, private IP ranges, client names, tokens, hashes, or sensitive evidence.

The `.gitignore` intentionally excludes generated logs.

Before pushing to GitHub, always verify:

```bash
git status
git diff --cached
```

---

## Uninstall

```bash
./uninstall.sh
source ~/.zshrc
```

Uninstall removes:

- installed `htb-history-*` commands from `~/bin`;
- zsh integration from `~/.config/htb-history`;
- the managed source block from `~/.zshrc`.

It does not delete your generated pentest logs.

---

## Roadmap

Possible future improvements:

- tmux integration;
- automatic Markdown report generation;
- per-command JSON export;
- asciinema integration;
- command tagging;
- project templates;
- sanitized export mode.

---

## Ethical use

Use this tool only in environments where you have explicit authorization to test, assess, or document activity.

It is intended for:

- personal labs;
- CTFs;
- Hack The Box / TryHackMe-style platforms;
- internal authorized testing;
- training and documentation workflows.