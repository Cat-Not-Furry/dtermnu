#!/usr/bin/env bash

# Normaliza la línea de comando (trim extremos).
normalize_command_input() {
	local s="${1-}"
	s="$(printf '%s' "${s}" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
	printf '%s' "${s}"
}
