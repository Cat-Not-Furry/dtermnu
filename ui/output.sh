#!/usr/bin/env bash

strip_ansi_stream() {
	sed 's/\x1b\[[0-9;]*m//g' 2>/dev/null || true
}

# Limpieza opcional (solo si smart_clean_output=1 en dtermnu_prepare_output_text).
clean_output_stream() {
	sed \
		-e '/^Device/d' \
		-e '/^[[:space:]]*$/d' \
		-e '/^Updated device/d' \
		-e '/^Max brightness/d' \
		-e '/^Device .*of class/d' \
		2>/dev/null || true
}

dtermnu_prepare_output_text() {
	local raw="$1"
	local text
	text="$(printf '%s' "${raw}" | strip_ansi_stream)"
	if [[ "${SMART_CLEAN_OUTPUT:-0}" == 1 ]]; then
		text="$(printf '%s\n' "${text}" | clean_output_stream)"
	fi
	printf '%s' "${text}"
}

# Heurística opt-in (smart_informative_filter=1): líneas con señales de métrica.
# Si el filtro deja 0 líneas, devuelve el texto preparado sin filtrar (fallback).
dtermnu_format_informative_lines() {
	local raw="$1"
	local prepared filtered
	prepared="$(dtermnu_prepare_output_text "${raw}")"
	if [[ "${SMART_INFORMATIVE_FILTER:-0}" != 1 ]]; then
		printf '%s' "${prepared}"
		return 0
	fi
	filtered="$(printf '%s\n' "${prepared}" | grep -E \
		'[0-9]+(%|°C|℃|GHz|MB|GB)|\<(CPU|RAM|brightness|temp)\>' 2>/dev/null || true)"
	if [[ -z "${filtered//[$'\t\r\n ']/}" ]]; then
		printf '%s' "${prepared}"
		return 0
	fi
	printf '%s\n' "${filtered}"
}

# Patrón único para métricas / palabras clave (heurística; sesgo inglés posible).
dtermnu_output_matches_informative_pattern() {
	local s="$1"
	printf '%s\n' "${s}" | grep -Eq \
		'[0-9]+(%|°C|℃|GHz|MB|GB)|\<(CPU|RAM|brightness|temp)\>' 2>/dev/null
}

# Opt-in legacy: misma heurística que tiers “informative”.
dtermnu_output_is_informative() {
	dtermnu_output_matches_informative_pattern "$1"
}

# Imprime una línea: short | informative | noisy | long
dtermnu_detect_output_tier() {
	local out="$1"
	local shortL="$2"
	local shortC="$3"
	local medL="$4"
	local lines chars

	lines="$(count_lines "${out}")"
	chars="$(count_output_chars "${out}")"

	if [[ "${lines}" -gt "${medL}" ]]; then
		printf 'long\n'
		return 0
	fi
	if [[ "${lines}" -le "${shortL}" ]] && [[ "${chars}" -le "${shortC}" ]]; then
		if dtermnu_output_matches_informative_pattern "${out}"; then
			printf 'informative\n'
		else
			printf 'short\n'
		fi
		return 0
	fi
	if [[ "${lines}" -le "${medL}" ]]; then
		printf 'noisy\n'
		return 0
	fi
	printf 'long\n'
	return 0
}

dtermnu_result_prompt() {
	local ec="$1"
	if [[ "${ec}" != 0 ]]; then
		printf '%s (%s)' "$(t UI_RESULT)" "${ec}"
	else
		printf '%s' "$(t UI_RESULT)"
	fi
}

