#!/usr/bin/env bash

dtermnu_log_info() {
	local msg="$1"
	[[ -n "${msg}" ]] || return 0
	if [[ "${LOG_COMMANDS:-0}" != 1 ]] && [[ "${DTERMNU_DEBUG:-0}" != 1 ]]; then
		return 0
	fi
	mkdir -p "${DTERMNU_LOG_DIR}"
	printf '%s %s\n' "$(date -Iseconds 2>/dev/null || date)" "${msg}" >>"${DTERMNU_LOG_FILE}" 2>/dev/null || true
}

dtermnu_show_help() {
	printf '%s\n' "$(t HELP_USAGE)"
	printf '%s\n' "$(t HELP_FLAGS)"
}

dtermnu_show_logs() {
	mkdir -p "${DTERMNU_LOG_DIR}"
	local f="${DTERMNU_LOG_FILE}"
	if [[ ! -f "${f}" ]]; then
		printf '%s\n' "$(t HELP_LOG_EMPTY)" >&2
		return 1
	fi
	if command -v less &>/dev/null; then
		less "${f}"
	else
		tail -n 200 "${f}"
	fi
}
