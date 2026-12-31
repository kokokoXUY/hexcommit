#!/bin/sh
# The GitHub Action: keeps one comment on a pull request, with the hexagram of
# its latest commit. All it needs is the hash. It never checks out or runs
# anything from the pull request, and it never fails the job.

notice() { echo "::notice title=HexCommit::$*"; }

# Everything in git-hex except the command line.
lib=$(mktemp) || exit 0
sed '/^main "\$@"$/,$d' "$(dirname "$0")/git-hex" >"$lib"
# shellcheck disable=SC1090
. "$lib"
rm -f "$lib"

case $HEX_LANG in
en | zh | both) ;;
*) notice "lang is '$HEX_LANG', but only en, zh and both exist. Using en." && HEX_LANG=en ;;
esac
case $HEX_SHA in
*[!0-9a-f]* | '') notice 'no commit to look at' && exit 0 ;;
esac
short=$(printf %.7s "$HEX_SHA")

# --- the comment we left last time ------------------------------------------

# Its first line is <!-- hexcommit:47:d29f5dd -->. Only our own comments count.
id='' last='' last_sha=''
comments="repos/$HEX_REPO/issues/$HEX_PR/comments"
if [ -n "$HEX_PR" ]; then
  ours=$(gh api --paginate "$comments?per_page=100" --jq '.[]
    | select(.user.login == "github-actions[bot]" and (.body | startswith("<!-- hexcommit:")))
    | "\(.id) \(.body | split("\n")[0])"' 2>/dev/null)
  read -r id _ mark _ <<EOF
$ours
EOF
  mark=${mark#hexcommit:}
  last=${mark%%:*} last_sha=${mark#*:}
  case $last in [1-9] | [1-5][0-9] | 6[0-4]) ;; *) last='' ;; esac
fi

# --- the new one ------------------------------------------------------------

in_chinese() {
  hexagram "$primary"
  case $omen in
  good) verdict=吉 advice='**今日宜合并。** 趁卦还没变，抓紧。' ;;
  bad) verdict=凶 advice='**今日不宜合并。** 再推一个 commit，就能换一卦。' ;;
  *) verdict=平 advice='**合不合并，卦上没说。** 去问 reviewer。' ;;
  esac
  printf '### %s 第 %s 卦 · %s · %s\n\n> %s\n\n%s\n' \
    "$(glyph "$primary")" "$primary" "$han" "$verdict" "$zh" "$advice"
  [ -n "$last" ] || return 0
  hexagram "$last"
  case $omen in good) verdict=吉 ;; bad) verdict=凶 ;; *) verdict=平 ;; esac
  printf '\n命已改，上一卦是%s，%s。\n' "$han" "$verdict"
}

in_english() {
  hexagram "$primary"
  case $omen in
  good) advice='**A good day to merge.** Be quick, the next push changes it.' ;;
  bad) advice='**Not a day to merge.** Push another commit to change its fate.' ;;
  *) advice='**The hexagram has no opinion on merging.** Ask a reviewer.' ;;
  esac
  printf '### %s Hexagram %s · %s %s · %s omen\n\n> %s\n\n%s\n' \
    "$(glyph "$primary")" "$primary" "$han" "$name" "$omen" "$en" "$advice"
  [ -n "$last" ] || return 0
  hexagram "$last"
  printf '\nFate amended. It was %s %s, a %s omen.\n' "$han" "$name" "$omen"
}

comment() {
  printf '<!-- hexcommit:%s:%s -->\n' "$primary" "$short"
  case $HEX_LANG in
  zh) in_chinese ;;
  en) in_english ;;
  both) in_chinese && echo && in_english ;;
  esac
  printf '\n<sub>%s · [HexCommit](https://github.com/kokokoXUY/hexcommit)</sub>\n' "$short"
}

cast "$HEX_SHA"
body=$(comment)
[ -z "${GITHUB_STEP_SUMMARY:-}" ] || printf '%s\n' "$body" >>"$GITHUB_STEP_SUMMARY"

if [ -z "$HEX_PR" ]; then
  notice 'not a pull request, the hexagram is in the job summary'
elif [ "$last_sha" = "$short" ]; then
  echo "The comment already shows $short."
elif if [ -n "$id" ]; then
  gh api -X PATCH "repos/$HEX_REPO/issues/comments/$id" -f body="$body" --silent
else
  gh api "$comments" -f body="$body" --silent
fi; then
  echo "Cast a hexagram for $short."
else
  notice 'could not comment, the hexagram is in the job summary. The workflow needs "pull-requests: write", and pull requests from forks need the pull_request_target event.'
fi
exit 0
