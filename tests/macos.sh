# shellcheck shell=bash
# Run from the repository root with bash tests/macos.sh.
set -euo pipefail

test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
export test_dir XDG_CONFIG_HOME="$test_dir/config"
unset WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_DESKTOP DESKTOP_SESSION ROFI_RETV
mkdir -p "$XDG_CONFIG_HOME/snippy/work"
printf '%s' "Hello \$USER {cursor}{clipboard}" >"$XDG_CONFIG_HOME/snippy/work/greeting card"
printf '##richsnippet\n<b>bold</b>' >"$XDG_CONFIG_HOME/snippy/bold"
printf 'a\\b\nsecond line\n' >"$test_dir/original"
cp "$test_dir/original" "$test_dir/clipboard"

# Exercise the real command line without touching a desktop or the system clipboard.
uname() { echo Darwin; }
choose() {
  cat >"$test_dir/menu"
  printf '%s\n' 'work/greeting card'
  return "${choose_status:-0}"
}
fzf() { grep -x "${mock_choice:-bold}"; }
pbpaste() { cat "$test_dir/clipboard"; }
pbcopy() { cat >"$test_dir/clipboard"; }
textutil() {
  [[ "$*" == "-convert rtf -format html -noload -stdin -stdout" ]] || return 1
  printf 'RTF:'
  cat
}
osascript() {
  if [[ $1 == -e ]]; then
    echo 1234
    return
  fi
  # The expanded clipboard text after {cursor} is 16 characters, including the last newline.
  [[ "$*" == "- 1234 16" ]] || return 1
  cat >"$test_dir/paste-script"
  cp "$test_dir/clipboard" "$test_dir/pasted"
  return "${paste_status:-0}"
}
export -f uname choose fzf pbpaste pbcopy textutil osascript

bash snippy
printf 'bold\nwork/greeting card\n' | cmp - "$test_dir/menu"
printf 'Hello %s a\\b\nsecond line\n' "$USER" | cmp - "$test_dir/pasted"
grep -q 'keystroke "v" using command down' "$test_dir/paste-script"
grep -q 'key code 123' "$test_dir/paste-script"
if command -v osacompile >/dev/null; then
  osacompile -o "$test_dir/paste.scpt" "$test_dir/paste-script"
fi
cmp "$test_dir/original" "$test_dir/clipboard"

# A rejected keystroke must also restore the clipboard and report failure.
if paste_status=1 bash snippy gui; then
  exit 1
fi
cmp "$test_dir/original" "$test_dir/clipboard"

# Ignore even nonempty picker output when the picker exits unsuccessfully.
mv "$test_dir/pasted" "$test_dir/previous"
choose_status=1 bash snippy gui || :
[[ ! -e "$test_dir/pasted" ]]
cmp "$test_dir/original" "$test_dir/clipboard"

# CLI leaves the selection on the clipboard and sends no keystrokes.
bash snippy cli
printf 'RTF:<b>bold</b>' | cmp - "$test_dir/clipboard"
[[ ! -e "$test_dir/pasted" ]]

# Text copied by the CLI can itself include a literal placeholder.
printf '%s' 'Copy {clipboard} and {clipboard}' >"$XDG_CONFIG_HOME/snippy/repeat"
printf '%s' '{clipboard}' >"$test_dir/clipboard"
mock_choice=repeat bash snippy cli
printf '%s' 'Copy {clipboard} and {clipboard}' | cmp - "$test_dir/clipboard"
