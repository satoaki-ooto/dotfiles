#!/usr/bin/env sh
set -eu

src="$HOME/.config/mise/tmux/tmuxinator"
dst="$HOME/.tmuxinator"

[ -d "$src" ] || exit 0

# 旧構成（~/.tmuxinator -> ~/.config/mise/tmux/tmuxinator）からの移行
# それ以外の symlink（別リポジトリ等）の場合は誤ってリンク先を汚さないよう止める
if [ -L "$dst" ]; then
  if [ "$(readlink "$dst")" = "$src" ]; then
    rm "$dst"
  else
    echo "tmuxinator: $dst is a symlink to $(readlink "$dst"); remove or back it up first" >&2
    exit 1
  fi
fi

mkdir -p "$dst"

for f in "$src"/*.yml.erb; do
  [ -e "$f" ] || continue
  ln -sfn "$f" "$dst/$(basename "$f" .erb)"
done

# 削除された .yml.erb に対応する symlink のみ掃除する
for link in "$dst"/*.yml; do
  [ -L "$link" ] || continue
  case "$(readlink "$link")" in
    "$src"/*)
      [ -e "$link" ] || rm "$link"
      ;;
  esac
done
