# log: aws-forensics-logs

## 0周目
- 問いと論点6件を map.md に作成。先行回答（一般知識ベース）は未確認として扱い、公式原典で裏付ける。
- 検索役2本を並列起動: 日本語公式文書中心 / 英語公式ガイド・ホワイトペーパー中心。
- 日本語検索役: 定番は「AWS セキュリティインシデント対応ガイド」（ホワイトペーパー日本語HTML）、AWS Japanブログ「AWS CloudTrail を使ったインシデント調査・対応ガイド パート1/2」（翻訳: 中島章博、原著組織: AWS SIRT）、中島章博 2020年資料。用語・媒体は docs.aws.amazon.com/ja_jp 各ガイド、Prescriptive Guidance、AWS Japanブログに集中。探したが無い: 同ガイドの日本語PDF、Run Command専用日本語ページ。探していない: Detective/Macie/Inspector/Security Hub、DynamoDB/Lambdaデータイベント、Traffic Mirroring、NLB/CloudFrontリアルタイムログ、Aurora監査ログ。
- 英語検索役: 定番は AWS Security Incident Response Guide（2020、contributors: Du Lac / Case / Hope / Cote ほか）、SEC04-BP01、SEC10-BP03、AWS SRA – cyber forensics（Prescriptive Guidance）、NIST SP 800-201 / SP 800-61。探したが無い: 同ガイド2020年版PDFのAWS公式ホスト上の直接URL、付録Aの単独ページ（SEC04本文中の参照名としてのみ出現）。探していない: 日本語版ドキュメント、Detective/Security Lake個別精査、Network Firewallログ。

## 1周目
- 原文15本を保存し ingest OK（SEC04-BP01、SIR Guide Collect relevant artifacts、同 付録A日本語版、SRA cyber forensics PDF、VPC Flow records、S3 server access logging、GuardDuty data sources、Route53 Resolver query logging、SSM Session Manager logging、EKS incident response (ja)、Aurora auditing、ALB access logs、WAF logging、CloudFront access logs、Config how it works）。
- たどった動き: 後ろへ — SEC04-BP01 本文中の参照から SIR Guide 付録A「Logging and Events」へ。英語版URLは新製品ガイドへリダイレクトされたため、日本語版（ja_jp）で取得した。
- 判断: 調査の論点6件すべてに原文の場所が付いたため停止。飽和は数えていない（論点充足が停止理由）。
- 問題: 検索役の検索ヒットJSONを queries.jsonl へ手で写す工程は、誤記リスクのため実施せず、digest.html の検索記録層は0本。検索役の報告全文はチャットのハンドオフに残っている。

## 手動追記（2026-12-09）
- 詳細レポート digest.html に表が無かったため（`<table>` 0件）、`table.md` の15行をそのまま HTML の表として digest.html の冒頭（`#log-table`）に組み込んだ。生成前の原本は `digest.before-table-20261209.html` に保存。検証済み: `<table>` 1件、行16（見出し+15）、セル75、table.md の全セルが一致。
- 注意: imozuru の生成スクリプトは表の差し込みに対応していないため、digest.html を再生成するとこの表は消える。再生成時は table.md から再度組み込むこと。
