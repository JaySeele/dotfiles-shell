# ------------------------------
# oh-my-zsh
# ------------------------------

export ZSH="/Users/soc/.oh-my-zsh"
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

# cargo
export PATH="$HOME/.cargo/bin:$PATH"

# homebrew
export PATH="/opt/homebrew/bin:$PATH"

# java
export JAVA_HOME="/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"
export PATH="$JAVA_HOME/bin:$PATH"

# npm
export PATH="$HOME/.npm-global/bin:$PATH"

# nvim
export EDITOR="/opt/homebrew/bin/nvim"

# obsidian
export PATH="$PATH:/Applications/Obsidian.app/Contents/MacOS"

# opencode
export PATH=/Users/soc/.opencode/bin:$PATH

# script
export PATH="$PATH:$HOME/script"

# python / pipx
export PATH="/opt/homebrew/opt/python@3.12/libexec/bin:$PATH"
export PATH="$PATH:$HOME/.local/bin"
export PATH="/Library/Frameworks/Python.framework/Versions/3.12/bin:${PATH}"

# ------------------------------
# Environment
# ------------------------------

# Keep terminal applications colorful even when launched from DSH.
unset NO_COLOR

# starship 提示符的 OS 标签（starship.toml 的 [env_var] 模块读取）
export OS_LABEL="Mac"

# bat
export BAT_THEME="Catppuccin Mocha"

# clash proxy (仅在代理处于活动状态时设置，否则curl会超时挂起)
# 用 nc 探测端口：Clash Verge 的核心 verge-mihomo 以 root 运行，普通用户 lsof 看不到它的监听 socket
if nc -z -G 1 127.0.0.1 7897 >/dev/null 2>&1; then
    export https_proxy=http://127.0.0.1:7897
    export http_proxy=http://127.0.0.1:7897
    export all_proxy=socks5://127.0.0.1:7897
    # 大写形式（原 .zprofile 无条件设置，合并后改为仅在代理活动时生效）
    export HTTPS_PROXY=http://127.0.0.1:7897
    export HTTP_PROXY=http://127.0.0.1:7897
fi

# Fix terminal type for TUI apps；但保留 kitty 的 xterm-kitty（否则 yazi 认不出 Kitty 图形协议，图片预览变马赛克）
[[ $TERM != xterm-kitty ]] && export TERM=xterm-256color

# Homebrew - USTC mirror
export HOMEBREW_BREW_GIT_REMOTE="https://mirrors.ustc.edu.cn/brew.git"
export HOMEBREW_CORE_GIT_REMOTE="https://mirrors.ustc.edu.cn/homebrew-core.git"
export HOMEBREW_API_DOMAIN="https://mirrors.ustc.edu.cn/homebrew-bottles/api"
export HOMEBREW_BOTTLE_DOMAIN="https://mirrors.ustc.edu.cn/homebrew-bottles"
export HOMEBREW_CASK_GIT_REMOTE="https://mirrors.ustc.edu.cn/homebrew-cask.git"
export HOMEBREW_PIP_INDEX_URL="https://mirrors.ustc.edu.cn/pypi/web/simple"

# XDG / config directories
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export PUB_CACHE="$HOME/.local/share/pub-cache"

# API keys（敏感，存于 secrets.zsh，被 .gitignore 排除，不入库）
if [[ -f "$ZDOTDIR/secrets.zsh" ]]; then
    source "$ZDOTDIR/secrets.zsh"
fi

# ------------------------------
# Tool Initialization
# ------------------------------

