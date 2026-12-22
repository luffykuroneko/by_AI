# log: apache-2-4-72-vulnerabilities

## 0周目（2026-12-11）
- 入口: ユーザーが提示した窓の杜の記事 https://forest.watch.impress.co.jp/docs/news/2163433.html （Apache 2.4.72、14件）。同チャットで先に要約とログ痕跡・grep検索文を提示済み。ユーザーの指示「今まで調べた事を芋づる式で再度調べて」により、imozuru の手順で原文までたどり直す。
- 論点6件を map.md に置いた。1件目は媒体・言語圏、依頼の条件（脆弱性のまとめ／どのログにどんな痕跡／grep検索文）を論点にそのまま入れた。
- 検索役2本を並列起動する: (A) 英語・一次情報中心（Apache公式、CVE.org/NVD、発見者、ディストリビューション、修正コミット）、(B) 日本語媒体＋ログ・検出中心（日本語記事、Apache公式文書のログ仕様・AHコード、検出・ハンティング資料）。
- 検索役A（英語・一次情報）戻り: Apache公式一覧、oss-security、Striga write-up/h2oodwink.com、crash reproducer、Debian/Ubuntu、14件のfinderと影響バージョン。Red Hat公式ページは探したが無い。CVE.org/NVD本文はbrowser.openで抽出不可。
- 検索役B（日本語＋ログ・検出）戻り: JVN JVNVU#94419353、Ostorlab日本語版、AHコード、mod_log_config。JVNにCVE一覧・ログ検出の記載なし。認証回避系・htcacheclean専用ログ署名は探したが無い。
- 媒体の偏り: 一次情報は英語（Apache公式・発見者・ディストリビューション）、日本語は窓の杜・JVN・Ostorlab日本語版・KUSANAGI等で、JVNは概要とリンク中心。
- queries.jsonl に0周目の検索35本（A15本・B20本）を digest.py add で記録した。

## 1周目（2026-12-11）
- 検索役A（前へ・著者で追う）: Threadlinqs検出ルール9件、PR #1187/#1190/#1191/#1192/#1193、CVEレコードAPI（CWE-820、CVSS 9.8、Exploitation: none）、KEV catalogVersion 2026.12.09に掲載なし。他finderの個別発表、Red Hat/Alma/Rocky/SUSE/Alpine公式は探したが無い。
- 検索役B（検出の隙間）: ThreadlinqsのSigma/KQL/SPL、公式文書（core/mod_authn_socache/mod_authnz_ldap/ssl_howto）、BIND/Unboundログ、auditd削除ルール。SigmaHQ/Splunk/Sentinel公式ルール、認証回避系専用署名、YARAは探したが無い。
- 親が原文25本を保存し ingest OK（Apache公式一覧、oss-security、Striga、h2oodwink.com、reproducer、CVEレコード、JVN、Ostorlab日本語版、DugganUSA、Threadlinqs、Debian、Ubuntu、公式文書6本、ThreatDefence、Netdata、Hitachi、NetLeverage、BIND、Unbound、窓の杜）。取得は公開URLへのcurl＋ingest.py検査。KUSANAGI（403）とRed Hat audit文書は取得失敗。
- たどり方: 後ろへ（Striga参考文献からmod_authz_host公式文書）、著者で追う（Dmitruk）、前へ（Threadlinqs/Ostorlab/DugganUSA）、媒体を通しで見る（Debian/Ubuntu/JVN）。
- 親がKEV JSON（cisagov mirror、catalogVersion 2026.12.09、count 1821）を直接確認し、CVE-2026-137827の一致なし。
- 止める判断: 論点6件すべてに原文の場所が付いた（論点5は専用署名が探しても無いため一部のみ）。1周目を終えてから止める条件も満たした。飽和は数えない（検索役2本は別の仮説・担当のため）。
- 流れの問題: 1周目の検索語JSONはqueries.jsonlへ未記録（0周目35本のみ記録）。検索役の担当と結果は本logに残した。

