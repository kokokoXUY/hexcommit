# HexCommit

**Your commit hash is a hexagram. Bad omen? Amend your fate.**

English | [简体中文](README.zh-CN.md)

![A commit draws hexagram 47, a bad omen. Amending it draws hexagram 11, a good omen.](demo/demo.gif)

```sh
curl -fsSL https://raw.githubusercontent.com/kokokoXUY/hexcommit/main/install.sh | sh
```

After every commit, HexCommit reads the new hash as one of the 64 hexagrams of
the I Ching and prints it with a one-line reading for programmers. If you do not
like the answer, `git commit --amend` changes the hash, and with it your fate.

It is a single shell script. It needs Git and nothing else, never goes online
after the install, and cannot stop a commit.

## Install

The command above puts `git-hex` into `~/.local/bin` and sets up the hook.
If you would rather read the code first:

```sh
git clone https://github.com/kokokoXUY/hexcommit
sh hexcommit/install.sh
```

| Your Git | Where it works |
|---|---|
| 2.54 or newer | In all your repositories, through your global Git config |
| older | In the repository you are in. Run `git hex install` in each one that should have it |

Uninstall everything, the program included:

```sh
git hex uninstall
```

Linux and macOS. On Windows, Git Bash should do, but nobody has tested it yet.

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
