#!/usr/bin/env bash

check_first_run() {
	[[ -f "${DTERMNU_INITIALIZED_FILE}" ]] && return 0
	local sel
	set +e
	sel="$(printf '%s\n' \
		"$(t UI_FIRST_RUN_LINE1)" \
		"$(t UI_FIRST_RUN_LINE2)" \
		"$(t UI_FIRST_RUN_OK)" \
		| dmenu_run_or_fail -p "$(t UI_FIRST_RUN_PROMPT)" -i)"
	local st=$?
	set -e
	if [[ "${st}" -ne 0 ]]; then
		sel=""
	fi
	if [[ -z "${sel}" ]]; then
		exit 0
	fi
	mkdir -p "${DTERMNU_CONFIG_DIR}"
	: >"${DTERMNU_INITIALIZED_FILE}"
	return 0
}

run_welcome_flow() {
	check_first_run
}
