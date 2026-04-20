#!/usr/bin/env bash

dtermnu_first_token_is_shell_defined() {
	local n="$1"
	[[ -z "${n}" ]] && return 1
	local out
	set +e
	out="$(bash -i -c "type -t -- $(printf '%q' "${n}")" 2>/dev/null)"
	set -e
	[[ "${out}" == alias || "${out}" == function ]]
}

# Imprime: simple | interactive | complex | shell
classify_command() {
	local cmd="$1"
	local first="${cmd%% *}"
	case "${first}" in
		vim|nvim|vi|nano|emacs|emacsclient|htop|btop|top|less|more|ssh)
			printf 'interactive'
			return 0
			;;
	esac
	case "${cmd}" in
		vim*|vi\ *|nano*|emacs*|htop*|top*|top\ *|btop*|less*|more*|ssh*)
			printf 'interactive'
			return 0
			;;
	esac
	if [[ "${cmd}" =~ [\;\|\&] ]]; then
		printf 'complex'
		return 0
	fi
	if [[ "${cmd}" =~ [\<\>] ]]; then
		printf 'complex'
		return 0
	fi
	if [[ "${cmd}" == *'$('* ]]; then
		printf 'complex'
		return 0
	fi
	if [[ "${cmd}" == *'`'* ]]; then
		printf 'complex'
		return 0
	fi
	if [[ "${DTERMNU_SKIP_SHELL_DETECT:-0}" != 1 ]] && dtermnu_feature_shell_integration_active; then
		case "${SHELL_INTEGRATION_MODE:-off}" in
			auto|full)
				if dtermnu_first_token_is_shell_defined "${first}"; then
					printf 'shell'
					return 0
				fi
				;;
		esac
	fi
	printf 'simple'
	return 0
}

is_complex_command() {
	[[ "$(classify_command "$1")" != simple ]]
}
