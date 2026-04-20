#!/usr/bin/env bash

dtermnu_tick_idle() {
	local to="${IDLE_TIMEOUT:-0}"
	[[ "${to}" =~ ^[0-9]+$ ]] || return 0
	[[ "${to}" -le 0 ]] && return 0
	local now
	now=$(date +%s)
	if [[ $((now - DTERMNU_LAST_ACTIVITY)) -ge "${to}" ]]; then
		dtermnu_debug "$(t DBG_IDLE_EXIT)"
		exit 0
	fi
	return 0
}

get_user_input() {
	local line="" iteration=0
	local lines="${DMENU_LIST_LINES:-30}"
	local sent="${DTERMNU_SENTINEL:-__DTERMNU_EXEC__}"
	local max_iter="${MAX_AUTOCOMPLETE_ITERATIONS:-10}"
	local suggestions selection st dmenu_in new_line payload pr
	while true; do
		pr="$(t UI_APP_NAME) [${CURRENT_DIR}] | ${line}"
		iteration=$((iteration + 1))
		if [[ "${iteration}" -gt "${max_iter}" ]]; then
			[[ "${DTERMNU_DEBUG}" == 1 ]] && dtermnu_debug "$(t DBG_AUTOCOMPLETE_ITER_LIMIT)"
			printf '%s' "${line}"
			return 0
		fi
		suggestions="$(generate_suggestions "${line}")"
		if [[ -n "${line}" ]]; then
			if [[ -n "${suggestions}" ]]; then
				dmenu_in="$(printf '%s\n%s\n' "${sent}" "${suggestions}")"
			else
				dmenu_in="${sent}"
			fi
		else
			if [[ -n "${suggestions}" ]]; then
				dmenu_in="${suggestions}"
			else
				dmenu_in=""
			fi
		fi
		set +e
		if [[ -n "${dmenu_in}" ]]; then
			selection="$(printf '%s\n' "${dmenu_in}" | dmenu_run_or_fail -i -l "${lines}" -p "${pr}")"
		else
			selection="$(dmenu_run_or_fail -i -l "${lines}" -p "${pr}" </dev/null)"
		fi
		st=$?
		set -e
		if [[ "${st}" -ne 0 ]] || [[ -z "${selection}" ]]; then
			if [[ "${DTERMNU_DEBUG}" == 1 ]] && [[ -z "${selection}" ]]; then
				dtermnu_debug "$(t DBG_INPUT_EMPTY)"
			fi
			printf ''
			return 0
		fi
		if [[ "${selection}" == "${sent}" ]]; then
			printf '%s' "${line}"
			return 0
		fi
		if [[ -z "${suggestions}" ]]; then
			printf '%s' "${selection}"
			return 0
		fi
		if ! printf '%s\n' "${suggestions}" | grep -Fxq "${selection}"; then
			printf '%s' "${selection}"
			return 0
		fi
		stats_record_autocomplete_hit
		payload="$(autocomplete_payload_from_line "${selection}")"
		new_line="$(autocomplete_apply_selection "${line}" "${payload}")"
		if [[ "${new_line}" == "${line}" ]]; then
			printf '%s' "${line}"
			return 0
		fi
		line="${new_line}"
	done
}

handle_exit_conditions() {
	local input="$1"
	if [[ -z "${input}" ]]; then
		exit 0
	fi
}

start_loop() {
	DTERMNU_LAST_ACTIVITY=$(date +%s)
	while true; do
		dtermnu_tick_idle
		local input
		input="$(get_user_input)"
		handle_exit_conditions "${input}"
		process_input "${input}" || continue
		dtermnu_history_add "${input}"
		DTERMNU_LAST_ACTIVITY=$(date +%s)
	done
}
