# map: aws-forensics-logs

問い: AWS上のシステムをフォレンジックする時、参考とすべきAWSのログは何があるか。公式の原典から芋づる式にたどり、ログごとの表を作る。
題: AWSフォレンジックのログ表
読み: じょう ほう
最初の検索語: AWS forensic logs / AWS フォレンジック ログ / AWS Incident Response Guide logs

## 調査の論点
- [x] この分野の知見はどこに集まっているか（媒体・言語圏） — AWS公式ドキュメント（docs.aws.amazon.com、英語が正本で日本語版あり）、Well-Architected Framework Security Pillar、Prescriptive Guidance、AWS Japanブログに集中。sources/aws-sec04-bp01-logging.md:52、sources/aws-sir-guide-appendix-a-logging-events.md:9
- [x] AWS公式のインシデント対応・フォレンジック原典では、どのログをどの目的で参照すべきとされているか — sources/aws-sec04-bp01-logging.md:52 "AWS CloudTrail Logs, VPC Flow Logs, and Route 53 resolver query logs are the basic logging sources"、sources/aws-sir-guide-collect-artifacts.md:14 "service/control plane logs (CloudTrail, Amazon S3 data events, VPC Flow Logs)"
- [x] どのログは事前有効化が必須で、事後に遡れないか。保存期間はどれくらいか（どこで失敗するか） — sources/aws-sec04-bp01-logging.md:48 "90-day retention of management events"、sources/aws-s3-server-access-logging.md:24 "By default, Amazon S3 doesn't collect server access logs"
- [x] 各ログで何が証明でき、何が証明できないか（粒度・欠落・改ざん耐性） — sources/aws-sir-guide-appendix-a-logging-events.md:13「ログファイルの検証は、セキュリティおよびフォレンジック調査で非常に重要です」、sources/aws-route53-resolver-query-logs.md:52 "logs only unique queries"、sources/aws-cloudfront-access-logs.md:47 "entry might not be delivered at all"
- [x] EC2／ネットワーク／データベース／ストレージなど、対象別に必要なログはどう分かれるか — sources/aws-sec04-bp01-logging.md:54 "such as Elastic Load Balancing logs, AWS WAF logs, AWS Config recorder logs"、sources/aws-aurora-mysql-auditing.md:14 "enable the collection of audit logs"
- [x] その一覧の元になった原典・ガイドはあるか — AWS Security Incident Response Guide 付録A「Logging and Events」への参照が SEC04-BP01 に明記。sources/aws-sec04-bp01-logging.md:54

## 用語
- AWS CloudTrail（クラウドトレイル）— sources/aws-sec04-bp01-logging.md
- VPC Flow Logs（VPCフローログ）— sources/aws-vpc-flow-log-records.md
- Amazon Route 53 Resolver query logs（リゾルバークエリログ）— sources/aws-route53-resolver-query-logs.md
- AWS Config recorder logs（設定記録）— sources/aws-config-how-it-works.md
- Amazon S3 data events / server access logging（S3データイベント／サーバーアクセスログ）— sources/aws-s3-server-access-logging.md
- GuardDuty findings（検出結果。原本ログではない）— sources/aws-guardduty-data-sources.md
- Amazon EKS audit logs（EKS監査ログ）— sources/aws-sec04-bp01-logging.md
- Advanced Auditing（Aurora MySQL監査）— sources/aws-aurora-mysql-auditing.md

## 人
- 中島 章博（AWS Japan、Security Solutions Architect）— AWS CloudTrailインシデント調査ガイド日本語版の翻訳者、2020年「AWS環境におけるセキュリティインシデントの調査対応方法」（未確認）
- AWS Security Incident Response Team / AWS CIRT（組織）— CloudTrail調査ガイドの原著組織（未確認）
- Joshua Du Lac、Nathan Case、Paco Hope、Ryan Cote ほか（AWS）— AWS Security Incident Response Guide 2020年版の contributors（未確認）
- Global Services Security Team（AWS）— AWS SRA cyber forensics の contributors（原文PDFで確認、sources/aws-sra-cyber-forensics.txt）

