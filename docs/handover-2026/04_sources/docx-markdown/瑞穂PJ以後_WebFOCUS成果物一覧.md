# 瑞穂PJ以後の基幹・周辺データ可視化・抽出 成果物一覧（WebFOCUS）

- 出典: `瑞穂pj以後作成した成果物の例_webforcus.md`（source-data配下）
- 整理日: 2026-05-11
- 対象期間: 瑞穂プロジェクト本稼働（2011年4月）以降〜現在
- 記録者: 松島 和文

---

## 1. 概要と位置づけ

### 1.1 背景

瑞穂プロジェクトにより GLOVIA Process/C1（以下 C1）が本稼働した後、基幹システムのデータを活用した**データ可視化・抽出ツール群**が順次構築された。これらは C1 本体機能では対応できない多様な帳票・分析ニーズに応えるものとして、**WebFOCUS** をレポートエンジン、**DataSpider** をDWH連携基盤として積み上げてきた成果物である。

### 1.2 技術スタック

| ツール | 役割 | 成果物の種別 |
|---|---|---|
| GLOVIA C1 | 基幹ERP | データソース |
| WebFOCUS | レポート・照会・ダッシュボード | `.fex`（プロシジャ）、`.htm`（画面）、`.xlsm`（Excelテンプレート） |
| DataSpider | DWH連携・バッチ処理 | DSフローとWebFOCUS画面の組み合わせ |
| DWH | 分析用データマート | C1からの抽出・集計データ |

### 1.3 開発規模（サマリ）

| 項目 | 数 |
|---|---|
| 帳票グループ（機能単位） | **147** |
| 構成ファイル総数（概算） | 約 **600〜700** ファイル |
| 主な担当者 | 竹下・松島・曽根田・桑田・藤井 |
| 共通基盤ファイル（kijyundate.fex等）の参照回数 | `kijyundate.fex` のみで **54回** 以上参照 |

---

## 2. 帳票分類一覧

### 2.1 業務領域別 帳票グループ一覧

#### 【A】在庫・物流系

| No | 機能名 | フォルダキー |
|---|---|---|
| 005 | マイナス在庫確認 | 005_rep_minus-zaiko |
| 006 | 取置き在庫一覧 | 006_rep_torioki-zaiko-list |
| 007 | 入荷関連帳票 | 007_rep_nyuka-etc |
| 010 | 出荷関連帳票 | 010_rep_syukka-etc |
| 029 | 倉庫関連照会 | 029_rep_soko-etc |
| 086 | 倉庫別原料在庫推移 | 086_rep_soko-gen-zaiko |
| 087 | 倉庫別受払実績月報 | 087_rep_soko-uke-zaiko |
| 088 | 倉庫別製品在庫推移 | 088_rep_soko-sei-zaiko |
| 089 | 主要原材料在庫月間集計 | 089_rep_syuyo-gen-zaiko |
| 090 | 月末在庫金額 | 090_rep_getsumatsu-kingaku |
| 091 | 社内消費入力確認 | 091_rep_syanaisyohi |
| 092 | 棚卸確認 | 092_rep_tana-ch |
| 093 | 製品輸送量調査表 | 093_rep_seihin-yuso |
| 103 | 倉庫別日程計画支援 | 103_rep_soko-nittei-shien |
| 109 | ストックポイント移庫支援 | 109_rep_stockpoint-shien |
| 129 | 倉庫別月別在庫推移表 | 129_rep_soko-seihin |
| 132 | 倉庫別製品計画・入出荷実績推移 | 132_rep_soko-seihinkeikaku |

#### 【B】生産系

| No | 機能名 | フォルダキー |
|---|---|---|
| 008 | 生産実績チェックリスト | 008_rep_seisan-ch |
| 009 | 工程別主品目生産月報 | 009_rep_kotei-seisan-month |
| 060 | レシピ原票作成 | 060_rep_recipe-etc |
| 061 | レシピチェックリスト | 061_rep_recipe-ch |
| 062 | 日次管理照会 | 062_rep_nichiji |
| 063 | 工程別倉庫情報照会 | 063_rep_kotei-soko |
| 064 | 工程別生産能力照会 | 064_rep_kotei-noryoku |
| 065 | 発注点管理原票作成 | 065_rep_hachuten-etc |
| 066 | 生産計画品目管理照会 | 066_rep_seisankeikaku |
| 102 | 生産実績数量推移表 | 102_rep_seisanjiseki |
| 114 | 製造場所別売上実績数量推移表 | 114_rep_seizo-uriage |
| 123 | 配合検索 | 123_rep_haigo |
| 125 | 工程グループマスタ照会 | 125_rep_kote-group |
| 130 | 工程マスタ照会 | 130_rep_kote |
| 134 | 生産分析データ作成 ※DS連携 | 134_ins_seisanbunseki |
| 135 | 月次生産計画更新管理 ※DS連携 | 135_upd_getsujiseisan |
| 145 | 生産営業見込入力フォーマット | 145_rep_seisaneigyomikomi |

