#!/bin/sh
# 按 OS 把本仓配置链到 ~/.config 和 $HOME。
#
#   Darwin → MacConfig/     Linux → DebianConfig/
#   两台共用 → kitty/ fastfetch/ starship/ lazygit/
#
# 幂等：已存在且指向正确的软链打印 ok；指向别处会 relink；目标位置是真目录/真文件则 skip，绝不覆盖。
set -eu
repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

os=$(uname -s)
case "$os" in
  Darwin) cfg=MacConfig ;;
  Linux)  cfg=DebianConfig ;;
  *) printf 'unsupported OS: %s\n' "$os" >&2; exit 1 ;;
esac

link_to() {
  target=$1
  source=$2
  if [ -L "$target" ]; then
    if [ "$(readlink "$target")" = "$source" ]; then
      printf 'ok     %s\n' "$target"
    else
      ln -sfn "$source" "$target"
      printf 'relink %s -> %s\n' "$target" "$source"
    fi
  elif [ -e "$target" ]; then
    printf 'skip   %s 已存在且不是软链（先备份/移走再重跑）\n' "$target"
  else
    mkdir -p "$(dirname -- "$target")"
    ln -s "$source" "$target"
    printf 'link   %s -> %s\n' "$target" "$source"
  fi
}

# 仓内按机器生成的入口（已 gitignore；换机或换 OS 后重跑本脚本即可）
gen_link() {
  ln -sfn "$2" "$1"
  printf 'gen    %s -> %s\n' "$1" "$2"
}

# 1) 按 OS 分家的配置
link_to "$HOME/.config/zsh"    "$repo_dir/$cfg/zsh"
link_to "$HOME/.config/zellij" "$repo_dir/$cfg/zellij"
if [ "$cfg" = MacConfig ]; then
  # 全局热键 option+return → kitty：Automator 快速操作 + 系统 Services 快捷键
  link_to "$HOME/Library/Services/Open kitty.workflow" "$repo_dir/MacConfig/services/Open kitty.workflow"
  defaults write pbs NSServicesStatus -dict-add '"(null) - Open kitty - runWorkflowAsService"' \
    '{ enabled_context_menu = 1; enabled_services_menu = 1; key_equivalent = "~↩"; presentation_modes = { ServicesMenu = 1; ContextMenu = 1; }; }'
  killall pbs 2>/dev/null || true
  /System/Library/CoreServices/pbs -update >/dev/null 2>&1 || true
  /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u >/dev/null 2>&1 || true
  printf 'ok     pbs Services shortcut option+return -> Open kitty\n'
fi

# 2) 两台共用的配置
link_to "$HOME/.config/kitty"         "$repo_dir/kitty"
link_to "$HOME/.config/fastfetch"     "$repo_dir/fastfetch"
link_to "$HOME/.config/lazygit"       "$repo_dir/lazygit"
link_to "$HOME/.config/starship.toml" "$repo_dir/starship/starship.toml"

# 3) 登录 shell 的入口（ZDOTDIR 等）；目标已有真文件时只提示，不覆盖
link_to "$HOME/.zprofile" "$repo_dir/$cfg/home/.zprofile"
if [ "$cfg" = DebianConfig ]; then
  link_to "$HOME/.zshenv" "$repo_dir/DebianConfig/home/.zshenv"
fi

# 4) 平台覆盖文件：kitty / fastfetch 没有条件语法，用生成软链按 OS 选择
case "$cfg" in
  MacConfig)    gen_link "$repo_dir/kitty/platform.conf" "../MacConfig/kitty/kitty-macos.conf" ;;
  DebianConfig) gen_link "$repo_dir/kitty/platform.conf" "../DebianConfig/kitty/kitty-linux.conf" ;;
esac
gen_link "$repo_dir/fastfetch/logo.png" "../$cfg/fastfetch/logo.png"

# 5) 旧版遗留：~/.config/starship 目录链没有用（starship 读的是 ~/.config/starship.toml）
if [ -e "$HOME/.config/starship" ] || [ -L "$HOME/.config/starship" ]; then
  printf 'note   ~/.config/starship 是旧目录链，starship 实际读 ~/.config/starship.toml；可删：rm ~/.config/starship\n'
fi

# 6) 字体检查
if [ -x "$repo_dir/kitty/font/install.sh" ] && ! "$repo_dir/kitty/font/install.sh" --check >/dev/null 2>&1; then
  printf 'warn   字体缺失，运行 %s/kitty/font/install.sh 安装\n' "$repo_dir"
fi
