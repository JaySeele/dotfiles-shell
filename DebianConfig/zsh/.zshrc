# ------------------------------
# oh-my-zsh
# ------------------------------

export ZSH="/home/soc/.oh-my-zsh"
ZSH_THEME=""
zstyle ':omz:update' mode disabled

plugins=(
    zsh-autosuggestions
    zsh-syntax-highlighting
)

fpath=($ZDOTDIR/completions $fpath)
source $ZSH/oh-my-zsh.sh

# vi mode
# bindkey -v
# setopt nobeep

# starship
eval "$(starship init zsh)"

# ------------------------------
# PATH
# ------------------------------

# java
export PATH="$JAVA_HOME/bin:$PATH"

# npm
export PATH="$HOME/.npm-global/bin:$PATH"

# pyenv
export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"

# python / pipx
export PATH="$PATH:$HOME/.local/bin"

# sqlmap
export SQLMAP_OUTPUT="/home/soc/Documents/Sqlmap/output"

# ------------------------------
# Environment
# ------------------------------

# clash proxy (仅在代理处于活动状态时设置，否则curl会超时挂起)
if lsof -i :7897 -sTCP:LISTEN -t >/dev/null 2>&1; then
    export https_proxy=http://127.0.0.1:7897
    export http_proxy=http://127.0.0.1:7897
    export all_proxy=socks5://127.0.0.1:7897
fi

# API keys（敏感，存于 secrets.zsh，被 .gitignore 排除，不入库）
if [[ -f "$ZDOTDIR/secrets.zsh" ]]; then
    source "$ZDOTDIR/secrets.zsh"
fi

# history 文件位置（跟随 ZDOTDIR，与 Mac 一致）
export HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"

# starship 提示符的 OS 标签（starship.toml 的 [env_var] 模块读取）
export OS_LABEL="Debian"

# Fix terminal type for TUI apps；但保留 kitty 的 xterm-kitty（否则 yazi 认不出 Kitty 图形协议，图片预览变马赛克）
[[ $TERM != xterm-kitty ]] && export TERM=xterm-256color

# systemd --user over SSH
export XDG_RUNTIME_DIR="/run/user/$(id -u)"

# niri：SSH / 非图形会话的 shell 里自动补图形会话环境（否则 niri msg / grim 报 NIRI_SOCKET 未设置）
if [[ -z "$NIRI_SOCKET" && -n "$XDG_RUNTIME_DIR" ]]; then
    for _niri_s in "$XDG_RUNTIME_DIR"/niri.*.sock(Nom); do
        export NIRI_SOCKET="$_niri_s"
        break
    done
    unset _niri_s 2>/dev/null
fi
if [[ -z "$WAYLAND_DISPLAY" && -n "$XDG_RUNTIME_DIR" ]]; then
    for _wl_s in "$XDG_RUNTIME_DIR"/wayland-*(Nom); do
        [[ "$_wl_s" == *.lock ]] && continue
        export WAYLAND_DISPLAY="${_wl_s:t}"
        break
    done
    unset _wl_s 2>/dev/null
fi

# ------------------------------
# Tool Initialization
# ------------------------------

# fzf
source <(fzf --zsh)

# pyenv
eval "$(pyenv init - zsh)"

# zoxide
eval "$(zoxide init zsh)"

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# ------------------------------
# Aliases
# ------------------------------