# Presentación unificada en dmenu o vista larga (sin re-ejecutar el comando).
# raw: salida cruda del comando (modo full siempre la usa tal cual en less/terminal).
# mode: compact | normal | truncated | full
# prompt, cap: en full se ignoran; en dmenu, cap es -l (mínimo 1).
# noisy_footer: 1 solo en mode=truncated → última línea UI_OUTPUT_TRUNCATED (tier noisy).
# prepared_override: si no vacío, sustituye a dtermnu_prepare_output_text(raw) como cuerpo.
dtermnu_render_output() {
	local raw="$1"
	local mode="$2"
	local prompt="$3"
	local cap="$4"
	local noisy_footer="${5:-0}"
	local prepared_override="${6-}"
	local prepared truncated dmenu_l

	case "${mode}" in
		full)
			dtermnu_view_long_output "${raw}"
			return 0
			;;
	esac

	if [[ -n "${prepared_override}" ]]; then
		prepared="${prepared_override}"
	else
		prepared="$(dtermnu_prepare_output_text "${raw}")"
	fi

	[[ "${cap}" -lt 1 ]] && cap=1
	dmenu_l="${cap}"

	case "${mode}" in
		compact)
			truncated="$(printf '%s\n' "${prepared}" | head -n "${cap}" || true)"
			;;
		normal)
			truncated="${prepared}"
			;;
		truncated)
			truncated="$(printf '%s\n' "${prepared}" | head -n "${cap}" || true)"
			if [[ "${noisy_footer}" == 1 ]]; then
				truncated="$(printf '%s\n%s\n' "${truncated}" "$(t UI_OUTPUT_TRUNCATED)")"
				dmenu_l="$((cap + 1))"
			fi
			;;
		*)
			return 1
			;;
	esac
	set +e
	printf '%s\n' "${truncated}" | dmenu_run_or_fail -p "${prompt}" -l "${dmenu_l}"
	set -e
}

dtermnu_show_dmenu_truncated() {
	dtermnu_render_output "$1" "compact" "$3" "$2" 0 ""
}

count_lines() {
	local s="$1"
	local n=0
	local line
	if [[ -z "${s}" ]]; then
		printf '0\n'
		return 0
	fi
	while IFS= read -r line || [[ -n "${line}" ]]; do
		((++n)) || true
	done <<<"$(printf '%s\n' "${s}")"
	printf '%s\n' "${n}"
}

count_output_chars() {
	local s="$1"
	printf '%s' "${#s}"
}

run_terminal_fallback() {
	local cmd="$1"
	stats_record_fallback
	local term="${DTERMNU_TERMINAL:-xterm}"
	local bin="${term%% *}"
	if ! command -v "${bin}" &>/dev/null; then
		printf '%s: %s\n' "$(t UI_APP_NAME)" "$(t ERR_TERMINAL_NOT_FOUND)" >&2
		return 1
	fi
	local qdir qcmd
	qdir="$(printf '%q' "${CURRENT_DIR}")"
	qcmd="$(printf '%q' "${cmd}")"
	# shellcheck disable=SC2086
	${term} -e bash -c "cd ${qdir} && bash --noprofile --norc -c ${qcmd}; echo; read -r -p \"\$1\" _" bash "$(t UI_PRESS_ENTER_CLOSE)"
}

dtermnu_view_long_output() {
	local out="$1"
	stats_record_fallback
	local mode="${LONG_OUTPUT_MODE:-terminal}"
	local term="${DTERMNU_TERMINAL:-xterm}"
	local bin="${term%% *}"
	local max="${MAX_LINES:-30}"
	local tmp title truncated

	case "${mode}" in
		dmenu)
			title="$(t UI_DMENU_LONG_OUTPUT)"
			truncated="$(printf '%s\n' "${out}" | head -n "${max}" || true)"
			set +e
			printf '%s\n' "${truncated}" | dmenu_run_or_fail -p "${title}" -l "${max}"
			set -e
			return 0
			;;
		truncate)
			title="$(t UI_DMENU_EXIT_PREFIX)…"
			truncated="$(printf '%s\n' "${out}" | head -n "${max}" || true)"
			set +e
			printf '%s\n%s\n' "${truncated}" "$(t UI_OUTPUT_TRUNCATED)" | dmenu_run_or_fail -p "${title}" -l "$((max + 2))"
			set -e
			return 0
			;;
	esac

	tmp="$(mktemp "${TMPDIR:-/tmp}/dtermnu.out.XXXXXX")"
	printf '%s\n' "${out}" >"${tmp}"
	if command -v "${bin}" &>/dev/null; then
		# shellcheck disable=SC2086
		${term} -e bash -c 'less "$1" 2>/dev/null || cat "$1"; rm -f "$1"; echo; read -r -p "$2" _' bash "${tmp}" "$(t UI_PRESS_ENTER)"
	else
		rm -f "${tmp}"
		printf '%s\n' "${out}" | head -n "${max}" || true
	fi
}

