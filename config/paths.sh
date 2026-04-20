#!/usr/bin/env bash
# Rutas y constantes globales (una sola fuente de verdad).

# Raíz del repo (asignada en dtermnu antes de sourcear este archivo).
DTERMNU_ROOT="${_DTERMNU_ROOT:-}"

DTERMNU_CONFIG_DIR="${DTERMNU_CONFIG_DIR:-${HOME}/.config/dtermnu}"
readonly DTERMNU_CONFIG_DIR

DTERMNU_CONFIG_FILE="${DTERMNU_CONFIG_DIR}/config.conf"
DTERMNU_COMMANDS_CONF="${DTERMNU_COMMANDS_CONF:-${DTERMNU_CONFIG_DIR}/commands.conf}"
DTERMNU_STATS_FILE="${DTERMNU_CONFIG_DIR}/stats.conf"
DTERMNU_COMMAND_USAGE_FILE="${DTERMNU_COMMAND_USAGE_FILE:-${DTERMNU_CONFIG_DIR}/command_usage.conf}"
DTERMNU_INITIALIZED_FILE="${DTERMNU_CONFIG_DIR}/.initialized"

DTERMNU_CACHE_DIR="${DTERMNU_CACHE_DIR:-${HOME}/.cache/dtermnu}"
DTERMNU_LOG_DIR="${DTERMNU_LOG_DIR:-${DTERMNU_CACHE_DIR}/logs}"
DTERMNU_AUTOCOMPLETE_CACHE_DIR="${DTERMNU_AUTOCOMPLETE_CACHE_DIR:-${DTERMNU_CACHE_DIR}/autocomplete}"
DTERMNU_LOG_FILE="${DTERMNU_LOG_FILE:-${DTERMNU_LOG_DIR}/dtermnu.log}"

DTERMNU_DEBUG="${DTERMNU_DEBUG:-0}"

dtermnu_debug() {
	if [[ "${DTERMNU_DEBUG}" == 1 ]]; then
		printf 'dtermnu[debug]: %s\n' "$*" >&2
	fi
}
