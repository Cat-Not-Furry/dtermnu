#!/usr/bin/env bash

# Menú dmenu para editar claves conocidas en config.conf (escritura atómica).

declare -a _DTERMNU_CONFIG_KEYS=(
	terminal
	max_lines
	dmenu_list_lines
	lang_override
	idle_timeout
	persist_on_empty_output
	stats_enabled
	long_output_mode
	cache_ttl
	dtermnu_stable
	feature_cache
	feature_config_ui
	feature_shell_integration
	feature_smart_output
	shell_integration_mode
	log_commands
	smart_short_max_lines
	smart_short_max_chars
	smart_medium_max_lines
	smart_clean_output
	smart_boost_informative
	smart_output_tiers
	smart_informative_filter
)

config_ui_current_value() {
	local key="$1"
	local line k v
	[[ -f "${DTERMNU_CONFIG_FILE}" ]] || return 0
	while IFS= read -r line || [[ -n "${line}" ]]; do
		[[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue
		[[ "$line" =~ ^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)=(.*)$ ]] || continue
		k="${BASH_REMATCH[1]}"
		v="${BASH_REMATCH[2]}"
		v="${v%\"}"
		v="${v#\"}"
		if [[ "${k}" == "${key}" ]]; then
			printf '%s' "${v}"
			return 0
		fi
	done <"${DTERMNU_CONFIG_FILE}"
}

config_ui_set_line() {
	local key="$1"
	local val="$2"
	local tmp newfound=0 line k
	tmp="$(mktemp "${DTERMNU_CONFIG_DIR}/.dtermnu.cfg.XXXXXX")"
	if [[ -f "${DTERMNU_CONFIG_FILE}" ]]; then
		while IFS= read -r line || [[ -n "${line}" ]]; do
			if [[ "$line" =~ ^[[:space:]]*# ]] || [[ -z "${line}" ]]; then
				printf '%s\n' "${line}" >>"${tmp}"
				continue
			fi
			if [[ "$line" =~ ^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)=(.*)$ ]]; then
				k="${BASH_REMATCH[1]}"
				if [[ "${k}" == "${key}" ]]; then
					printf '%s=%s\n' "${key}" "${val}" >>"${tmp}"
					newfound=1
					continue
				fi
			fi
			printf '%s\n' "${line}" >>"${tmp}"
		done <"${DTERMNU_CONFIG_FILE}"
	fi
	if [[ "${newfound}" == 0 ]]; then
		printf '%s=%s\n' "${key}" "${val}" >>"${tmp}"
	fi
	mv -f "${tmp}" "${DTERMNU_CONFIG_FILE}"
}

show_config_menu() {
	local choice key cur new sel
	while true; do
		set +e
		choice="$(printf '%s\n' "${_DTERMNU_CONFIG_KEYS[@]}" "$(t UI_CONFIG_DONE)" | dmenu_run_or_fail -p "$(t UI_CONFIG_TITLE)" -l 20)"
		set -e
		[[ -z "${choice}" ]] && return 0
		if [[ "${choice}" == "$(t UI_CONFIG_DONE)" ]]; then
			dtermnu_reload_config
			load_language
			return 0
		fi
		key="${choice}"
		cur="$(config_ui_current_value "${key}")"
		set +e
		new="$(dmenu_run_or_fail -p "${key}=${cur}" </dev/null)"
		set -e
		[[ -z "${new}" ]] && continue
		config_ui_set_line "${key}" "${new}"
	done
}
