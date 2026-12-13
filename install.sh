#!/usr/bin/env bash
# Install npcc for the current user. Safe to re-run: it updates the command
# and keeps your existing config and CLAUDE.md template.
#
#   ./install.sh [--bin-dir DIR] [--projects-dir DIR]
#                [--git-name NAME] [--git-email EMAIL]
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bin_dir="$HOME/.local/bin"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/npcc"
opt_projects="" opt_name="" opt_email=""

die()  { printf 'install: %s\n' "$*" >&2; exit 1; }
need() { [ $# -ge 2 ] && [ -n "$2" ] || die "$1 needs a value"; }

while [ $# -gt 0 ]; do
  case "$1" in
    --bin-dir)      need "$@"; bin_dir="$2"; shift 2 ;;
    --projects-dir) need "$@"; opt_projects="$2"; shift 2 ;;
    --git-name)     need "$@"; opt_name="$2"; shift 2 ;;
    --git-email)    need "$@"; opt_email="$2"; shift 2 ;;
    -h|--help)      sed -n '2,7p' "$0"; exit 0 ;;
    *)              die "unknown option: $1 (see --help)" ;;
  esac
done

# ---- 1. dependencies (warn only: npcc checks again when it runs) -------------
missing=""
for cmd in git jq rex claude; do
  command -v "$cmd" >/dev/null || missing="$missing $cmd"
done
[ -n "$missing" ] && echo "! not installed yet:$missing (npcc needs them to run)"

# ---- 2. the command -----------------------------------------------------------
mkdir -p "$bin_dir"
install -m 755 "$repo/bin/npcc" "$bin_dir/npcc"
echo "• installed $bin_dir/npcc"

# ---- 3. CLAUDE.md template (never overwrite your edits) ----------------------
mkdir -p "$config_dir"
if [ -f "$config_dir/CLAUDE.md" ]; then
  if cmp -s "$repo/templates/CLAUDE.md" "$config_dir/CLAUDE.md"; then
    echo "• template $config_dir/CLAUDE.md is up to date"
  else
    echo "• kept your template $config_dir/CLAUDE.md (differs from the repo's; diff them to see what changed)"
  fi
else
  cp "$repo/templates/CLAUDE.md" "$config_dir/CLAUDE.md"
  echo "• installed template $config_dir/CLAUDE.md"
fi

# ---- 4. config: start from the existing one, apply flags, fill gaps ----------
PROJECTS_DIR="$HOME/Projects" GIT_NAME="" GIT_EMAIL="" AGENT_CMD=(claude)
had_config=0
if [ -f "$config_dir/config" ]; then
  # shellcheck source=/dev/null
  . "$config_dir/config"; had_config=1
fi
[ -n "$opt_projects" ] && PROJECTS_DIR="$opt_projects"
[ -n "$opt_name" ]     && GIT_NAME="$opt_name"
[ -n "$opt_email" ]    && GIT_EMAIL="$opt_email"

if [ -z "$GIT_NAME" ] || [ -z "$GIT_EMAIL" ]; then
  # GitHub's private noreply address, if the GitHub CLI is logged in.
  if command -v gh >/dev/null && gh_id="$(gh api user --jq '"\(.login) \(.id)"' 2>/dev/null)"; then
    login="${gh_id% *}"; id="${gh_id#* }"
    [ -z "$GIT_NAME" ]  && GIT_NAME="$login"
    [ -z "$GIT_EMAIL" ] && GIT_EMAIL="$id+$login@users.noreply.github.com"
    echo "• git identity from your GitHub login: $GIT_NAME <$GIT_EMAIL>"
  elif [ -t 0 ]; then
    [ -z "$GIT_NAME" ]  && read -r -p "Git author name for new projects (blank = global git config): " GIT_NAME
    [ -z "$GIT_EMAIL" ] && read -r -p "Git author email for new projects (blank = global git config): " GIT_EMAIL
  fi
fi

{
  echo "# npcc settings. Written by install.sh; safe to edit by hand."
  printf 'PROJECTS_DIR=%q\n' "$PROJECTS_DIR"
  printf 'GIT_NAME=%q\n' "$GIT_NAME"
  printf 'GIT_EMAIL=%q\n' "$GIT_EMAIL"
  printf 'AGENT_CMD=('; printf '%q ' "${AGENT_CMD[@]}"; printf ')\n'
} > "$config_dir/config.tmp"
mv "$config_dir/config.tmp" "$config_dir/config"
[ "$had_config" = 1 ] && echo "• updated $config_dir/config" || echo "• wrote $config_dir/config"
sed 's/^/    /' "$config_dir/config" | tail -n +2

# ---- 5. PATH -----------------------------------------------------------------
case ":$PATH:" in
  *":$bin_dir:"*) echo "✓ done. Try: npcc my-project \"what it is\"" ;;
  *) echo "! $bin_dir is not on your PATH. Add this to ~/.zshrc (or ~/.bashrc), then open a new terminal:"
     echo "    export PATH=\"$bin_dir:\$PATH\"" ;;
esac
