# AWSフォレンジックで参照すべきログ表

出典はすべて `sources/` の原文。基本3ログの指定は SEC04-BP01（aws-sec04-bp01-logging.md:52）、全リストの参照先は AWS Security Incident Response Guide 付録A（同:54）。

| ログ | 何が分かる | 事前設定 | 注意・保存期間 | 主な原文 |
|---|---|---|---|---|
| CloudTrail（管理イベント） | 誰が・いつ・どのAPIを呼んだか。ログイン、IAM変更、EC2操作、SG変更 | 既定で有効 | イベント履歴は90日。長期は証跡→S3かCloudTrail Lake（最大7年） | aws-sec04-bp01-logging.md:48 |
| CloudTrail（データイベント） | S3オブジェクト操作、Lambda実行など | 証跡で別途有効化 | 有効化していない期間は存在しない | aws-sir-guide-collect-artifacts.md:14 |
| VPC Flow Logs | 送信元／宛先IP・ポート、ACCEPT／REJECT | VPC／サブネット／ENI単位で作成 | 通信の中身は見えない。集約区間で欠落（SKIPDATA）がありうる | aws-vpc-flow-log-records.md |
| Route 53 Resolverクエリログ | どのインスタンスが・どのドメインを引いたか | VPCごとにログ設定が必要 | キャッシュ応答分は記録されない | aws-route53-resolver-query-logs.md:52 |
| AWS Config | リソース設定の変更履歴・差分（SG、IAM、S3公開設定など） | レコーダー開始が必要 | 履歴はレコーダー開始時点から | aws-config-how-it-works.md:28 |
| EC2 OS／アプリログ（CloudWatch Logs） | OSイベント、アプリの挙動 | CloudWatch Agent等での送信が必要 | 送っていない端末のOSログはAWS側に無い | aws-sir-guide-appendix-a-logging-events.md:23 |
| Systems Manager Session Managerログ | 誰が端末に入り、何を実行したか | セッションログ保存（S3／CloudWatch）を設定 | 接続レポートは過去30日。ポートフォワーディング／SSH接続はログ対象外 | aws-ssm-session-manager-logging.md:18,57 |
| GuardDuty検出結果 | 不審なAPI操作、C2、認証情報漏えい等の検出 | 有効化のみ（元ログは独自ストリームで取得） | 原本ログではない。裏付けはCloudTrail／Flow Logs側で取る | aws-guardduty-data-sources.md:65,111 |
| ALBアクセスログ | クライアントIP、パス、ステータス、UA | LBごとに有効化、S3へ保存 | 有効化前は無い | aws-alb-access-logs.md:13 |
| AWS WAFログ | 検査したWebリクエスト、ルール一致・遮断理由 | Web ACLごとにログ設定 | 追加のフォレンジック用途が公式に明記 | aws-sir-guide-appendix-a-logging-events.md:27 |
| CloudFront標準ログ | 配信リクエスト、応答 | ディストリビューションで有効化 | エントリが全く配信されない場合がある | aws-cloudfront-access-logs.md:47 |
| S3サーバーアクセスログ | バケットへのアップロード／ダウンロード／変更 | バケットごとに有効化 | 既定では収集されない。CloudTrailとは別系統 | aws-s3-server-access-logging.md:24 |
| EKSコントロールプレーン／監査ログ | Kubernetes API操作、認証 | ログタイプごとに有効化 | 有効化していない監査ログは遡れない | aws-sec04-bp01-logging.md:54 |
| RDS／Aurora監査ログ | DBへの接続、クエリ、DDL／DCL | パラメータ設定で有効化（Aurora Advanced Auditing等） | OS側アーティファクトは無い。DB側ログが代替 | aws-aurora-mysql-auditing.md:14 |
| AWS Network Firewallログ | ファイアウォールを通過した通信 | ログ設定が必要 | SEC04-BP01の設定対象一覧に含まれる。専用原文は未取得 | aws-sec04-bp01-logging.md（実装ステップ一覧） |

集約用: Security Lake／Detective／Security Hub は原本ログではなく、調査の入口。