# --- system ---
alias a='yazi'
alias ba='echo "apt update && apt upgrade && autoremove && autoclean && flatpak update" && aptba && echo "✅ ba done"'
alias cdd='cd ~/Documents/docker/'
alias cls='clear'
alias cp='cp -r'
alias cz='cat ~/.config/zsh/.zshrc'
alias e='exit'
alias f='fzf'
alias ff='ffmpeg'
alias fa='clear && LC_TIME=en_US.UTF-8 fastfetch'
# greetd 恢复：改回「无 greeter 直启 niri」（tuigreet 登录坏掉时在 tty 里用；10 秒内 Ctrl+C 可取消重启）
alias gdr='sudo cp /etc/greetd/config.direct-niri.toml /etc/greetd/config.toml && echo "✅ 已恢复直启 niri，10 秒后重启（Ctrl+C 取消）" && sleep 10 && sudo reboot'
alias la='eza -la --icons --group-directories-first'
alias ll='eza -lAh --icons --group-directories-first | sed "s/^/   /"'
alias ls='eza -x --icons --group-directories-first'
alias lt='eza --tree --icons'
alias nset='unset ALL_PROXY HTTPS_PROXY HTTP_PROXY all_proxy https_proxy http_proxy'
alias re='sudo reboot'
alias rr='rm -rf'
alias rra='rm -rf *'
alias rrd='find . -name ".DS_Store" -type f -delete'
alias rrm='rm -rf main.py'
alias rrg='rm -rf .git'
alias so='sudo !!'
alias souz='clear && source ~/.config/zsh/.zshrc'
alias sql="unset all_proxy HTTP_PROXY http_proxy HTTPS_PROXY https_proxy && sqlmap --batch"
alias targz='tar xzvf'
alias te='tree'
alias zc='cd ~/.config'
alias zm='cd ~/tmp'
alias zn='cd /mnt/external'
alias znf='cd /mnt/external/Films'
alias z1='cd /home/soc/smb_share/videos'
alias zz='z -'

# 十点自动关机
alias auto='(crontab -l 2>/dev/null | grep -v "sbin/shutdown -h now"; echo "0 10 * * * sudo /sbin/shutdown -h now") | crontab - && echo "✅ 已启动：每天上午 10:00 自动关机"'
alias unauto='(crontab -l 2>/dev/null | grep -v "sbin/shutdown -h now"; echo "#0 10 * * * sudo /sbin/shutdown -h now  <- 十点自动关机（已取消）") | crontab - && echo "✅ 已取消：十点自动关机"'

# --- apt ---
alias af='sudo apt install -f'

# --- docker ---
# 系统级
alias dcom='docker-compose up -d'
alias dim='docker images'
alias dlog='docker logs -f'
alias dps='docker ps --format "table {{.Names}}	{{.Ports}}"'
alias dpsa='docker ps -a'

# aria2
alias aria='cd ~/Documents/docker/aria2 && docker compose up -d'
alias ariast='cd ~/Documents/docker/aria2 && docker compose down'

# adou
alias adou='cd ~/Documents/docker/douyin-game && docker compose up -d'
alias adoust='cd ~/Documents/docker/douyin-game && docker compose down'

# cyberchef
alias cy='docker-compose -f ~/Documents/docker/cyberchef/docker-compose.yml up -d'
alias cyst='docker stop cyberchef'

# dvwa
alias dv='docker-compose -f ~/Documents/docker/dvwa/docker-compose.yml up -d'
alias dvst='docker stop dvwa dvwadb'

# dydownload
alias dyd='cd ~/Documents/docker/dydownload && docker compose up -d'
alias dydst='cd ~/Documents/docker/dydownload && docker compose down'

# dst
alias dst-down='cd ~/Documents/docker/dst && docker compose down'
alias dst-logs='docker logs -f dst'
alias dst-up='cd ~/Documents/docker/dst && docker compose up -d'

# immich
alias immich-down='cd ~/Documents/docker/immich && docker compose down'
alias immich-logs='cd ~/Documents/docker/immich && docker compose logs -f'
alias immich-status='cd ~/Documents/docker/immich && docker compose ps'
alias immich-update='cd ~/Documents/docker/immich && docker compose pull && docker compose up -d'
alias immich-up='cd ~/Documents/docker/immich && docker compose up -d'

# lazygit
alias gg='lazygit'

# musicn
alias mus='cd ~/Documents/docker/musicn && docker compose up -d'
alias musst='cd ~/Documents/docker/musicn && docker compose down'

# pikachu
alias pika='docker-compose -f ~/Documents/docker/pikachu/docker-compose.yml up -d'
alias pikast='docker stop pikachu pikadb'

