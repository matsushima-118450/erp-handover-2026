# Gitを見られない人向け参照ガイド（ファイルサーバ版）

- 作成日: 2026-05-07
- 目的: Git未利用者でも、引き継ぎ資料を迷わず参照できる状態を作る

---

## 1. 推奨運用（結論）

GitHubを直接見られない利用者向けには、次の二層で運用する。

1. ファイルサーバに「参照用フォルダ」を設置する
2. SharePointに原本リンク一覧を置く

この方式により、閲覧者はファイルサーバから入り、必要に応じてSharePoint原本に遷移できる。

加えて、Markdown直読の読みにくさ対策として、HTMLビューアを入口に使うことを推奨する。

- HTML入口: ../viewer/index.html

---

## 2. フォルダ構成（例）

以下のように、GitHub構成と同じ階層をファイルサーバ側に用意する。

- \\FILESRV01\社内共通\情報システム\handover-2026\README.md
- \\FILESRV01\社内共通\情報システム\handover-2026\01_timeline\
- \\FILESRV01\社内共通\情報システム\handover-2026\02_poc-ghec-copilot\
- \\FILESRV01\社内共通\情報システム\handover-2026\03_proposals\
- \\FILESRV01\社内共通\情報システム\handover-2026\04_sources\

ポイント:
- GitHubの相対パスをできるだけ維持する
- 閲覧者はREADMEから順に辿るだけで目的資料に到達できる

---

## 3. 参照導線（リンク運用）

### 3.1 ファイルサーバ入口リンク

ポータルやメールで最初に案内するリンクは1本に絞る。

- 入口: \\FILESRV01\社内共通\情報システム\handover-2026\README.md
- 閲覧用HTML入口: \\FILESRV01\社内共通\情報システム\handover-2026\viewer\index.html

### 3.2 SharePoint原本リンク

バイナリ原本は SharePoint に置き、以下で管理する。

- 一覧管理: ../04_sources/README.md

運用ルール:
- GitHub/ファイルサーバ側には概要とリンクのみ記載
- PDF、PPTX、XLSX、DOCXはSharePoint原本を正本とする

---

## 4. 配布手順（簡易）

1. GitHubの最新Markdownをファイルサーバに同期
2. viewer/index.html, app.js, styles.css も同時に同期
3. 入口READMEのリンク切れを確認
4. HTMLビューアから主要資料が表示できるか確認
5. SharePoint原本リンク表を更新
6. 利用者へ入口リンクのみ案内

---

## 5. 案内文テンプレート（社内向け）

件名: 引き継ぎ資料参照先（Git未利用者向け）

本文例:
引き継ぎ資料は以下から参照してください。

- 参照入口: \\FILESRV01\社内共通\情報システム\handover-2026\README.md
- 参照入口（HTML表示）: \\FILESRV01\社内共通\情報システム\handover-2026\viewer\index.html

バイナリ原本（PDF、Excel等）は次の索引から参照してください。

- 原本リンク一覧: \\FILESRV01\社内共通\情報システム\handover-2026\04_sources\README.md

不明点は情報システム部門までお願いします。

---

## 6. 補足

- SharePointリンクの最終整理は退職までに実施予定
- UNCパス（\\FILESRV01...）は実際の社内サーバ名に置換すること
