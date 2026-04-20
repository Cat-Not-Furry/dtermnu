#!/usr/bin/env bash

CURRENT_DIR=""
DTERMNU_OLDPWD=""

init_working_directory() {
	CURRENT_DIR="${HOME}"
	[[ -n "${CURRENT_DIR}" ]] || {
		printf '%s\n' "$(t ERR_HOME_UNDEFINED)" >&2
		exit 1
	}
}

handle_cd_command() {
	local cmd="$1"
	[[ "$cmd" == cd || "$cmd" == cd\ * ]] || return 1
	local target prev_dir
	prev_dir="${CURRENT_DIR}"
	target="${cmd#cd}"
	target="${target#"${target%%[![:space:]]*}"}"
	if [[ -z "$target" ]]; then
		target="${HOME}"
	fi
	if [[ "$target" == "-" ]]; then
		if [[ -z "${DTERMNU_OLDPWD}" ]]; then
			notify_warning "$(t WARN_INVALID_DIR)"
			return 0
		fi
		target="${DTERMNU_OLDPWD}"
	fi
	if [[ "$target" =~ ^\".*\"$ ]]; then
		target="${target#\"}"
		target="${target%\"}"
	elif [[ "$target" =~ ^\'.*\'$ ]]; then
		target="${target#\'}"
		target="${target%\'}"
	fi
	if ! (cd "${CURRENT_DIR}" && cd -- "${target}" 2>/dev/null); then
		dtermnu_debug "$(t DBG_CD_FAILED): ${target}"
		notify_warning "$(t WARN_INVALID_DIR)"
		return 0
	fi
	local new_dir
	new_dir="$(cd "${CURRENT_DIR}" && cd -- "${target}" && pwd -P 2>/dev/null)" || return 0
	DTERMNU_OLDPWD="${prev_dir}"
	CURRENT_DIR="${new_dir}"
	return 0
}

run_in_context() {
	local cmd="$1"
	if [[ -z "${CURRENT_DIR}" ]]; then
		printf '%s\n' "$(t ERR_CURRENT_DIR_EMPTY)" >&2
		return 1
	fi
	local sec="${EXEC_TIMEOUT_SEC:-0}"
	set +e
	if [[ "${sec}" =~ ^[0-9]+$ ]] && [[ "${sec}" -gt 0 ]] && command -v timeout &>/dev/null; then
		(cd "${CURRENT_DIR}" && timeout "${sec}" bash --noprofile --norc -c "${cmd}" 2>&1)
	else
		(cd "${CURRENT_DIR}" && bash --noprofile --norc -c "${cmd}" 2>&1)
	fi
	local ec=$?
	set -e
	return "${ec}"
}
