# Nano Banana 3 作品归档调研报告

## 结论

本归档共收录 **86 条**已验证的 Nano Banana 3 作品原帖，媒体全部下载自原帖、按 sha256 内容寻址保存，并为每条帖子生成了 GIF／WebP 预览。

Nano Banana 3 是真实存在的 Google／Gemini 图像模型，于 **2026-12-08** 发布：`blog.google` 与 `deepmind.google` 的发布博文与模型卡页面均已成功抓取，官方账号 @GoogleDeepMind 的原帖（2130347348953845824）也在当日发布，说明这是一次真实的产品发布，而不是传闻或概念图。本归档不收录官方发布帖本身，只收录第三方创作者用它做的作品。

每一条进入 `archive-index.json` 的帖子都满足两个条件：先通过公共元数据 API（`api.fxtwitter.com`，备用 `cdn.syndication.twimg.com`）拿到 200 响应并确认媒体字段存在，再实际下载到至少一个通过魔数校验的媒体文件。没有一条帖子是靠标题、截图或转述进入归档的。

## 搜索关键词

发现阶段由真实浏览器会话在 x.com 上完成（页面可直接访问，未触发登录墙）。检索分两轮进行，全部查询串如下，每条都注明所用标签页；最终候选按落盘文件 `nb3-pass2.json` 的 6 个标签（`live1`／`live2`／`top1`／`top2`／`madewith`／`prompt`）汇总，共 635 条原始命中。

### 第一轮（浏览器 X 搜索，x.com，无需登录）

- `"Nano Banana 3"` — Latest
- `"Nano Banana 3"` — Media（结果为空）
- `#nanobanana3` — Latest
- `nanobanana3` — Latest
- `nano banana 3` — Latest

### 第二轮（浏览器 X 搜索，深度滚动）

- `"Nano Banana 3"` — Latest（滚动约 40 轮）
- `"Nano Banana 3"` — Top
- `nanobanana3` — Latest
- `nanobanana3` — Top
- `#NanoBanana3` — Latest（无新增）
- `"Nano Banana 3" prompt` — Latest
- `"made with Nano Banana 3"` — Latest
- `ナノバナナ3` — Latest（无新增）

### 未执行的查询（因此覆盖不完整）

- `"Nano Banana 3" lang:ja`
- `"Nano Banana 3" lang:en`
- `纳米香蕉3`
- `"Nano Banana 3" video`

以上四条语言限定／中文／视频定向查询均未执行，所以本归档对日语圈、中文圈和纯视频作品的覆盖是有偏的切片，而非全量。

### 无浏览器的检索路线（全部被封锁，未产生任何收录）

- DuckDuckGo HTML / Lite：202 反爬挑战
- Bing：200，但不遵守 `site:x.com`，0 条 X 结果
- Brave：429；Startpage：200 Anubis 挑战；Google：200 但为 JS 空壳
- Mojeek / Ecosia / Qwant：403；Yahoo：500；Ask：404；SearXNG：429
- xcancel：451 服务暂停；nitter.net：200 但为项目关停公告；nitter.space / lightbrd：403；kavin.rocks：502
- r.jina.ai 代理 Google：403；Reddit：403；HN Algolia：200 但无 x.com 链接

这些路线没有贡献任何一条候选：无头研究代理本身无法检索 X，发现环节只能靠上面的真实浏览器会话；而公共搜索引擎与 X 镜像要么反爬、要么已关停，实际全部不可用。参考仓库 `huntingrin/opus56-works-archive` 的目录结构通过 `api.github.com` 正常取回，用于对齐 `archive-index.json` 的字段与 README／ARCHIVE 的版式。

### 验证与下载所用接口（可用）

- `api.fxtwitter.com/<handle>/status/<id>` — 200，完整 JSON
- `cdn.syndication.twimg.com/tweet-result?id=<id>&token=x` — 200，媒体与计数
- `r.jina.ai/https://x.com/<handle>/status/<id>` — 200，仅文本
- `api.vxtwitter.com` — 403，未使用

验证走的是 `api.fxtwitter.com`（全部待处理候选均 200），`cdn.syndication.twimg.com` 作为备用；`r.jina.ai` 只取文本、不用于判定媒体。

## 时间范围

86 条已归档帖子的 `created_at` 实际区间为：

- 最早：`2026-12-08T08:30:20Z`
- 最晚：`2026-12-08T23:09:29Z`

即全部集中在发布当天约 14.5 小时内（UTC），与「发布首日作品」的定位一致。时间取自 `manifest.json` 中每帖的 `created_at`，不是估算。

## 收录数量

| 项目 | 数量 |
| --- | --- |
| 已归档帖子 | 86 |
| 唯一媒体文件（`media/files/`） | 126 |
| 预览文件（`previews/`） | 172（86 组 GIF + WebP） |
| 在范围候选池（`nb3-final.json`） | 130 |
| 原始检索池（`nb3-pass2.json`） | 635 |
| 有媒体但未达展示标准（`nb3-excluded.json`） | 356 |
| 媒体目录字节数 | 1,631,210,881 B |
| 预览目录字节数 | 338,159,891 B |
| 媒体 + 预览合计 | 1,969,370,772 B（约占 2 GB 预算的 98.5%） |

635 条原始命中中，130 条进入在范围候选、356 条另存排除记录，其余 149 条未纳入分类统计（多为同一帖的重复命中与明确范围外内容），因此 130 + 356 不等于 635。

媒体引用共 134 处（81 处图片、53 处视频），去重后为 126 个唯一文件——差值来自同一作者的系列帖复用了同一张原图。

