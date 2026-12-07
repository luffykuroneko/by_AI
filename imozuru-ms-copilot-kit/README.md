# imozuru MS Copilot 導入キット

Microsoft 365 Copilot に imozuru（手法のみ版）を入れるためのキット。

## 中身

- `手順書.md` — 前提確認、パッケージの作り方、入れ方（Copilot Chat 直接／Agent Builder の2経路）、入れた後の確認、つまずきどころ、落ちる機能の一覧。
- `SKILL.template.md` — 手法のみ版 SKILL.md の雛形。frontmatter と本文の骨格。本文を埋めて20,000文字未満に収めれば、そのままパッケージの SKILL.md として使える。

## 使い方

1. `手順書.md` の「0. 前提の確認」から順に進める。
2. パッケージを作るときは `SKILL.template.md` を `SKILL.md` に改名して使う。
3. ZIP 化するときは、SKILL.md が ZIP のルートに来るようにする（フォルダごと圧縮しない）。

## 注意

- このキットは手順と雛形であり、スキル本体の完成品ではない。本文の圧縮と MS Copilot 向けの書き換えは手順書の「1-3」に従って行う。
- 対象は Microsoft 365 Copilot（Premium 等）。個人向け無料 Copilot にはスキルの投入口はない。GitHub Copilot 用の手順は含まない。
