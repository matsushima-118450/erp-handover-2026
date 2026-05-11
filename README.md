# 引き継ぎ資料（システム変遷とPoC総括）

> **はじめに読む方へ**
>
> この資料は、松島が退職にあたり後任者のために残した引き継ぎ資料です。
> 単なる業務手順書ではなく、**42年のシステム変遷の記録と、2031年ERP刷新に向けた問いかけ**を含みます。
>
> まず、あなたの立場に合わせた読み始め方を選んでください。

---

## あなたはどこから読みますか？

| あなたの立場 | まず読む資料 |
|---|---|
| 経営層・意思決定者 | [ERP刷新 経営向けサマリー](docs/handover-2026/03_proposals/02_matsushima-observations-executive-summary.md) |
| 情報システム部門の担当者 | [情報システム部門あて助言資料](docs/handover-2026/03_proposals/01_matsushima-advisory-to-is-dept.md) |
| 業務部門の管理職 | [AI時代のEUCと情シス役割転換（問いかけ集）](docs/handover-2026/03_proposals/06_ai-era-euc-and-is-role-shift-proposal.md) |
| 全体像をまず把握したい | [引き継ぎ資料インデックス](docs/handover-2026/README.md) |
| Gitに不慣れ・ブラウザで読みたい | [ビューアを起動する →](#ビューア閲覧方法) |

---

## 主要資料へのリンク

### 提言・所見（03_proposals）

| 資料 | 内容 | 宛先 |
|---|---|---|
| [情報システム部門あて助言資料](docs/handover-2026/03_proposals/01_matsushima-advisory-to-is-dept.md) | 1984年〜2026年のシステム史・構造的課題・具体的助言 | 情報システム部門 |
| [ERP刷新 経営向けサマリー](docs/handover-2026/03_proposals/02_matsushima-observations-executive-summary.md) | 現状認識・V5評価・2009年三菱UFJ指摘との照合 | 経営層 |
| [ERP刷新 IT戦略提言](docs/handover-2026/03_proposals/03_erp-renewal-it-strategy-proposal.md) | 全社IT構造の整理・生成AI活用の方向性 | 経営層・情報システム部門 |
| [実行計画（参考例）](docs/handover-2026/03_proposals/04_matsushima-observations-execution-plan.md) | WBS・アクション・リスク（議論の出発点として） | 引き継ぎ先 |
| [AI時代のEUCと情シス役割転換](docs/handover-2026/03_proposals/06_ai-era-euc-and-is-role-shift-proposal.md) | 2031年刷新に向けて立ち止まって考えるための問いかけ集 | 全員 |

### 背景・歴史（01_timeline）

| 資料 | 内容 |
|---|---|
| [コンピュータ化の歴史 1984-2003年](docs/handover-2026/01_timeline/1984-2003_system-evolution.md) | オフコン〜ERP化・BI活用までの進化史 |
| [瑞穂PJ正式発足前の活動記録](docs/handover-2026/01_timeline/2009_pre-launch-activities.md) | 中期経営計画・CSF策定・発足経緯 |
| [プロジェクト時系列整理計画](docs/handover-2026/01_timeline/2026-04-28_project-chronology-plan.md) | V5経緯・人財育成・プロジェクト全体計画 |

### V5バージョンアップ（06_v5-effectiveness）

| 資料 | 内容 |
|---|---|
| [V5プロジェクト課題と教訓](docs/handover-2026/06_v5-effectiveness/v5-project-lessons-learned.md) | 事前調査不足・PM交代・ベンダー体制崩壊の詳細 |
| [担当者インタビュー（定量効果）](docs/handover-2026/06_v5-effectiveness/v5-effectiveness-interview.md) | V5の定量効果の整理 |

### PoC・ツール活用（02_poc-ghec-copilot）

| 資料 | 内容 |
|---|---|
| [Copilot活用による資料整理プロセス](docs/handover-2026/02_poc-ghec-copilot/2026-05-07_copilot-driven-repo-build-process.md) | AIと協働してこのリポジトリを構築した進め方と教訓 |

### 研修教材（07_training-fiction）

| 資料 | 内容 |
|---|---|
| [プロジェクト追体験教材（フィクション）](docs/handover-2026/07_training-fiction/README.md) | 実際の事実・論点をもとに再構成した研修用物語教材 |
| [講師用進行ガイド（90分）](docs/handover-2026/07_training-fiction/INSTRUCTOR_GUIDE_90min.md) | 研修の進行台本、討議テーマ、成果物定義 |
| [研修当日チェックリスト（90分）](docs/handover-2026/07_training-fiction/TRAINING_DAY_CHECKLIST.md) | 当日運用の準備・持ち物・進行・回収物チェック |
| [判断ログテンプレート（A4・1枚）](docs/handover-2026/07_training-fiction/DECISION_LOG_TEMPLATE.md) | 事実と解釈を分けた意思決定記録フォーマット |
| [判断ログ（空欄版・印刷用）](docs/handover-2026/07_training-fiction/DECISION_LOG_BLANK_PRINT.md) | 受講者記入用の空欄シート |
| [判断ログ（講師採点用チェック版）](docs/handover-2026/07_training-fiction/DECISION_LOG_INSTRUCTOR_CHECKLIST.md) | 講師評価観点とフィードバック記録用 |

---

## ビューア閲覧方法

Gitに不慣れな方・ブラウザで読みたい方向けのビューアがあります。

**起動方法（推奨）:**  
[start-viewer.bat](docs/handover-2026/viewer/start-viewer.bat) をダブルクリックしてください。  
ブラウザが自動で開きます。終了は `Ctrl+C` です。

**PowerShellから起動する場合:**

```powershell
.\docs\handover-2026\viewer\start-viewer-server.ps1
```

---

## ファイル管理方針

**GitHub には Markdown・テキスト・スクリプトのみを保管する。**

| ファイル種別 | 保管場所 |
|---|---|
| .md / .txt / .sh / .bat / .ps1 | GitHub（本リポジトリ） |
| .pdf / .pptx / .xlsx / .docx | SharePoint（準備中） |

SharePoint フォルダが確保され次第、[04_sources/README.md](docs/handover-2026/04_sources/README.md) に各資料のリンクと概要を追記する。

---

## この資料が伝えたいこと

> 「システムは作ったあとが本番である。運用・改善・継承・刷新、このサイクルを途切れさせないことが、情報システム部門の最も本質的な役割だと私は思っている。」  
> — 松島所感より

is-handover-2026　変更予定
