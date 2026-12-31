<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
    <img src="assets/logo-light.svg" alt="HexCommit" width="600">
  </picture>
</p>

<p align="center">
  <b>每个 commit hash 都是一卦。抽到凶卦？amend 改命。</b>
</p>

<p align="center">
  <a href="https://github.com/kokokoXUY/hexcommit/actions/workflows/test.yml"><img src="https://img.shields.io/github/actions/workflow/status/kokokoXUY/hexcommit/test.yml?branch=main&label=tests&style=flat-square&labelColor=1f2328" alt="tests"></a>
  <a href="https://github.com/kokokoXUY/hexcommit/releases"><img src="https://img.shields.io/github/v/release/kokokoXUY/hexcommit?label=release&color=d1242f&style=flat-square&labelColor=1f2328" alt="release"></a>
  <a href="#安装"><img src="https://img.shields.io/badge/dependencies-0-d1242f?style=flat-square&labelColor=1f2328" alt="dependencies"></a>
  <a href="git-hex"><img src="https://img.shields.io/badge/shell-POSIX-d1242f?style=flat-square&labelColor=1f2328" alt="shell"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-d1242f?style=flat-square&labelColor=1f2328" alt="license"></a>
</p>

<p align="center">
  <a href="#安装">安装</a> ·
  <a href="#使用">使用</a> ·
  <a href="#集齐六十四卦">集齐六十四卦</a> ·
  <a href="#pr-算卦">PR 算卦</a> ·
  <a href="#名-commit-的卦">名 commit 的卦</a> ·
  <a href="#起卦规则">起卦规则</a> ·
  <a href="README.md">English</a>
</p>

<p align="center">
  <img src="demo/demo.zh-CN.gif" alt="第一次提交抽到第 47 卦困，凶。amend 之后变成第 11 卦泰，吉。" width="760">
</p>

```sh
curl -fsSL https://raw.githubusercontent.com/kokokoXUY/hexcommit/main/install.sh | sh
```

每次 `git commit` 之后，HexCommit 用新的 hash 起一卦，在终端里显示易经六十四卦之一，
再配一句程序员版解读。不满意就 `git commit --amend`：hash 变了，命也就变了。

整个工具就是一个 shell 脚本，只依赖 Git。装好之后不联网，也不会影响正常提交。

## 安装

上面的命令会把 `git-hex` 放进 `~/.local/bin`（Windows 上是 `~/bin`），并设置好 hook。
Linux、macOS 和 Windows 的 Git Bash 都能用。如果你用 PowerShell 或 cmd，就让 Git 来运行它：

```sh
git -c alias.get="!curl -fsSL https://raw.githubusercontent.com/kokokoXUY/hexcommit/main/install.sh | sh" get
```

想先看代码再装：

```sh
git clone https://github.com/kokokoXUY/hexcommit
sh hexcommit/install.sh
```

| 你的 Git | 生效范围 |
|---|---|
| 2.54 及以上 | 所有仓库，通过全局 Git 配置生效 |
| 更早的版本 | 当前仓库。其他仓库里再运行一次 `git hex install`，或者用 `git hex install ~/code` 一次装好整个文件夹 |

卸载，连程序一起删除：

```sh
git hex uninstall
```

### 不会动坏你已有的 hook

Git 2.54 及以上完全不碰 hook 文件。更早的版本分几种情况：

- **没有 `post-commit` hook**：新建一个。
- **已经有，而且是 shell 脚本**：在开头加三行带标记的代码，卸载时只删这三行。
- **用别的语言写的、是软链接、没有启用，或者由 husky 之类的工具管理**：什么都不改，
  只告诉你该手动加哪一行。

## 使用

```sh
git hex                  # 当前 commit
git hex v1.0             # 任意 commit、分支或标签
git hex --oneline HEAD~3
git hex --lang both      # zh、en 或 both
git hex dex              # 看看集齐了哪些卦
```

```
  ━━━ ━━━     第 47 卦 · 困 · 凶 ䷮
  ━━━━━━━ ○   commit d29f5dd
  ━━━━━━━     依赖锁死，CI 排队，方案还在会上。先喝口水。
  ━━━ ━━━
  ━━━━━━━     变卦 → 40 解
  ━━━ ━━━
```

| 设置 | 作用 |
|---|---|
| `git config --global hexcommit.lang zh` | `zh`、`en` 或 `both`，默认跟随系统语言 |
| `git config --global hexcommit.style oneline` | 只显示一行，不显示卡片 |
| `git config hook.hexcommit.enabled false` | 在当前仓库关闭（Git 2.54 及以上） |
| `HEXCOMMIT=off git commit` | 只跳过这一次 |

rebase 期间、CI 里，以及没有终端的地方，HexCommit 不会输出任何内容。
它也遵守 `NO_COLOR` 和 Git 自己的 `color.ui` 设置。

## 集齐六十四卦

`git hex dex` 显示这个仓库抽到过哪些卦。提交时抽到没见过的新卦，卡片上会提示。

```
  六十四卦图鉴 · 已集齐 19/64

   1 ??     2 坤     3 ??     4 ??     5 ??     6 ??     7 师     8 比
   9 ??    10 履    11 ??    12 否    13 同人  14 ??    15 ??    16 ??
  17 ??    18 ??    19 临    20 ??    21 噬嗑  22 贲    23 ??    24 复
  25 ??    26 大畜  27 ??    28 ??    29 坎    30 ??    31 ??    32 ??
  33 遁    34 ??    35 ??    36 明夷  37 ??    38 ??    39 ??    40 ??
  41 ??    42 ??    43 ??    44 ??    45 ??    46 ??    47 ??    48 ??
  49 ??    50 ??    51 ??    52 ??    53 ??    54 归妹  55 丰    56 ??
  57 ??    58 兑    59 ??    60 节    61 ??    62 ??    63 ??    64 未济

  提交总数   26
  最常抽到   7 师，3 次
  凶卦比例   15%（平均 19%）
  集齐全部   按概率还要大约 281 次提交
```