#### 【C】原価・損益系

| No | 機能名 | フォルダキー |
|---|---|---|
| 011 | 製造原価推移表（チェック用） | 011_rep_seizo-genka-ch |
| 012 | 工場別品名別材料費予実分析表 | 012_rep_kojo-zairyohi-ch |
| 013 | 製造原価推移表 | 013_rep_seizo-genka |
| 014 | 月末在庫金額推移表 | 014_rep_getsumatsu-zaiko |
| 015 | 原価報告書（エクセル） | 015_rep_genka-hokoku |
| 016 | 経費トレンド | 016_rep_keihi-trend |
| 017 | 一貫製品製造費分析表 | 017_rep_ikkanseihin |
| 080 | 原価データ種類マスタ照会 | 080_rep_genkadatasyurui |
| 081 | 原価入力種類マスタ照会 | 081_rep_genkanyuryokusyurui |
| 082 | 処理一覧マスタ照会 | 082_rep_syori-list |
| 083 | 原価計算設定マスタ照会 | 083_rep_genkakeisansettei |
| 100 | 月次経費入力確認 | 100_rep_getsujikeihi |
| 127 | 組別原価要素別計算マスタ | 127_rep_kumibetsugenka |
| 139 | 経理用予実分析データDWH連携 ※DS連携 | 139_upd_ac10000_keiri-yojitsu |
| 140 | 原価損益データDWH連携 ※DS連携 | 140_ins_ac30000_genkasoneki-dwh |
| 141 | 原価損益データ削除 ※DS連携 | 141_del_ac40000_genkasoneki |

#### 【D】営業利益・損益・シミュレーション系

| No | 機能名 | フォルダキー |
|---|---|---|
| 018 | 営業利益一覧表 | 018_rep_eigyo-rieki-list |
| 118 | 営業利益簡易シミュレーション（担当者別） | 118_rep_eigyo-shimulation-tan |
| 119 | 営業利益簡易シミュレーション | 119_rep_eigyo-shimulation |
| 120 | 売上・粗利 予実累計比較 | 120_rep_uriage-arari |

#### 【E】販売・売上系

| No | 機能名 | フォルダキー |
|---|---|---|
| 001 | 販売単価改定チェックリスト | 001_rep_tanka-ch |
| 067 | 最終用途照会 | 067_rep_saisyuyoto |
| 068 | 販売系登録原票作成 | 068_rep_hanbai-all-etc |
| 069 | 販売系登録原票作成（公開） | 069_rep_hanbai-open-etc |
| 070 | 届日数照会 | 070_rep_todokenissu |
| 071 | 販売FAX宛先（内部） | 071_rep_hanbai-fax |
| 074 | InterFAX用宛先一覧照会 | 074_rep_interfax-list |
| 106 | 受注関連帳票 | 106_rep_jyuchu-etc |
| 111 | 売上関連帳票〈月次〉 | 111_rep_uriage-month-etc |
| 112 | 売上関連帳票〈年間〉 | 112_rep_uriage-year-etc |
| 113 | 月次販売計画数量差 | 113_rep_getsujihanbai |
| 133 | 営業用途照会 | 133_rep_eigyoyoto |
| 136 | 販売計画・予実データ更新 ※DS連携 | 136_upd_hanbaikeikaku |

#### 【F】購買・仕入系

| No | 機能名 | フォルダキー |
|---|---|---|
| 002 | 発注入力チェックリスト | 002_rep_hachu-ch |
| 003 | 受入実績入力明細票 | 003_rep_ukeire-ch |
| 076 | 購入取引条件／購入取引明細原票（公開） | 076_rep_konyu-open-etc |
| 077 | 購入取引条件／購入取引明細原票 | 077_rep_konyu-all-etc |
| 096 | 検収明細 | 096_rep_kensyu-all-etc |
| 097 | 検収明細（全社公開版） | 097_rep_kensyu-open-etc |
| 137 | 仕入予実データ更新 ※DS連携 | 137_upd_shiireyojitsu |

#### 【G】債権・債務・経理系

