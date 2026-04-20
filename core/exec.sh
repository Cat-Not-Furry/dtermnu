#!/usr/bin/env bash

process_input() {
	local cmd
	cmd="$(normalize_command_input "$1")"
	[[ -z "${cmd}" ]] && return 0
	validate_command "${cmd}" || return 1
	if handle_history_command "${cmd}"; then
		return 0
	fi
	if handle_cd_command "${cmd}"; then
		return 0
	fi
	if dtermnu_feature_config_ui_active; then
		if [[ "${cmd}" == config || "${cmd}" == config\ * ]]; then
			show_config_menu
			return 0
		fi
	fi
	if dtermnu_feature_shell_integration_active; then
		case "${SHELL_INTEGRATION_MODE:-off}" in
			auto|full)
				if [[ "${cmd}" == z\ * ]] || [[ "${cmd}" == z ]]; then
					set +e
					run_terminal_fallback "${cmd}"
					set -e
					stats_record_run 0
					return 0
				fi
				;;
		esac
	fi
	run_command "${cmd}"
}

preview_command() {
	local cmd="$1"
	local kind
	DTERMNU_SKIP_SHELL_DETECT=1
	kind="$(classify_command "${cmd}")"
	unset DTERMNU_SKIP_SHELL_DETECT
	dtermnu_log_info "dry-run kind=${kind} cmd=${cmd}"
	if command -v notify-send &>/dev/null; then
		notify-send -a dtermnu "$(t UI_APP_NAME)" "$(t MSG_DRY_RUN_PREVIEW): ${kind}"
	else
		printf '%s: %s %s\n' "$(t UI_APP_NAME)" "$(t MSG_DRY_RUN_PREVIEW)" "${kind}" >&2
	fi
}

run_command() {
	local cmd="$1"
	if [[ "${DTERMNU_DRY_RUN:-0}" == 1 ]]; then
		preview_command "${cmd}"
		return 0
	fi
	execute_command "${cmd}"
}

execute_command() {
	local cmd="$1"
	local kind
	kind="$(classify_command "${cmd}")"
	dtermnu_log_info "exec kind=${kind} cmd=${cmd}"
	if [[ "${kind}" == interactive ]] || [[ "${kind}" == complex ]] || [[ "${kind}" == shell ]]; then
		set +e
		run_terminal_fallback "${cmd}"
		set -e
		stats_record_run 0
		dtermnu_record_command_usage "${cmd}"
		return 0
	fi
	local out ec
	set +e
	out="$(run_in_context "${cmd}")"
	ec=$?
	set -e
	if [[ "${ec}" == 124 ]] && [[ "${EXEC_TIMEOUT_SEC:-0}" =~ ^[0-9]+$ ]] && [[ "${EXEC_TIMEOUT_SEC}" -gt 0 ]]; then
		notify_warning "$(t WARN_COMMAND_TIMED_OUT)"
	fi
	stats_record_run "${ec}"
	if [[ "${ec}" == 0 ]]; then
		dtermnu_record_command_usage "${cmd}"
	fi
	handle_output "${out}" "${ec}" "${cmd}" 0
}
