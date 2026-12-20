# ClipMind｜智能素材库

**让拍过的每一段素材，都能被找到、用起来。**
Every shot you've ever filmed, findable and reusable.

ClipMind 将原片入库、镜头拆分、标签管理、素材检索与预览打包整合在一起，让团队告别反复翻找文件的低效工作。

剪辑人员可以按产品、场景、动作、拍摄设备等条件快速筛选，也可以直接输入脚本或画面描述，找到匹配的候选镜头，确认后打包所需片段或完整原片。每个镜头都能追溯原始文件、来源区间和使用记录，方便团队管理与复用。

同时，团队还能看清哪些画面已经拍过、哪些素材仍然缺失，让拍摄更有方向，让素材不再只是一次性消耗品，而是可以持续积累、反复利用的内容资产。

```text
原片丢进文件夹 → 自动拆成镜头 → 看画面打标签 → 按分类归进「镜头库」 → 筛选 / 描述找 / 按脚本配 → 打包
```

**给剪辑师**：打开「镜头库」文件夹，镜头已经按产品和用途分好，能不能用也标好了，直接拖进剪映、Premiere、Final Cut。
**给 AI**：同一份镜头和标签，AI 助手可以按一句话或一段脚本挑镜头、列出缺口，再接自动剪辑（比如 [ReelCrew](https://github.com/deanysw/reelcrew)）。

- **任何文件夹都行**：本机、移动硬盘、NAS、网盘同步目录。
- **原片一律不动**：只读原片，拆出来的镜头另存一份，所有记录都在这个文件夹里的 `.clipmind/`。
- **记得做过什么**：哪些原片拆过、哪些没拆，按文件内容认，重复的副本和改了名的文件都不会再拆一遍。
- **换电脑、换人都不丢**：团队指向同一个文件夹，就是同一份镜头库和用量记录。
- **分类规则可以改**：按产品/用途、按场景、按拍摄月份都行，改完一条命令重新归类。
- **只要 Python 3 和 FFmpeg**，FFmpeg 缺了会自动装。打标签需要一个能看图的 AI（Codex、Claude Code 等），不用另买接口。

## 能做什么

| 你说 | ClipMind 做 |
|---|---|
| 「把这个文件夹设成素材库」 | 建好 `.clipmind/`，带你写产品识别卡 |
| 「新素材处理一下」 | 找出新视频，按内容去重，改名或挪了位置的自动认回；按画面变化切镜头，每个镜头导出成独立文件，先放「镜头库/_待打标」 |
| 「都打上标签」 | AI 逐个看预览图，写画面、产品、场景、动作、能证明的卖点、适合当开头还是做证明、能不能直接用；整批校验后写入，镜头文件自动挪进 产品/用途 文件夹 |
| 「找 10 个户外边走边用的镜头」 | 按标签排序，默认只给能直接用、没用满的；可按产品、场景、拍摄设备筛选；只有沾边的结果时直接说没找到 |
| 「按这段脚本配镜头，缺的列出来」 | 每句给候选镜头，同一条视频不重复用一个镜头，没有的列进补拍清单 |
| 「把选好的打包给我」 | 每个镜头切成独立片段（或给完整原片），打成 ZIP，附清单 |
| 「哪些画面拍过、还缺什么？」 | 按产品×用途统计可用镜头，列出偏少的组合；给一张需要的画面清单，逐条标出已有 / 缺 |
| 「这个镜头用了几次？」 | 用量账本：每个镜头用进了哪条成片，默认最多 3 次 |

## 安装

```bash
git clone https://github.com/deanysw/clipmind.git
cd clipmind && ./install.sh      # 把 Skill 装到 ~/.codex/skills 和/或 ~/.claude/skills
./tests/smoke.sh                 # 可选：用生成的测试视频把全流程跑一遍
```

也可以当命令行工具装：`pip install git+https://github.com/deanysw/clipmind.git`，之后直接用 `clipmind` 命令。

## 开始用

对你的 AI 助手说：

1. 「用 clipmind 把 `~/Videos/素材` 设成素材库」，然后照它的提示写清你的产品长什么样。
2. 「用 clipmind-ingest 把新素材拆条」
3. 「用 clipmind-tag 把待打标镜头都打完」
4. 「用 clipmind 找 5 个适合当开头的镜头」
5. 「用 clipmind-match 给这段脚本配镜头，缺的列成补拍清单」
6. 「把选中的打包成 zip」

## 四个 Skill

| Skill | 做什么 |
|---|---|
| `clipmind` | 设素材库、体检、找镜头、看详情、记用量、打包（其他三个都依赖它） |
| `clipmind-ingest` | 扫描新视频、按内容去重、拆镜头、生成预览图 |
| `clipmind-tag` | AI 看图打标，统一格式，整批校验 |
| `clipmind-match` | 按脚本逐句配镜头，生成补拍清单 |

## 命令行

```text
clipmind setup                      自动安装 FFmpeg（没有包管理器就下载免安装版，不要管理员权限）
clipmind init <文件夹>              设为素材库
clipmind connect smb://用户@服务器/共享名/文件夹   连上共享盘里的素材库并记住，断了自动重连
clipmind doctor                     体检（环境、产品、镜头数、找不到的原片）
clipmind scan                       新视频 / 被挪动的（自动认回）/ 重复的
clipmind auto                       一条命令：找新原片 → 拆镜头 → 导出并归类镜头文件
clipmind split --all-new            只拆镜头
clipmind organize                   按标签重新归类镜头文件（改了规则或标签后用）
clipmind pending                    待打标镜头
clipmind tag --file tags.json       提交标签（格式见 skills/clipmind/references/tag-schema.md）
clipmind find "关键词" [--product P] [--scene S] [--device 设备] [--usage hook|pain|demo|proof|scene|cta]
clipmind show <id>                  镜头详情
clipmind match lines.json --out match.json     按脚本配镜头
clipmind use <id...> --video <成片名>          记账
clipmind usage                      用量统计
clipmind coverage [--needs 清单.txt]  哪些画面拍过、哪些还缺
clipmind clip <id> --out x.mp4      切出一个镜头
clipmind pack <id...> --out x.zip   打包（--from-match match.json / --originals）
clipmind mcp                        以 MCP 服务运行
```

所有命令都输出 JSON，方便 AI 和脚本读。用哪个素材库：本次命令的 `--library` > 环境变量 `CLIPMIND_LIBRARY` > 当前文件夹所在的库 > 最近用过的库。人在甲库里却指定乙库时，会先停下、列出两边、什么都不改；确认是故意的，加 `--confirm-library`。好几个库都可能、或最近的库连不上时，会请你选或接上，不会新建空库。

## 接入任何支持 MCP 的 AI 工具

```json
{
  "mcpServers": {
    "clipmind": {
      "command": "python3",
      "args": ["/path/to/clipmind/skills/clipmind/scripts/clipmind.py", "mcp", "--library", "/path/to/footage"]
    }
  }
}
```

提供的工具：`library_status` `auto_process` `organize_shots` `scan_new` `split_new` `pending_shots` `submit_tags` `find_shots` `show_shot` `match_script` `coverage_report` `record_use` `usage_report` `pack_shots`。

## 素材库里有什么

```text
你的素材文件夹/
├── 任意子文件夹/原片.mp4 …      ← 原片，ClipMind 只读
├── 镜头库/                       ← 拆好的镜头文件，按标签自动归类
│   ├── _待打标/
│   ├── 产品A/开头/  产品A/演示/ …
│   └── _不可用/
└── .clipmind/
    ├── products.md               ← 产品识别卡（你写）
    ├── config.json               ← 用量上限、拆镜参数
    ├── index.json                ← 原片和镜头索引、标签
    ├── ledger.json               ← 用量账本
    └── sheets/                   ← 每个镜头的三帧预览图
```

镜头 ID 由原片内容（SHA-256）和序号组成，同一个原片在哪台电脑上拆，ID 都一样。

## 多人一起用

- 同一时间只允许一个人写（`.clipmind/write.lock`），读不受影响。
- 放在 NAS 或网盘同步目录里，团队每个人指向同一个文件夹即可。
- 公司共享盘（SMB）：每人运行一次 `clipmind connect smb://自己的账号@服务器/共享名/素材库文件夹`，第一次用系统窗口输密码并记住。之后共享盘断了，ClipMind 会自己重连，挂载名变了也找得到。ClipMind 只存地址和用户名，不存密码。
- 素材库设在整个共享盘根目录时，在 `.clipmind/config.json` 的 `scan_dirs` 里写只找新原片的子文件夹，其他文件夹（参考视频、成片）不会被当成素材。
- 从 ReelCrew 的 `.reelcrew/` 素材库升级：不用迁移，ClipMind 直接认。

## 路线图

- [x] 0.1：入库去重、拆镜、打标校验、找镜头、按脚本配镜、用量账本、打包、MCP
- [x] 0.2：镜头导出成文件，按标签自动归类（规则可改）；`auto` 一条命令处理新素材
- [x] 0.3：长镜头自动再切、6 帧预览、拍摄设备筛选、哪些拍过/哪些缺（coverage）、没有包管理器也能装 FFmpeg
- [x] 0.4：连接公司共享盘（SMB / NAS），断了自动重连；只在指定子文件夹里找新原片
- [ ] 本地语义搜索：意思相近的说法也能搜到，不依赖 AI 助手
- [ ] 本地网页素材墙：浏览、筛选、预览、人工复核
- [ ] 镜头低码率预览片段
- [ ] 可选的视觉模型 API 打标（给没有 AI 助手的人）

## License

Apache 2.0 © 2026 Dean Yang。再分发或修改请保留 [NOTICE](NOTICE) 文件。