| No | 機能名 | フォルダキー |
|---|---|---|
| 084 | 予算レート照会 | 084_rep_yosan-rate |
| 085 | 為替レート照会 | 085_rep_kawase-rate |
| 115 | 債権債務関連 | 115_rep_saikensaimu-etc |
| 116 | 債権関連 | 116_rep_saiken-etc |
| 117 | 債務関連 | 117_rep_saimu-etc |
| 144 | 債権・債務管理表データ更新 ※DS連携 | 144_ins_saikensaimu |

#### 【H】検査系

| No | 機能名 | フォルダキー |
|---|---|---|
| 057 | 検査関連マスタ原票作成 | 057_rep_kensa-etc |
| 058 | 品目別検査注意コメント照会 | 058_rep_hinmoku-kensa |
| 104 | 出荷済製品検査値一覧表 | 104_rep_syukkazumi-kensa-list |
| 105 | 在庫検査値一覧表 | 105_rep_zaiko-kensa-list |
| 122 | 製品検査値一覧表 | 122_rep_seihinkensa-list |
| 124 | 検査実績一覧表 | 124_rep_kensa-jiseki-list |

#### 【I】マスタ管理・照会系

| No | 機能名 | フォルダキー |
|---|---|---|
| 020 | メニュー | 020_rep_menu |
| 021 | ユーザ登録 | 021_rep_user |
| 022 | 法人関連（全社公開版） | 022_rep_hojin-open-etc |
| 023 | 法人関連（営業専用版） | 023_rep_hojin-all-etc |
| 024 | 国照会 | 024_rep_kuni |
| 025 | 品目系原票作成 | 025_rep_hinmoku-etc |
| 026 | 荷姿関連照会 | 026_rep_nisugata-etc |
| 027 | 数単関連照会 | 027_rep_sutan-etc |
| 028 | 度量衡換算係数 | 028_rep_doryoko |
| 030 | カレンダ関連 | 030_rep_calendar-etc |
| 031 | 銀行 | 031_rep_ginko |
| 032 | 収支条件（回収）原票作成 | 032_rep_syushi-kaisyu-etc |
| 033 | 収支条件（支払） | 033_rep_syushi-shiharai-etc |
| 034 | 住所照会 | 034_rep_jyusyo |
| 035 | SBU照会 | 035_rep_sbu |
| 036 | 科目一覧抽出 | 036_rep_kamoku |
| 037 | 港照会 | 037_rep_minato |
| 038 | 担当者原票作成 | 038_rep_tanto-etc |
| 039 | 訂正理由照会 | 039_rep_teisei |
| 040 | 税率照会 | 040_rep_zeiritsu |
| 041 | 締処理関連 | 041_rep_shimesyori-etc |
| 042 | テーブルファイル管理マスタ照会 | 042_rep_tablefile-kanri |
| 043 | テーブルファイル一覧照会 | 043_rep_tablefile |
| 054〜056 | 名称マスタ・統計用品名・購買用小分類名称照会 | _rep_meisyo |
| 059 | 振替条件マスタ照会 | 059_rep_furikae |
| 072 | 輸送業者照会 | 072_rep_yusogyosya |
| 073 | 倉庫別業者照会 | 073_rep_soko-gyosya |
| 079 | 支払振込手数料照会 | 079_rep_shiharai-tesuryo |

#### 【J】テーブルファイル個別管理系（ABT/ALT/ANT/DWH テーブルファイル）

| No | 機能名 | 対象テーブルコード |
|---|---|---|
| 044 | 物流伝票印刷画面表示可能ユーザ | ABT00000 |
| 045 | 品質保証責任者原票 | ALT06001 |
| 046 | FB入金先原票作成 | ANT03005 |
| 047〜049 | 外貨FB銀行情報 | ANT14005/06/07 |
| 050 | 主要原材料マスタ原票作成 | DWH02001 |
| 051 | タンク能力マスタ原票作成 | DWH02002 |
| 052 | 工程集約マスタ原票作成 | DWH03001 |
| 053 | 生産品ソートマスタ原票作成 | DWH03002 |

#### 【K】棚卸系（DWH連携）

| No | 機能名 | フォルダキー |
|---|---|---|
| 142 | 棚卸調整データ作成 ※DS連携 | 142_ins_tana-chose |
| 143 | 棚卸関連帳票 ※DS連携 | 143_upd_tana-etc |

#### 【L】ダッシュボード系

| No | 機能名 | フォルダキー |
|---|---|---|
| 146 | 売上関連ダッシュボード | 146_dbd_uriage-etc |
| 147 | 原料関連ダッシュボード | 147_dbd_genryo_etc |

### 2.2 DataSpider連携帳票（DS_XXX 連携フロー）

