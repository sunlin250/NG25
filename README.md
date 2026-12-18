# GitHub 托管视频并获取可贴论坛的直链

本目录就是一个可以直接推送的 GitHub Pages 站点：

| 文件 | 说明 |
| --- | --- |
| `final-r2.mp4` | 已转码压缩的成片，**77.8 MiB**（源文件 111 MiB / 344 秒 / 1024×798 / 29.92fps），`moov` 前置（faststart），支持边下边播与拖动 |
| `index.html` | 播放页，自动生成 5 种可复制的链接/嵌入代码 |
| `.nojekyll` | 跳过 Jekyll 构建，加快 Pages 部署 |
| `push.sh` | 一键初始化仓库、提交、推送（可选自动开启 Pages） |

> 为什么要转码：GitHub 的 git 仓库**单文件硬上限 100 MB**（超过直接拒收），111 MiB 的原片推不上去。
> 重新按 CRF 23 编码后为 77.8 MiB，画面分辨率/帧率/时长与原片一致。

---

## 一、前置条件

1. 有一个 GitHub 账号（Free 即可）。
2. GitHub 上新建一个**公开（Public）**空仓库，例如 `video-host`（不要勾 README / .gitignore / License）。
   - GitHub Pages 对 Free 账号**只支持公开仓库**；私有仓库需要 Pro。
3. 本机已有 git（已确认 `git version 2.55.0`）。

## 二、推送（30 秒）

在本目录（`E:/AI/github-video-publish`）打开 Git Bash：

```bash
# 方式 A：推荐，一条命令（把 yourname 换成你的 GitHub 用户名）
bash push.sh yourname video-host

# 方式 B：带 Token 自动开启 Pages（Token 需 classic 的 repo 权限，或 fine-grained 的 Pages+Contents 读写）
GH_TOKEN=ghp_xxxxxxxx bash push.sh yourname video-host
```

`push.sh` 内部做的事，等同于手动执行：

```bash
cd /e/AI/github-video-publish
git init -b main
git config user.name "yourname"
git config user.email "yourname@users.noreply.github.com"
git add -A
git commit -m "publish: 决赛第2轮 视频"
git remote add origin https://github.com/yourname/video-host.git
git push -u origin main
```

首次推送会弹出 GitHub 登录（Git Credential Manager 浏览器授权即可；若手动填，用户名=GitHub 账号，密码=**Personal Access Token**，不是账号密码）。

## 三、开启 GitHub Pages（只做一次）

仓库页面 → **Settings → Pages** → Source 选 **Deploy from a branch** → Branch 选 `main` / `/ (root)` → **Save**。
（方式 B 已通过 API 自动完成，可跳过。）

等 1~2 分钟部署完成，得到两个地址（仓库名为 `video-host`、用户名为 `yourname` 时）：

| 用途 | URL |
| --- | --- |
| 视频直链 | `https://yourname.github.io/video-host/final-r2.mp4` |
| 播放页 | `https://yourname.github.io/video-host/` |

自检（返回 `HTTP/2 200`、`content-type: video/mp4`、`accept-ranges: bytes` 才算合格）：

```bash
curl -sI https://yourname.github.io/video-host/final-r2.mp4 | grep -iE 'HTTP/|content-type|content-length|accept-ranges|content-disposition'
```

## 四、贴到别的论坛

**A. 论坛支持 HTML（博客、自建站、部分 Discuz 开放 HTML 的版块）**

```html
<video controls preload="metadata" width="640" style="max-width:100%">
  <source src="https://yourname.github.io/video-host/final-r2.mp4" type="video/mp4">
</video>
```

**B. Discuz / phpwind 类论坛的 BBCode**

```text
[video]https://yourname.github.io/video-host/final-r2.mp4[/video]

或退而求其次（任何论坛都能点开）：
[url=https://yourname.github.io/video-host/]点此观看：决赛 第 2 轮[/url]
```

