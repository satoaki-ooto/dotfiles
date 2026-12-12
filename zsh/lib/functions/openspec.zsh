# openspec init は DEFAULT_SCHEMA = 'spec-driven' が固定のため、
# 新規初期化直後に issue-driven 用の config.yaml テンプレートと空ディレクトリ用 .gitkeep を反映する。

_openspec_init_target() {
  local target="."
  while (( $# > 0 )); do
    case "$1" in
      -h|--help) return 1 ;;
      --tools|--language|--profile|--scope) (( $# >= 2 )) && shift 2 || break ;;
      --) shift; [[ $# -gt 0 ]] && target="$1"; break ;;
      -*) shift ;;
      *) target="$1"; shift ;;
    esac
  done
  printf '%s\n' "$target"
}

_openspec_apply_init_defaults() {
  local target="$1"
  local had_config="$2"
  local openspec_dir="$target/openspec"
  local template="${XDG_DATA_HOME:-$HOME/.local/share}/openspec/templates/config.yaml"

  [[ -d "$openspec_dir" ]] || return 0

  # 既存の config.yaml/yml は上書きしない。--language 指定時は既存の context を壊さないよう触らない。
  if (( ! had_config )) && [[ -r "$template" ]] && ! grep -q '^context:' "$openspec_dir/config.yaml" 2>/dev/null; then
    cp "$template" "$openspec_dir/config.yaml"
  fi

  local dir
  for dir in "$openspec_dir/specs" "$openspec_dir/changes/archive"; do
    if [[ -d "$dir" && -z "$(ls -A "$dir")" ]]; then
      : > "$dir/.gitkeep"
    fi
  done
}

function openspec() {
  if [[ "${1-}" != "init" ]]; then
    command openspec "$@"
    return
  fi

  local target
  if ! target="$(_openspec_init_target "${@:2}")"; then
    command openspec "$@"
    return
  fi

  local had_config=0
  if [[ -f "$target/openspec/config.yaml" || -f "$target/openspec/config.yml" ]]; then
    had_config=1
  fi

  command openspec "$@" || return
  _openspec_apply_init_defaults "$target" "$had_config"
}