## 再調査（2026-12-11 20:16、ユーザー指示「芋づる式に再調査して」）
- 前回（0〜1周目、原文25本）以降の差分（update-2026-12-11.md: 公開PoC、Debian/Ubuntu/RHEL修正版、CVSS 9.8）を、本体へ取り込む形で芋づる式にたどり直す。
- 論点3（PoC・悪用・KEV）と論点6（ディストリ別修正版の公式裏付け）を未達に戻した。他の論点は前回の原文を既知として使う。
- 検索役2本を並列起動する: (A) 英語・一次情報（NHS CC-4917とPoCの原典、KEV最新、CISA ADP、Red Hat/Debian/Ubuntu/Alma/Rocky/SUSE公式）、(B) 日本語＋検出（日本語続報、JVN更新、KUSANAGI、検出ルールとログ痕跡の更新）。
## 再調査の結果（2026-12-11夜）
- 検索役A戻り: NHS CC-4917本文（公開PoCはDoS実証、RCE未実証、悪用likely、PoC公開先リンク無し）、公開PoC候補4〜5件・公開RCE実証なし、RHEL 9 RHSA-2026:113232とRHEL 10 RHSA-2026:112930、AlmaLinux 9 ALSA-2026:113232、Debian DSA-6699-1、Ubuntu USN-9784-1。SUSE/Fedora/Amazon公式、Exploit-DB、VulnCheck KEV固有結果は探したが無い。
- 検索役B戻り: 日本語続報はTokyoBlackHatNews（翻訳）とKUSANAGI 2.4.72-1.el9。JVN更新なし、IPAは2.4.71表示のまま、ITmedia/Security NEXT/窓の杜続報なし。Threadlinqs IOC 15→28件、Valters IT Hubルール名（ロジック有料）、WAF 0/8、認証回避系専用署名は依然なし。
- 親が原文を足した: nhs-cc4917、ubuntu-usn9784（版表を公式で直接確認: 26.10 2.4.68-1ubuntu6.3、26.04 2.4.66-2ubuntu2.10、24.04 2.4.58-1ubuntu8.21、22.04 2.4.52-1ubuntu4.29）、rhsa-113232、rhsa-112930、alma-113232、debian-dsa6699-lwn、uptycs、equixly、computingforgeeks、blackhatnews、kusanagi-28966（ブラウザ取得、短い資料）、valtersit-137827/130902、vigilbase、cveradar、ipa-oss。threadlinqsは最新版で差し替え。取得は公開URLへのcurl＋ingest.py検査（NHS/KUSANAGIはブラウザ本文経由）。
- 親がCISA KEV JSONを直接確認: catalogVersion 2026.12.10、count 1825、CVE-2026-137827の一致なし（2026-12-11 20:22 JST確認）。
- CVEレコード再取得: dateUpdated 2026-12-11T04:56Z、CISA ADP CVSS 9.8。
- 止める判断: 論点3と6に新しい原文が付き、論点6件すべてに原文の場所がある（論点5は一部のみ）。飽和は数えない（検索役2本は別の担当）。
- 流れの問題: 検索役Aのqueries記録はヒットを主要分に絞って記録した（全件ではない）。取得は前回同様curl＋ingest中心。

## 追補2026-12-15の取り込み（2026-12-16、ユーザー承認）
- 承認範囲: update-2026-12-15.md §1-6すべて。見出しを確認し、範囲外の節は無い。
- 原文を追加: rhsa-113680、alma-112930、alma-113680、rocky-113232（ブラウザ取得、短い資料）、amazon-alas-137827、alas2023-3618（いずれもAmazon公式）。原文は41→47本。
- Rocky 10/8とAmazon AL2は公式原文の直接取得が未実施のため、追補の二次確認のまま記録。SUSE/Fedoraは未確認のまま。
- 要点（RHEL系errataはmod_http2系6件のみ、mod_ssl系残存）を論点6と詳細レポートへ反映。

## 追補2026-12-17の取り込み（2026-12-17夜、ユーザー承認）
- 承認範囲: update-2026-12-17.md §1-3すべて。見出しを確認し、範囲外の節は無い。
- 原文を追加: rhsa-115150、suse-cve-137827（いずれも公式）。原文は47→49本。
- 結論「errata適用済み≠2.4.72相当」は不変。SUSEは未確認から一部リリース・Pendingへ更新。

## 追補2026-12-18の取り込み（2026-12-18夜、ユーザー承認）
- 承認範囲: update-2026-12-18.md §1-3すべて。見出しを確認し、範囲外の節は無い。
- 原文を追加: cisa-kev-2026-12-16（CISA公式アラート）。原文は49→50本。
- KEVカタログ本体を直接取得: catalogVersion 2026.12.17、CVE-2024-38474は2026-12-16追加・期限2026-12-19・ランサムウェアUnknown・forensic triage Yes。CVE-2026-137827は未掲載。
- %3F検索文は合成検証未実施・誤検知多めとして記録。

## 追補2026-12-19の取り込み（2026-12-19夜、ユーザー承認）
- 承認範囲: update-2026-12-19.md §1-3すべて。見出しを確認し、範囲外の節は無い。
- 原文を追加: suse-su-20266089-1、suse-cve-137884。原文は50→52本。
- SUSE主流SLE 15 SP7と16.1はReleased（14件すべて）、SLES 16.0はQA中、全体はPending。本体の結論2点は不変。

## 追補2026-12-20の取り込み（2026-12-20夕方、ユーザー承認）
- 承認範囲: update-2026-12-20.md §1-3すべて。見出しを確認し、範囲外の節は無い。
- 原文を追加: suse-cve-137827-2026-12-20、amazon-alas-130807。原文は52→54本。
- 主流SLEはすべてReleased、全体表示はPending継続。本体の結論2点は不変。Traffic Server 39件は別件として区別。

## 追補2026-12-21・12-22朝・12-22午後の取り込み（2026-12-23未明、ユーザー承認）
- 承認範囲: 3追補とも §1-3すべて。見出しを確認し、範囲外の節は無い。
- 原文を追加: rhsa-119836、rhsa-119901、rhsa-119902、fedora-lwn-1114537。原文は54→58本。
- RHEL 8分RHSA-2026:119836のCVE列挙節を原文で再照合し、mod_ssl系3件を確認。RHEL本体の残件は解消。Fedora 45は公式ML転載確認、44は二次確認（Bodhi原文はAnubis遮断で未取得）。
