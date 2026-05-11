# Handover Docs 2026

このフォルダは、退職に伴う引き継ぎ資料を段階的に蓄積するための保管場所です。

## 構成
- 01_timeline: システム変遷の時系列記録
- 02_poc-ghec-copilot: GitHub Enterprise Cloud / GitHub Copilot の PoC結果
- 03_proposals: 提言・実行計画
- 04_sources: 元資料インデックス
- 05_meeting-notes: 打ち合わせログ
- 06_v5-effectiveness: V5バージョンアップ効果・教訓
- 07_training-fiction: 事実ベースで再構成した研修向けフィクション教材
- viewer: MarkdownをHTML表示する閲覧ポータル
- _templates: 記入テンプレート

## 主要ドキュメント一覧

| ファイル | 内容 | 宛先 |
|---|---|---|
| [情報システム部門あて 助言資料](03_proposals/01_matsushima-advisory-to-is-dept.md) | 瑞穂PJ参画者・再雇用スタッフとしての現状所見と具体的助言 | 情報システム部門 |
| [ERP刷新 経営向けサマリー](03_proposals/02_matsushima-observations-executive-summary.md) | 現状認識・V5評価・三菱UFJ指摘と現状の照合・提言 | 経営層 |
| [ERP刷新 IT戦略提言](03_proposals/03_erp-renewal-it-strategy-proposal.md) | 次期ERP刷新に向けたIT戦略の整理 | 経営層・情報システム部門 |
| [実行計画（参考例）](03_proposals/04_matsushima-observations-execution-plan.md) | 計画検討時のイメージ用参考例（WBS・リスク・アクション） | 引き継ぎ先 |
| [Copilot活用による資料整理・リポジトリ構築プロセス](02_poc-ghec-copilot/2026-05-07_copilot-driven-repo-build-process.md) | Copilotと対話しながら資料を整理し、本リポジトリを構築した進め方と教訓 | 引き継ぎ先・実務担当者 |
| [Gitを見られない人向け参照ガイド](04_sources/2026-05-07_non-git-reference-guide.md) | ファイルサーバ起点で資料参照するための運用手順と案内文テンプレート | 業務部門・Git未利用者 |
| [プロジェクト追体験教材（フィクション）](07_training-fiction/README.md) | 事実をもとに再構成した研修用の物語教材と利用上の注意 | 研修受講者・育成担当 |
| [講師用進行ガイド（90分）](07_training-fiction/INSTRUCTOR_GUIDE_90min.md) | 進行台本、討議テーマ、成果物定義、評価観点 | 研修講師・育成担当 |
| [研修当日チェックリスト（90分）](07_training-fiction/TRAINING_DAY_CHECKLIST.md) | 当日準備、持ち物、進行、回収物、代替運用 | 研修講師・事務局 |
| [判断ログ（空欄版・印刷用）](07_training-fiction/DECISION_LOG_BLANK_PRINT.md) | 受講者ディスカッション記入用 | 研修受講者 |
| [判断ログ（講師採点用チェック版）](07_training-fiction/DECISION_LOG_INSTRUCTOR_CHECKLIST.md) | 講師評価と講評記録用 | 研修講師 |
| [引き継ぎ資料ビューア](viewer/index.html) | MarkdownをHTMLとして閲覧するポータル（index.html + js + css） | Git未利用者・業務部門 |
| [プロジェクト時系列整理計画](01_timeline/2026-04-28_project-chronology-plan.md) | V5経緯・人財育成・プロジェクト全体計画 | 引き継ぎ先 |
| [瑞穂PJ正式発足前の活動記録](01_timeline/2009_pre-launch-activities.md) | 中期経営計画の要旨・CSF策定・発足経緯 | 引き継ぎ先 |

## 運用ルール
- 1トピック1ファイルで追加する。
- ファイル名は日付プレフィックスを付与する（例: 2026-04-28_テーマ.md）。
- 重要な意思決定は必ず根拠を記載する。

## viewer の起動補足
- 起動スクリプトは viewer/start-viewer-server.ps1。
- 通常起動: PowerShell で .\docs\handover-2026\viewer\start-viewer-server.ps1 を実行する。
- 権限不足が疑われる場合は、一時的に管理者権限で .\docs\handover-2026\viewer\start-viewer-server.ps1 -RunAsAdmin を実行する。
- 黒い画面が出て起動しない場合は、ダブルクリックではなく PowerShell 端末から実行してエラーメッセージを確認する。
- 自動でブラウザを開きたくない場合は -NoOpen を付ける。

## ファイル管理方針
**GitHub に保管するのは Markdown・テキスト・スクリプトのみ。**

| ファイル種別 | 保管場所 | 備考 |
|---|---|---|
| .md / .txt / .sh | GitHub (本リポジトリ) | テキスト資産として管理 |
| .pdf | SharePoint（準備中） | スキャン原本・報告書など |
| .pptx | SharePoint（準備中） | プレゼン資料 |
| .xlsx | SharePoint（準備中） | 一覧表・集計表など |
| .docx | SharePoint（準備中） | Word 文書 |

SharePoint フォルダが確保され次第、`04_sources/README.md` に各資料の SharePoint リンクと概要を追記する。