handle_output() {
	local out="$1"
	local ec="$2"
	local cmd="$3"
	local was_cd="${4:-0}"

	if [[ "${was_cd}" == 1 ]]; then
		return 0
	fi

	if [[ -z "${out}" ]]; then
		if [[ "${PERSIST_ON_EMPTY_OUTPUT}" == 1 ]]; then
			return 0
		fi
		exit 0
	fi

	local lines chars max ptype pmax shortL shortC medL cleaned truncated title dmenu_l
	local boost tier pr inf_body

	lines="$(count_lines "${out}")"
	chars="$(count_output_chars "${out}")"
	max="${MAX_LINES:-30}"

	if dtermnu_smart_output_active; then
		ptype="$(get_command_profile_type "${cmd}")"
		pmax="$(get_command_profile_max_lines "${cmd}")"
		[[ -n "${pmax}" ]] && max="${pmax}"
		shortL="${SMART_SHORT_MAX_LINES:-5}"
		shortC="${SMART_SHORT_MAX_CHARS:-300}"
		medL="${SMART_MEDIUM_MAX_LINES:-8}"

		# prefer_terminal: solo presentación de salida ya capturada (nunca re-ejecutar).
		if [[ "${ptype}" == prefer_terminal ]]; then
			dtermnu_render_output "${out}" "full" "" "" 0 ""
			return 0
		fi

		# prefer_dmenu: siempre dmenu truncado al tope visual; nunca terminal solo por volumen.
		if [[ "${ptype}" == prefer_dmenu ]]; then
			dtermnu_render_output "${out}" "compact" "$(dtermnu_result_prompt "${ec}")" "${max}" 0 ""
			return 0
		fi

		if dtermnu_smart_output_tiers_active; then
			tier="$(dtermnu_detect_output_tier "${out}" "${shortL}" "${shortC}" "${medL}")"
			if [[ "${lines}" -gt "${max}" ]] && [[ "${tier}" != "long" ]]; then
				tier=long
			fi
			pr="$(dtermnu_result_prompt "${ec}")"
			case "${tier}" in
				informative)
					inf_body="$(dtermnu_format_informative_lines "${out}")"
					dtermnu_render_output "${out}" "compact" "${pr}" "${medL}" 0 "${inf_body}"
					;;
				short)
					dtermnu_render_output "${out}" "normal" "${pr}" "${shortL}" 0 ""
					;;
				noisy)
					dtermnu_render_output "${out}" "truncated" "${pr}" "${medL}" 1 ""
					;;
				long | *)
					dtermnu_render_output "${out}" "full" "" "" 0 ""
					;;
			esac
			return 0
		fi

		boost=0
		if [[ "${SMART_BOOST_INFORMATIVE:-0}" == 1 ]] && dtermnu_output_is_informative "${out}"; then
			boost=1
		fi

		if [[ "${lines}" -gt "${max}" ]]; then
			if [[ "${boost}" == 1 ]]; then
				dtermnu_render_output "${out}" "compact" "$(dtermnu_result_prompt "${ec}")" "${medL}" 0 ""
				return 0
			fi
			dtermnu_render_output "${out}" "full" "" "" 0 ""
			return 0
		fi

		if [[ "${lines}" -le "${shortL}" ]] && [[ "${chars}" -le "${shortC}" ]]; then
			dtermnu_render_output "${out}" "normal" "$(dtermnu_result_prompt "${ec}")" "${shortL}" 0 ""
			return 0
		fi

		if [[ "${lines}" -le "${medL}" ]]; then
			dtermnu_render_output "${out}" "truncated" "$(dtermnu_result_prompt "${ec}")" "${medL}" 0 ""
			return 0
		fi

		if [[ "${boost}" == 1 ]]; then
			dtermnu_render_output "${out}" "compact" "$(dtermnu_result_prompt "${ec}")" "${medL}" 0 ""
			return 0
		fi

		dtermnu_render_output "${out}" "full" "" "" 0 ""
		return 0
	fi

	if [[ "${lines}" -gt "${max}" ]]; then
		dtermnu_render_output "${out}" "full" "" "" 0 ""
		return 0
	fi

	cleaned="$(printf '%s' "${out}" | strip_ansi_stream)"
	truncated="$(printf '%s\n' "${cleaned}" | head -n "${max}" || true)"
	title="$(t UI_DMENU_EXIT_PREFIX)${ec}"
	dmenu_l="${DMENU_LIST_LINES:-30}"
	[[ "${dmenu_l}" -lt 1 ]] && dmenu_l=30
	dtermnu_render_output "${out}" "normal" "${title}" "${dmenu_l}" 0 "${truncated}"
}
