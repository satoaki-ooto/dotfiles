# GH_COMPANY=0 (または GH_TOKEN/GITHUB_TOKEN 設定済み) なら ghtkn を経由せず wt を実行する
#
# wt (worktrunk) は pr:N の解決などで PATH 上の素の gh (mise / Homebrew) を直接呼ぶため、
# gh.zsh の gh() を通らず keyring の古いトークンが使われてしまう。
# ここで ghtkn のトークンを GH_TOKEN として渡し、wt から呼ばれる gh にも効かせる。
#
# `wt config shell init zsh`（00.eval.sh）はこのファイルより後に wt() を定義し直す（cd 反映用）。
# 読み込み順に依存しないよう、読み込み時と最初のプロンプト表示前 (precmd, 1 回だけ) に
# その時点の wt() を退避してラッパーに差し替える。
# wt の実行ファイルが PATH に無い端末ではラッパーを定義しない（00.eval.sh の command -v wt を誤検知させないため）。

# ラッパー本体
function __wt_ghtkn() {
  if [[ "${GH_COMPANY:-1}" == "0" || -n "${GH_TOKEN:-}" || -n "${GITHUB_TOKEN:-}" || -n "${COMPLETE:-}" ]]; then
    __wt_dispatch "$@"
    return
  fi

  # トークンを使わないサブコマンドは ghtkn を通さない（gh.zsh と同じ理由）
  case "${1-}" in
    (''|-h|--help|help|-V|--version|version|completion)
      __wt_dispatch "$@"
      return
      ;;
  esac

  # wt.zsh だけが読まれた場合でも動くよう、必要なら ghtkn.zsh を読む
  if (( ! $+functions[ghtkn_token] )); then
    source "$HOME/.zsh/functions/ghtkn.zsh"
  fi

  # トークンが取れなくても wt 自体は実行する（既存 worktree への switch など、GitHub を使わない操作を止めないため）
  local token
  if (( $+functions[ghtkn_token] )) && token="$(ghtkn_token "$(ghtkn_app)")"; then
    local -x GH_TOKEN="$token"
  else
    print -u2 "wt: could not get a ghtkn token; running without GH_TOKEN (GitHub lookups may fail or use the keyring token)"
  fi
  __wt_dispatch "$@"
}

# shell init 由来の関数が退避されていればそちらへ委譲し、無ければ素のバイナリを実行する
function __wt_dispatch() {
  if (( $+functions[__wt_shell_init_original] )); then
    __wt_shell_init_original "$@"
  else
    command wt "$@"
  fi
}

# その時点の wt() がラッパーでなければ退避し、wt() をラッパーにする
function __wt_ghtkn_install() {
  (( $+commands[wt] )) || return 1
  if (( $+functions[wt] )) && [[ "${functions[wt]}" != *__wt_ghtkn* ]]; then
    functions[__wt_shell_init_original]=$functions[wt]
  fi
  function wt() { __wt_ghtkn "$@" }
}

# 最初のプロンプト表示前に 1 回だけ差し替え直す（後から読まれる shell init に勝つため）
# wt がまだ PATH に無い（後から mise 等で入る）ときは、差し替えられるまで毎回試す
function __wt_ghtkn_precmd() {
  __wt_ghtkn_install || return 0
  autoload -Uz add-zsh-hook
  add-zsh-hook -d precmd __wt_ghtkn_precmd
}

__wt_ghtkn_install || true
if [[ -o interactive ]]; then
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd __wt_ghtkn_precmd
fi