# --- rust ---
alias carc='cls && echo "cargo check" && cargo check'
alias carn='cls && echo "cargo new" && cargo new'
alias caru='cls && echo "cargo run" && cargo run'

# yt-dlp-webui
alias yt='docker-compose -f ~/Documents/docker/yt-dlp-webui/docker-compose.yml up -d'
alias ytst='docker stop yt-dlp-webui'

# --- dsh ---
alias dshh='dsh --profile headless'
alias dshplug='~/.dsh/bin/dsh-update --auto'
alias dshre='systemctl --user restart dsh-web && for i in {1..40}; do ss -ltn 2>/dev/null | grep -q "127.0.0.1:3080" && break; sleep 0.5; done; sleep 1; dshu'
alias dshst='systemctl --user stop dsh-web'
alias dshu='~/.dsh/bin/dsh-url'
alias dshup='~/.dsh/bin/dsh-upgrade'
alias dshw='systemctl --user start dsh-web && for i in {1..40}; do ss -ltn 2>/dev/null | grep -q "127.0.0.1:3080" && break; sleep 0.5; done; sleep 1; dshu'

# --- git ---
alias ga='git add .'
alias gm='git commit -m'
alias gpush='git push -f gitee main && git push -f github main'

# --- niri ---
alias niri-cfg='niri validate -c ~/.config/niri/config.kdl'
alias niri-shot='grim ~/Pictures/Screenshots/shot-$(date +%F-%H%M%S).png'
alias niri-sun='systemctl --user restart app-dev.lizardbyte.app.Sunshine.service'
alias niri-vnc='systemctl --user status wayvnc --no-pager'

# --- nvim ---
alias nv='nvim'
alias nvk='nv /home/soc/.config/kitty/kitty.conf'
alias nvz='nv ~/.config/zsh/.zshrc'

# --- python ---
alias soud='deactivate'
alias soup='source ./.venv/bin/activate'

# --- ssh ---
alias de='ssh -p 2222 soc@100.67.58.98'
alias mac='ssh -p 22 soc@100.117.171.44'

# --- zellij ---
alias zj='zellij'
alias zja='zellij attach'
alias zjd='zellij delete-session'
alias zjk='zellij kill-session'
alias zjl='zellij list-sessions'
alias zjn='zellij -s'
alias zkill='zellij kill-all-sessions'

# ------------------------------
# Function
# ------------------------------

# ba 的实现：apt update / upgrade / autoremove / autoclean + flatpak（可选，失败不致命）
aptba() {
    setopt localoptions pipefail
    sudo apt update &&
        sudo apt upgrade -y &&
        sudo apt autoremove -y &&
        sudo apt autoclean || return 1
    if command -v flatpak >/dev/null; then
        flatpak update -y 2>/dev/null || true
    fi
    return 0
}

