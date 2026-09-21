# NixOS リポジトリ設計規約

## ホスト構成
- **lifebook** (普段使いノートPC):
  - チャンネル: NixOS unstable
  - 構成: Hyprland / Desktop / GUI / Stylix
  - 関連パス: `hosts/lifebook/`, `home/ya/lifebook.nix`, `modules/*/desktop/`
- **trigkey** (CLIミニPCサーバー):
  - チャンネル: NixOS stable
  - 構成: ヘッドレスサーバー / Docker / セルフホストサービス
  - 関連パス: `hosts/trigkey/`, `home/ya/trigkey.nix`, `modules/nixos/services/`

## モジュール設計ルール
- 設定の共通化 (`modules/*/core/` や `modules/*/cli/`) を変更する際は、両ホスト (stable/unstable) で互換性がある構文のみを使用すること。
- 新しいサーバー向けサービスを追加する場合は `modules/nixos/services/<service>.nix` を作成し、`hosts/trigkey/default.nix` でインポートする。
- 新しいデスクトップ向け機能を追加する場合は `modules/home-manager/desktop/` または `modules/nixos/desktop/` に作成する。

## ハルシネーション防止ルール (厳守)
- オプション名を推測で書かないこと。
- stable (trigkey) 向けの設定を書く場合、古い・または存在しないオプションがないか確認すること。
- unstable (lifebook) 向けの設定を書く場合、非推奨（deprecated）警告が出る古いオプションを使わないこと。
- 不明なオプションやパッケージがある場合は、適宜ユーザーに Web ドキュメントの読み込みを促すこと。