134番以降の一部は WebFOCUS 画面から DataSpider のトリガーURLを呼び出す構造になっている。

| No | DS フロー名 | WebFOCUS側機能 |
|---|---|---|
| 134 | DS_生産分析データ作成 | 生産分析DWHデータの作成トリガー |
| 135 | DS_月次生産計画更新管理 | 月次生産計画のDWH更新 |
| 136 | DS_販売計画・予実データ更新 | 販売計画・予実DWH更新 |
| 137 | DS_仕入予実データ更新 | 仕入予実DWH更新 |
| 138 | DS_経費入力チェックリストデータ更新 | 経費データ更新 |
| 139 | DS_経理用予実分析データDWH連携 | 損益制御（AC10000）連携 |
| 140 | DS_原価損益データDWH連携 | 損益データ挿入（AC30000） |
| 141 | DS_原価損益データ削除 | 損益データ削除（AC40000） |
| 142 | DS_棚卸調整データ作成 | 棚卸調整データ挿入 |
| 143 | DS_棚卸過不足表データ作成 | 棚卸過不足表の作成・出力 |
| 144 | DS_債権・債務管理表データ更新 | 債権債務管理表の更新 |

---

## 3. アーキテクチャ上の特徴と課題

### 3.1 強み

- **C1データの多角的な可視化**: 基幹システムのデータを横断的に抽出・集計し、業務ニーズに応じた帳票・分析ツールを提供。
- **共通基盤の活用**: `kijyundate.fex`（基準日取得）、`c1_seisansosiki.fex`（組織コード取得）など共通モジュールが複数帳票から再利用されており、保守性に配慮した設計。
- **権限別ポータル構成**: `level_s`（経営管理）・`level_s_eigyou`（営業）・`level_s_seisan`（生産）・`level_s_kensa`（検査）・`level_s_koubaibu`（購買）等、閲覧権限を意識したフォルダ構成。

### 3.2 技術負債リスク（2031年ERP刷新を見据えて）

> **このまま放置すると、2031年のERP刷新時に大きな負債となる。**

| リスク項目 | 内容 |
|---|---|
| **WebFOCUS依存** | 約600〜700ファイルが WebFOCUS の独自言語（FEX）で記述されている。次期ERPがWebFOCUSを継続採用しなければ、全帳票を再開発が必要。 |
| **DataSpider連携** | 11本のDWH連携フローが DataSpider 前提で構築されている。DataSpider が刷新対象となる場合、連携ロジックの全面見直しが必要。 |
| **C1スキーマ依存** | 各FEXファイルはC1のテーブル構造・カラム名を直接参照しており、次期ERPのデータ構造変更の影響を直接受ける。 |
| **ドキュメント不足** | 元の管理台帳（本ファイルの元データ）はタブ区切りの開発管理表であり、業務要件・仕様書は別途整備されていない帳票が多い。 |
| **属人化リスク** | 主担当者（竹下・松島）が開発内容を把握しているが、組織的な知識移転は十分でない。 |
| **SQLパフォーマンス問題** | 一部帳票（010出荷関連、017一貫製品製造費等）に「応答が遅いSQL要調査」の注記あり。未解消の可能性あり。 |

### 3.3 2031年に向けた推奨アクション

| 優先度 | アクション | 対象 |
|---|---|---|
| 高 | **帳票の利用状況調査**: 147帳票のうち実際に利用されているものを特定し、再開発スコープを絞り込む | 全帳票 |
| 高 | **次期BIツール選定**: 次期ERPにおけるレポートエンジンの方針を早期に確定する（WebFOCUS継続 vs 他ツール移行） | 経営・IT戦略 |
| 中 | **業務要件のドキュメント化**: 利用頻度の高い帳票について、業務仕様書を整備しておく（再開発時の要件定義コスト削減） | 主要帳票 |
| 中 | **DataSpider移行計画**: DS連携フロー11本について、次期ERP移行時の代替方式を検討する | 134〜144 |
| 低 | **SQLパフォーマンス改善**: 応答遅延が指摘されている帳票のSQL見直し | 010,017等 |

---

## 4. 出典・参照

- 元データ: `瑞穂pj以後作成した成果物の例_webforcus.md`（プロジェクトルート）
- 関連資料: [docs/handover-2026/06_v5-effectiveness/v5-effectiveness-interview.md](../06_v5-effectiveness/v5-effectiveness-interview.md)
- 関連資料: [docs/handover-2026/03_proposals/03_erp-renewal-it-strategy-proposal.md](../03_proposals/03_erp-renewal-it-strategy-proposal.md)
