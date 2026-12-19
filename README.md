# ClipMind

**给 AI 用的视频素材库。** An AI-native footage library.

指定一个文件夹，把拍好的原片丢进去。ClipMind 自动拆成镜头、打上标签、按分类存好，并且记得哪些拆过、哪些没拆。之后用一句话或一段脚本，就能找到对的镜头。

```text
原片丢进文件夹 → 自动拆镜头 → AI 打标签 → 按 产品/用途 归进文件夹 → 一句话找 / 按脚本配
```

- **任何文件夹都行**：本机、移动硬盘、NAS、网盘同步目录。
- **原片一律不动**：不改、不挪、不复制，所有数据都在这个文件夹里的 `.clipmind/`。
- **换电脑、换人、换 AI 都不丢**：指向同一个文件夹，就是同一份标签和用量。
- **不绑模型、不收费**：打标由你自己的 AI 助手看图完成（Codex、Claude Code 等），不需要另买接口。
- **只要 Python 3 和 FFmpeg**，FFmpeg 缺了会自动装。

分类规则可以改：按产品/用途、按场景、按拍摄月份都行，改完一条命令重新归类。

ClipMind 也是 [ReelCrew](https://github.com/deanysw/reelcrew)（AI 短视频团队）的素材底座。只想管素材、不需要自动剪辑的人，单独用 ClipMind 就够了。

## 能做什么

| 你说 | ClipMind 做 |
|---|---|
| 「把这个文件夹设成素材库」 | 建好 `.clipmind/`，带你写产品识别卡 |
| 「新素材处理一下」 | 找出新视频，按内容去重，改名或挪了位置的自动认回；按画面变化切镜头，每个镜头导出成独立文件，先放「镜头库/_待打标」 |
| 「都打上标签」 | AI 逐个看预览图，写画面、产品、场景、动作、能证明的卖点、适合当开头还是做证明、能不能直接用；整批校验后写入，镜头文件自动挪进 产品/用途 文件夹 |
| 「找 10 个户外边走边用的镜头」 | 按标签排序，默认只给能直接用、没用满的 |
| 「按这段脚本配镜头，缺的列出来」 | 每句给候选镜头，同一条视频不重复用一个镜头，没有的列进补拍清单 |
| 「把选好的打包给我」 | 每个镜头切成独立片段（或给完整原片），打成 ZIP，附清单 |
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
clipmind setup                      自动安装 FFmpeg
clipmind init <文件夹>              设为素材库
clipmind doctor                     体检（环境、产品、镜头数、找不到的原片）
clipmind scan                       新视频 / 被挪动的（自动认回）/ 重复的
clipmind auto                       一条命令：找新原片 → 拆镜头 → 导出并归类镜头文件
clipmind split --all-new            只拆镜头
clipmind organize                   按标签重新归类镜头文件（改了规则或标签后用）
clipmind pending                    待打标镜头
clipmind tag --file tags.json       提交标签（格式见 skills/clipmind/references/tag-schema.md）
clipmind find "关键词" [--product P] [--usage hook|pain|demo|proof|scene|cta]
clipmind show <id>                  镜头详情
clipmind match lines.json --out match.json     按脚本配镜头
clipmind use <id...> --video <成片名>          记账
clipmind usage                      用量统计
clipmind clip <id> --out x.mp4      切出一个镜头
clipmind pack <id...> --out x.zip   打包（--from-match match.json / --originals）
clipmind mcp                        以 MCP 服务运行
```

所有命令都输出 JSON，方便 AI 和脚本读。素材库位置默认是上次 `init` 的文件夹，也可以用 `--library` 或环境变量 `CLIPMIND_LIBRARY` 指定。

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

提供的工具：`library_status` `auto_process` `organize_shots` `scan_new` `split_new` `pending_shots` `submit_tags` `find_shots` `show_shot` `match_script` `record_use` `usage_report` `pack_shots`。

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
- 从 ReelCrew 的 `.reelcrew/` 素材库升级：不用迁移，ClipMind 直接认。

## 路线图

- [x] 0.1：入库去重、拆镜、打标校验、找镜头、按脚本配镜、用量账本、打包、MCP
- [x] 0.2：镜头导出成文件，按标签自动归类（规则可改）；`auto` 一条命令处理新素材
- [ ] 本地语义搜索：意思相近的说法也能搜到，不依赖 AI 助手
- [ ] 本地网页素材墙：浏览、筛选、预览、人工复核
- [ ] 镜头低码率预览片段
- [ ] 可选的视觉模型 API 打标（给没有 AI 助手的人）

## License

Apache 2.0 © 2026 Dean Yang。再分发或修改请保留 [NOTICE](NOTICE) 文件。
