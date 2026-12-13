# npcc — new project, Claude Code

One command that sets up a new project for working with Claude Code inside
[Rex](https://www.superlogical.com/rex/docs):

```sh
npcc tox "A site to help me learn about working with electricity"
```

It creates the project folder, makes it a git repo with a starter `CLAUDE.md`,
and opens a Rex session for it with Claude already running. It's a plain shell
script: it does the same thing every time and uses no Claude tokens.

## Install

Requires: `git`, `jq`, [Rex](https://www.superlogical.com/rex/docs) and
[Claude Code](https://code.claude.com) (`claude`). The installer warns about
any that are missing. On macOS, `brew install jq` if you don't have it.

```sh
git clone https://github.com/nixpwastaken/npcc.git
cd npcc
./install.sh
```

The installer:

1. Copies `bin/npcc` to `~/.local/bin/npcc`.
2. Copies `templates/CLAUDE.md` to `~/.config/npcc/CLAUDE.md`, unless you
   already have one there. Your edits are never overwritten.
3. Writes your settings to `~/.config/npcc/config`. If the GitHub CLI (`gh`)
   is logged in, it uses your GitHub username and private noreply address
   (`ID+username@users.noreply.github.com`) as the git author for new
   projects, so your real email never lands in a public repo's history.
   Otherwise it asks; leave it blank to use your global git identity.
4. Tells you if `~/.local/bin` isn't on your `PATH`, and the line to add.

Options:

```sh
./install.sh --git-name NAME --git-email EMAIL   # set the git author yourself
./install.sh --projects-dir ~/code               # where projects go (default ~/Projects)
./install.sh --bin-dir /some/dir                 # where the command goes (default ~/.local/bin)
```

**Updating:** `git pull`, then `./install.sh` again. It replaces the command
and keeps your config and template.

**Uninstalling:** `./uninstall.sh` removes the command. Add `--purge` to also
remove `~/.config/npcc`. Projects and Rex sessions npcc created are never
touched.

## Usage

```sh
npcc NAME ["one-line description"]
```

`NAME` must be lowercase letters, digits, `.`, `_` or `-`: it becomes both
the folder name and the Rex session name.

Running it again for a project that already exists is safe: it skips the
setup and just reopens the project's Rex session. So `npcc tox` is also the
quickest way back to a project.

The first time Claude starts in a new folder, it asks **"Do you trust this
folder?"**. Answer yes; that's Claude Code's own check, once per folder.

## What it does, step by step

### 1. Safety checks

- Validates the name.
- Checks that `git`, `rex`, `jq` and `claude` are installed.
- Refuses if `~/Projects/NAME` exists and has files in it, so it can never
  overwrite real work. An empty folder is fine.

### 2. The project folder

- `git init -b main` makes it a git repo. Every change Claude makes can then
  be reviewed with `git diff` and undone.
- Sets the git author name and email **for this repo only** (from your
  config). Your global git settings are left alone.
- Writes `CLAUDE.md` from your template, filling in the project's name,
  description and git author. Claude Code reads `CLAUDE.md` automatically
  every time it starts in this folder, so it's where a project's standing
  instructions belong. Add to it as you go.
- Writes a `.gitignore` that keeps junk and secrets (`node_modules/`,
  `.DS_Store`, `.env`) out of git.
- Makes the first commit, so you have a clean starting point.

### 3. The Rex session

A session named after the project, with three tabs, all starting in the
project folder:

| Tab | Runs | For |
|---|---|---|
| `agent` | `claude` | Your Claude Code conversation |
| `dev` | a shell | Dev server, tests, anything long-running |
| `shell` | a shell | Your own git, `gh` and checks |

Starting Claude **inside the project folder** matters: Claude Code files its
conversation history and memory by the folder it was started in, so
everything stays with the project instead of piling up in your home folder.

Rex also remembers what ran in each tab: after a restart, it relaunches the
agent tab with `claude --resume`, continuing the same conversation.

### 4. Bringing it to the front

npcc selects the `agent` tab and asks the Rex app to show the new session.
That needs **Remote Control** turned on in Rex → Settings → General; if it's
off, npcc says so and you pick the session from Rex's session list instead.

## Customizing

| To change | Edit |
|---|---|
| What every new `CLAUDE.md` starts with | `~/.config/npcc/CLAUDE.md` |
| Projects folder, git author, agent command | `~/.config/npcc/config` |

The template can use `{{NAME}}`, `{{DESCRIPTION}}` and `{{GIT_AUTHOR}}`.

The config is a small shell file:

```sh
PROJECTS_DIR=/Users/you/Projects
GIT_NAME=yourname
GIT_EMAIL=12345+yourname@users.noreply.github.com
AGENT_CMD=(claude)
```

For one run, the environment variables `PROJECTS_DIR` and `NPCC_TEMPLATE`
override the config.

## Files

```
bin/npcc             the command
templates/CLAUDE.md  default template for new projects' CLAUDE.md
install.sh           installs the command, template and config
uninstall.sh         removes them
```
