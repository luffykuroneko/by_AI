# Fess 14.19.2 (ZIP/Linux) → 15.10.0 (Docker) 並行構築キット

公式 docker-fess `v15.10.0` の Compose 2ファイルを基に、次だけ変更済みです。

- `compose.yaml`: 公開ポートを `8081:8080`（旧Fessと並行）、旧環境の
  `app.cipher.key` を `.env` 経由で `FESS_CONFIG_APP_CIPHER_KEY` として渡す
- `compose-opensearch3.yaml`: OpenSearch の `9200` を `127.0.0.1` のみに束縛
  （セキュリティプラグイン無効のため外部公開しない）

## なぜ cipher key が要るか

クロール設定等に保存されたパスワードは `app.cipher.key` で暗号化され、
`*.bulk` バックアップ内でも暗号化されたままです。復元先で同じキーを
設定しないと復号できません。`setup.sh` が旧ZIP環境の
`app/WEB-INF/classes/fess_config.properties` からキーを読み取り、
画面に出さずに `.env`（mode 600）へ書きます。`.env` と `*.bulk` は
機密として扱ってください。

## 手順

1. 旧Fess管理画面「システム情報 → バックアップ」から
   `fess_basic_config.bulk` と `fess_user.bulk` をダウンロードする。
   あわせて旧 `system.properties`（一般設定）も控える（下記注意）。
2. このフォルダをサーバーへ置き、次を実行する（Docker 20.10+ /
   Compose 2.0+ が前提。`--up` なしなら確認のみで起動しない）。

   ```bash
   chmod +x setup.sh
   ./setup.sh /path/to/fess-14.19.2 --up
   ```

3. `http://<サーバー>:8081/` を開き、初期管理者でログインして
   パスワードを変更する。バックアップ2ファイルを復元する。
4. Default Crawler を実行して再クロールし、検索結果を確認する
   （バックアップにクロール済み文書は含まれない）。
5. 問題なければ旧Fessを止め、`compose.yaml` の `"8081:8080"` を
   `"8080:8080"` に変えて
   `docker compose -f compose.yaml -f compose-opensearch3.yaml up -d`
   で切り替える。旧ディレクトリは無傷なので、戻す場合は旧Fessを
   起動し直すだけです。

## 注意

- クロール対象がホスト上のローカルファイルの場合、コンテナからは
  見えません。`compose.yaml` の `volumes` コメントを外して対象を
  マウントし、クロール設定のパスをコンテナ側パスに合わせてください。
  Webクロール／SMB共有はそのままで問題ありません。
- 旧環境でプラグインを使っている場合は、15.10対応版を
  `FESS_PLUGINS`（`compose.yaml` 内コメント参照）で指定してください。
  管理画面から入れたプラグインはコンテナ再作成で消えます。
- `fess01` にはボリュームが無く、管理画面「システム → 一般」の
  設定（`system.properties`）は `docker compose down` で消えます。
  既定から変えている項目は控えておき、必要なら `FESS_SYSTEM_<KEY>`
  環境変数で固定してください。クロール設定・ユーザー・インデックスは
  OpenSearch側ボリュームに残ります。
- OpenSearch のヒープは既定 `-Xms1g -Xmx1g` です。文書量が多い場合は
  `compose-opensearch3.yaml` の `OPENSEARCH_JAVA_OPTS` を調整してください。

出典: https://fess.codelibs.org/stable/install/upgrade.html /
https://fess.codelibs.org/stable/install/install-docker.html /
https://github.com/codelibs/docker-fess (v15.10.0)
