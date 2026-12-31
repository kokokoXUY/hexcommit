#!/bin/sh
# Runs everything in a throwaway folder with its own HOME and Git config.
#
#   sh test/run.sh                       git-hex under /bin/sh
#   TEST_SHELL=/bin/bash sh test/run.sh  git-hex under another shell, as sh

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(cd "$(mktemp -d)" && pwd -P)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' INT TERM

passed=0 failed=0
ok() {
  if [ "$2" = "$3" ]; then
    passed=$((passed + 1))
  else
    failed=$((failed + 1))
    printf 'FAIL %s\n  want: %s\n  got:  %s\n' "$1" "$2" "$3"
  fi
}
has() {
  case $3 in
  *"$2"*) passed=$((passed + 1)) ;;
  *)
    failed=$((failed + 1))
    printf 'FAIL %s\n  want text: %s\n  got: %s\n' "$1" "$2" "$3"
    ;;
  esac
}

# Git for Windows has no real symbolic links or executable bits, and programs
# from outside its shell want C:/ paths.
case $(uname -s) in
*_NT*) windows=1 && native() { cygpath -m "$1"; } ;;
*) windows='' && native() { printf '%s\n' "$1"; } ;;
esac
url() { case $1 in /*) echo "file://$1" ;; *) echo "file:///$1" ;; esac; }

# --- a clean world ----------------------------------------------------------

unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE HEXCOMMIT HEXCOMMIT_BIN HEXCOMMIT_URL
unset LC_CTYPE LC_MESSAGES LANG NO_COLOR
export HOME="$tmp/home" GIT_CONFIG_GLOBAL="$tmp/home/.gitconfig" GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com
export GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
export LC_ALL=en_US.UTF-8
mkdir -p "$HOME" "$tmp/bin" "$tmp/old"
: >"$GIT_CONFIG_GLOBAL"

# git-hex as installed, under the shell being tested.
if [ -n "$windows" ]; then
  cp "$root/git-hex" "$tmp/bin/git-hex"
else
  ln -s "${TEST_SHELL:-/bin/sh}" "$tmp/sh"
  { echo "#!$tmp/sh" && tail -n +2 "$root/git-hex"; } >"$tmp/bin/git-hex"
fi
chmod +x "$tmp/bin/git-hex"

# A Git that claims to be old, so the file hook is tested on every machine.
# It starts git-hex itself: the real Git would put its own folder first in PATH.
real_git=$(command -v git)
cat >"$tmp/old/git" <<EOF
#!/bin/sh
case \$1 in
version) echo 'git version 2.47.3' ;;
hex) shift && exec git-hex "\$@" ;;
*) exec "$real_git" "\$@" ;;
esac
EOF
chmod +x "$tmp/old/git"
base_path=$PATH
PATH=$tmp/old:$tmp/bin:$base_path

# A commit at a chosen time, so its hash is always the same. The clock is a
# file because commit mostly runs in $( ), where a variable would be lost.
echo 1700000000 >"$tmp/clock"
commit() {
  now=$(($(cat "$tmp/clock") + 1))
  echo $now >"$tmp/clock"
  GIT_AUTHOR_DATE="$now +0000" GIT_COMMITTER_DATE="$now +0000" \
    HEXCOMMIT=${show-always} git commit -q --allow-empty "$@" 2>&1
}
repo() {
  rm -rf "$tmp/a repo"
  git init -q "$tmp/a repo" 2>/dev/null
  cd "$tmp/a repo" || exit 1
  git checkout -q -b main
}

# --- casting and texts ------------------------------------------------------

(
  sed '/^main "\$@"$/,$d' "$root/git-hex" >"$tmp/lib.sh"
  # shellcheck disable=SC1091
  . "$tmp/lib.sh"

  try() {
    cast "$1"
    ok "cast $1" "$2" "$lines > $primary > $changed"
  }
  # Three real commits, worked out by hand from the rules.
  try 12c36a1 ' 0 1 2 1 1 2 > 47 > 58'
  try 3d5afc9 ' 1 3 1 2 2 2 > 11 > 36'
  try 063692f ' 0 1 1 2 2 1 > 18 > 26'
  try fffff00 ' 3 3 3 3 3 3 > 1 > 2'
  try 00000ff ' 0 0 0 0 0 0 > 2 > 1'
  try 0000300 ' 0 0 0 0 0 0 > 2 > 1' # the last two bits do not count
  try 053977a ' 0 1 1 2 1 2 > 48 > 5' # 000 001 010 011 100 101

  # The famous commits in the README.
  try 1da177e4c3f4 ' 0 3 2 1 0 2 > 40 > 17'
  try e83c5163316f ' 3 1 0 2 2 1 > 41 > 18'
  try 4405b78d6059 ' 1 1 0 0 1 2 > 60 > 43'
  try 9d7895c567e8 ' 1 3 1 3 1 1 > 1 > 37'
  try 4817504d069b ' 1 1 0 1 2 2 > 54 > 34'
  try 96db9023b881 ' 1 2 2 2 2 2 > 24 > 24'
  try cf44e4b7f5df ' 2 2 2 1 1 2 > 45 > 45'

  # tally() repeats the casting in awk, so the two must agree.
  i=1
  while [ $i -le 30 ]; do
    h=$(printf '%05x' $((i * 34603 % 1048576)))
    cast "$h"
    # shellcheck disable=SC2046
    set -- $(echo "$h" | tally)
    ok "tally counts one for $h" 1 "$1"
    shift "$primary"
    ok "tally agrees with cast on $h" 1 "$1"
    ok "tally stops at $h" '' "$(echo "$h" | tally "$primary")"
    i=$((i + 1))
  done

  # King Wen order: every number once, and each pair is the same figure
  # upside down, or inverted when it is symmetrical.
  flip() { echo $((($1 & 1) << 5 | ($1 & 2) << 3 | ($1 & 4) << 1 | ($1 & 8) >> 1 | ($1 & 16) >> 3 | ($1 & 32) >> 5)); }
  i=0
  while [ $i -lt 64 ]; do
    king_wen $((i >> 3)) $((i & 7))
    eval "figure_$number=$i"
    i=$((i + 1))
  done
  i=1
  while [ $i -lt 64 ]; do
    eval "a=\${figure_$i:-none} b=\${figure_$((i + 1)):-none}"
    want=$(flip "$a")
    [ "$want" != "$a" ] || want=$((63 - a))
    ok "King Wen pair $i" "$want" "$b"
    i=$((i + 2))
  done

  i=1 bad=0 names='|'
  while [ $i -le 64 ]; do
    han='' name='' omen='' zh='' en=''
    hexagram $i
    ok "hexagram $i is complete" yes "$([ -n "$han" ] && [ -n "$name" ] && [ -n "$zh" ] && echo yes)"
    case $omen in good | neutral) ;; bad) bad=$((bad + 1)) ;; *) ok "omen of $i" valid "$omen" ;; esac
    ok "hexagram $i has ASCII English" '' "$(printf %s "$name$en" | LC_ALL=C tr -d ' -~')"
    ok "hexagram $i fits 80 columns" yes "$([ ${#en} -le 66 ] && [ ${#en} -gt 0 ] && echo yes || echo "${#en}")"
    # Bytes minus UTF-8 continuation bytes = characters; no char is over 2 wide.
    chars=$(printf %s "$zh" | LC_ALL=C tr -d '\200-\277' | wc -c)
    ok "hexagram $i fits 80 columns in Chinese" yes "$([ "$chars" -le 33 ] && echo yes || echo "$chars")"
    case $names in *"|$han|"* | *"|$name|"*) ok "name of $i" unique "$han $name" ;; esac
    names="$names$han|$name|"
    i=$((i + 1))
  done
  ok 'number of bad omens' 12 $bad
  ok 'first glyph' '䷀' "$(glyph 1)"
  ok 'last glyph' '䷿' "$(glyph 64)"

  for line in '#!/bin/sh' '#!/usr/bin/env bash' '#! /bin/dash -e' '#!/usr/bin/env -S zsh -f'; do
    ok "shell: $line" yes "$(echo "$line" | is_posix_shell && echo yes || echo no)"
  done
  for line in '#!/usr/bin/env python3' '#!/usr/bin/fish' '#!/bin/csh' 'echo hi' '' '#!'; do
    ok "not a shell: $line" no "$(echo "$line" | is_posix_shell && echo yes || echo no)"
  done

  echo "$passed $failed" >"$tmp/counts"
)
read -r passed failed <"$tmp/counts"

# --- git hex ----------------------------------------------------------------

cd "$tmp" || exit 1
has 'outside a repository' 'not in a Git repository' "$(git hex 2>&1)"
repo
has 'no commits yet' 'HEAD is not a commit here' "$(git hex 2>&1)"
commit -m one >/dev/null
git tag -a v1 -m v1
first=$(git rev-parse HEAD)
ok 'default is HEAD' "$(git hex "$first")" "$(git hex)"
ok 'annotated tag' "$(git hex)" "$(git hex v1)"
has 'names the commit' "commit $(git rev-parse --short HEAD)" "$(git hex)"
has 'no such commit' 'nope is not a commit here' "$(git hex nope 2>&1)"
has 'unknown option' 'unknown option --nope' "$(git hex --nope 2>&1)"
has 'bad language' 'zh, en or both' "$(git hex --lang fr 2>&1)"
ok 'errors fail' 1 "$(git hex nope 2>/dev/null; echo $?)"
ok 'success is 0' 0 "$(git hex >/dev/null; echo $?)"
ok 'one line' 1 "$(git hex --oneline | wc -l | tr -d ' ')"
has 'English by default' 'omen' "$(git hex)"
has 'Chinese locale' '卦' "$(LC_ALL=zh_CN.UTF-8 git hex)"
has '--lang wins over locale' '卦' "$(git hex --lang zh)"
ok 'plain terminals get ASCII' '' "$(LC_ALL=C git hex | LC_ALL=C tr -d ' -~\n')"
escapes() { git hex | LC_ALL=C tr -dc '\033' | wc -c | tr -d ' '; }
ok 'no colour in a pipe' 0 "$(escapes)"
git config color.ui always
ok 'color.ui' yes "$([ "$(escapes)" -gt 0 ] && echo yes)"
ok 'NO_COLOR' 0 "$(NO_COLOR=1 escapes)"
git config color.hexcommit false
ok 'color.hexcommit wins over color.ui' 0 "$(escapes)"
git config color.hexcommit always && git config color.ui never
ok 'and the other way round' yes "$([ "$(escapes)" -gt 0 ] && echo yes)"
git config --remove-section color

# PowerShell and cmd set no locale, so Windows is asked for its language.
bare() { (unset LC_ALL && PATH=$tmp/fake:$PATH && export MSYSTEM="$1" && git hex); }
mkdir "$tmp/fake"
printf '#!/bin/sh\n[ "$1" = -uU ] && echo zh_CN.UTF-8\n' >"$tmp/fake/locale" && chmod +x "$tmp/fake/locale"
has 'no locale, Chinese Windows' '卦' "$(bare MINGW64)"
echo 'echo de_DE.UTF-8' >"$tmp/fake/locale"
has 'no locale, any other Windows' '━━━' "$(bare MINGW64)"
[ -n "$windows" ] || ok 'no locale elsewhere means ASCII' '' "$(bare '' | LC_ALL=C tr -d ' -~\n')"
git config hexcommit.lang both
has 'language setting' '卦' "$(git hex)"
git config hexcommit.style oneline
ok 'style setting' 1 "$(git hex | wc -l | tr -d ' ')"

# --- git hex dex -------------------------------------------------------------

repo
has 'dex without commits' 'no commits to look at' "$(git hex dex 2>&1)"
drawn='|' n=0
while [ $n -lt 12 ]; do
  commit -m $n >/dev/null
  drawn="$drawn$(git hex --oneline | cut -d' ' -f2)|"
  n=$((n + 1))
done
unique=$(echo "$drawn" | tr '|' '\n' | grep '#' | sort -u | wc -l | tr -d ' ')
out=$(git hex dex)
has 'dex counts what was drawn' "$unique of 64 collected" "$out"
has 'dex counts the commits' 'Commits       12' "$out"
has 'dex knows the time left' 'more commits, if fate is fair' "$out"
has 'dex takes git log options' 'no commits to look at' "$(git hex dex --author=nobody 2>&1)"
has 'dex limits the history' 'Commits       5' "$(git hex dex -n 5)"
has 'dex in Chinese' "已集齐 $unique/64" "$(LC_ALL=zh_CN.UTF-8 git hex dex 2>/dev/null)"
ok 'dex on plain terminals' '' "$(LC_ALL=C git hex dex | LC_ALL=C tr -d ' -~\n')"

# --- the file hook, Git before 2.54 -----------------------------------------

repo
hook=.git/hooks/post-commit
rm -rf .git/hooks
has 'fresh install' 'created .git/hooks/post-commit' "$(git hex install)"
has 'installing twice' 'already installed' "$(git hex install)"
out=$(commit -m one)
has 'shows after a commit' 'omen' "$out"
has 'the first one is new' 'New in your dex · 1 of 64' "$out"
figure() { git hex --oneline "$@" | cut -d' ' -f2; }
n=0 again='' # until a hexagram comes up a second time
while [ $n -lt 60 ] && [ -z "$again" ]; do
  out=$(commit -m "again $n")
  git log --skip=1 --format=%H >"$tmp/before"
  while read -r h; do
    [ "$(figure "$h")" != "$(figure)" ] || { again=$out && break; }
  done <"$tmp/before"
  n=$((n + 1))
done
has 'a repeated hexagram shows' 'omen' "$again"
case $again in *'New in your dex'*) ok 'a repeat is not new' '' "$again" ;; esac
ok 'quiet without a terminal' '' "$(show='' commit -m two)"
ok 'HEXCOMMIT=off' '' "$(show=off commit -m three)"

# Reroll until both kinds of omen have come up.
seen_bad='' seen_other='' tries=0
while [ $tries -lt 200 ] && { [ -z "$seen_bad" ] || [ -z "$seen_other" ]; }; do
  out=$(commit --amend --no-edit)
  case $out in *'bad omen'*) seen_bad=$out ;; *) seen_other=$out ;; esac
  tries=$((tries + 1))
done
has 'bad omen offers amend' 'git commit --amend --no-edit' "$seen_bad"
case $seen_other in *amend*) ok 'other omens stay quiet about it' '' "$seen_other" ;; esac

tries=0
while [ $tries -lt 200 ]; do
  case $(commit --amend --no-edit) in *'bad omen'*) break ;; esac
  tries=$((tries + 1))
done
echo $(($(cat "$tmp/clock") - 1)) >"$tmp/clock" # the same second again
before=$(git rev-parse HEAD)
out=$(commit --amend --no-edit)
ok 'same second, same hash' "$before" "$(git rev-parse HEAD)"
has 'says why nothing changed' 'Same second, same hash' "$out"

git checkout -q -b side HEAD
for n in 1 2 3; do echo $n >"$n" && git add "$n" && commit -m "s$n" >/dev/null; done
git checkout -q main
commit -m ahead >/dev/null
git checkout -q side
out=$(HEXCOMMIT=always git rebase main 2>&1)
case $out in *omen*) ok 'quiet during rebase' '' "$out" ;; *) ok 'rebase works' "$(git rev-parse main)" "$(git merge-base main side)" ;; esac
git checkout -q main
out=$(HEXCOMMIT=always git cherry-pick side~2 side~1 side 2>&1)
case $out in *omen*) ok 'quiet while picking several' '' "$out" ;; esac
git worktree add -q "$tmp/tree" side 2>/dev/null
has 'works in a worktree' 'omen' "$(cd "$tmp/tree" && commit -m w)"
git worktree remove --force "$tmp/tree"

mv "$tmp/bin/git-hex" "$tmp/gone"
ok 'commits work without git-hex' ' 0' "$(commit -m gone) $?"
printf '#!/bin/sh\nexit 3\n' >"$tmp/bin/git-hex" && chmod +x "$tmp/bin/git-hex"
ok 'commits work with a broken git-hex' ' 0' "$(commit -m broken) $?"
mv -f "$tmp/gone" "$tmp/bin/git-hex"

has 'uninstall' 'removed .git/hooks/post-commit' "$(git hex uninstall --local)"
ok 'the hook we created is gone' no "$([ -e $hook ] && echo yes || echo no)"
has 'uninstalling twice' 'not installed' "$(git hex uninstall --local)"

# --- hooks that were there first ---------------------------------------------

theirs() {
  rm -rf .git/hooks && mkdir .git/hooks
  printf "$1" >$hook
  chmod "${2:-755}" $hook
  cp -p $hook "$tmp/theirs"
}
same() { cmp -s $hook "$tmp/theirs" && ls -l $hook "$tmp/theirs" | cut -c1-10 | uniq | wc -l | tr -d ' '; }

theirs '#!/usr/bin/env bash\nset -e\necho mine >&2\nexit 0' 750
has 'joins an existing hook' 'added to your existing' "$(git hex install)"
out=$(commit -m both)
has 'their hook still runs' 'mine' "$out"
has 'ours runs too, despite exit 0' 'omen' "$out"
has 'leaves the rest' 'the rest is untouched' "$(git hex uninstall --local)"
ok 'restored byte for byte, same mode' 1 "$(same)"

theirs '#!/usr/bin/env python3\nprint("hi")\n'
has 'python hook' 'not a shell script' "$(git hex install 2>&1)"
ok 'python hook untouched' 1 "$(same)"
has 'shows how to do it by hand' 'git-hex --hook file' "$(git hex install 2>&1)"

if [ -z "$windows" ]; then
  theirs '#!/bin/sh\necho off\n' 644
  has 'switched-off hook' 'not executable' "$(git hex install 2>&1)"
  ok 'switched-off hook untouched' 1 "$(same)"

  theirs '#!/bin/sh\necho linked\n'
  mv $hook tracked.sh && ln -s ../../tracked.sh $hook
  has 'linked hook' 'symbolic link' "$(git hex install 2>&1)"
  ok 'linked hook untouched' yes "$([ -L $hook ] && cmp -s $hook "$tmp/theirs" && echo yes)"
  rm tracked.sh $hook
fi

git config core.hooksPath .husky/_
has 'husky and friends' 'another tool manages them' "$(git hex install 2>&1)"
ok 'their folder untouched' no "$([ -e .husky ] && echo yes || echo no)"
git config --unset core.hooksPath

git hex install >/dev/null
echo 'echo added later' >>$hook
git hex uninstall --local >/dev/null
has 'keeps lines added to our file' 'echo added later' "$(cat $hook)"

rm -f $hook && git hex install >/dev/null
grep -v '<<< hexcommit' $hook >"$tmp/edited" && echo 'echo precious' >>"$tmp/edited"
cat "$tmp/edited" >$hook
has 'refuses to guess after edits' 'remove them by hand' "$(git hex uninstall --local 2>&1)"
has 'edited hook untouched' 'echo precious' "$(cat $hook)"

# --- a folder full of repositories --------------------------------------------

folders() {
  rm -rf "$tmp/code"
  for r in one 'two words' deep/er/three .hidden/four node_modules/five; do
    git init -q "$tmp/code/$r" 2>/dev/null && rm -rf "$tmp/code/$r/.git/hooks"
  done
  git init -q "$tmp/code/husky" 2>/dev/null && git -C "$tmp/code/husky" config core.hooksPath .husky
  mkdir "$tmp/empty"
}
folders
out=$(cd "$tmp" && git hex install code)
has 'a folder: how many' 'set up in 3 of 4 repositories' "$out"
has 'a folder: a name with a space' 'code/two words: created .git/hooks/post-commit' "$out"
has 'a folder: says what it left alone' 'code/husky: left your hooks alone' "$out"
ok 'a folder: hooks are there' 3 "$(find "$tmp/code" -name post-commit | wc -l | tr -d ' ')"
has 'a folder: twice' 'one: already installed' "$(git hex install "$tmp/code")"
cd "$tmp/code/deep/er/three" && has 'a folder: it works' 'omen' "$(commit -m one)"
cd "$tmp" || exit 1
has 'a folder: uninstall' 'one: removed .git/hooks/post-commit' "$(git hex uninstall "$tmp/code")"
ok 'a folder: all hooks are gone' '' "$(find "$tmp/code" -name post-commit)"
has 'the repository itself counts' 'set up in 1 of 1' "$(git hex install "$tmp/code/one")"
has 'a folder without repositories' 'no Git repositories' "$(git hex install "$tmp/empty" 2>&1)"
has 'no such folder' 'is not a folder' "$(git hex install "$tmp/code" "$tmp/nope" 2>&1)"
ok 'and then nothing is installed' no "$([ -e "$tmp/code/deep/er/three/.git/hooks/post-commit" ] && echo yes || echo no)"
for wrong in --all '' ; do has "install '$wrong'" 'usage: git hex install' "$(git hex install "$wrong" 2>&1)"; done
rm -rf "$tmp/empty"

# --- install.sh --------------------------------------------------------------

repo
rm -rf .git/hooks
mv "$tmp/bin/git-hex" "$tmp/git-hex"
out=$(HEXCOMMIT_BIN="$tmp/bin" HEXCOMMIT_URL=$(url "$(native "$root/git-hex")") sh <"$root/install.sh" 2>&1)
has 'piped installer' "installed $tmp/bin/git-hex" "$out"
has 'piped installer adds the hook' 'created .git/hooks/post-commit' "$out"
has 'installed command works' 'hexcommit 0' "$(git hex --version)"
git config --global hexcommit.lang zh
has 'full uninstall' "deleted $(native "$tmp/bin/git-hex")" "$(git hex uninstall)"
ok 'nothing left behind' 'no no ' "$([ -e "$tmp/bin/git-hex" ] && echo yes || echo no) $([ -e $hook ] && echo yes || echo no) $(cat "$GIT_CONFIG_GLOBAL")"

out=$(HEXCOMMIT_BIN="$HOME/new bin" sh "$root/install.sh" 2>&1)
has 'installer from a clone' "installed $HOME/new bin/git-hex" "$out"
has 'mentions a missing PATH' 'not on your PATH' "$out"
"$HOME/new bin/git-hex" uninstall >/dev/null
out=$(sh "$root/install.sh" 2>&1)
case $windows in 1) home_bin=$HOME/bin ;; *) home_bin=$HOME/.local/bin ;; esac
has 'the usual folder' "installed $home_bin/git-hex" "$out"
"$home_bin/git-hex" uninstall >/dev/null

head -n 300 "$root/git-hex" >"$tmp/half"
out=$(HEXCOMMIT_BIN="$tmp/bin" HEXCOMMIT_URL=$(url "$(native "$tmp/half")") sh <"$root/install.sh" 2>&1)
has 'cut-off download' 'incomplete' "$out"
ok 'cut-off download leaves nothing' '' "$(ls "$tmp/bin")"
echo 'someone else' >"$tmp/bin/git-hex"
out=$(HEXCOMMIT_BIN="$tmp/bin" sh "$root/install.sh" 2>&1)
has 'foreign git-hex' 'leaving it alone' "$out"
ok 'foreign git-hex untouched' 'someone else' "$(cat "$tmp/bin/git-hex")"
mv -f "$tmp/git-hex" "$tmp/bin/git-hex"

# --- the GitHub Action --------------------------------------------------------

if command -v jq >/dev/null; then
  mkdir "$tmp/gh"
  cat >"$tmp/gh/gh" <<'EOF'
#!/bin/sh
# Answers questions from comments.json and writes down everything else.
[ ! -e "$FAKE/broken" ] || exit 1
question='' notes=''
while [ $# -gt 0 ]; do
  case $1 in
  --jq) question=$2 ;;
  -X) notes="method $2
" ;;
  repos/*) notes="${notes}path $1
" ;;
  body=*) notes=$notes${1#body=} ;;
  esac
  shift
done
if [ -n "$question" ]; then
  jq -r "$question" "$FAKE/comments.json" | tr -d '\r'
else
  printf '%s\n' "$notes" >"$FAKE/sent"
fi
EOF
  chmod +x "$tmp/gh/gh"
  comments() { printf '[%s]' "$1" >"$tmp/gh/comments.json"; }
  action() { # <hash> [<pull request>] [<language>]
    rm -f "$tmp/gh/sent" "$tmp/gh/summary"
    said=$(FAKE=$tmp/gh PATH=$tmp/gh:$PATH GITHUB_STEP_SUMMARY=$tmp/gh/summary \
      HEX_SHA=$1 HEX_PR=${2-7} HEX_LANG=${3-en} HEX_REPO=o/r "${TEST_SHELL:-/bin/sh}" "$root/action.sh" 2>&1)
    code=$? sent=$(cat "$tmp/gh/sent" 2>/dev/null)
  }
  first=d29f5dd000000000000000000000000000000000 second=9cbb757000000000000000000000000000000000
  someone='{"id":1,"user":{"login":"mallory"},"body":"<!-- hexcommit:1:9cbb757 -->\nmine"}'
  other='{"id":2,"user":{"login":"github-actions[bot]"},"body":"coverage went up"}'
  ours='{"id":3,"user":{"login":"github-actions[bot]"},"body":"<!-- hexcommit:47:d29f5dd -->\n### old"}'

  comments "$someone,$other"
  action $first
  has 'action: a new comment' 'path repos/o/r/issues/7/comments
<!-- hexcommit:47:d29f5dd -->
### ䷮ Hexagram 47 · 困 Exhausted · bad omen' "$sent"
  has 'action: advice' 'Not a day to merge' "$sent"
  case $sent in *'Fate amended'*) ok 'action: no fate to amend yet' '' "$sent" ;; esac
  has 'action: job summary' 'Hexagram 47' "$(cat "$tmp/gh/summary")"
  action $first 7 zh
  has 'action: Chinese' '第 47 卦 · 困 · 凶' "$sent"
  action $first 7 both
  has 'action: both languages' '再推一个 commit' "$sent"
  has 'action: both languages' 'Push another commit' "$sent"
  action $first 7 fr
  has 'action: unknown language' 'Using en' "$said"

  comments "$someone,$other,$ours"
  action $second
  has 'action: updates its own comment' 'method PATCH
path repos/o/r/issues/comments/3
<!-- hexcommit:11:9cbb757 -->' "$sent"
  has 'action: remembers the old fate' 'It was 困 Exhausted, a bad omen' "$sent"
  action $first
  ok 'action: nothing new, nothing sent' '' "$sent"

  action $first ''
  ok 'action: outside a pull request' '0 ' "$code $sent"
  action 'x; touch pwned'
  ok 'action: not a hash' '0 ' "$code $sent"
  touch "$tmp/gh/broken"
  action $first
  has 'action: may not comment' 'pull_request_target' "$said"
  ok 'action: never fails the job' 0 $code
  has 'action: summary even then' 'Hexagram 47' "$(cat "$tmp/gh/summary")"
else
  echo 'skip: testing the GitHub Action needs jq'
fi

# --- the config hook, Git 2.54 and later --------------------------------------

PATH=$tmp/bin:$base_path
# shellcheck disable=SC2046
set -- $(git version)
minor=${3#*.}
if [ "${3%%.*}" -gt 2 ] || [ "${minor%%[!0-9]*}" -ge 54 ]; then
  repo
  theirs '#!/usr/bin/env python3\nimport sys\nprint("snake", file=sys.stderr)\n'
  has 'global install' 'all your repositories' "$(git hex install)"
  ok 'the command is stored as written' "$(sed -n "s/^CONFIG_COMMAND='\(.*\)'$/\1/p" "$root/git-hex")" \
    "$(git config --global hook.hexcommit.command)"
  git hex install >/dev/null
  out=$(commit -m one)
  has 'shows after a commit (config)' 'omen' "$out"
  has 'their hook still runs (config)' 'snake' "$out"
  ok 'their hook file is untouched' 1 "$(same)"
  ok 'installing twice draws once' 1 "$(echo "$out" | grep -c omen)"

  theirs '#!/bin/sh\n'
  PATH=$tmp/old:$PATH git hex install >/dev/null
  ok 'both kinds of hook draw once' 1 "$(commit -m two | grep -c omen)"
  PATH=$tmp/old:$PATH git-hex uninstall --local >/dev/null

  has 'local uninstall explains' 'hook.hexcommit.enabled false' "$(git hex uninstall --local)"
  git config hook.hexcommit.enabled false
  ok 'switched off in one repository' '' "$(commit -m three)"
  git config --unset hook.hexcommit.enabled

  has 'global uninstall' 'removed from your global Git config' "$(git hex uninstall)"
  ok 'global config is clean' '' "$(cat "$GIT_CONFIG_GLOBAL")"
  has 'local install' 'for this repository' "$(git hex install --local)"
  has 'local install shows' 'omen' "$(commit -m four)"
  git hex uninstall --local >/dev/null
  ok 'local uninstall' '' "$(commit -m five)"

  folders
  has 'a folder (config)' 'set up in 4 of 4 repositories' "$(git hex install "$tmp/code")"
  ok 'a folder leaves the global config alone' '' "$(cat "$GIT_CONFIG_GLOBAL")"
  cd "$tmp/code/husky" && has 'works next to husky (config)' 'omen' "$(commit -m one)"
else
  echo "skip: config hooks need Git 2.54, this is $3"
fi

echo "$passed passed, $failed failed (git-hex under ${TEST_SHELL:-/bin/sh}, Git $3)"
[ "$failed" -eq 0 ]
