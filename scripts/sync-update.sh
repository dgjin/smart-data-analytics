#!/usr/bin/env bash
# 由项目助手在更新完成后调用。只提交已经逐项复核的暂存内容。
set -euo pipefail
cd "$(dirname "$0")/.."

fail() { printf '%s\n' "$*" >&2; exit 1; }
branch=$(git symbolic-ref --quiet --short HEAD) || fail "当前没有检出分支，停止同步。"
base=$(git rev-parse HEAD)
for remote in origin gitee; do
  host=github.com
  if [[ "$remote" == gitee ]]; then host=gitee.com; fi
  url=$(git remote get-url --push --all "$remote")
  case "$url" in
    "git@$host:dgjin/smart-data-analytics.git"|"https://$host/dgjin/smart-data-analytics.git") ;;
    *) fail "$remote 推送地址与本项目不一致，请核对目标仓库。" ;;
  esac
done

if [[ "${1:-}" == --retry ]]; then
  [[ $# == 2 && "$(git rev-parse --verify "$2^{commit}")" == "$base" ]] ||
    fail "补推的提交必须是当前分支最新提交。"
else
  [[ $# == 1 && -n "$1" ]] || fail '请提供本次更新的提交说明。'
  if git diff --cached --quiet; then
    echo '没有已暂存的更新，未创建提交。'
    exit 0
  fi
  git diff --cached --check
  tree=$(git write-tree)
  wb verify
  [[ "$(git write-tree)" == "$tree" && "$(git rev-parse HEAD)" == "$base" &&
     "$(git symbolic-ref --short HEAD)" == "$branch" ]] ||
    fail "校验期间分支或暂存区发生变化，请重新核对。"
  git commit -m "$1"
fi

commit=$(git rev-parse HEAD)
printf '当前提交 %s %s\n' "$branch" "$commit"
# wb 会重设 GIT_SSH_COMMAND。仅在本次推送及回读时为 SSH 接入工作台的 SOCKS5 代理。
proxy_bin=$(mktemp -d)
relay_pid=
cleanup_sync() {
  if [[ -n "$relay_pid" ]]; then
    kill "$relay_pid" 2>/dev/null || true
    wait "$relay_pid" 2>/dev/null || true
  fi
  rm -f "$proxy_bin/ssh" "$proxy_bin/ready"
  rmdir "$proxy_bin"
}
trap cleanup_sync EXIT

# 仅在本仓库明确配置了本机代理端口时启用临时转接，工作台始终使用 7890。
upstream=$(git config --local --get wb.socksUpstreamPort || true)
if ! nc -z 127.0.0.1 7890 2>/dev/null; then
  [[ -n "$upstream" ]] || fail "工作台代理未启动，已保留本地提交 $commit。"
  node scripts/sync-proxy.mjs "$upstream" "$proxy_bin/ready" &
  relay_pid=$!
  for attempt in {1..60}; do
    [[ -f "$proxy_bin/ready" ]] && break
    kill -0 "$relay_pid" 2>/dev/null || break
    sleep 0.1
  done
  [[ -f "$proxy_bin/ready" ]] || fail "本机代理不可用，已保留本地提交 $commit。"
fi

cat > "$proxy_bin/ssh" <<'SSH'
#!/bin/sh
exec /usr/bin/ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o ConnectTimeout=12 \
  -o 'ProxyCommand=nc -X 5 -x 127.0.0.1:7890 %h %p' "$@"
SSH
chmod 700 "$proxy_bin/ssh"
export PATH="$proxy_bin:$PATH" GIT_SSH_COMMAND=ssh GIT_TERMINAL_PROMPT=0
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=http.proxy GIT_CONFIG_VALUE_0=socks5h://127.0.0.1:7890

# 工作台在任意一端成功时就可能返回成功，必须分别回读实际推送地址。
status=0
wb push all --no-tags || status=1
for remote in origin gitee; do
  url=$(git remote get-url --push "$remote")
  if ref=$(git ls-remote --exit-code "$url" "refs/heads/$branch") &&
     [[ "${ref%%[[:space:]]*}" == "$commit" ]]; then
    printf '%s/%s 已同步 %s\n' "$remote" "$branch" "$commit"
  else
    printf '%s/%s 未确认同步，请核对远程分支。\n' "$remote" "$branch" >&2
    status=1
  fi
done
exit "$status"
