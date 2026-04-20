#!/usr/bin/env bash

# Perfiles opcionales: primer token → type (default|prefer_dmenu|prefer_terminal), max_lines opcional.
# Formato por línea: nombre:type=prefer_dmenu,max_lines=12

declare -A _DTERMNU_CMD_PROFILE_TYPE=()
declare -A _DTERMNU_CMD_PROFILE_MAX_LINES=()

dtermnu_commands_profile_clear() {
	_DTERMNU_CMD_PROFILE_TYPE=()
	_DTERMNU_CMD_PROFILE_MAX_LINES=()
}

dtermnu_commands_profile_refresh() {
	dtermnu_commands_profile_clear
	[[ -f "${DTERMNU_COMMANDS_CONF:-}" ]] || return 0
	local line key attrs pair k v
	while IFS= read -r line || [[ -n "${line}" ]]; do
		[[ -z "${line}" || "${line}" =~ ^[[:space:]]*# ]] && continue
		[[ "$line" =~ ^([A-Za-z0-9_.-]+):(.*)$ ]] || continue
		key="${BASH_REMATCH[1]}"
		attrs="${BASH_REMATCH[2]}"
		IFS=',' read -ra pairs <<<"${attrs}"
		for pair in "${pairs[@]}"; do
			pair="${pair#"${pair%%[![:space:]]*}"}"
			pair="${pair%"${pair##*[![:space:]]}"}"
			[[ -z "${pair}" ]] && continue
			k="${pair%%=*}"
			v="${pair#*=}"
			k="${k#"${k%%[![:space:]]*}"}"
			k="${k%"${k##*[![:space:]]}"}"
			case "${k}" in
				type)
					case "${v}" in
						default | prefer_dmenu | prefer_terminal | info)
							[[ "${v}" == info ]] && v="prefer_dmenu"
							_DTERMNU_CMD_PROFILE_TYPE["${key}"]="${v}"
							;;
					esac
					;;
				max_lines)
					if [[ "${v}" =~ ^[0-9]+$ ]] && [[ "${v}" -ge 1 ]]; then
						_DTERMNU_CMD_PROFILE_MAX_LINES["${key}"]="${v}"
					fi
					;;
			esac
		done
	done <"${DTERMNU_COMMANDS_CONF}"
}

dtermnu_command_base_token() {
	local s="${1%% *}"
	s="${s##*/}"
	printf '%s' "${s}"
}

get_command_profile_type() {
	local tok
	tok="$(dtermnu_command_base_token "${1:-}")"
	printf '%s' "${_DTERMNU_CMD_PROFILE_TYPE[${tok}]:-default}"
}

get_command_profile_max_lines() {
	local tok ml
	tok="$(dtermnu_command_base_token "${1:-}")"
	ml="${_DTERMNU_CMD_PROFILE_MAX_LINES[${tok}]:-}"
	if [[ -n "${ml}" ]]; then
		printf '%s' "${ml}"
	fi
}
