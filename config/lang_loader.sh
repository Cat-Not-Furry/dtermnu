#!/usr/bin/env bash

# Resuelve código de idioma (es|en) desde LANG o LANG_OVERRIDE.
detect_language() {
	local lang="${LANG:-en_US.UTF-8}"
	case "${lang}" in
		es_* | es.*) printf 'es' ;;
		en_* | en.*) printf 'en' ;;
		*) printf 'en' ;;
	esac
}

t() {
	local key="$1"
	local val
	val="${!key-}"
	if [[ -z "${val}" ]]; then
		printf '%s' "${key}"
	else
		printf '%s' "${val}"
	fi
}

load_language() {
	local lang_code
	if [[ -n "${LANG_OVERRIDE:-}" ]]; then
		lang_code="${LANG_OVERRIDE}"
	else
		lang_code="$(detect_language)"
	fi
	case "${lang_code}" in
		es) ;;
		en) ;;
		*) lang_code="en" ;;
	esac
	if [[ -z "${DTERMNU_ROOT}" ]]; then
		printf 'dtermnu: DTERMNU_ROOT vacío, no se puede cargar idioma.\n' >&2
		return 1
	fi
	local f
	f="${DTERMNU_ROOT}/lang/${lang_code}.sh"
	[[ -f "${f}" ]] || f="${DTERMNU_ROOT}/lang/en.sh"
	# shellcheck source=lang/en.sh
	source "${f}"
}
