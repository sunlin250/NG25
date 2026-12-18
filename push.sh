#!/usr/bin/env bash
# 把本目录推送到 GitHub 并（如提供 GH_TOKEN）自动开启 GitHub Pages
# 用法：
#   bash push.sh <github用户名> [仓库名，默认 video-host]
#   GH_TOKEN=ghp_xxx bash push.sh <github用户名> [仓库名]   # 额外自动开启 Pages
set -uo pipefail

USER_NAME="${1:-}"
REPO="${2:-video-host}"
BRANCH="main"

if [ -z "$USER_NAME" ]; then
  echo "用法: bash push.sh <github用户名> [仓库名，默认 video-host]"
  exit 1
fi

cd "$(dirname "$0")" || exit 1

if [ ! -d .git ]; then
  git init -b "$BRANCH" || exit 1
fi

git config user.name "$USER_NAME"
git config user.email "${USER_NAME}@users.noreply.github.com"

git add -A
if ! git commit -m "publish: 决赛第2轮 视频" >/dev/null 2>&1; then
  echo "[i] 没有新改动，跳过 commit"
fi

git remote remove origin >/dev/null 2>&1
git remote add origin "https://github.com/${USER_NAME}/${REPO}.git"

echo "[1/3] 正在推送 $(git rev-parse --abbrev-ref HEAD) -> https://github.com/${USER_NAME}/${REPO}"
echo "     首次推送会弹出登录框：Git Credential Manager 里用浏览器授权 GitHub 账号，"
echo "     或用户名填 GitHub 账号、密码填 Personal Access Token（需 repo 权限）。"
git push -u origin "$BRANCH" || { echo "[x] 推送失败：请确认 GitHub 上已建好同名【公开】空仓库 ${REPO}"; exit 1; }

API="https://api.github.com/repos/${USER_NAME}/${REPO}/pages"
if [ -n "${GH_TOKEN:-}" ]; then
  echo "[2/3] 通过 API 开启 GitHub Pages ..."
  code=$(curl -s -o /tmp/pages_resp.json -w "%{http_code}" -X POST \
    -H "Authorization: Bearer ${GH_TOKEN}" \
    -H "Accept: application/vnd.github+json" \
    "$API" \
    -d "{\"source\":{\"branch\":\"${BRANCH}\",\"path\":\"/\"}}")
  if [ "$code" = "201" ]; then
    echo "      Pages 已开启"
  elif [ "$code" = "409" ]; then
    echo "      Pages 之前已开启，跳过"
  else
    echo "      API 返回 $code：$(cat /tmp/pages_resp.json)"
    echo "      可手动到 Settings -> Pages 开启"
  fi
else
  echo "[2/3] 未提供 GH_TOKEN，跳过自动开启 Pages"
  echo "      请手动操作：仓库 -> Settings -> Pages -> Source: Deploy from a branch"
  echo "      -> Branch 选 ${BRANCH} / (root) -> Save"
fi

echo "[3/3] 完成。等 1~2 分钟后访问检查："
echo "      播放页 : https://${USER_NAME}.github.io/${REPO}/"
echo "      直链   : https://${USER_NAME}.github.io/${REPO}/final-r2.mp4"
echo "      校验头 : curl -sI https://${USER_NAME}.github.io/${REPO}/final-r2.mp4 | grep -iE 'HTTP/|content-type|content-length|accept-ranges'"
