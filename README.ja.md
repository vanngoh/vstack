# vstack

[English](README.md) | [繁體中文](README.zh-TW.md) | **日本語**

AI コーディングエージェントが、ミッション（自然な文章での依頼、または GitHub issue）をアイデアから検証済みで最小限のプルリクエストまで仕上げるためのスキル集です。

発想 → 計画 → 実装 → バグ探し → 修正 → 削減 → 検証 → 出荷

1 回の完全な実行を **イテレーション** と呼びます。イテレーションに決まった長さはありませんが、各フェーズにかかった実時間がすべて記録されます。そのため PM を含む誰でも、納品までにかかった時間と、その時間がどこに使われたかを確認できます。

- **フロー**は [gstack](https://github.com/garrytan/gstack) を参考に、専門の役割を一つの流れにつなげています。
- **品質の考え方**は [pstack](https://github.com/cursor/plugins/tree/main/pstack) を参考に、コードは少なく、すべての行を検証します。
- **vstack で追加したもの**：フェーズごとの実測時間、`/vs-report` による定量的な表、並列イテレーション用の独立した worktree、そして issue や PR への短く平易なコメント。

Claude Code、Codex、Grok Build、および Agent Skills（`SKILL.md`）を読み込めるあらゆるエージェントで動作します。

## フロー

```
think → plan → build → ┌→ hunt → fix → trim → verify ┐→ ship
                       └──── ゲート不合格なら繰り返す ───┘（デフォルト最大 3 ループ）
```

| コマンド | 役割 | 成果物 |
|---|---|---|
| [`/vstack <mission>`](skills/vstack/SKILL.md) | 統括：1 イテレーションの全フェーズを実行 | 平易な最終レポート |
| [`/vs-think`](skills/vs-think/SKILL.md) | PM：問題を捉え直し、価値のある最小の範囲に絞る | `brief.md` |
| [`/vs-plan`](skills/vs-plan/SKILL.md) | アーキテクト：型とシグネチャを先に決め、行数予算とテスト計画を立てる | `plan.md` |
| [`/vs-build`](skills/vs-build/SKILL.md) | エンジニア：テストファーストで、計画にあるものだけを作る | コードとテスト |
| [`/vs-hunt`](skills/vs-hunt/SKILL.md) | 敵対的レビュアー。コードを書いていない新しいサブエージェントが実行 | `findings.md` |
| [`/vs-fix`](skills/vs-fix/SKILL.md) | デバッガー：根本原因を修正し、各バグに回帰テストを付ける | 修正 |
| [`/vs-trim`](skills/vs-trim/SKILL.md) | 削減：12 項目のチェックリストで AI 由来の冗長なコードを削る | より小さな差分 |
| [`/vs-verify`](skills/vs-verify/SKILL.md) | QA：テスト、型、lint、E2E をすべて証拠付きで確認 | `verify.md` とゲート判定 |
| [`/vs-ship`](skills/vs-ship/SKILL.md) | リリース：正直な PR を作成。自動でマージやデプロイはしない | PR |
| [`/vs-report`](skills/vs-report/SKILL.md) | 指標：イテレーションの時間、ループ数、バグ、規模 | Markdown の表 |

各フェーズは単独でも使えます。

## ゲート（出荷条件）

以下をすべて満たした場合のみ出荷します。満たさない場合は hunt に戻ってもう一周し、ループを使い切っても通らなければ、理由を平易に書いて `blocked` で停止します。

1. テスト、型、lint、E2E がすべて合格
2. 未解決の P0/P1 バグがない
3. 純増行数が計画した予算の 1.2 倍以内
4. brief に書いた「完了の状態」を実際に E2E で示した

## インストール

**Claude Code**（プラグイン、Claude Code 2.1.275 以降）：

```
/plugin install vstack --marketplace vanngoh/vstack
```

プラグインとしてインストールした場合、コマンドには名前空間が付きます：`/vstack:vstack`、`/vstack:vs-think`、`/vstack:vs-report` など。

**Agent Skills に対応したエージェント**（Claude Code、Codex、Cursor、Grok Build など）：

```sh
npx skills add vanngoh/vstack
```

**手動インストール：**

```sh
git clone https://github.com/vanngoh/vstack && cd vstack
./install.sh            # Claude Code、すべてのプロジェクト
./install.sh --project  # Claude Code、現在のリポジトリのみ
./install.sh --codex    # Codex
./install.sh --grok     # Grok Build
./install.sh --agents   # grok-cli、および ~/.agents/skills を読むその他のエージェント
```

Grok Build は Claude Code のプラグインと `.claude/skills/` も読み込みます。無人で実行する場合（CI、スケジュール実行）はヘッドレスモードを使います。例：`claude -p "/vstack <mission>"` または `grok -p "/vstack <mission>"`。

## 使い方

```
/vstack https://github.com/acme/app/issues/123          # 既存の issue をミッションにする
/vstack acme/app#123                                     # 同上（短縮形）
/vstack 会員一覧を名前で検索できるようにする -i acme/app    # 似た issue を探し、なければ作成
/vstack 決済画面でたまに起きる二重請求を直す --gate --max-loops 5
```

| 入力 | 動作 |
|---|---|
| issue の URL または `owner/repo#123` | issue のタイトル、本文、コメントをミッションとして読み込みます。PR に `Closes owner/repo#123` と書くので、マージすると issue が自動で閉じます |
| `#123` | 現在のディレクトリのリポジトリを使います。判断できない場合は一度だけ確認します |
| `<説明> -i owner/repo` | そのリポジトリで一致するオープンな issue を探して使います。なければ新しく作成します |
| `<説明>` | issue の読み込みも作成もしません |

issue はミッションを定義するだけで、どのリポジトリを変更するかは `vs-plan` が決めます。

- `--gate`：計画の後で一度止まり、承認を待ちます
- `--max-loops N`：品質ループの最大回数
- `--no-ship`：検証で止め、PR は作りません

## 指標：`/vs-report`

`/vs-report` は、直近のイテレーションの指標を Markdown の表で返します。そのまま issue や PR に貼り付けられます。ID を指定したり「直近 5 件」と頼んだりすれば、他のイテレーションも見られます。

| 指標 | 意味 |
|---|---|
| Time to deliver | 開始から PR 作成までの実時間 |
| Agent time / waiting | エージェントが作業した時間と、人の承認を待った時間 |
| Quality loops | 使ったループ数。1 回で通れば「first pass」 |
| Bugs found → fixed | 重大度別に見つけた数と直した数 |
| Size | 純増行数と予算の比較 |
| Trimmed | `vs-trim` が削った行数 |
| Tests added | 追加したテストケース数 |
| Human interventions | 人が介入した回数（少ないほど自律的） |
| フェーズごとの時間 | 各フェーズの実行回数、時間、全体に占める割合 |

数値はすべて `status.json` の実際のタイムスタンプから計算され、推定は一切しません。

## 並列イテレーション

複数のセッションで、同じリポジトリに対して同時に `/vstack` を実行しても干渉しません：

- 各イテレーションは専用の git worktree（`~/.vstack/worktrees/<repo>/<id>`）と専用ブランチ（`vstack/<id>`）で作業し、メインのチェックアウトには一切触れません。
- ID には時刻とランダムな部分が含まれるため（例：`2026-12-04-1740-a3f9-member-search`）、重複しません。
- すべての状態はメインのチェックアウトの `.vstack/iterations/` に集約されるため、レポートやダッシュボードから全イテレーションが見えます。
- 2 つの PR が同じファイルを変更した場合は、通常のマージコンフリクトとして、人間同士の共同作業と同じように解決します。

## ダッシュボードや GUI との連携

各イテレーションの状態は `.vstack/iterations/<id>/` にあります：

```
brief.md  plan.md  findings.md  verify.md  status.json
```

`status.json` のスキーマは [PRINCIPLES.md](skills/vstack/PRINCIPLES.md) にあります。これらのファイルを監視するだけで、ボード（現在のフェーズ）、フェーズごとの時間、バグ数、チェック結果、予算に対する規模、ブロックされている項目を表示できます。実行層と管理層は完全に分離されています。

## 記憶：コードベースこそが記憶

pstack と同じく、vstack は学びを別ファイルに残しません。学んだことは、次のエージェントが必ず目にする場所に、次の優先順位で書き込みます：

1. **テスト**：バグ、境界条件、モジュール間の約束。テストは黙って古くなることがありません。
2. **型や名前**：誤った使い方を書けなくする、または一目で分かるようにする。
3. **why コメント**：問題が起きた箇所の横に、分かりにくい制約や落とし穴を書く。
4. **`AGENTS.md` / `CLAUDE.md`**：ビルド、テスト、実行の方法など、コードでは表せないことだけ。

## コメントは短く、あなたの言語で

エージェントが issue や PR に書くコメントには厳しい長さの上限があります。要点を先に書き、前置き、称賛、差分の言い直しはしません。

| 種類 | 上限 |
|---|---|
| issue コメント | 6 行 |
| PR の説明 | 10 行。証拠は折りたたみの `<details>` に入れる |
| コードレビュー | 実際の問題 1 件につき 1 コメント、最大 2 文：何が壊れるか、どう直すか。スタイルの指摘やまとめコメントはしない |

人が読むものは、すべてミッションまたは issue と同じ言語で書きます。コード、コメント、コミットメッセージはリポジトリの慣例に従います。

## 原則

全文は [PRINCIPLES.md](skills/vstack/PRINCIPLES.md) にあります。優先順位は **正しさ > 最小限 > 明快さ > 誠実さ > コードベースが記憶 > 短く書く** です。

## クレジットとライセンス

フローは [gstack](https://github.com/garrytan/gstack)（Garry Tan）、最小限の考え方は [pstack](https://github.com/cursor/plugins/tree/main/pstack)（Lauren Tan）から着想を得ています。vstack の内容はすべて一から書き直したもので、これらのプロジェクトのコードや文章はコピーしていません。

[MIT License](LICENSE) · [Changelog](CHANGELOG.md)
