#!/bin/sh
# 由 Automator Quick Action「Open kitty」在全局热键 cmd+return 时调用。
# - kitty 在前台：在当前窗口横向分屏（等价于 kitty-keymap.conf 里的 cmd+enter）
# - 其他情况：打开/聚焦 kitty（未运行则启动，已运行则激活）

KITTY_BUNDLE_ID="net.kovidgoyal.kitty"
KITTY_BIN="/Applications/kitty.app/Contents/MacOS/kitty"

front_bundle=$(/usr/bin/lsappinfo info -only bundleID "$(/usr/bin/lsappinfo front)" 2>/dev/null)

if printf '%s' "$front_bundle" | /usr/bin/grep -q "bundleID=\"$KITTY_BUNDLE_ID\""; then
  # kitty 的 listen_on 会按进程号生成 /tmp/mykitty-<pid>，逐个找可用 socket
  for pid in $(/usr/bin/pgrep -x kitty); do
    socket="/tmp/mykitty-$pid"
    if [ -S "$socket" ]; then
      "$KITTY_BIN" @ --to "unix:$socket" launch --bias=50 --location=hsplit --cwd=current >/dev/null 2>&1
      exit $?
    fi
  done
fi

exec /usr/bin/open -a kitty