## 媒体
- AWS Well-Architected Framework Security Pillar — https://docs.aws.amazon.com/wellarchitected/latest/security-pillar/
- AWS Whitepapers（AWS Security Incident Response Guide） — https://docs.aws.amazon.com/whitepapers/latest/aws-security-incident-response-guide/
- AWS Prescriptive Guidance（AWS SRA – cyber forensics） — https://docs.aws.amazon.com/prescriptive-guidance/
- AWS公式ドキュメント各サービスガイド — https://docs.aws.amazon.com/
- AWS Japanブログ — https://aws.amazon.com/jp/blogs/news/

## 原文（sources/）
| 論文・資料 | ファイル | 元の URL | どこから来たか（周・動き） |
|---|---|---|---|
| 〔公式〕SEC04-BP01 Configure service and application logging | aws-sec04-bp01-logging.md | https://docs.aws.amazon.com/wellarchitected/latest/security-pillar/sec_detect_investigate_events_app_service_logging.html | 0周目・英語検索役→1周目で保存 |
| 〔公式〕AWS Security Incident Response Guide – Collect relevant artifacts | aws-sir-guide-collect-artifacts.md | https://docs.aws.amazon.com/whitepapers/latest/aws-security-incident-response-guide/collect-relevant-artifacts.html | 0周目・両検索役→1周目で保存 |
| 〔公式〕同ガイド 付録A ログ記録とイベント（日本語版） | aws-sir-guide-appendix-a-logging-events.md | https://docs.aws.amazon.com/ja_jp/whitepapers/latest/aws-security-incident-response-guide/logging-and-events.html | 1周目・SEC04-BP01本文中の参照を後ろへたどった |
| 〔公式〕AWS SRA – cyber forensics (PDF) | aws-sra-cyber-forensics.pdf / .txt | https://docs.aws.amazon.com/pdfs/prescriptive-guidance/latest/security-reference-architecture-cyber-forensics/security-reference-architecture-cyber-forensics.pdf | 0周目・英語検索役→1周目で保存 |
| 〔公式〕VPC Flow Logs – Flow log records | aws-vpc-flow-log-records.md | https://docs.aws.amazon.com/vpc/latest/userguide/flow-log-records.html | 1周目 |
| 〔公式〕S3 server access logging | aws-s3-server-access-logging.md | https://docs.aws.amazon.com/AmazonS3/latest/userguide/enable-server-access-logging.html | 1周目 |
| 〔公式〕GuardDuty foundational data sources | aws-guardduty-data-sources.md | https://docs.aws.amazon.com/guardduty/latest/ug/guardduty_data-sources.html | 1周目 |
| 〔公式〕Route 53 Resolver query logging | aws-route53-resolver-query-logs.md | https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/resolver-query-logs.html | 1周目 |
| 〔公式〕Systems Manager Session Manager logging | aws-ssm-session-manager-logging.md | https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-logging.html | 1周目 |
| 〔公式〕EKS インシデント対応とフォレンジック（日本語版） | aws-eks-incident-response-forensics.md | https://docs.aws.amazon.com/ja_jp/eks/latest/best-practices/incident-response-and-forensics.html | 1周目 |
| 〔公式〕Aurora MySQL Advanced Auditing | aws-aurora-mysql-auditing.md | https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/AuroraMySQL.Auditing.html | 1周目 |
| 〔公式〕ALB access logs | aws-alb-access-logs.md | https://docs.aws.amazon.com/elasticloadbalancing/latest/application/load-balancer-access-logs.html | 1周目 |
| 〔公式〕AWS WAF logging | aws-waf-logging.md | https://docs.aws.amazon.com/waf/latest/developerguide/logging.html | 1周目 |
| 〔公式〕CloudFront access logs (standard logs) | aws-cloudfront-access-logs.md | https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/AccessLogs.html | 1周目 |
| 〔公式〕How AWS Config Works | aws-config-how-it-works.md | https://docs.aws.amazon.com/config/latest/developerguide/how-does-config-work.html | 1周目 |

## 次の手がかり
- NIST SP 800-201 Cloud Computing Forensic Reference Architecture — AWS外の原典。今回の表はAWS公式で飽和したため未取得
- AWS Network Firewall ログ、CloudTrail data events のサービス別ページ（DynamoDB/Lambda）— 対象システムに含まれる場合に追加でたどる