上面是 [tasseographer](https://github.com/dmotz/tasseographer) 的真实提交历史。
集齐一套平均要 300 次左右的提交，12 个凶卦也缺一不可。所以 amend 掉凶卦之前，先想清楚。

后面的参数会交给 `git log`，可以拿来互相比较：`git hex dex --author=alice`，
或者 `git hex dex --since=2026-01-01`。

## PR 算卦

让全队一起认命。这个 GitHub Action 会给每个 PR 算一卦：

> ### ䷮ 第 47 卦 · 困 · 凶
>
> 依赖锁死，CI 排队，方案还在会上。先喝口水。
>
> **今日不宜合并。** 再推一个 commit，就能换一卦。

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
          lang: zh   # 也可以是 en 或 both
```

每个 PR 只有一条评论，推了新 commit 就原地更新，还会写上一卦是什么。它只是个玩笑，
不会让检查失败，也不会拦住合并。

它只看 commit hash，不会检出或运行 PR 里的任何代码。来自 fork 的 PR，GitHub 只允许
`on: pull_request_target` 的工作流发评论；不用它的话，卦会显示在任务摘要里。

## 名 commit 的卦

| | commit | 卦 | 解读 |
|---|---|---|---|
| Linux 在 Git 里的第一个 commit | [`1da177e`](https://github.com/torvalds/linux/commit/1da177e4c3f41524e886b7f1b8a0c1fc7321cac2) | 40 解，吉 | 卡了三天的 bug 解开了。是个拼写错误。 |
| Git 的第一个 commit | [`e83c516`](https://github.com/git/git/commit/e83c5163316f89bfbde7d9ab23ca2e25604af290) | 41 损，吉 | 删了 400 行，功能一个没少。最好的那种 commit。 |
| 比特币的第一个 commit | [`4405b78`](https://github.com/bitcoin/bitcoin/commit/4405b78d6059e536c36974088a8ed4d9f0f29898) | 60 节，平 | 触发限流了。API 要歇一歇，你也是。 |
| Node.js 的第一个 commit | [`9d7895c`](https://github.com/nodejs/node/commit/9d7895c567e8f38abfff35da1b6d6d6a0a06f9aa) | 1 乾，吉 | 六爻全阳，检查全绿。趁测试没反应过来，赶紧推。 |
| OpenSSL 引入 Heartbleed 漏洞 | [`4817504`](https://github.com/openssl/openssl/commit/4817504d069b4c5082161b02a22116ad75f822b1) | 54 归妹，**凶** | 没看 README 就跟这个依赖过上了日子。 |
| OpenSSL 修复 Heartbleed | [`96db902`](https://github.com/openssl/openssl/commit/96db9023b881d7cd9f379b0c154650d6c108e9a3) | 24 复，吉 | revert 也是一种前进。绿灯回来了。 |
| xz 后门 | [`cf44e4b`](https://github.com/tukaani-project/xz/commit/cf44e4b7f5dfdbf8c78aef377c10f71e274f63c0) | 45 萃，吉 | 人到齐了，会议居然有结论。 |

这些 hash 都是真的，解读也不是为它们写的。另外，易经查不出后门。

## 起卦规则

取 hash 的前 5 位十六进制，共 20 比特，用前 18 比特。每 3 比特为一爻，从下往上排六爻。

| 3 比特里 1 的个数 | 爻 | 显示 | 概率 |
|---|---|---|---|
| 3 | 老阳，动爻 | `━━━━━━━ ○` | 1/8 |
| 2 | 少阴 | `━━━ ━━━` | 3/8 |
| 1 | 少阳 | `━━━━━━━` | 3/8 |
| 0 | 老阴，动爻 | `━━━ ━━━ ×` | 1/8 |

以 `d29f5dd` 为例，前 5 位 `d29f5` 是 `1101 0010 1001 1111 0101`，六爻依次是
`110 100 101 001 111 101`，从下往上排出第 47 卦困。第五爻是老阳，变成阴爻后得到
第 40 卦解，这就是变卦。

各种爻的概率和传统的三枚铜钱法一致，64 卦出现的机会相等。

## 凶卦

64 卦里有 12 个凶卦，大约每五次提交遇到一次：

屯 3、讼 6、否 12、蛊 18、剥 23、大过 28、坎 29、明夷 36、睽 38、蹇 39、困 47、归妹 54。

改命之前请注意：

- **只 amend 还没 push 的 commit。** amend 会生成新的 commit，要替换已经 push 的那个，
  只能 force push。
- **等一秒再摇。** Git 的时间只精确到秒，内容没改又在同一秒内 amend，hash 不会变。
  遇到这种情况 HexCommit 会提醒你。
- 对反复追问同一件事的人，第 4 卦蒙有话要说。

## 参与贡献

解读都写在 [`git-hex`](git-hex) 的 `hexagram` 函数里，每卦一条。欢迎提交更好笑的版本，
中文英文都行。改完跑一下测试：

```sh
sh test/run.sh
```

## 相关项目

[tasseographer](https://github.com/dmotz/tasseographer) 早在 2016 年就开始从 Git hash
里找预兆了，它的办法是在 hash 里找英文单词。

## 许可证

[MIT](LICENSE)
