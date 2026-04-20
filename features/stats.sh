#!/usr/bin/env bash

DTERMNU_STAT_COMMANDS=0
DTERMNU_STAT_ERRORS=0
DTERMNU_STAT_AUTOCOMPLETE_HITS=0
DTERMNU_STAT_FALLBACK_COUNT=0

stats_load() {
	DTERMNU_STAT_COMMANDS=0
	DTERMNU_STAT_ERRORS=0
	DTERMNU_STAT_AUTOCOMPLETE_HITS=0
	DTERMNU_STAT_FALLBACK_COUNT=0
	[[ -f "${DTERMNU_STATS_FILE}" ]] || return 0
	while IFS= read -r line || [[ -n "${line}" ]]; do
		[[ -z "${line}" || "$line" =~ ^# ]] && continue
		if [[ "$line" =~ ^commands=([0-9]+)$ ]]; then
			DTERMNU_STAT_COMMANDS="${BASH_REMATCH[1]}"
		fi
		if [[ "$line" =~ ^errors=([0-9]+)$ ]]; then
			DTERMNU_STAT_ERRORS="${BASH_REMATCH[1]}"
		fi
		if [[ "$line" =~ ^autocomplete_hits=([0-9]+)$ ]]; then
			DTERMNU_STAT_AUTOCOMPLETE_HITS="${BASH_REMATCH[1]}"
		fi
		if [[ "$line" =~ ^fallback_count=([0-9]+)$ ]]; then
			DTERMNU_STAT_FALLBACK_COUNT="${BASH_REMATCH[1]}"
		fi
	done <"${DTERMNU_STATS_FILE}"
}

stats_record_run() {
	local ec="$1"
	[[ "${STATS_ENABLED}" == 1 ]] || return 0
	DTERMNU_STAT_COMMANDS=$((DTERMNU_STAT_COMMANDS + 1))
	if [[ "${ec}" != 0 ]]; then
		DTERMNU_STAT_ERRORS=$((DTERMNU_STAT_ERRORS + 1))
	fi
	stats_save
}

stats_record_autocomplete_hit() {
	[[ "${STATS_ENABLED}" == 1 ]] || return 0
	DTERMNU_STAT_AUTOCOMPLETE_HITS=$((DTERMNU_STAT_AUTOCOMPLETE_HITS + 1))
}

stats_record_fallback() {
	[[ "${STATS_ENABLED}" == 1 ]] || return 0
	DTERMNU_STAT_FALLBACK_COUNT=$((DTERMNU_STAT_FALLBACK_COUNT + 1))
	stats_save
}

dtermnu_record_command_usage() {
	local full_cmd="$1"
	local base file tmp
	base="${full_cmd%%[[:space:]]*}"
	[[ -n "${base}" ]] || return 0
	[[ "${base}" != *"="* ]] || return 0
	file="${DTERMNU_COMMAND_USAGE_FILE:-${DTERMNU_CONFIG_DIR}/command_usage.conf}"
	mkdir -p "${DTERMNU_CONFIG_DIR}"
	tmp="$(mktemp "${DTERMNU_CONFIG_DIR}/.usage.XXXXXX")" || return 0
	if [[ -f "${file}" ]]; then
		awk -F= -v cmd="${base}" '
			BEGIN { updated = 0 }
			NF >= 2 {
				key = $1
				val = $2 + 0
				if (key == cmd) {
					val = val + 1
					updated = 1
				}
				printf "%s=%d\n", key, val
			}
			END {
				if (!updated) {
					printf "%s=1\n", cmd
				}
			}
		' "${file}" >"${tmp}"
	else
		printf '%s=1\n' "${base}" >"${tmp}"
	fi
	mv -f "${tmp}" "${file}" 2>/dev/null || rm -f "${tmp}"
}

stats_save() {
	[[ "${STATS_ENABLED}" == 1 ]] || return 0
	mkdir -p "${DTERMNU_CONFIG_DIR}"
	{
		printf 'commands=%s\n' "${DTERMNU_STAT_COMMANDS}"
		printf 'errors=%s\n' "${DTERMNU_STAT_ERRORS}"
		printf 'autocomplete_hits=%s\n' "${DTERMNU_STAT_AUTOCOMPLETE_HITS}"
		printf 'fallback_count=%s\n' "${DTERMNU_STAT_FALLBACK_COUNT}"
	} >"${DTERMNU_STATS_FILE}"
}
