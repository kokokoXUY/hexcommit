<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
    <img src="assets/logo-light.svg" alt="HexCommit" width="600">
  </picture>
</p>

<p align="center">
  <b>Your commit hash is a hexagram. Bad omen? Amend your fate.</b>
</p>

<p align="center">
  <a href="https://github.com/kokokoXUY/hexcommit/actions/workflows/test.yml"><img src="https://img.shields.io/github/actions/workflow/status/kokokoXUY/hexcommit/test.yml?branch=main&label=tests&style=flat-square&labelColor=1f2328" alt="tests"></a>
  <a href="https://github.com/kokokoXUY/hexcommit/releases"><img src="https://img.shields.io/github/v/release/kokokoXUY/hexcommit?label=release&color=d1242f&style=flat-square&labelColor=1f2328" alt="release"></a>
  <a href="#install"><img src="https://img.shields.io/badge/dependencies-0-d1242f?style=flat-square&labelColor=1f2328" alt="dependencies"></a>
  <a href="git-hex"><img src="https://img.shields.io/badge/shell-POSIX-d1242f?style=flat-square&labelColor=1f2328" alt="shell"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-d1242f?style=flat-square&labelColor=1f2328" alt="license"></a>
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#use">Usage</a> ·
  <a href="#collect-all-64">Collect all 64</a> ·
  <a href="#pull-requests">Pull requests</a> ·
  <a href="#famous-commits">Famous commits</a> ·
  <a href="#how-a-hash-becomes-a-hexagram">How it works</a> ·
  <a href="README.zh-CN.md">简体中文</a>
</p>

<p align="center">
  <img src="demo/demo.gif" alt="A commit draws hexagram 47, a bad omen. Amending it draws hexagram 11, a good omen." width="760">
</p>

```sh
curl -fsSL https://raw.githubusercontent.com/kokokoXUY/hexcommit/main/install.sh | sh
```

After every commit, HexCommit reads the new hash as one of the 64 hexagrams of
the I Ching and prints it with a one-line reading for programmers. If you do not
like the answer, `git commit --amend` changes the hash, and with it your fate.

It is a single shell script. It needs Git and nothing else, never goes online
after the install, and cannot stop a commit.

## Install

The command above puts `git-hex` into `~/.local/bin` (`~/bin` on Windows) and
sets up the hook. It works on Linux, macOS and in Git Bash on Windows. In
PowerShell or cmd, let Git run it:

```sh
git -c alias.get="!curl -fsSL https://raw.githubusercontent.com/kokokoXUY/hexcommit/main/install.sh | sh" get
```

If you would rather read the code first:

```sh
git clone https://github.com/kokokoXUY/hexcommit
sh hexcommit/install.sh
```

| Your Git | Where it works |
|---|---|
| 2.54 or newer | In all your repositories, through your global Git config |
| older | In the repository you are in. For the others, run `git hex install` there, or `git hex install ~/code` for every repository in a folder |

Uninstall everything, the program included:

```sh
git hex uninstall
```

### Your existing hooks are safe

With Git 2.54 or newer, no hook file is touched. With an older Git:

- **You have no `post-commit` hook:** HexCommit creates one.
- **You have one, and it is a shell script:** HexCommit adds three marked lines
  at the top. Uninstalling removes those three lines and nothing else.
- **It is in another language, a symbolic link, switched off, or managed by a
  tool like husky:** HexCommit changes nothing and prints the line for you to add.

## Use

```sh
git hex                  # the current commit
git hex v1.0             # any commit, branch or tag
git hex --oneline HEAD~3
git hex --lang both      # zh, en or both
git hex dex              # the hexagrams you have collected
```

```
  ━━━ ━━━     #47 困 Exhausted · bad omen ䷮
  ━━━━━━━ ○   commit d29f5dd
  ━━━━━━━     Deadlocked deps, queued CI, one more meeting. Drink some water.
  ━━━ ━━━
  ━━━━━━━     changing to → #40 解 Release
  ━━━ ━━━
```

| Setting | Effect |
|---|---|
| `git config --global hexcommit.lang zh` | `zh`, `en` or `both`. The default follows your locale |
| `git config --global hexcommit.style oneline` | One line instead of the card |
| `git config hook.hexcommit.enabled false` | Off in this repository (Git 2.54 or newer) |
| `HEXCOMMIT=off git commit` | Skip it once |

HexCommit stays quiet during a rebase, in CI, and wherever there is no terminal.
`NO_COLOR` and Git's own `color.ui` are respected.

## Collect all 64

`git hex dex` shows which hexagrams a repository has drawn so far. When a commit
draws a new one, the card says so.

```
  Hexagram dex · 19 of 64 collected

   1 ??     2 坤     3 ??     4 ??     5 ??     6 ??     7 师     8 比
   9 ??    10 履    11 ??    12 否    13 同人  14 ??    15 ??    16 ??
  17 ??    18 ??    19 临    20 ??    21 噬嗑  22 贲    23 ??    24 复
  25 ??    26 大畜  27 ??    28 ??    29 坎    30 ??    31 ??    32 ??
  33 遁    34 ??    35 ??    36 明夷  37 ??    38 ??    39 ??    40 ??
  41 ??    42 ??    43 ??    44 ??    45 ??    46 ??    47 ??    48 ??
  49 ??    50 ??    51 ??    52 ??    53 ??    54 归妹  55 丰    56 ??
  57 ??    58 兑    59 ??    60 节    61 ??    62 ??    63 ??    64 未济

  Commits       26
  Most drawn    #7 师 Army, 3 times
  Bad omens     15% (19% is average)
  Completion    about 281 more commits, if fate is fair
```