**C. 只允许纯链接的论坛**：直接贴 `https://yourname.github.io/video-host/`，对方点开即播放页，页面里还能一键复制直链。

**D. 支持 Markdown 的地方（GitHub Issue/README、Discourse 等）**

```markdown
[![点击播放](https://img.shields.io/badge/▶_播放-决赛_第2轮-2f81f7)](https://yourname.github.io/video-host/)
```

> 以上所有链接/代码也都能在播放页 `index.html` 上自动生成并一键复制（页面按当前域名自动拼，不写死用户名）。

## 五、为什么不推荐其他几种 GitHub 玩法

| 方案 | 直链形态 | 上限 | 能否作为 `<video>` 直链 | 结论 |
| --- | --- | --- | --- | --- |
| **GitHub Pages（本方案）** | `https://<user>.github.io/<repo>/final-r2.mp4` | 单文件需 < 100 MB（git 限制）；站点 ≤ 1 GB；软带宽 100 GB/月 | ✅ `video/mp4` + `Accept-Ranges` + Fastly CDN，支持拖动进度条 | **首选** |
| Releases 附件 | `https://github.com/<user>/<repo>/releases/download/v1/final-r2.mp4` | 单附件 ≤ 2 GB | ⚠️ 会 302 跳到 `objects.githubusercontent.com` 且带 `Content-Disposition: attachment`，部分论坛播放器/微信内置浏览器会当附件下载 | 适合放**原始 111 MB 未压缩片**、或给下载用；不适合当播放直链 |
| `raw.githubusercontent.com` | `https://raw.githubusercontent.com/<user>/<repo>/main/final-r2.mp4` | 同样受 100 MB 限制 | ⚠️ 响应头不是稳定的 `video/mp4`，且对仓库流量有限制，国内访问不稳定 | 不推荐做视频直链 |
| Git LFS | pointer 文件 | — | ❌ GitHub Pages 不支持 LFS，raw 链接拿到的只是指针文本 | 不采用 |

## 六、注意事项

- **仓库必须 Public**：Pages 站点对外可见，视频谁拿到 URL 都能看；不想公开的内容别放这里。
- **带宽软上限 100 GB/月**：77.8 MiB 的片子约可完整播放 1300 次/月，论坛里贴一贴够用；超了 GitHub 可能限速或发邮件提醒。
- **国内访问**：`*.github.io` 在部分运营商/地区可能慢或偶发打不开；若受众主要在国内论坛，建议同时保留 YouTube/Bilibili 等备链，或换对象存储（Cloudflare R2 免费 10 GB 存储、出站免费，支持直链与 Range）。
- **改视频后要刷新缓存**：Pages 走 CDN，同名覆盖后几分钟才生效；急用就换个文件名（如 `final-r2-v2.mp4`）。
- **版权**：只托管你有权发布的内容。
- 原片 `E:/AI/决赛2轮.mp4` 未做任何改动，仍保留在原处。

## 七、常见问题

| 现象 | 原因 / 处理 |
| --- | --- |
| push 报 `pre-receive hook declined` / `exceeds 100 MB` | 文件超 100 MB。本目录的 `final-r2.mp4` 为 77.8 MiB 不会触发；如果把原片放进来就会。 |
| `git push` 提示要密码，输密码失败 | GitHub 已禁用账号密码推送，改用 Personal Access Token（Settings → Developer settings → Personal access tokens）。 |
| 打开链接 404 | Pages 还在部署（看仓库 Actions 里的 `pages build and deployment` 是否绿色）；或仓库不是 Public；或分支不是 `main` / 目录不是根目录。 |
| 视频能下但不能在线播 / 卡住 | 检查文件名是否被改回中文（URL 编码后部分论坛解析不了，保持 ASCII 文件名）；检查响应头 `content-type` 是否为 `video/mp4`。 |
| 论坛 `[video]` 不生效 | 该论坛不支持外链 mp4，改用播放页链接 `[url]...[/url]`。 |
