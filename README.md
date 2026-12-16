# dotfiles
My dotfiles

## Installation

```bash
./setup.sh
```

### Prerequisites
- Bash, Vim, and Git
- For full language support: Python, Go, Node.js

### After installation
After running `setup.sh`, open Vim and run `:PlugInstall` to install plugins.

Open any Go file in Vim and wait a bit so that the gopls setup can complete once. The file doesn't even have to contain any Go code. It will initialize `coc-go`.

### Tooling
Development tooling (linters, formatters, language servers) for Python, Go, JavaScript/TypeScript, Shell, Java, and more is configured in `provisioning/packages/`.

## Claude Code

`setup.sh` symlinks two directories into `~/.claude/` so that Claude Code configuration is version-controlled and portable across machines. Because the dotfiles repo may land at different paths on different machines, the symlinks always point into wherever the repo was cloned — never hardcoded absolute paths.

### `claude-skills/` → `~/.claude/skills`

Skills are prompt files that extend Claude Code with project-specific slash commands (e.g. `/review`, `/extract-adr`). Each skill is a markdown file that gets expanded into a full prompt when invoked.

Skills in this repo are global — they work across all projects.

### `claude-memory/` → `~/.claude/memory`

Memory files give Claude persistent context that survives across conversations. Claude writes to this directory automatically during sessions; commit the changes when they look correct.

There are four memory types:

| Type | Purpose |
|------|---------|
| `user` | Who you are — role, expertise, working style |
| `feedback` | How Claude should behave — corrections and confirmed approaches |
| `project` | In-flight work context: goals, constraints, decisions not visible in the code |
| `reference` | Pointers to external systems (Linear projects, Grafana boards, Slack channels) |

`MEMORY.md` inside the directory is an index file Claude maintains automatically — it lists all memory files with one-line descriptions and is always loaded into context.

## Screen and tmux

`screenrc` is the primary config. `tmux.conf` is a translation of it for hosts that only have tmux (e.g. heracles), and the two must be kept in sync: when you change one, update the other. `setup.sh` links both into place.

`shell/bin/screen` is a shim that translates the common Screen invocations (list, attach, create, quit) to tmux. If a real `screen` is on `PATH` it runs that instead, so it is safe on every host.

### Screen inside Screen

On WSL2 every terminal starts inside Screen. Starting tmux on heracles from there nests one multiplexer inside the other. Both use the prefix `Ctrl-j`, so the outer one always catches it, and both status bars end up at the bottom. Options:

1. **Different prefix and status position for the inner tmux.** For example `Ctrl-k` and a status bar at the top. Each layer has its own key and bar, with nothing to pass through. Costs two prefixes in muscle memory, and `tmux.conf` stops being a plain translation of `screenrc`, so the sync note would need rewording. Simplest and most predictable.
2. **Detect the nesting.** tmux checks at server start whether `$TERM` starts with `screen` and only then uses the alternate prefix and top status bar. Plain terminals keep `Ctrl-j`. Automatic, but the setting comes from whichever client started the tmux server, so a server first started from a nested login keeps it when later attached from a plain terminal. Needs a check that `TERM` actually arrives as `screen*` over ssh.
3. **Don't nest.** Ssh to heracles from a terminal that is not inside Screen, or turn off the local auto-start for those windows. Gives up the outer layer, which is the one that survives a lost connection to heracles itself.
4. **Pass the prefix through.** Do nothing. `Ctrl-j j` sends a literal `Ctrl-j` to the inner tmux, so a new inner window is `Ctrl-j j c`. Works today, but awkward.

No option is implemented yet.