That is the real history of [tasseographer](https://github.com/dmotz/tasseographer).
A full set takes about 300 commits on average, and you need the twelve bad omens
too. So think twice before you amend one away.

Options go to `git log`, so you can compare: `git hex dex --author=alice`, or
`git hex dex --since=2026-01-01`.

## Pull requests

Your whole team can share the blame. This GitHub Action casts a hexagram for
every pull request:

> ### ䷮ Hexagram 47 · 困 Exhausted · bad omen
>
> Deadlocked deps, queued CI, one more meeting. Drink some water.
>
> **Not a day to merge.** Push another commit to change its fate.

```yaml
# .github/workflows/hexagram.yml
name: hexagram
on: pull_request
permissions:
  pull-requests: write
jobs:
  cast:
    runs-on: ubuntu-latest
    steps:
      - uses: kokokoXUY/hexcommit@v0.4.0
        with:
          lang: en   # or zh, or both
```

It keeps a single comment up to date and remembers the previous hexagram. It is
a joke, not a gate: it never fails, and never blocks a merge.

It only looks at the commit hash and never checks out or runs any code from the
pull request. GitHub lets no workflow comment on pull requests from forks unless
it runs `on: pull_request_target`. Without that, the hexagram is in the job summary.

## Famous commits

| | Commit | Hexagram | Reading |
|---|---|---|---|
| Linux, first commit in Git | [`1da177e`](https://github.com/torvalds/linux/commit/1da177e4c3f41524e886b7f1b8a0c1fc7321cac2) | 40 解 Release, good | The three-day bug is solved. It was a typo. |
| Git, first commit | [`e83c516`](https://github.com/git/git/commit/e83c5163316f89bfbde7d9ab23ca2e25604af290) | 41 损 Decrease, good | Minus 400 lines, zero features lost. The best kind of commit. |
| Bitcoin, first commit | [`4405b78`](https://github.com/bitcoin/bitcoin/commit/4405b78d6059e536c36974088a8ed4d9f0f29898) | 60 节 Limits, neutral | Rate limit reached. The API needs a break, and so do you. |
| Node.js, first commit | [`9d7895c`](https://github.com/nodejs/node/commit/9d7895c567e8f38abfff35da1b6d6d6a0a06f9aa) | 1 乾 Force, good | All lines solid, all checks green. Push before the tests notice. |
| OpenSSL, Heartbleed goes in | [`4817504`](https://github.com/openssl/openssl/commit/4817504d069b4c5082161b02a22116ad75f822b1) | 54 归妹 Hasty Match, **bad** | You married that dependency without reading its README. |
| OpenSSL, Heartbleed is fixed | [`96db902`](https://github.com/openssl/openssl/commit/96db9023b881d7cd9f379b0c154650d6c108e9a3) | 24 复 Return, good | Reverting is also progress. The build is green again. |
| xz, the backdoor | [`cf44e4b`](https://github.com/tukaani-project/xz/commit/cf44e4b7f5dfdbf8c78aef377c10f71e274f63c0) | 45 萃 Gathering, good | Everyone showed up and the meeting reached a decision. |

The hashes are real, and the readings were not written for them. And no, the I Ching
does not detect backdoors.

## How a hash becomes a hexagram

Take the first five hex digits of the hash. That is 20 bits, and the first 18 are
used. Every three bits make one line, and the lines are stacked from the bottom up.

| 1s in the three bits | Line | Drawn as | Chance |
|---|---|---|---|
| 3 | old yang, about to change | `━━━━━━━ ○` | 1/8 |
| 2 | young yin | `━━━ ━━━` | 3/8 |
| 1 | young yang | `━━━━━━━` | 3/8 |
| 0 | old yin, about to change | `━━━ ━━━ ×` | 1/8 |

For `d29f5dd`, the digits `d29f5` are `1101 0010 1001 1111 0101`. The six lines are
`110 100 101 001 111 101`, which stack up to 困, number 47. Its fifth line is old
yang. Turn it into yin and you get 解, number 40: the hexagram it is changing to.

These are the odds of the traditional three-coin method, and all 64 hexagrams are
equally likely.

## Bad omens

Twelve of the 64 are bad, so about one commit in five:

屯 3, 讼 6, 否 12, 蛊 18, 剥 23, 大过 28, 坎 29, 明夷 36, 睽 38, 蹇 39, 困 47, 归妹 54.

Before you argue with fate:

- **Amend only what you have not pushed.** An amended commit is a new commit, and
  replacing a pushed one means a force push.
- **Wait a second.** Git dates have a resolution of one second, so an unchanged
  commit amended within the same second keeps its hash. HexCommit tells you when
  that happens.
- 蒙, number 4, has an opinion on people who keep asking the same question.

## Contributing

The readings live in the `hexagram` function of [`git-hex`](git-hex), one entry per
hexagram. Funnier ones are welcome, in either language. Then run the tests:

```sh
sh test/run.sh
```

## Related

[tasseographer](https://github.com/dmotz/tasseographer) was finding omens in Git
hashes back in 2016. It looks for dictionary words in them.

## License

[MIT](LICENSE)
