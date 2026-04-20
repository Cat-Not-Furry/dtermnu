#!/usr/bin/env bash

load_defaults() {
	DTERMNU_TERMINAL="${TERMINAL:-xterm}"
	MAX_LINES="${MAX_LINES:-30}"
	DMENU_LIST_LINES="${DMENU_LIST_LINES:-30}"
	AUTOCOMPLETE_MAX="${AUTOCOMPLETE_MAX:-30}"
	DTERMNU_SENTINEL="${DTERMNU_SENTINEL:-__DTERMNU_EXEC__}"
	MAX_AUTOCOMPLETE_ITERATIONS="${MAX_AUTOCOMPLETE_ITERATIONS:-10}"
	COMPGEN_FILES_MAX="${COMPGEN_FILES_MAX:-120}"
	EXEC_TIMEOUT_SEC="${EXEC_TIMEOUT_SEC:-0}"
	HISTORY_FILE_READ_LINES="${HISTORY_FILE_READ_LINES:-400}"
	HISTORY_FILE_MENU_LINES="${HISTORY_FILE_MENU_LINES:-45}"
	LANG_OVERRIDE="${LANG_OVERRIDE:-}"
	IDLE_TIMEOUT="${IDLE_TIMEOUT:-0}"
	PERSIST_ON_EMPTY_OUTPUT="${PERSIST_ON_EMPTY_OUTPUT:-0}"
	STATS_ENABLED="${STATS_ENABLED:-1}"
	DTERMNU_LAST_ACTIVITY="${DTERMNU_LAST_ACTIVITY:-$(date +%s)}"
	LONG_OUTPUT_MODE="${LONG_OUTPUT_MODE:-terminal}"
	CACHE_TTL="${CACHE_TTL:-5}"
	DTERMNU_STABLE="${DTERMNU_STABLE:-0}"
	FEATURE_CACHE="${FEATURE_CACHE:-0}"
	FEATURE_CONFIG_UI="${FEATURE_CONFIG_UI:-0}"
	FEATURE_SHELL_INTEGRATION="${FEATURE_SHELL_INTEGRATION:-0}"
	FEATURE_SMART_OUTPUT="${FEATURE_SMART_OUTPUT:-0}"
	SHELL_INTEGRATION_MODE="${SHELL_INTEGRATION_MODE:-off}"
	LOG_COMMANDS="${LOG_COMMANDS:-0}"
	SMART_SHORT_MAX_LINES="${SMART_SHORT_MAX_LINES:-5}"
	SMART_SHORT_MAX_CHARS="${SMART_SHORT_MAX_CHARS:-300}"
	SMART_MEDIUM_MAX_LINES="${SMART_MEDIUM_MAX_LINES:-8}"
	SMART_CLEAN_OUTPUT="${SMART_CLEAN_OUTPUT:-0}"
	SMART_BOOST_INFORMATIVE="${SMART_BOOST_INFORMATIVE:-0}"
	SMART_OUTPUT_TIERS="${SMART_OUTPUT_TIERS:-0}"
	SMART_INFORMATIVE_FILTER="${SMART_INFORMATIVE_FILTER:-0}"
	DTERMNU_DRY_RUN="${DTERMNU_DRY_RUN:-0}"
}

load_user_config() {
	[[ -f "${DTERMNU_CONFIG_FILE}" ]] || return 0
	while IFS= read -r line || [[ -n "$line" ]]; do
		[[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
		[[ "$line" =~ ^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)=(.*)$ ]] || continue
		local key="${BASH_REMATCH[1]}"
		local val="${BASH_REMATCH[2]}"
		val="${val%\"}"
		val="${val#\"}"
		case "$key" in
			terminal) DTERMNU_TERMINAL="$val" ;;
			max_lines) MAX_LINES="$val" ;;
			dmenu_list_lines) DMENU_LIST_LINES="$val" ;;
			autocomplete_max) AUTOCOMPLETE_MAX="$val" ;;
			dtermnu_sentinel) DTERMNU_SENTINEL="$val" ;;
			max_autocomplete_iterations) MAX_AUTOCOMPLETE_ITERATIONS="$val" ;;
			compgen_files_max) COMPGEN_FILES_MAX="$val" ;;
			exec_timeout_sec) EXEC_TIMEOUT_SEC="$val" ;;
			history_file_read_lines) HISTORY_FILE_READ_LINES="$val" ;;
			history_file_menu_lines) HISTORY_FILE_MENU_LINES="$val" ;;
			lang_override) LANG_OVERRIDE="$val" ;;
			idle_timeout) IDLE_TIMEOUT="$val" ;;
			persist_on_empty_output) PERSIST_ON_EMPTY_OUTPUT="$val" ;;
			stats_enabled) STATS_ENABLED="$val" ;;
			long_output_mode) LONG_OUTPUT_MODE="$val" ;;
			cache_ttl) CACHE_TTL="$val" ;;
			dtermnu_stable) DTERMNU_STABLE="$val" ;;
			feature_cache) FEATURE_CACHE="$val" ;;
			feature_config_ui) FEATURE_CONFIG_UI="$val" ;;
			feature_shell_integration) FEATURE_SHELL_INTEGRATION="$val" ;;
			feature_smart_output) FEATURE_SMART_OUTPUT="$val" ;;
			shell_integration_mode) SHELL_INTEGRATION_MODE="$val" ;;
			log_commands) LOG_COMMANDS="$val" ;;
			smart_short_max_lines) SMART_SHORT_MAX_LINES="$val" ;;
			smart_short_max_chars) SMART_SHORT_MAX_CHARS="$val" ;;
			smart_medium_max_lines) SMART_MEDIUM_MAX_LINES="$val" ;;
			smart_clean_output) SMART_CLEAN_OUTPUT="$val" ;;
			smart_boost_informative) SMART_BOOST_INFORMATIVE="$val" ;;
			smart_output_tiers) SMART_OUTPUT_TIERS="$val" ;;
			smart_informative_filter) SMART_INFORMATIVE_FILTER="$val" ;;
		esac
	done <"${DTERMNU_CONFIG_FILE}"
}

apply_config() {
	mkdir -p "${DTERMNU_CONFIG_DIR}" 2>/dev/null || true
	mkdir -p "${DTERMNU_CACHE_DIR}" 2>/dev/null || true
	mkdir -p "${DTERMNU_LOG_DIR}" 2>/dev/null || true
	mkdir -p "${DTERMNU_AUTOCOMPLETE_CACHE_DIR}" 2>/dev/null || true
}

dtermnu_reload_config() {
	load_defaults
	load_user_config
	validate_config
	apply_config
	dtermnu_commands_profile_refresh
}

dtermnu_stable_active() {
	[[ "${DTERMNU_STABLE:-0}" == 1 ]]
}

dtermnu_feature_cache_active() {
	! dtermnu_stable_active && [[ "${FEATURE_CACHE:-0}" == 1 ]]
}

dtermnu_feature_config_ui_active() {
	! dtermnu_stable_active && [[ "${FEATURE_CONFIG_UI:-0}" == 1 ]]
}

dtermnu_feature_shell_integration_active() {
	! dtermnu_stable_active && [[ "${FEATURE_SHELL_INTEGRATION:-0}" == 1 ]]
}

dtermnu_smart_output_active() {
	! dtermnu_stable_active && [[ "${FEATURE_SMART_OUTPUT:-0}" == 1 ]]
}

dtermnu_smart_output_tiers_active() {
	dtermnu_smart_output_active && [[ "${SMART_OUTPUT_TIERS:-0}" == 1 ]]
}
