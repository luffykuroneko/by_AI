# map: apache-2-4-72-vulnerabilities

問い: Apache HTTP Server 2.4.72 で修正された14件の脆弱性（窓の杜の記事が入口）と、その攻撃痕跡がどのログにどう残るか・grepでどう探すかを、原文までたどって確かめる
題: Apache脆弱性とログ痕跡
読み: ぜいじゃくせい ろぐ こんせき
最初の検索語: Apache HTTP Server 2.4.72 CVE-2026-137827 mod_http2

## 調査の論点
- [x] この分野の知見はどこに集まっているか（媒体・言語圏） — sources/apache-vuln-list.md:181「Fixed in Apache HTTP Server 2.4.72」、sources/jvn.md:12「Apache HTTP Server 2.4.72が公開されました」、sources/striga-h2oodwink.md:109「Ways in, each of which crashed」
- [x] 14件それぞれの仕組み・影響範囲・前提条件（モジュール／設定）はどれくらいか — sources/apache-vuln-list.md:183「14 CVEs: 1 critical」、sources/oss-security.md:88「Summary (1 critical, 4 important」
- [x] Critical CVE-2026-137827（再調査: 公開PoC・悪用・KEVの現在） — sources/nhs-cc4917.md:25「A public proof-of-concept (PoC) has been released」、sources/cveradar.md:30 の原典・一次発表はあるか、悪用可能性・PoC・実環境での悪用はどこまで確認できるか、どこで失敗するか — sources/striga-h2oodwink.md:111「The name is stored first」、sources/h2oodwink-com.md:122「We know of no exploitation.」、sources/cve-record-137827.md:138「Exploitation」
- [x] どのログにどんな痕跡が残るか、grep検索文は原文・公式文書で裏付けられるか、痕跡が残らない／誤検知になる条件は何か — sources/ostorlab-ja.md:215「公開された侵害指標はありません」、sources/threatdefence-hunting.md:193「AH00052: child pid 1234」、sources/mod-log-config.md:124「Remote hostname」
- [x] 認証回避系・ローカル系など他13件の検出はどこで失敗するか（成功時にログで見分けられるか） — sources/apache-vuln-list.md（CVE-2026-121991等の説明）、sources/hitachi-ah.md:283「AH02039」。専用ログ署名資料は検索役2本とも探したが無い（一部のみ）
- [x] 修正版・回避策・影響確認（バージョン／設定）の原典はあるか（再調査: ディストリ別修正版を公式で裏付ける） — sources/ubuntu-usn9784.md:225、sources/rhsa-113232.md:131、sources/rhsa-112930.md:131、sources/kusanagi-28966.md:7 — sources/striga-h2oodwink.md:283「Upgrade. Where that has to wait」、sources/debian-dla-lwn.md:97「We recommend that you upgrade」

## 用語
- Apache HTTP Server 2.4.72 — https://forest.watch.impress.co.jp/docs/news/2163433.html
- CVE-2026-137827（mod_http2 RCE via host name lookups）— https://forest.watch.impress.co.jp/docs/news/2163433.html
- h2oodwink / H2Oodwink（CVE-2026-137827の別名）— https://www.striga.ai/research/h2oodwink
- missing synchronization / reverse DNS lookup / Require host / HostnameLookups On— https://httpd.apache.org/security/vulnerabilities_24.html
- Allow from / Deny from（ホスト名指定）、HostnameLookups Double、UseCanonicalName DNS、REMOTE_HOST、SetEnvIf Remote_Host、RewriteCond、PTR record、forward DNS、prefork、Protocols h2 / h2c— https://h2oodwink.com/
- c1（real connection）、c2（secondary connection）、conn_rec、client_addr、apr_sockaddr_t、apr_pool_t、borrowed pool、apr_getnameinfo()、DATA frame、apr_pool_destroy、ASLR— https://www.striga.ai/research/h2oodwink
- mod_remoteip、PROXY protocol、h2_c2_copy_sockaddr、apr_sockaddr_info_copy— https://github.com/apache/httpd/commit/2bdd1d8a4be2c35a35a0d4267e545e21c10e4571
- CWE-820（Missing Synchronization）— https://www.cvealarm.de/CVE/CVE-2026-137827
- ssl_callback_SSLVerify、SSLVerifyClient、SSLVerifyDepth、TLS 1.2 renegotiation、TLS 1.3 post-handshake authentication— https://httpd.apache.org/security/vulnerabilities_24.html
- :method pseudo-header、LimitRequestLine、GOAWAY、EnableMMAP、H2CopyFiles、mod_include、apr_mmap_t、nghttp2 user_data、mod_http2 worker pool / allocator— https://httpd.apache.org/security/vulnerabilities_24.html
- mod_authn_socache、socache、shmcb、dbm、event MPM、defer_linger_chain、htcacheclean、mod_authnz_ldap、AuthLDAPCompareDNOnServer ON、Require ldap-dn— https://httpd.apache.org/security/vulnerabilities_24.html
- CVE-2026-119618（2.4.71で修正された前件のmod_http2問題）— https://h2oodwink.com/
- %h、%{c}h、%H、%a、%L、%P、%r、%>s、%X、LogFormat、CustomLog、BufferedLogs— https://httpd.apache.org/docs/trunk/mod/mod_log_config.html
- ErrorLog、ErrorLogFormat、LogLevel— Apache core文書
- AH00051、AH00052、exit signal Segmentation fault (11)、exit signal Aborted、exit signal Bus error、malloc(): corrupted、double free or corruption— https://threatdefence.com/article/apache-http-server-cve-2026-119618-http2-rce-patching-hunting
- AH01630、AH01797、client denied by server configuration、mod_authz_core、mod_access_compat— https://netleverage.com/ffb9917-articles/apache-ah01630-client-denied-by-server-configuration.html
- AH02039 Certificate Verification: Error、AH02040 Certificate Chain too long、AH02042 rejecting client initiated renegotiation— https://itpfdoc.hitachi.co.jp/manuals/3021/30213J0910e/HJ090418.HTM
- AH02261: Re-negotiation handshake failed— https://github.com/esp8266/Arduino/issues/9170
- 253-character name、www-data— https://www.dugganusa.com/post/apache-httpd-cve-2026-137827-h2oodwink-http2-reverse-dns
- JVNVU#94419353— https://jvn.jp/vu/JVNVU94419353/index.html

## 人
- Bartłomiej Dmitruk（striga.ai）— CVE-2026-137827、CVE-2026-106165のfinder。h2oodwink write-up https://www.striga.ai/research/h2oodwink
- Aviral Srivastava— CVE-2026-121991、CVE-2026-141404のfinder
- Stephan Zeisberg（Security Research Labs）— CVE-2026-121991のfinder
- Simon Scannell、Anthony Weems（Google Cloud Vulnerability Research team）— CVE-2026-130807のfinder
- Adam Kues（Assetnote）— CVE-2026-130807のfinder
- yyanyan1211（GitHub）— CVE-2026-138782のfinder
- Tristran Jones、Phil Brass（Atredis Partners）— CVE-2026-106165のfinder
- Lee Hyojae— CVE-2026-128881のfinder
- Guy Moria（Factorial Security）— CVE-2026-136280のfinder
- Craig Young— CVE-2026-137884のfinder
- yuzi— CVE-2026-58577のfinder
- sungbyeongchan— CVE-2026-130902のfinder
- opopbear— CVE-2026-138785のfinder
- Yuqi Qiu、Xiang Li（Nankai University, AOSP Lab）— CVE-2026-140065のfinder
- covener— oss-securityへの2.4.72発表メール送信者 https://www.openwall.com/lists/oss-security/2026/12/09/29
- notroj— GitHub PR #1188の作成者ハンドル
- Xavier Guimard— Debian DLA-4978-1の送信者

## 媒体
- 窓の杜（Impress Watch）— https://forest.watch.impress.co.jp/docs/news/2163433.html
- Apache HTTP Server 2.4 vulnerabilities（Apache公式脆弱性一覧）— https://httpd.apache.org/security/vulnerabilities_24.html
- oss-security（Openwallアーカイブ）— https://www.openwall.com/lists/oss-security/2026/12/09/29
- CVE.org CVERecord— https://www.cve.org/CVERecord?id=CVE-2026-137827
- NVD— https://nvd.nist.gov/vuln/detail/CVE-2026-137827
- Debian Security Tracker— https://security-tracker.debian.org/tracker/CVE-2026-137827
- Debian LTS Advisory DLA-4978-1（LWN掲載）— https://lwn.net/Articles/1112758/
- Ubuntu Security CVEページ— https://ubuntu.com/security/CVE-2026-137827
- GitHub apache/httpd（修正コミット／PR）— https://github.com/apache/httpd/pull/1188
- striga.ai Research / CVEs— https://www.striga.ai/research/h2oodwink
- h2oodwink.com— https://h2oodwink.com/
- GitHub striga-ai/CVE-2026-137827（crash reproducer）— https://github.com/striga-ai/CVE-2026-137827
- CISA Known Exploited Vulnerabilities catalog— https://www.cisa.gov/known-exploited-vulnerabilities-catalog
- JVN（JPCERT/CC、IPA）— https://jvn.jp/vu/JVNVU94419353/index.html
- Ostorlab日本語版— https://blog.ostorlab.co/ja/apache-http-server-http2-rce-cve-2026-137827.html
- Oflight— https://www.oflight.co.jp/ja/columns/vulnerability-digest-2026-12-10
- KUSANAGI— https://kusanagi.tokyo/en/releases/28970/
- Apache HTTP Server公式文書— https://httpd.apache.org/docs/trunk/mod/mod_log_config.html
- Hitachiマニュアル（AHメッセージ一覧）— https://itpfdoc.hitachi.co.jp/manuals/3021/30213J0910e/HJ090418.HTM
- DugganUSA— https://www.dugganusa.com/post/apache-httpd-cve-2026-137827-h2oodwink-http2-reverse-dns
- ThreatDefence— https://threatdefence.com/article/apache-http-server-cve-2026-119618-http2-rce-patching-hunting
- Netdata— https://www.netdata.cloud/guides/apache-httpd/apache-httpd-segmentation-fault/
- Threadlinqs Intel— https://intel.threadlinqs.com/threat/TL-2026-7903

## 原文（sources/）
| 論文・資料 | ファイル | 元の URL | どこから来たか（周・動き） |
|---|---|---|---|
| 〔まとめ〕窓の杜 Apache 2.4.72記事 | forest-watch.md | https://forest.watch.impress.co.jp/docs/news/2163433.html | 入口 |
| 〔公式〕Apache HTTP Server 2.4 vulnerabilities | apache-vuln-list.md | https://httpd.apache.org/security/vulnerabilities_24.html | 1周目・後ろへ |
| 〔公式〕oss-security 2.4.72発表 | oss-security.md | https://www.openwall.com/lists/oss-security/2026/12/09/29 | 1周目・後ろへ |
| 〔本人〕測定あり h2oodwink write-up（Dmitruk） | striga-h2oodwink.md | https://www.striga.ai/research/h2oodwink | 1周目・著者で追う |
| 〔本人〕h2oodwink.com | h2oodwink-com.md | https://h2oodwink.com/ | 1周目・著者で追う |
| 〔本人〕作例あり crash reproducer | github-reproducer.md | https://github.com/striga-ai/CVE-2026-137827 | 1周目・後ろへ |
| 〔公式〕CVE Record CVE-2026-137827 | cve-record-137827.md | https://cveawg.mitre.org/api/cve/CVE-2026-137827 | 1周目・言葉で引き直す |
| 〔公式〕JVNVU#94419353 | jvn.md | https://jvn.jp/vu/JVNVU94419353/index.html | 1周目・媒体を通しで見る |
| 〔まとめ〕Ostorlab日本語版 | ostorlab-ja.md | https://blog.ostorlab.co/ja/apache-http-server-http2-rce-cve-2026-137827.html | 1周目・前へ |
| 〔観察〕DugganUSA | dugganusa.md | https://www.dugganusa.com/post/apache-httpd-cve-2026-137827-h2oodwink-http2-reverse-dns | 1周目・前へ |
| 〔観察〕Threadlinqs TL-2026-7903 | threadlinqs.md | https://intel.threadlinqs.com/threat/TL-2026-7903 | 1周目・前へ |
| 〔公式〕Debian DLA-4978-1（LWN転載） | debian-dla-lwn.md | https://lwn.net/Articles/1112758/ | 1周目・媒体を通しで見る |
| 〔公式〕Ubuntu CVE-2026-137827 | ubuntu-cve.md | https://ubuntu.com/security/CVE-2026-137827 | 1周目・媒体を通しで見る |
| 〔公式〕mod_log_config文書 | mod-log-config.md | https://httpd.apache.org/docs/trunk/mod/mod_log_config.html | 1周目・後ろへ |
| 〔公式〕mod_authz_host文書 | mod-authz-host-docs.md | https://httpd.apache.org/docs/2.4/mod/mod_authz_host.html | 1周目・後ろへ（Striga参考文献） |
| 〔公式〕core文書 | apache-core-docs.md | https://httpd.apache.org/docs/2.4/mod/core.html | 1周目・言葉で引き直す |
| 〔公式〕mod_authn_socache文書 | mod-authn-socache-docs.md | https://httpd.apache.org/docs/2.4/mod/mod_authn_socache.html | 1周目・言葉で引き直す |
| 〔公式〕mod_authnz_ldap文書 | mod-authnz-ldap-docs.md | https://httpd.apache.org/docs/2.4/mod/mod_authnz_ldap.html | 1周目・言葉で引き直す |
| 〔公式〕SSL How-To | ssl-howto.md | https://httpd.apache.org/docs/2.4/ssl/ssl_howto.html | 1周目・言葉で引き直す |
| 〔まとめ〕ThreatDefence hunting（前件CVE-2026-119618） | threatdefence-hunting.md | https://threatdefence.com/article/apache-http-server-cve-2026-119618-http2-rce-patching-hunting | 1周目・近くを眺める |
| 〔まとめ〕Netdata segfault guide | netdata-segfault.md | https://www.netdata.cloud/guides/apache-httpd/apache-httpd-segmentation-fault/ | 1周目・言葉で引き直す |
| 〔公式〕Hitachi AHメッセージ一覧 | hitachi-ah.md | https://itpfdoc.hitachi.co.jp/manuals/3021/30213J0910e/HJ090418.HTM | 1周目・言葉で引き直す |
| 〔まとめ〕NetLeverage AH01630 | netleverage-ah01630.md | https://netleverage.com/ffb9917-articles/apache-ah01630-client-denied-by-server-configuration.html | 1周目・言葉で引き直す |
| 〔公式〕BIND logging categories | bind-logging.md | https://bind9.readthedocs.io/en/v9.16.18/logging-categories.html | 1周目・言葉で引き直す |
| 〔公式〕unbound.conf | unbound-conf.md | https://unbound.docs.nlnetlabs.nl/en/latest/manpages/unbound.conf.html | 1周目・言葉で引き直す |

## 次の手がかり
- 他のfinder側の個別発表は検索役Aが探したが無い（Assetnote、Atredis、SRLabs等）
- Red Hat／Alma／Rocky／SUSE／Alpine公式アドバイザリは探したが無い（2026-12-11時点）
- 認証回避系・htcacheclean専用のログ署名は検索役Bが探したが無い。SigmaHQ/Splunk/Sentinel公式リポジトリのルールも無い（Threadlinqsのみ、9件中8件は有料解除）
- KUSANAGI公式ページは403で取得失敗、Red Hat audit文書も取得失敗
- CVE.orgページ本文は抽出不可のためAPIレコードで代替した
