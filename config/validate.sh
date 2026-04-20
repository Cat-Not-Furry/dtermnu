#!/usr/bin/env bash

# Normaliza variables de configuración tras load_user_config (valores seguros).

validate_config() {
	local v

	if [[ ! "${MAX_LINES:-30}" =~ ^[0-9]+$ ]] || [[ "${MAX_LINES}" -lt 1 ]]; then
		MAX_LINES=30
	fi
	if [[ ! "${DMENU_LIST_LINES:-30}" =~ ^[0-9]+$ ]] || [[ "${DMENU_LIST_LINES}" -lt 1 ]]; then
		DMENU_LIST_LINES=30
	fi
	if [[ ! "${AUTOCOMPLETE_MAX:-30}" =~ ^[0-9]+$ ]] || [[ "${AUTOCOMPLETE_MAX}" -lt 1 ]]; then
		AUTOCOMPLETE_MAX=30
	fi
	if [[ ! "${MAX_AUTOCOMPLETE_ITERATIONS:-10}" =~ ^[0-9]+$ ]] || [[ "${MAX_AUTOCOMPLETE_ITERATIONS}" -lt 1 ]]; then
		MAX_AUTOCOMPLETE_ITERATIONS=10
	fi
	if [[ ! "${COMPGEN_FILES_MAX:-120}" =~ ^[0-9]+$ ]] || [[ "${COMPGEN_FILES_MAX}" -lt 1 ]]; then
		COMPGEN_FILES_MAX=120
	fi
	if [[ ! "${EXEC_TIMEOUT_SEC:-0}" =~ ^[0-9]+$ ]]; then
		EXEC_TIMEOUT_SEC=0
	fi
	if [[ ! "${HISTORY_FILE_READ_LINES:-400}" =~ ^[0-9]+$ ]] || [[ "${HISTORY_FILE_READ_LINES}" -lt 1 ]]; then
		HISTORY_FILE_READ_LINES=400
	fi
	if [[ ! "${HISTORY_FILE_MENU_LINES:-45}" =~ ^[0-9]+$ ]] || [[ "${HISTORY_FILE_MENU_LINES}" -lt 1 ]]; then
		HISTORY_FILE_MENU_LINES=45
	fi
	if [[ ! "${IDLE_TIMEOUT:-0}" =~ ^[0-9]+$ ]]; then
		IDLE_TIMEOUT=0
	fi
	if [[ ! "${CACHE_TTL:-5}" =~ ^[0-9]+$ ]] || [[ "${CACHE_TTL}" -lt 0 ]]; then
		CACHE_TTL=5
	fi
	if [[ ! "${SMART_SHORT_MAX_LINES:-5}" =~ ^[0-9]+$ ]] || [[ "${SMART_SHORT_MAX_LINES}" -lt 1 ]]; then
		SMART_SHORT_MAX_LINES=5
	fi
	if [[ ! "${SMART_SHORT_MAX_CHARS:-300}" =~ ^[0-9]+$ ]] || [[ "${SMART_SHORT_MAX_CHARS}" -lt 1 ]]; then
		SMART_SHORT_MAX_CHARS=300
	fi
	if [[ ! "${SMART_MEDIUM_MAX_LINES:-8}" =~ ^[0-9]+$ ]] || [[ "${SMART_MEDIUM_MAX_LINES}" -lt 1 ]]; then
		SMART_MEDIUM_MAX_LINES=8
	fi

	case "${LANG_OVERRIDE:-}" in
		es | en | "") ;;
		*) LANG_OVERRIDE="" ;;
	esac

	for v in PERSIST_ON_EMPTY_OUTPUT STATS_ENABLED DTERMNU_STABLE FEATURE_CACHE FEATURE_CONFIG_UI FEATURE_SHELL_INTEGRATION FEATURE_SMART_OUTPUT LOG_COMMANDS SMART_CLEAN_OUTPUT SMART_BOOST_INFORMATIVE SMART_OUTPUT_TIERS SMART_INFORMATIVE_FILTER; do
		if [[ "${!v:-0}" != 0 ]] && [[ "${!v:-0}" != 1 ]]; then
			printf -v "${v}" '%s' '0'
		fi
	done

	if [[ "${DTERMNU_STABLE:-0}" == 1 ]]; then
		SMART_OUTPUT_TIERS=0
		SMART_INFORMATIVE_FILTER=0
	fi

	case "${LONG_OUTPUT_MODE:-terminal}" in
		terminal | dmenu | truncate) ;;
		*) LONG_OUTPUT_MODE="terminal" ;;
	esac

	case "${SHELL_INTEGRATION_MODE:-off}" in
		off | auto | full) ;;
		*) SHELL_INTEGRATION_MODE="off" ;;
	esac
}
