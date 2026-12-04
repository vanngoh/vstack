# vstack

[English](README.md) | **繁體中文** | [日本語](README.ja.md)

讓 AI coding agent 把一個任務（mission，可以是一段白話描述或一個 GitHub issue）從想法一路做到通過驗證、精簡的 pull request：

發想 → 規劃 → 實作 → 找 bug → 修補 → 精簡 → 驗證 → 出貨

每一次完整的執行叫做一個 **iteration**。iteration 沒有固定時長，但每個階段實際花了多少時間都會記錄下來，所以包括 PM 在內的任何人，都能看出交付花了多久、時間花在哪裡。

- **流程**參考 [gstack](https://github.com/garrytan/gstack)：把不同角色串成一條流程。
- **品質觀**參考 [pstack](https://github.com/cursor/plugins/tree/main/pstack)：寫少一點，但每一行都要經過驗證。
- **vstack 新增的部分**：記錄每個階段的實際耗時、`/vs-report` 量化表格、平行 iteration 用獨立的 worktree，以及在 issue 和 PR 上簡短、白話的留言。

支援 Claude Code、Codex、Grok Build，以及任何能讀取 Agent Skills（`SKILL.md`）的 agent。

## 流程

```
think → plan → build → ┌→ hunt → fix → trim → verify ┐→ ship
                       └──────── gate 沒過就重跑 ─────┘ (預設最多 3 輪)
```

| 指令 | 角色 | 產出 |
|---|---|---|
| [`/vstack <mission>`](skills/vstack/SKILL.md) | 總指揮：自動跑完一個 iteration 的全部階段 | 白話的最終報告 |
| [`/vs-think`](skills/vs-think/SKILL.md) | PM：重新框定問題，砍到最小可交付範圍 | `brief.md` |
| [`/vs-plan`](skills/vs-plan/SKILL.md) | 架構師：先寫型別和簽名，訂下行數預算和測試計畫 | `plan.md` |
| [`/vs-build`](skills/vs-build/SKILL.md) | 工程師：先寫測試，只做計畫內的事 | 程式碼和測試 |
| [`/vs-hunt`](skills/vs-hunt/SKILL.md) | 對抗式 reviewer，由沒寫過這段 code 的新 subagent 執行 | `findings.md` |
| [`/vs-fix`](skills/vs-fix/SKILL.md) | 除錯：找根因，每個 bug 都附回歸測試 | 修補 |
| [`/vs-trim`](skills/vs-trim/SKILL.md) | 去冗：用 12 項檢查清單刪掉 AI 生成的冗碼 | 更小的 diff |
| [`/vs-verify`](skills/vs-verify/SKILL.md) | QA：測試、型別、lint、端到端都要附證據 | `verify.md` 和 gate 判定 |
| [`/vs-ship`](skills/vs-ship/SKILL.md) | Release：開出誠實的 PR，不會自動 merge 或 deploy | PR |
| [`/vs-report`](skills/vs-report/SKILL.md) | 報表：iteration 的耗時、輪數、bug、大小 | Markdown 表格 |

每個階段也可以單獨使用。

## Gate（出貨條件）

以下全部成立才會出貨，否則回到 hunt 再跑一輪。用完輪數還沒通過，就停在 `blocked`，並用白話寫明原因。

1. 測試、型別、lint、端到端全部通過
2. 沒有未處理的 P0/P1 bug
3. 淨增行數不超過預算的 1.2 倍
4. 已實際示範 brief 裡寫的「完成的樣子」

## 安裝

**Claude Code**（plugin，需要 Claude Code 2.1.275 以上）：

```
/plugin install vstack --marketplace vanngoh/vstack
```

用 plugin 安裝時，指令會加上命名空間：`/vstack:vstack`、`/vstack:vs-think`、`/vstack:vs-report`，以此類推。

**任何支援 Agent Skills 的 agent**（Claude Code、Codex、Cursor、Grok Build 等）：

```sh
npx skills add vanngoh/vstack
```

**手動安裝：**

```sh
git clone https://github.com/vanngoh/vstack && cd vstack
./install.sh            # Claude Code，所有專案共用
./install.sh --project  # Claude Code，只裝在目前的 repo
./install.sh --codex    # Codex
./install.sh --grok     # Grok Build
./install.sh --agents   # grok-cli，以及其他讀取 ~/.agents/skills 的 agent
```

Grok Build 也會讀取 Claude Code 的 plugin 和 `.claude/skills/`。要在沒人看著的情況下執行（CI、排程），可以用 headless 模式，例如 `claude -p "/vstack <mission>"` 或 `grok -p "/vstack <mission>"`。

## 使用方式

```
/vstack https://github.com/acme/app/issues/123      # 用現有的 issue 當任務
/vstack acme/app#123                                 # 同上，短寫法
/vstack 讓使用者可以用名字搜尋會員列表 -i acme/app    # 先找相似的 issue，沒有就自動開一個
/vstack 修掉結帳頁偶發的重複扣款 --gate --max-loops 5  # 純文字任務，不開 issue
```

| 輸入 | 行為 |
|---|---|
| issue 網址或 `owner/repo#123` | 讀取 issue 的標題、內文、留言當作任務。PR 會寫上 `Closes owner/repo#123`，merge 時 issue 自動關閉 |
| `#123` | 用目前目錄所在 repo 的 issue；判斷不出來時會問你一次 |
| `<描述> -i owner/repo` | 先在該 repo 找相似的 open issue，找到就沿用，沒有就新開一個 |
| `<描述>` | 不讀也不開 issue |

issue 只負責定義任務，實際要改哪些 repo 由 `vs-plan` 決定。

- `--gate`：計畫完成後先停下來等你核准
- `--max-loops N`：品質循環的最大輪數
- `--no-ship`：驗證完就停，不開 PR

## 量化：`/vs-report`

輸入 `/vs-report`，agent 會直接回傳最近一個 iteration 的 Markdown 表格，可以自行複製到 issue 或 PR 留存。也可以指定 id，或說「最近 5 個」。

| 指標 | 意義 |
|---|---|
| Time to deliver | 從開始到開出 PR 的實際時間 |
| Agent time / waiting | AI 實際工作的時間 vs 等人核准的時間 |
| Quality loops | 跑了幾輪品質循環；1 輪就過叫 first pass |
| Bugs found → fixed | 依嚴重度找到幾個、修掉幾個 |
| Size | 淨增行數和預算的比較 |
| Trimmed | `vs-trim` 刪掉多少冗碼 |
| Tests added | 新增幾個測試 |
| Human interventions | 中途需要人介入幾次（越少代表越自動化） |
| 各階段耗時 | 每個階段跑了幾次、花多久、佔總時間的比例 |

所有數字都來自 `status.json` 裡的實際時間戳，不會估算。

## 同時跑多個 iteration

可以開多個 session，同時對同一個 repo 下不同的 `/vstack`，彼此不會互相干擾：

- 每個 iteration 都有獨立的 git worktree（`~/.vstack/worktrees/<repo>/<id>`）和 branch（`vstack/<id>`），不會動到主目錄。
- id 含時間和隨機碼（例如 `2026-12-04-1740-a3f9-member-search`），不會撞名。
- 所有 iteration 的狀態都集中寫在主 repo 的 `.vstack/iterations/`，所以報表和 GUI 看得到全部。
- 兩個 PR 改到同一個檔案時，會在 merge 時出現一般的 git 衝突，跟人類協作一樣處理。

## 給 GUI 管理工具接的介面

每個 iteration 的狀態都在 `.vstack/iterations/<id>/` 底下：

```
brief.md  plan.md  findings.md  verify.md  status.json
```

`status.json` 的格式定義在 [PRINCIPLES.md](skills/vstack/PRINCIPLES.md)。GUI 只要監看這些檔案，就能顯示看板（目前在哪個階段）、各階段耗時、bug 數量、檢查結果、行數和預算的比較，以及卡在哪裡。執行層和管理層因此完全分開。

## 記憶：codebase 本身就是記憶

vstack 不另外維護學習檔，這點跟 pstack 的理念相同。學到的東西會當下寫進 agent 下次一定會讀到的地方，優先順序如下：

1. **測試**：bug、邊界條件、模組之間的約定。測試不會默默過時。
2. **型別或命名**：讓錯誤的用法寫不出來，或一看就知道不對。
3. **why-comment**：寫在出事的那一行旁邊，說明不明顯的限制或陷阱。
4. **`AGENTS.md` / `CLAUDE.md`**：只放程式碼表達不了的內容，例如怎麼 build、test、run。

## 留言要短，並用你的語言

agent 在 issue 和 PR 上的留言都有硬性長度限制：先講重點，不寫開場白、不稱讚、不重述 diff。

| 類型 | 上限 |
|---|---|
| issue 留言 | 6 行 |
| PR 描述 | 10 行，證據收進可展開的 `<details>` |
| code review | 每個問題一則留言，最多 2 句：哪裡會壞、怎麼修。不挑風格，不寫總結 |

給人看的內容，一律使用 mission 或 issue 的語言撰寫。程式碼、註解和 commit message 則依照 repo 原本的慣例。

## 原則

完整內容在 [PRINCIPLES.md](skills/vstack/PRINCIPLES.md)，優先順序是：**正確 > 極簡 > 清楚 > 誠實 > codebase 即記憶 > 寫短**。

## 致謝與授權

流程靈感來自 [gstack](https://github.com/garrytan/gstack)（Garry Tan），極簡原則參考 [pstack](https://github.com/cursor/plugins/tree/main/pstack)（Lauren Tan）。vstack 的所有內容都是重新撰寫的，沒有複製上述專案的程式碼或文字。

[MIT License](LICENSE) · [Changelog](CHANGELOG.md)
