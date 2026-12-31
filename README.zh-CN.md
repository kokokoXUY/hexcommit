# HexCommit

**每个 commit hash 都是一卦。抽到凶卦？amend 改命。**

[English](README.md) | 简体中文

![第一次提交抽到第 47 卦困，凶。amend 之后变成第 11 卦泰，吉。](demo/demo.zh-CN.gif)

```sh
curl -fsSL https://raw.githubusercontent.com/kokokoXUY/hexcommit/main/install.sh | sh
```

每次 `git commit` 之后，HexCommit 用新的 hash 起一卦，在终端里显示易经六十四卦之一，
再配一句程序员版解读。不满意就 `git commit --amend`：hash 变了，命也就变了。

整个工具就是一个 shell 脚本，只依赖 Git。装好之后不联网，也不会影响正常提交。

## 安装

上面的命令会把 `git-hex` 放进 `~/.local/bin`，并设置好 hook。想先看代码再装：

```sh
git clone https://github.com/kokokoXUY/hexcommit
sh hexcommit/install.sh
```

| 你的 Git | 生效范围 |
|---|---|
| 2.54 及以上 | 所有仓库，通过全局 Git 配置生效 |
| 更早的版本 | 当前仓库。想在哪个仓库用，就在哪里运行 `git hex install` |

卸载，连程序一起删除：

```sh
git hex uninstall
```

支持 Linux 和 macOS。Windows 上用 Git Bash 应该可以，但还没有人测过。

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