# 一键全量更新：apt+flatpak（复用 aptba，即 ba 的实现）→ Node/nvm 全局包 → dsh 核心
# 单步失败不中断，末尾汇总；有失败步骤时返回非 0
au() {
    setopt localoptions pipefail
    local cur
    local -a failed=()
    local -a pkgs

    echo "📦 [1/3] 更新 apt 与 flatpak（系统包）..."
    aptba || failed+=(apt)
    echo "----------------------------------------"
    echo ""

    echo "🟢 [2/3] 更新 Node.js (nvm) 和 nvm 全局包（已排除 dsh，交 [3/3] 处理）..."
    if [[ ! -s "${NVM_DIR:-$HOME/.nvm}/nvm.sh" ]]; then
        echo "⚠️  未找到 nvm（${NVM_DIR:-$HOME/.nvm}），跳过 Node 更新"
    else
        # 子 shell 隔离：NVM_BIN 非空不等于 PATH 上的 node/npm 来自 nvm —— source 过
        # .zshrc 后多个 PATH prepend 可能把 nvm 的 bin 挤到系统 node 之后，那时 npm 会去
        # 更新别的前缀的全局包。这里显式把 nvm default 的 bin 提到最前，且不影响父 shell。
        if (
            source "${NVM_DIR:-$HOME/.nvm}/nvm.sh" >/dev/null 2>&1 || exit 1
            nvm use default >/dev/null 2>&1 || exit 1
            # nvm use 只打印成功、并不总是真正 prepend PATH，显式再提一次
            nvm_node_bin=$(nvm which default 2>/dev/null)
            case "$nvm_node_bin" in
            */node) nvm_node_bin=${nvm_node_bin%/node} ;;
            *) exit 1 ;;
            esac
            export PATH="$nvm_node_bin:$PATH"
            hash -r 2>/dev/null || rehash 2>/dev/null
            cur=$(nvm version 2>/dev/null)
            # 只能传字面量 current：nvm 发现来源 == 目标版本时直接 exit 4
            # （"You can't reinstall global packages from the same version"）
            if [[ "$cur" == v22.* ]]; then
                # 已在 22 大版本：只做补丁升级，离线或已是最新不算失败
                nvm install 22 --reinstall-packages-from=current ||
                    echo "⚠️  Node 22 未能升级（可能已是最新或离线），继续使用 $cur"
            elif [[ "$cur" == v* ]]; then
                nvm install 22 --reinstall-packages-from=current || exit 2
            else
                nvm install 22 || exit 2
            fi
            nvm alias default 22 >/dev/null || exit 3
            npm install -g npm@latest || exit 4
            echo "📦 全局包可更新情况（已跳过 @deepseek-ai/*、npm、corepack）："
            npm outdated -g 2>/dev/null | grep -v -e '^@deepseek-ai/' -e '^corepack' || true
            # parseable 输出取 /node_modules/ 之后的目录名；空输出时数组为空
            # corepack 随 Node 版本自带，且 npm update -g 会重建整个全局依赖树（会连带
            # 遍历 dsh 的依赖并刷 install-scripts warn），所以排除，交由 nvm install 更新
            pkgs=(${(f)"$(npm ls -g --depth=0 --parseable 2>/dev/null | sed -n 's#^.*/node_modules/##p' | grep -v '^@deepseek-ai/' | grep -v '^npm$' | grep -v '^corepack$')"})
            if ((${#pkgs[@]})); then
                npm update -g "${pkgs[@]}" || exit 5
            fi
            echo "ℹ️  Node: $(node -v 2>/dev/null), npm: $(npm -v 2>/dev/null)"
        ); then
            :
        else
            case $? in
            2) failed+=(Node) ;;
            3) failed+=(Node-default) ;;
            4) failed+=(npm) ;;
            5) failed+=(npm-globals) ;;
            *) failed+=(nvm) ;;
            esac
        fi
    fi
    echo "----------------------------------------"
    echo ""

    echo "🔍 [3/3] 检查并自动更新 dsh（含启动验证与自动回滚）..."
    # dsh 0.2.2-rc.1 起要求 node >= 24.9，本机若是 node 22 直接升级必然 EBADENGINE
    # 并回滚，白等一轮；先比较主版本，不满足就提示跳过
    dsh_node_req=$(npm view @deepseek-ai/dsh@latest engines.node 2>/dev/null | tr -d '[:space:]')
    if [[ -n "$dsh_node_req" ]]; then
        need_major=${dsh_node_req#>=}
        need_major=${need_major%%.*}
        have_major=${$(node -v 2>/dev/null)#v}
        have_major=${have_major%%.*}
        if [[ "$have_major" =~ ^[0-9]+$ && "$need_major" =~ ^[0-9]+$ ]] && ((have_major < need_major)); then
            echo "⏭️  跳过 dsh 升级：最新版要求 node $dsh_node_req，当前 $(node -v)"
            echo "   如需升级：nvm install $need_major，再重指 ~/.dsh/profiles/node_modules/@deepseek-ai 的符号链接"
        else
            "$HOME/.dsh/bin/dsh-upgrade" || failed+=(dsh)
        fi
    else
        "$HOME/.dsh/bin/dsh-upgrade" || failed+=(dsh)
    fi
    echo "----------------------------------------"
    echo ""

    if ((${#failed[@]})); then
        print -u2 "⚠️  未成功的步骤: ${(j: / :)failed}"
        return 1
    fi
    echo "🎉 全部更新完成"
}

# 从 Mac 拉文件/目录到 Debian（断点续传，断了重跑同一条命令）
# 用法：dr <mac 路径> [本地目录]   默认落在 ~/Downloads/
# 走 ssh config 的 mac 主机（端口 22 + 密钥）；源路径带尾斜杠则只拷目录内容
# --rsync-path：Mac 上非交互 SSH 默认是 /usr/bin/rsync（openrsync），不支持这些参数
dr() {
    if (($# < 1)); then
        print -u2 "用法：dr <mac 路径> [本地目录，默认 ~/Downloads/]"
        return 1
    fi
    local dest="${2:-$HOME/Downloads}"
    mkdir -p "$dest" || return 1
    rsync -ah --no-owner --no-group --partial --inplace --info=progress2 --mkpath \
        --rsync-path=/opt/homebrew/bin/rsync -e "ssh -o Compression=no" "mac:$1" "$dest"
}

# nvup：拉取 Mac 最新 Neovim 配置，并把 Debian 已装插件对齐到 lock 版本
# Debian 只是副本：lock 一律跟随 Mac，出现的漂移全部丢弃、不提交
nvup() {
    local repo=~/Git/dotfiles-editor
    local lock=nvim/lazy-lock.json
    cd "$repo" || return 1

    echo "⬇️  拉取 Mac 最新配置..."
    git pull --ff-only || return 1

    echo "🔌 按 lock 对齐插件（gitsigns 这类大仓库可能要 1 分钟）..."
    nvim --headless '+Lazy! restore' +qa >/dev/null 2>&1

    if [[ -z "$(git status --porcelain -- "$lock")" ]]; then
        echo "✅ 插件已与 Mac 的 lock 对齐，可以直接用 nv 了"
        return 0
    fi

    # lock 被 lazy 按实际状态重写 → 说明有插件没切成功（lazy checkout 有 120s 超时）
    local -a drifted
    drifted=($(git diff -U0 -- "$lock" | sed -n 's/^[+-]  "\([^"]*\)".*/\1/p' | sort -u))
    echo "⚠️  这些插件没切成功：${(j:, :)drifted}"
    git restore --staged --worktree -- "$lock"
    echo "   已丢弃 lock 改动（Debian 侧不提交）。单个重试可执行："
    echo "   cd ~/.local/share/nvim/lazy/<插件名> && git checkout <lock 里该插件的 commit>"
    return 1
}

# 把文件/目录推到 Mac（断点续传，断了重跑同一条命令）
# 用法：pr <本地路径> [mac 目录]   默认落到 /Users/soc/Downloads/
# 远端目录不存在会自动建（--mkpath）；本地路径带尾斜杠则只拷目录内容
pr() {
    if (($# < 1)); then
        print -u2 "用法：pr <本地路径> [mac 目录，默认 /Users/soc/Downloads/]"
        return 1
    fi
    local dest="${2:-/Users/soc/Downloads}"
    rsync -ah --no-owner --no-group --partial --inplace --info=progress2 --mkpath \
        --rsync-path=/opt/homebrew/bin/rsync -e "ssh -o Compression=no" "$1" "mac:$dest"
}

# vnc-fit：远程看桌面时把外接屏 DP-1 降到 1920x1080 并重启 wayvnc（整屏适配 Mac 屏幕）
vnc-fit() {
    niri msg output DP-1 mode 1920x1080@60 || return 1
    systemctl --user restart wayvnc.service
}

# vnc-hd：把外接屏 DP-1 切回 2560x1440@185 并重启 wayvnc（本地使用时恢复高刷）
vnc-hd() {
    niri msg output DP-1 mode 2560x1440@184.998 || return 1
    systemctl --user restart wayvnc.service
}

# yazi: cd to selected directory on exit
function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd <"$tmp"
    [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
}

export PATH="$HOME/bin:$PATH"

. "$HOME/.local/bin/env"
