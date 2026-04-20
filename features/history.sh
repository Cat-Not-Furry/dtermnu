#!/usr/bin/env bash

declare -a DTERMNU_SESSION_CMDS=()

dtermnu_history_add() {
	local c="$1"
	[[ -z "$c" ]] && return 0
	local i
	for ((i = 0; i < ${#DTERMNU_SESSION_CMDS[@]}; i++)); do
		if [[ "${DTERMNU_SESSION_CMDS[i]}" == "$c" ]]; then
			return 0
		fi
	done
	DTERMNU_SESSION_CMDS+=("$c")
}

load_session_history() {
	local i
	for ((i = ${#DTERMNU_SESSION_CMDS[@]} - 1; i >= 0; i--)); do
		printf '%s\n' "${DTERMNU_SESSION_CMDS[i]}"
	done
}

load_bash_history_file() {
	local f read_n menu_n
	f="${HISTFILE:-${HOME}/.bash_history}"
	read_n="${HISTORY_FILE_READ_LINES:-400}"
	menu_n="${HISTORY_FILE_MENU_LINES:-45}"
	[[ -r "$f" ]] || return 0
	tail -n "${read_n}" "${f}" | sed 's/^[[:space:]]*[0-9]*[* ]*[[:space:]]*//' | sed '/^$/d' | tail -n "${menu_n}"
}

format_history_menu() {
	local acc=""
	acc="$(load_session_history)"
	local fileh
	fileh="$(load_bash_history_file)"
	printf '%s\n%s\n' "${acc}" "${fileh}" | awk 'NF && !seen[$0]++' | head -n "${HISTORY_FILE_MENU_LINES:-45}"
}

# Vista de history: hasta 30 entradas en una sola columna; solo lectura en dmenu.
handle_history_command() {
	local cmd="$1"
	[[ "$cmd" == history || "$cmd" == history\ * ]] || return 1
	local display nlines dl empty_lbl
	display="$(format_history_menu | head -n 30 | sed '/^$/d')"
	empty_lbl="$(t UI_HISTORY_EMPTY)"
	if [[ -z "${display}" ]]; then
		display="${empty_lbl}"
		nlines=1
	else
		nlines="$(printf '%s\n' "${display}" | grep -c '^' || true)"
		[[ -z "${nlines}" || "${nlines}" -lt 1 ]] && nlines=1
	fi
	dl="${DMENU_LIST_LINES:-30}"
	[[ "${nlines}" -lt "${dl}" ]] && dl="${nlines}"
	set +e
	printf '%s\n' "${display}" | dmenu_run_or_fail -p "$(t UI_HISTORY_TITLE)" -l "${dl}"
	set -e
	stats_record_run 0
	return 0
}
