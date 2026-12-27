# dotfiles-shell

zsh · starship · kitty · zellij · fastfetch · lazygit · 全局热键（仅 macOS）

两台机器共用一份仓库，但配置按"是否真的因系统而异"分成三层：

```
共用（两台都链）        按 OS 分家（只链对应系统）        按机器生成（gitignore）
kitty/                  MacConfig/  DebianConfig/          kitty/platform.conf
fastfetch/              ├── home/   ├── home/              fastfetch/logo.png
starship/               ├── zsh/    ├── zsh/               MacConfig/zellij/plugins/
lazygit/                ├── kitty/  ├── kitty/
install.sh              ├── fastfetch/ ├── fastfetch/
                        ├── zellij/ └── zellij/
                        └── services/（仅 macOS）
```

## 安装 / 重建软链

在仓库根目录执行：

```bash
./install.sh
```

脚本用 `uname -s` 自动选择 `MacConfig/`（Darwin）或 `DebianConfig/`（Linux），然后建这些链：

| 目标 | 源 |
| --- | --- |
| `~/.config/zsh` | `MacConfig/zsh` 或 `DebianConfig/zsh` |
| `~/.config/zellij` | `MacConfig/zellij` 或 `DebianConfig/zellij` |
| `~/.config/kitty` | `kitty/` |
| `~/.config/fastfetch` | `fastfetch/` |
| `~/.config/lazygit` | `lazygit/` |
| `~/.config/starship.toml` | `starship/starship.toml` |
| `~/.zprofile` | `MacConfig/home/.zprofile` 或 `DebianConfig/home/.zprofile` |
| `~/.zshenv`（仅 Debian） | `DebianConfig/home/.zshenv` |
| `~/Library/Services/Open kitty.workflow`（仅 macOS） | `MacConfig/services/Open kitty.workflow` |

另外会生成两个**不入库**的入口（换机/换 OS 后重跑脚本即可）：

- `kitty/platform.conf` → `MacConfig/kitty/kitty-macos.conf` 或 `DebianConfig/kitty/kitty-linux.conf`
- `fastfetch/logo.png` → `MacConfig/fastfetch/logo.png` 或 `DebianConfig/fastfetch/logo.png`

幂等：已存在的软链打印 `ok`，指向别处会 `relink`；目标位置是真目录/真文件则 `skip`，绝不覆盖（先备份/移走再重跑）。

> **首次安装必须先跑 `install.sh`**：`kitty.conf` 末尾 `include platform.conf`，缺这个文件 kitty 会报错；`~/.config/zsh/.zshrc` 也是整目录链到 OS 目录后才存在。

## zsh

两台各一份完整的 `.zshrc`，不再尝试合并：

- `MacConfig/zsh/.zshrc`：Homebrew、`/Applications`、kitty/lazygit/rsync 等 Mac 区块。
- `DebianConfig/zsh/.zshrc`：pyenv、apt、docker、niri、dsh 等 Debian 区块。

两份都从 `secrets.zsh` 读密钥：

```bash
# ~/.config/zsh/secrets.zsh（即 MacConfig/zsh 或 DebianConfig/zsh 下，已 gitignore，权限 600）
export DEEPSEEK_API_KEY="..."
export KIMI_API_KEY="..."
export MIMO_API_KEY="..."
export OPENCODE_GO_API_KEY="..."
export QWEN_API_KEY="..."
```

`OS_LABEL` 在各自 `.zshrc` 里设置（`Mac` / `Debian`），供 starship 的 `[env_var]` 模块显示。

登录入口 `~/.zprofile`（Mac / Debian）与 `~/.zshenv`（仅 Debian）也由本仓管理，负责设置 `ZDOTDIR`；Debian 的 `.zshenv` 同时给非交互 shell 加载 nvm/pyenv。

## kitty

- 共用：`kitty.conf`、`kitty-basic.conf`、`kitty-current-theme.conf`、`kitty-font.conf`、`kitty-keymap.conf`、`*.py`。
- macOS 专属：`MacConfig/kitty/kitty-macos.conf`（`macos_*` 键）。
- Linux 专属：`DebianConfig/kitty/kitty-linux.conf`（字体 `postscript_name`、隐藏标题栏、`Ctrl+C/V`、`Alt+S`）。
- 字体不入库，装法见 `kitty/font/README.md`（`kitty/font/install.sh` 一条命令）。

## fastfetch

`fastfetch/config.jsonc` 两台共用，logo 走 `~/.config/fastfetch/logo.png`（由 install.sh 指向对应 OS 的图片）。

## zellij

两台 zellij 版本不同（Mac 0.46 / Debian 0.45），配置不通用，所以按 OS 分家：

- `MacConfig/zellij/`：0.46 配置 + zjstatus 布局；插件不入库，首次或升级后跑 `MacConfig/zellij/fetch-plugins.sh`（`--force` 重下）。
- `DebianConfig/zellij/`：0.45 自带的 315 行配置，不依赖外部插件。

别名：`zj` / `zjn <名字>` / `zja <名字>` / `zjl` / `zjk`。

## 全局热键（仅 macOS）

`MacConfig/services/Open kitty.workflow` 是一个 Automator 快速操作，`install.sh` 会把它软链到 `~/Library/Services/`，并把系统 Services 快捷键设为 `option+return`：

- 其他 app 在前台：打开/聚焦 kitty（`open -a kitty`）
- kitty 在前台：在当前窗口横向分屏（等价于 kitty 的 `cmd+enter`）

动作逻辑在 `MacConfig/services/open-kitty.sh`。首次安装或改动后如快捷键未生效，可在「系统设置 → 键盘 → 键盘快捷键 → 服务」里确认，或注销重登。

## starship / lazygit

单份共用。starship 的 `Mac:` / `Debian:` 标签由 `[env_var]` 读 `OS_LABEL`；lazygit 的 `P` 是"推所有实际存在的远端"。

## 撤销

```bash
rm ~/.config/{zsh,zellij,kitty,fastfetch,lazygit,starship.toml}   # 只删链，不删目标
rm ~/Library/Services/"Open kitty.workflow"
rm ~/.zprofile ~/.zshenv 2>/dev/null
```

## 换机

```bash
git clone <repo> ~/Git/shell
~/Git/shell/install.sh   # 含 Mac 全局热键 option+return → kitty
# 复制 secrets.zsh 到 ~/.config/zsh/（chmod 600）
# 装字体：~/Git/shell/kitty/font/install.sh
# Mac 跑一次 ~/Git/shell/MacConfig/zellij/fetch-plugins.sh
```
