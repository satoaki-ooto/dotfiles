# paddock

`harness-paddock`（`pdk` / `pdkctl`）のグローバルロール定義（`~/.config/paddock/roles/`）とワークフロー定義（`~/.config/paddock/workflows/`）を、**personal 端末のみ**このリポジトリの `paddock/roles/` / `paddock/workflows/` への symlink として管理する（`config.personal.toml` で宣言）。
ツール本体は `packages/harness-paddock.toml` で管理し、ランタイム状態（`~/.local/state/paddock/state.json`）やプロジェクト固有の `.paddock/roles/` はこのリポジトリの対象外。

work 端末では利用可能なエージェント・モデル構成が異なるため自動配布せず、このリポジトリの `paddock/roles/` / `paddock/workflows/` を参考に各端末ローカルの `~/.config/paddock/roles/` / `~/.config/paddock/workflows/` を作成・管理する。

## 管理分担

| 対象 | 管理 | 実体 |
|---|---|---|
| `~/.config/paddock/roles`（personal） | 自分（ディレクトリ symlink） | `paddock/roles/`（このリポジトリ） |
| `~/.config/paddock/roles`（work） | 端末ローカル管理 | 各端末の `~/.config/paddock/roles/`（`paddock/roles/` を参考に作成） |
| `~/.config/paddock/workflows`（personal） | 自分（ディレクトリ symlink） | `paddock/workflows/`（このリポジトリ） |
| `~/.config/paddock/workflows`（work） | 端末ローカル管理 | 各端末の `~/.config/paddock/workflows/`（`paddock/workflows/` を参考に作成） |
| `pdk` / `pdkctl` 本体 | mise（`packages/harness-paddock.toml`） | 各端末の mise インストール先 |
| `~/.local/state/paddock/state.json` | paddock ランタイム | 各端末ローカル（リポジトリ対象外） |

- personal 端末では `~/.config/paddock/roles` / `~/.config/paddock/workflows` がリポジトリ内ディレクトリへの symlink のため、ロールファイル（`*.toml`）・ワークフローファイル（`*.md`）の追加・編集はどちら側からでも同じ（`config.personal.toml` への追記も不要）
- 編集後の読み込み確認は `pdk role list` または `pdk role get <role>` で行う
- ロールはプロジェクトの `.paddock/roles/*.toml` とグローバルの `~/.config/paddock/roles/*.toml` がマージされる（プロジェクト側が優先）。公開リポジトリに置きたくないロールやプロジェクト固有のロールは、プロジェクト側の `.paddock/roles/` に置く

## 既存の `~/.config/paddock/roles` / `~/.config/paddock/workflows` からの移行（personal 端末）

既存の `~/.config/paddock/roles`（通常ディレクトリや別リポジトリへの symlink）がある端末では、`mise bootstrap --update` は上書きせず競合で止まる。
ディレクトリごと symlink に切り替えると既存のローカル固有ロールは読み込まれなくなるため、まず差分を確認し、必要なロールを公開してよいか確認したうえで取り込む（公開しないものはプロジェクトの `.paddock/roles/` へ移す）。確認・退避後に `paddock/roles` だけ適用する（`mise bootstrap --force-dotfiles` は他の競合ファイルも一括で上書きするため使わない）。

```sh
mise dot status
diff -ru ~/.config/paddock/roles ~/.config/mise/paddock/roles
mv -i ~/.config/paddock/roles ~/.config/paddock/roles.bak
mise dot apply '~/.config/paddock/roles'
pdk role list

diff -ru ~/.config/paddock/workflows ~/.config/mise/paddock/workflows
mv -i ~/.config/paddock/workflows ~/.config/paddock/workflows.bak
mise dot apply '~/.config/paddock/workflows'
```
