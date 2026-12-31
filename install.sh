#!/bin/sh
# Installs hexcommit: puts git-hex into ~/.local/bin and sets up the hook.
# On Windows that is ~/bin, which Git for Windows has on its PATH everywhere.
#
#   curl -fsSL https://raw.githubusercontent.com/kokokoXUY/hexcommit/main/install.sh | sh
#
# In PowerShell or cmd, let Git run the same line:
#
#   git -c alias.get="!curl -fsSL https://raw.githubusercontent.com/kokokoXUY/hexcommit/main/install.sh | sh" get
#
# HEXCOMMIT_BIN  another folder to install into
# HEXCOMMIT_URL  another place to download git-hex from

set -eu

say() { printf 'hexcommit: %s\n' "$*"; }
die() {
  say "$*" >&2
  exit 1
}

download() {
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$1" -o "$2"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$2" "$1"
  else
    die 'needs curl or wget to download git-hex'
  fi
}

main() {
  command -v git >/dev/null 2>&1 || die 'needs git'
  url=${HEXCOMMIT_URL:-https://raw.githubusercontent.com/kokokoXUY/hexcommit/main/git-hex}
  case $(uname -s) in
  CYGWIN*) bin=$HOME/.local/bin ;;
  *_NT*) bin=$HOME/bin ;;
  *) bin=$HOME/.local/bin ;;
  esac
  bin=${HEXCOMMIT_BIN:-$bin}
  program=$bin/git-hex

  if [ -e "$program" ] && ! grep -q '^# hexcommit - ' "$program"; then
    die "$program exists and is not hexcommit, leaving it alone"
  fi

  mkdir -p "$bin"
  bin=$(cd "$bin" && pwd)
  program=$bin/git-hex
  new=$program.new.$$
  trap 'rm -f "$new"' EXIT

  # Run from a clone, install that copy. Piped into sh, $0 is just "sh".
  case $0 in
  */install.sh | install.sh) here=$(dirname "$0") ;;
  *) here='' ;;
  esac
  if [ -n "$here" ] && [ -f "$here/git-hex" ]; then
    cp "$here/git-hex" "$new"
  else
    download "$url" "$new" || die "could not download $url"
  fi

  # A cut-off download or an error page must not become a command.
  [ "$(tail -n 1 "$new")" = '# end of hexcommit' ] && sh -n "$new" ||
    die 'the download is incomplete, nothing was installed'
  chmod 755 "$new"
  mv -f "$new" "$program"
  say "installed $program"
  git config --global hexcommit.installpath "$program" ||
    say 'could not write your global Git config, uninstall will leave git-hex in place'

  # The command is in place either way, so a hook left alone is not a failure.
  "$program" install || :

  case :$PATH: in
  *:"$bin":*) say 'try it now: git hex' ;;
  *)
    say "$bin is not on your PATH, so Git cannot find it yet. Add this to your shell profile:"
    printf '\n  export PATH="%s:$PATH"\n\n' "$bin"
    ;;
  esac
}

main
