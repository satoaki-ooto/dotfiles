# paddock

`harness-paddock`（`pdk` / `pdkctl`）のグローバルロール定義（`~/.config/paddock/roles/`）を、このリポジトリの `paddock/roles/` への symlink として管理する。
ツール本体は `packages/harness-paddock.toml` で管理し、ランタイム状態（`~/.local/state/paddock/state.json`）やプロジェクト固有の `.paddock/roles/` はこのリポジトリの対象外。

## 管理分担

| 対象 | 管理 | 実体 |
|---|---|---|
| `~/.config/paddock/roles` | 自分（ディレクトリ symlink） | `paddock/roles/`（このリポジトリ） |
| `pdk` / `pdkctl` 本体 | mise（`packages/harness-paddock.toml`） | 各端末の mise インストール先 |
| `~/.local/state/paddock/state.json` | paddock ランタイム | 各端末ローカル（リポジトリ対象外） |

- `~/.config/paddock/roles` はリポジトリ内ディレクトリへの symlink のため、ロールファイル（`*.toml`）の追加・編集はどちら側からでも同じ（`config.toml` への追記も不要）
- 編集後の読み込み確認は `pdk role list` または `pdk role get <role>` で行う
- ロールはプロジェクトの `.paddock/roles/*.toml` とグローバルの `~/.config/paddock/roles/*.toml` がマージされる（プロジェクト側が優先）

## 既存の `~/.config/paddock/roles` からの移行

既存の `~/.config/paddock/roles`（通常ディレクトリや別リポジトリへの symlink）がある端末では、`mise bootstrap --update` は上書きせず競合で止まる。
内容を確認し、必要なら退避してから対象だけ適用する（`mise bootstrap --force-dotfiles` は他の競合ファイルも一括で上書きするため使わない）。

```sh
mise dot status
mise dot diff
mv -i ~/.config/paddock/roles ~/.config/paddock/roles.bak
mise dot apply '~/.config/paddock/roles'
pdk role list
```