# cargo（补 --bin 后的 bin 名：官方补全没写这一项，这里从 src/bin/*.rs 取）
_cargo_complete() {
    local -a bins
    bins=(src/bin/*.rs(N:t:r))
    if (($#bins)); then
        if [[ ${words[CURRENT - 1]} == --bin ]]; then
            compadd -a bins
            return
        elif [[ ${words[CURRENT]} == --bin=* ]]; then
            compset -P '--bin='
            compadd -a bins
            return
        fi
    fi
    _cargo
}
compdef _cargo_complete cargo

# fzf
source <(fzf --zsh)

# lazygit
# (no init needed, just alias)

# nvm (lazy load — 延迟加载，首次使用 node/npm/nvm 时才初始化)
export NVM_DIR="$HOME/.nvm"
lazy_load_nvm() {
    unset -f nvm node npm npx yarn pnpm corepack 2>/dev/null
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
    [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
}
for cmd in nvm node npm npx yarn pnpm corepack; do
    eval "$cmd() { lazy_load_nvm; $cmd \"\$@\" }"
done

# zoxide
eval "$(zoxide init zsh)"

# ------------------------------
# Aliases
# ------------------------------

# --- system ---
alias a='yazi'
alias c='clear'
alias cat='bat'
alias ch='rr ~/.thumbnails ~/.adobe ~/.ntfstool ~/.playwright-* ~/.dart-tool ~/.immich-photos-sync.log ~/.zsh-defer ~/Temp ~/.zcompdump* 2>/dev/null; echo "✅ 已清理无用缓存"'
alias cls='clear'
alias cp='cp -r'
alias cz='cat ~/.config/zsh/.zshrc'
alias e='exit'
alias f='fzf'
alias fa='clear && LC_TIME=en_US.UTF-8 fastfetch'
alias ff='echo "ffmpeg" && ffmpeg'
alias la='eza -la --icons --group-directories-first'
alias ll='eza -lAh --icons --group-directories-first | sed "s/^/   /"'
alias ls='eza -x --icons --group-directories-first'
alias lt='eza --tree --icons'
alias m1='mv ~/Downloads/*.mp4 /Users/soc/Applications/.1/vedios && cd /Users/soc/Applications/.1/vedios/'
alias nv='nvim'
alias nvz='nvim ~/.config/zsh/.zshrc'
alias op='open .'
alias re='sudo reboot'
alias rr='rm -rf'
alias rra='rm -rf *'
alias rrd='find . -name ".DS_Store" -type f -delete'
alias rrg='rm -rf .git'
alias souz='clear && source ~/.config/zsh/.zshrc'
alias ss='sudo !!'
alias targz='tar xzvf'
alias te='tree'
alias xf='sudo xattr -rd com.apple.quarantine '
alias zc='cd ~/.config'
alias zg='cd ~/Git'
alias zk='cd ~/.config/kitty/'
alias zm='cd /tmp'
alias zs='cd /Users/soc/Library/Application\ Support/'
alias zz='z -'
alias z1='cd /Users/soc/Applications/.1'

# --- git ---
alias gc='git clone'
alias gf='echo "gitee:" && git push --force-with-lease gitee main && echo "github:" && git push --force-with-lease github main'
alias gl='git log'
alias gpush-u='echo "gitee:" && git push -u gitee main && echo "github:" &&  git push -u github main'
alias gpush-f='echo "gitee:" && git push -f gitee main && echo "github:" &&  git push -f github main'
alias gr='git remote -v'

# --- homebrew ---
alias ba='echo "brew update && brew upgrade && brew cleanup" && brewba'
alias bc='echo "bc is disabled. Use \bc if you really need it."'
alias cb='brew cleanup -s && rm -rf ~/Library/Caches/Homebrew/*'

# --- kitty ---
alias icat='echo "kitty +kitten icat" && kitty +kitten icat'
alias nvk='nvim ~/.config/kitty/kitty.conf'
alias souk='clear && kitten @ load-config'
alias ssh='kitty +kitten ssh'

# --- lazygit ---
alias gg='lazygit'

# --- lua ---
alias lj='echo "luajit" && luajit'
alias lu='echo "lua" && lua'

# --- python ---
alias pyrun='echo "uv run python" && uv run python'
alias soud='echo "deactivate" && deactivate'
alias soup='echo "source ./.venv/bin/activate" && source ./.venv/bin/activate'

# --- rsync (sync) ---
alias imgo="echo \"immich-go upload\" && immich-go upload from-folder -s http://100.67.58.98:2283 -k \$IMMICH_API_KEY --manage-heic-jpeg StackCoverHEIC $HOME/Pictures/Photos Library.photoslibrary"
alias musicsyn="echo \"rsync musicn\" && rsync -avz -e \"ssh -p 2222\" soc@100.67.58.98:~/docker/musicn/data/ ~/Music/musicn/"

# --- rust ---
alias carc='echo "cargo check" && cargo check'
alias carn='echo "cargo new" && cargo new'
alias caru='echo "cargo run" && cargo run'

# --- ssh ---
alias de='echo "ssh debian" && ssh debian'
alias dlm3u8='echo "ssh debian: dl-m3u8" && ssh soc@100.67.58.98 "/home/soc/bin/dl-m3u8"'
alias geta='echo "scp debian: ~/downloads/aria2/" && scp soc@100.67.58.98:/home/soc/downloads/aria2/'
alias niri='ssh -p 2222 soc@100.67.58.98 "zsh -ic vnc-fit" >/dev/null 2>&1 || true; echo "TigerVNC → debian:5900"; lsof -tiTCP:5900 -sTCP:LISTEN >/dev/null 2>&1 || ssh -f -N -o ExitOnForwardFailure=yes -o ServerAliveInterval=30 -L 5900:127.0.0.1:5900 -p 2222 soc@100.67.58.98; open -a /Applications/TigerVNC.app --args -FullScreen -FullScreenMode=Current 127.0.0.1:5900'

# --- uv ---
alias ur='echo "uv run" && uv run'

# --- zellij ---
alias zj='zellij'
alias zja='zellij attach'
alias zjd='zellij delete-session'
alias zjk='zellij kill-session'
alias zjl='zellij list-sessions'
alias zjn='zellij -s'

# ------------------------------
# Function
# ------------------------------

# 一键全量更新：Homebrew（复用 brewba，即 ba 的实现）→ Node/nvm 全局包
# 单步失败不中断，末尾汇总；有失败步骤时返回非 0
# （dsh CLI 已于 2026-12-04 卸载，原先的 [3/3] dsh 步骤与 dshup() 一并移除）
au() {
    setopt localoptions pipefail
    local cur
    local -a failed=()
    local -a pkgs

    echo "🍺 [1/2] 更新 Homebrew（系统工具和依赖）..."
    brewba || failed+=(Homebrew)
    # brew 换代 bottle 后偶尔会留下链接错位（2026-12-05：本地 tap 把 llhttp 钉在 9.4.1，
    # 而 node/libgit2 已按 9.5.0 重建，两个都起不来）。这里只提示，让 Homebrew 的 node
    # 坏掉时不再静默（dst / dsh-tui 靠它运行）。
    if [[ -x /opt/homebrew/bin/node ]] && ! /opt/homebrew/bin/node -v >/dev/null 2>&1; then
        print -u2 "⚠️  Homebrew 的 node 起不来（依赖链接错位？），可试：brew reinstall node"
        failed+=(Homebrew-node)
    fi
    echo "----------------------------------------"
    echo ""

    echo "🟢 [2/2] 更新 Node.js (nvm) 和 nvm 全局包..."
    if [[ ! -s "${NVM_DIR:-$HOME/.nvm}/nvm.sh" ]]; then
        echo "⚠️  未找到 nvm（${NVM_DIR:-$HOME/.nvm}），跳过 Node 更新"
    else
        # 子 shell 隔离：souz 会重复 prepend PATH，把 nvm 的 bin 挤到 /opt/homebrew/bin
        # 之后，此时 NVM_BIN 仍非空但 PATH 上的 npm 已是 Homebrew 的 —— 直接用会去更新
        # Homebrew 的全局包。也不能改父 shell 的 PATH。
        if (
            source "${NVM_DIR:-$HOME/.nvm}/nvm.sh" >/dev/null 2>&1 || exit 1
            nvm use default >/dev/null 2>&1 || exit 1
            # nvm use 只打印成功、并不总是真正 prepend PATH，显式把 default 的 bin 提到最前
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
            # @deepseek-ai/* 是已卸载的 dsh CLI，留着过滤是防止被旧版本 nvm 的全局包
            # 重新带回 PATH（2026-12-04 明确不再装 dsh CLI）
            echo "📦 全局包可更新情况（已跳过 npm、corepack、@deepseek-ai/*）："
            npm outdated -g 2>/dev/null | grep -v -e '^@deepseek-ai/' -e '^corepack' || true
            # parseable 输出取 /node_modules/ 之后的目录名；空输出时数组为空
            # corepack 随 Node 版本自带，且 npm update -g 会重建整个全局依赖树（曾刷出
            # 上万条 ERESOLVE），所以排除，交由 nvm install 一并更新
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

    if ((${#failed[@]})); then
        print -u2 "⚠️  未成功的步骤: ${(j: / :)failed}"
        return 1
    fi
    echo "🎉 全部更新完成"
}

# 下载 B 站视频（自动合并 mp4）并转成 H.264；用法: bili <视频页URL>
bili() {
    yt-dlp --cookies-from-browser edge -P "$HOME/Downloads" \
        -f "bv*+ba/b" --merge-output-format mp4 \
        --exec 'h264ify {}' "$@"
}

# 只下载 B 站音频并转成 mp3；用法: bilia <视频页URL>
bilia() {
    yt-dlp --cookies-from-browser edge -P "$HOME/Downloads" \
        -f "ba/b" -x --audio-format mp3 --audio-quality 0 "$@"
}

# ba 的实现：brew update / upgrade / cleanup；输出逐行转斜体（终端下强制彩色）
# 三步各自算账：update 失败（多为第三方 tap 的 git fetch 抖动）不再连坐 upgrade/cleanup
brewba() {
    setopt localoptions pipefail
    local -a hb=(brew)
    local -a failed=()
    [[ -t 1 ]] && hb=(env HOMEBREW_COLOR=1 brew)
    if ! "${hb[@]}" update 2>&1 | italicize; then
        # 等上一轮的 update 锁释放，否则重试会撞上 "Another `brew update` process is already running"
        sleep 2
        print -u2 "⚠️  brew update 失败（常见于 GitHub tap 的 fetch 抖动），重试一次..."
        "${hb[@]}" update 2>&1 | italicize || failed+=(update)
    fi
    ("${hb[@]}" upgrade 2>&1 | awk 'BEGIN{f=0} /Warning: Not upgrading [0-9]* pinned packages:/{f=1} {if(!f) print}') | italicize || failed+=(upgrade)
    "${hb[@]}" cleanup 2>&1 | italicize || failed+=(cleanup)
    if ((${#failed[@]})); then
        print -u2 "⚠️  brew 未成功的步骤: ${(j: / :)failed}"
        return 1
    fi
}

# 列出 Debian 远程目录文件（方便复制确切文件名）
dlls() {
    ssh debian-home ls -lh "${1:-/home/soc/downloads/aria2/}"
}

# 从 Debian 拉文件到 Mac（断点续传 + 进度条）
dlpull() {
    if [[ -z "$1" ]]; then
        echo "Usage: dlpull <remote-path> [local-dest]" >&2
        return 1
    fi
    local src="$1"
    local dest="${2:-$HOME/Downloads/debian-pull/}"
    mkdir -p "$dest"
    rsync -avzPs "debian-home:$src" "$dest"
}

# 从 Debian 拉文件/目录到 Mac（断点续传，断了重跑同一条命令）
# 用法：dr <debian 路径> [本地目录]   默认落在 ~/Downloads/
# 走 ssh config 的 debian 主机（端口 2222 + 密钥）；源路径带尾斜杠则只拷目录内容
dr() {
    if (($# < 1)); then
        print -u2 "用法：dr <debian 路径> [本地目录，默认 ~/Downloads/]"
        return 1
    fi
    local dest="${2:-$HOME/Downloads}"
    mkdir -p "$dest" || return 1
    # --no-owner/--no-group：两台机器 uid/gid 不同，保留会刷 chgrp 失败
    rsync -ah --no-owner --no-group --partial --inplace --info=progress2 --mkpath \
        -e "ssh -o Compression=no" "debian:$1" "$dest"
}

# git 状态 + 逐个远端的领先/落后对比（gitee、github，或只有其中一个的仓库都适用；
# 远端列表自动从 `git remote` 读取，没配远端或名字不叫 gitee/github 也不会出错）
# 用法：gs        直接显示（读本地缓存，毫秒级）
#       gs -f     先 fetch 所有远端再显示（网络慢，约数秒）
#       gs ...    其余参数原样传给 git status，如 gs -uno
# 旧版本 gs 是 alias：重载配置时先清掉，否则 zsh 解析 `gs() {` 会做别名展开报 parse error，
# 或让残留的别名继续遮蔽函数。用 function 关键字定义，本身也能免掉解析期展开。
unalias gs 2>/dev/null
function gs {
    if ! git rev-parse --git-dir >/dev/null 2>&1; then
        print -u2 "gs: 当前目录不是 git 仓库"
        return 1
    fi

    local do_fetch=0 arg
    local -a args=()
    for arg in "$@"; do
        case $arg in
        -f | --fetch) do_fetch=1 ;;
        *) args+=("$arg") ;;
        esac
    done

    local tag="缓存，gs -f 可先拉取"
    if ((do_fetch)); then
        if git fetch --all --prune --quiet 2>/dev/null; then
            tag="已 fetch"
        else
            print "⚠️  fetch 失败（离线？），下面是本地缓存"
        fi
    fi

    git status -sb "${args[@]}"

    local branch
    branch=$(git branch --show-current)
    if [[ -z $branch ]]; then
        print "\n（detached HEAD，跳过远端对比）"
        return 0
    fi

    local -a remotes=(${(f)"$(git remote)"})
    if ((!${#remotes})); then
        print "\n（未配置任何远端）"
        return 0
    fi

    print "\n远端同步（$branch）[$tag]:"
    local r line ahead behind mark
    for r in $remotes; do
        if ! git rev-parse --verify --quiet "refs/remotes/$r/$branch" >/dev/null; then
            printf "  %-8s 无 %s 分支\n" "$r" "$branch"
            continue
        fi
        line=$(git rev-list --left-right --count "refs/remotes/$r/$branch...HEAD")
        behind=${line%%[[:space:]]*}
        ahead=${line##*[[:space:]]}
        mark=""
        ((ahead == 0 && behind == 0)) && mark="  ✓ 一致"
        printf "  %-8s ahead %-3d behind %-3d%s\n" "$r" "$ahead" "$behind" "$mark"
    done
}

# 逐行包成斜体（kitty 的 italic_font）；每遇 \e[0m 重置后重新开启斜体，
# 非终端输出（重定向/管道）原样透传，避免转义符写进日志
italicize() {
    if [[ -t 1 ]]; then
        sed $'s/\x1b\\[0m/\x1b[0m\x1b[3m/g; s/^/\x1b[3m/; s/$/\x1b[0m/'
    else
        cat
    fi
}

# 把文件/目录推到 Debian（断点续传，断了重跑同一条命令）
# 用法：pr <本地路径> [debian 目录]   默认落到 /home/soc/Downloads/
# 远端目录不存在会自动建（--mkpath）；本地路径带尾斜杠则只拷目录内容
pr() {
    if (($# < 1)); then
        print -u2 "用法：pr <本地路径> [debian 目录，默认 /home/soc/Downloads/]"
        return 1
    fi
    local dest="${2:-/home/soc/Downloads}"
    rsync -ah --no-owner --no-group --partial --inplace --info=progress2 --mkpath \
        -e "ssh -o Compression=no" "$1" "debian:$dest"
}

# 让 sudo 支持 alias 展开
sudo() {
    if [[ -n "${aliases[$1]}" ]]; then
        eval "command sudo ${aliases[$1]} \${@:2}"
    elif type "$1" &>/dev/null; then
        command sudo "$@"
    else
        command sudo $(whence -p "$1") "${@:2}"
    fi
}

# yazi: cd to selected directory on exit
function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd <"$tmp"
    [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$tmp"
    rm -f -- "$tmp"
}
