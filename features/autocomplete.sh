#!/usr/bin/env bash

_AUTOCOMPLETE_TAB=$'\t'

# Extrae el payload (tras la primera tab) de una línea interna de sugerencia.
autocomplete_payload_from_line() {
	local line="$1"
	printf '%s' "${line}" | awk '{
		i = index($0, "\t")
		if (i < 1) print $0
		else print substr($0, i + 1)
	}'
}

autocomplete_registry_command_candidates() {
	local partial="$1"
	if ! declare -F dtermnu_registry_list_commands >/dev/null 2>&1; then
		return 0
	fi
	dtermnu_registry_list_commands 2>/dev/null | awk -v p="${partial}" '
		{
			gsub(/^[[:space:]]+|[[:space:]]+$/, "", $0)
			if ($0 == "") next
			if (index($0, p) == 1) print $0
		}
	'
}

autocomplete_usage_command_candidates() {
	local partial="$1"
	local file="${DTERMNU_COMMAND_USAGE_FILE:-}"
	[[ -n "${file}" ]] || return 0
	[[ -f "${file}" ]] || return 0
	awk -F= -v p="${partial}" '
		NF >= 2 {
			cmd = $1
			cnt = $2 + 0
			if (cmd == "") next
			if (index(cmd, p) != 1) next
			printf "%d\t%s\n", cnt, cmd
		}
	' "${file}" | sort -t$'\t' -k1,1nr -k2,2 | awk -F'\t' '{ print $2 }'
}

# stdout: líneas internas tag<TAB>payload (sin sentinela), máximo AUTOCOMPLETE_MAX.
# Solo compgen (comandos / rutas); el historial no se mezcla aquí — véase el comando `history`.
generate_suggestions() {
	local partial max comp_raw comp_tagged merged sent cap
	local registry_raw usage_raw payloads tagged_mode
	local ck cache_f ttl now ts ctmp mode
	partial="$(printf '%s' "${1-}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
	max="${AUTOCOMPLETE_MAX:-30}"
	sent="${DTERMNU_SENTINEL:-__DTERMNU_EXEC__}"
	cap="${COMPGEN_FILES_MAX:-120}"
	ttl="${CACHE_TTL:-5}"
	cache_f=""
	[[ -z "${partial}" ]] && return 0

	if dtermnu_feature_cache_active; then
		if [[ "${partial}" == *" "* ]]; then
			mode=f
		else
			mode=c
		fi
		ck="$(printf '%s\0%s\0%s\0%s' "${partial}" "${CURRENT_DIR:-}" "${cap}" "${mode}" | cksum | awk '{print $1}')"
		cache_f="${DTERMNU_AUTOCOMPLETE_CACHE_DIR}/${ck}.cache"
		if [[ -f "${cache_f}" ]]; then
			read -r ts <"${cache_f}" || ts=0
			now="$(date +%s)"
			if [[ "${ts}" =~ ^[0-9]+$ ]] && [[ $((now - ts)) -lt "${ttl}" ]]; then
				tail -n +2 "${cache_f}" 2>/dev/null
				return 0
			fi
		fi
	fi

	comp_raw=""
	tagged_mode="__DTERMNU_C__"
	if [[ "${partial}" == *" "* ]]; then
		local last_token
		tagged_mode="__DTERMNU_F__"
		last_token="${partial##* }"
		last_token="$(printf '%s\n' "${last_token}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
		if [[ -n "${last_token}" ]]; then
			if [[ -n "${CURRENT_DIR:-}" ]] && [[ -d "${CURRENT_DIR}" ]]; then
				comp_raw="$(cd "${CURRENT_DIR}" && compgen -f -- "${last_token}" 2>/dev/null | head -n "${cap}")"
			else
				comp_raw="$(compgen -f -- "${last_token}" 2>/dev/null | head -n "${cap}")"
			fi
		else
			if [[ -n "${CURRENT_DIR:-}" ]] && [[ -d "${CURRENT_DIR}" ]]; then
				comp_raw="$(cd "${CURRENT_DIR}" && compgen -f -- "" 2>/dev/null | head -n "${cap}")"
			else
				comp_raw="$(compgen -f -- "" 2>/dev/null | head -n "${cap}")"
			fi
		fi
		comp_tagged="${comp_raw}"
	else
		registry_raw="$(autocomplete_registry_command_candidates "${partial}" | head -n "${cap}")"
		usage_raw="$(autocomplete_usage_command_candidates "${partial}" | head -n "${cap}")"
		comp_raw="$(compgen -c -- "${partial}" 2>/dev/null | head -n "${cap}")"
		comp_tagged="$(printf '%s\n%s\n%s\n' "${registry_raw}" "${usage_raw}" "${comp_raw}")"
	fi
	payloads="$(printf '%s\n' "${comp_tagged}" | sed '/^$/d' | awk '!seen[$0]++' | head -n "${max}")"
	merged="$(while IFS= read -r entry || [[ -n "${entry}" ]]; do
		[[ -z "${entry}" ]] && continue
		printf '%s%s%s\n' "${tagged_mode}" "${_AUTOCOMPLETE_TAB}" "${entry}"
	done <<<"${payloads}")"
	if [[ -n "${sent}" ]]; then
		merged="$(printf '%s\n' "${merged}" | grep -vFx "${sent}" || true)"
	fi

	if dtermnu_feature_cache_active && [[ -n "${cache_f}" ]] && [[ -n "${merged}" ]]; then
		ctmp="$(mktemp "${DTERMNU_AUTOCOMPLETE_CACHE_DIR}/.ac.XXXXXX")" || ctmp=""
		if [[ -n "${ctmp}" ]]; then
			{
				printf '%s\n' "$(date +%s)"
				printf '%s\n' "${merged}"
			} >"${ctmp}" && mv -f "${ctmp}" "${cache_f}" 2>/dev/null || rm -f "${ctmp}"
		fi
	fi

	[[ -n "${merged}" ]] && printf '%s\n' "${merged}"
}

# Reconstruye la línea tras elegir una sugerencia (payload ya sin tag).
autocomplete_apply_selection() {
	local line="$1"
	local sel="$2"
	if [[ "${line}" != *" "* ]]; then
		printf '%s' "${sel}"
		return 0
	fi
	local prefix="${line% *}"
	printf '%s %s' "${prefix}" "${sel}"
}
