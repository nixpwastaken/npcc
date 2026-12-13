#!/usr/bin/env bash
# Remove the npcc command. Your config and template stay unless you pass --purge.
# Projects and Rex sessions npcc created are never touched.
#
#   ./uninstall.sh [--bin-dir DIR] [--purge]
set -euo pipefail

bin_dir="$HOME/.local/bin"
config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/npcc"
purge=0
while [ $# -gt 0 ]; do
  case "$1" in
    --bin-dir) [ -n "${2:-}" ] || { echo "uninstall: --bin-dir needs a value" >&2; exit 1; }; bin_dir="$2"; shift 2 ;;
    --purge)   purge=1; shift ;;
    -h|--help) sed -n '2,5p' "$0"; exit 0 ;;
    *)         echo "uninstall: unknown option: $1" >&2; exit 1 ;;
  esac
done

rm -f "$bin_dir/npcc" && echo "• removed $bin_dir/npcc"
if [ "$purge" = 1 ]; then
  rm -rf "$config_dir" && echo "• removed $config_dir"
else
  echo "• kept $config_dir (pass --purge to remove it)"
fi
