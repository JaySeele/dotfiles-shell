# dotfiles-shell

zsh · starship · kitty · zellij · fastfetch · lazygit

## 安装 / 重建软链

```bash
~/Git/shell/install.sh
```

幂等：已存在的软链打印 `ok`，目标位置是真目录则打印 `skip`（不会覆盖）。

## zellij（0.46+）

- 主题 `catppuccin-mocha` + zjstatus 状态栏 + zjhints 按键提示行，布局在 `zellij/layouts/default.kdl`
- 底部两行：上面一行是 zjstatus（模式/会话/tabs/git/时间），下面一行是当前模式的按键提示（zjhints）
- 插件（zjstatus / autolock / sessionizer / forgot / zjhints）**不入库**，首次或换机跑一次：

```bash
~/Git/shell/zellij/fetch-plugins.sh          # 已存在会跳过；--force 重下
```

- 升级 zellij 后插件要跟着换版本：改 `fetch-plugins.sh` 里的 URL → 跑 `--force` → 清缓存 `rm -rf ~/Library/Caches/org.Zellij-Contributors.Zellij`（会撤销授权，需重新按 `y`）
- 别名：`zj`（新会话）/ `zjn <名字>`（新建命名会话）/ `zja <名字>`（连接，裸 `zja` 列会话）/ `zjl`（列会话）/ `zjk`（杀会话）
- 锁定时（yazi / nvim / fzf 等）`Alt h` `Alt l` 仍可直接切 pane/tab，不用先 `Ctrl g`（绑定在 keybinds 的 `shared` 里）
- 想只留一行状态栏：删掉布局里 zjhints 的 `pane size=1 borderless=true { plugin location="zjhints" }`
- 想用回内置状态栏：删 `zellij/layouts/default.kdl`（或在 `config.kdl` 里改 `pane_frames true`）

## 撤销

```bash
rm ~/.config/{zsh,starship,kitty,fastfetch,lazygit,zellij}   # 只删链，不删目标
```

## 说明

- 本目录每个子目录 = `~/.config/<同名>` 的软链目标
- 字体不入库，装法见 `kitty/font/README.md`（`kitty/font/install.sh` 一条命令）
- 换机：clone → 跑 `install.sh` → 复制 `secrets.zsh` → 装字体 → 跑 `zellij/fetch-plugins.sh`
