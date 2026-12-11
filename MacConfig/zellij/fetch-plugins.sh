#!/bin/sh
# 按固定版本下载 zellij 插件（.wasm）。幂等：已存在则跳过；FORCE=1 或 --force 重新下载。
# 插件版本与 zellij 版本有耦合（见 README），升级 zellij 后先改这里的版本号再跑一遍。
set -eu
repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
plugins_dir="$repo_dir/plugins"
mkdir -p "$plugins_dir"

force=0
for arg in "$@"; do
    [ "$arg" = "--force" ] && force=1
done
[ "${FORCE:-0}" = "1" ] && force=1

fetch() {
    name=$1
    url=$2
    dest="$plugins_dir/$name"
    if [ -f "$dest" ] && [ "$force" != 1 ]; then
        printf 'ok    %s (%s 字节，已存在；--force 重下)\n' "$name" "$(wc -c <"$dest" | tr -d ' ')"
        return
    fi
    printf 'get   %s\n' "$name"
    curl -fsSL --retry 3 --retry-delay 2 -o "$dest.tmp" "$url"
    if [ ! -s "$dest.tmp" ]; then
        rm -f "$dest.tmp"
        printf 'fail  %s 下载为空\n' "$name" >&2
        return 1
    fi
    mv "$dest.tmp" "$dest"
    printf 'done  %s (%s 字节)\n' "$name" "$(wc -c <"$dest" | tr -d ' ')"
}

# zjstatus v0.25.0 —— 要求 zellij >= 0.45
fetch zjstatus.wasm \
    "https://github.com/dj95/zjstatus/releases/download/v0.25.0/zjstatus.wasm"
# zellij-autolock 0.3.0 —— 要求 zellij >= 0.45
fetch zellij-autolock.wasm \
    "https://github.com/fresh2dev/zellij-autolock/releases/download/0.3.0/zellij-autolock.wasm"
# zellij-sessionizer v0.5.0
fetch zellij-sessionizer.wasm \
    "https://github.com/laperlej/zellij-sessionizer/releases/download/v0.5.0/zellij-sessionizer.wasm"
# zjhints v0.5.2 —— 0.46 专用（按键提示，pipe 进 zjstatus）
fetch zjhints.wasm \
    "https://github.com/myah-mitchell/zjhints/releases/download/v0.5.2/zjhints.wasm"
# zellij-forgot 0.4.2 —— 2025-03 版本，若 0.46 下加载失败就删掉（内置 About 可替代）
fetch zellij_forgot.wasm \
    "https://github.com/karimould/zellij-forgot/releases/download/0.4.2/zellij_forgot.wasm"

printf '\n插件目录：%s\n' "$plugins_dir"
