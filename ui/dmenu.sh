#!/usr/bin/env bash

dmenu_require() {
	if ! command -v dmenu &>/dev/null; then
		printf 'dtermnu: dmenu no está en PATH. Instálalo o ajusta el PATH.\n' >&2
		if command -v notify-send &>/dev/null; then
			notify-send -u critical -a dtermnu "dtermnu" "dmenu no encontrado en PATH."
		fi
		exit 1
	fi
}

# Invoca dmenu; no hace exit si el usuario cancela (p. ej. Esc → código ≠ 0).
# Nota: dmenu no replica Ctrl+D como EOF de readline en terminal; salir con Esc / vacío.
dmenu_run_or_fail() {
	dmenu_require
	dmenu "$@"
}

dmenu_prompt() {
	local prompt="${1:-dtermnu>}"
	dmenu_run_or_fail -p "${prompt}"
}

dmenu_show_lines() {
	local prompt="${1:-resultado}"
	local lines="${DMENU_LIST_LINES:-30}"
	dmenu_run_or_fail -p "${prompt}" -l "${lines}"
}