分类分布：视频／3D 35 条、其他视觉 25 条、静态视觉 21 条、工具 2 条、应用 2 条、网页／交互演示 1 条。

## 排除原因

已归档 86 条之外，本轮处理过程中共排除 404 条，分四类：

**1. 超出体积预算（37 条）** — 预算为 min(2 GB, 空闲空间 60%) = 2,000,000,000 字节。候选按点赞数、转推数降序处理，累计体积触顶后的帖子一律不下原片，理由记为「超出体积预算，未下载原片」。这是纯粹的容量取舍，不代表这些帖子质量不足。

**2. 媒体无法取到（8 条）** — 元数据 API 返回 200，但帖子本身没有可下载的媒体（纯文字、外链或引用他人帖子），记为「原帖无可下载媒体（正文为文字或外链）」。

**3. 内容判断后拒绝（3 条）**
- `2130438244915401214`（RaphaMassagardi）：是「5 prompts that worked」提示词教程串，配图是四格拼贴封面，无法确认是作者本人用 Nano Banana 3 生成的单幅作品。
- `2130438760806645824`（乃々のえる）：作者自述配图是 Nano Banana 3 发布前用 ChatGPT Work 流程做的，并非本模型产出。
- `2130412867258134945`（Sam）：配图来自第三方 TikTok 幻灯片（经 viralgrow.ai 制作），无法确认是作者本人生成。

**4. 有媒体但非作品展示（356 条，来自 `nb3-excluded.json`）** — 按原因分类：无原创媒体 228 条、提示词教程 69 条、新闻转述 31 条、工具推广 28 条。

其中「无原创媒体」这一桶是已知的召回缺口：判定由关键词规则完成（例如正文只出现链接、只有官方演示画面、或作者自述「配图为示意」），而规则对短文案、纯日文／阿拉伯文／土耳其文文案、以及以图为主几乎不写字的作品并不友好，很可能误伤了真实的个人作品。由于预算已经用掉 98.5%，即使补回这部分也难以全部下载。

## 采集方法与局限

**流程**：真实浏览器在 x.com 完成检索与候选落盘 → 逐条调用 `api.fxtwitter.com/<handle>/status/<id>` 验证（全部 123 条待处理候选均返回 200；`cdn.syndication.twimg.com/tweet-result` 作为备用路线）→ 用 `curl` 下载原件，图片取 `?format=<ext>&name=orig`，视频取 API 报告中码率最高的 mp4 变体 → 用 `file`／魔数校验扩展名与字节是否匹配 → 计算 sha256，以 `<sha256>.<ext>` 落盘并按哈希去重 → 用 ffmpeg 9.0.2 与 cwebp 1.6.0 生成预览（单图一帧 GIF、多图 1 秒一张的轮播 GIF、视频取前 4 秒 12 fps；全部限宽 640）。

**体积**：预算 2,000,000,000 字节（min(2 GB, 空闲空间 60%)），最终占用 1,969,370,772 字节，用量 98.5%。候选按互动量降序处理，一旦触顶即停止新增。

**覆盖不全的地方**：
- `lang:ja`、`lang:en` 语言限定检索未执行；
- 中文查询「纳米香蕉3」未执行；
- 单独针对 `video` 的查询未执行。

因此本归档是发布首日的高互动切片，不是全量清单；日语与中文创作圈、以及纯视频作品的实际数量都可能高于这里反映的比例。

**媒体判定方式**：媒体类型与数量来自推文 DOM 标记和 API 返回的 `media.all` 字段，不是逐张人工审图；因此「视频／图片」的归类可信，但「画面内容是否确为该模型产出」仅在有作者文字自述时才有依据，其余靠作者自述与上下文推断。标题与摘要均为据原帖文字与媒体改写的中文，未引入帖子之外的事实；对于只有一句「Made with Nano Banana 3 + Higgsfield HappyWan」的帖子，标题只能写到「Nano Banana 3 + HappyWan 生成的短片」这一层，不臆造情节。


### GitHub 推送说明

GitHub 不允许单个文件超过 100MB。以下 3 个原视频超过了这个限制：

- `99f259395b258443c96f2d52d88afb2d2533ae21df0e03ec22704933e7198a52.mp4`（109,675,161 字节，约 104.6 MB）
- `79f9a88aad6a4a884bb08f2207348ac38a65a6d90779f91adffebd2d7a64d7b7.mp4`（118,675,135 字节，约 113.2 MB）
- `f588f8ef20dace02b9e3641320170e2bb69f9f658ef91b409868c5a57f4ccb3a.mp4`（129,671,770 字节，约 123.7 MB）

参照仓库 `huntingrin/opus56-works-archive` 的做法：它没有使用 Git LFS（仓库里没有 `.gitattributes`），也没有 GitHub Release；它的全部历史里最大的单个文件是 91.3 MB，没有超过 100MB 的文件。它把约 1.4 GB 的内容拆成 14 个互不相连的「transfer batch」提交分别推送，再用一次合并提交（`f32325d5`，14 个父提交）合到一起。这种分批只能解决「一次推送太大」的问题，解决不了「单个文件超过 100MB」。

因此这 3 个视频按字节切成每段不超过 90 MiB（94,371,840 字节）的 2 个分段，放在 `media/parts/`，作为普通 git 文件提交。分段按顺序拼接即可还原原视频，还原后的 sha256 与原文件名一致（已本地核对）。还原命令和分段对照表见 `media/parts/README.md`。`ARCHIVE.md`、`archive-index.json`、`media/index.json` 中这 3 条的链接已改为指向对应的两个分段。

完整原视频仍保留在本机 `media/large-skipped/`，该目录不纳入 git。
