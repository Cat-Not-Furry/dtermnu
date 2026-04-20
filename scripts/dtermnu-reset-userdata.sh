#!/usr/bin/env bash
# Quita datos de usuario de dtermnu (no el código del repo) para volver a
# probar first run y configuración limpia. Por defecto: ~/.config/dtermnu

set -euo pipefail

DIR="${DTERMNU_CONFIG_DIR:-${HOME}/.config/dtermnu}"

usage() {
	printf 'Uso: %s [-y] [-n]\n' "$(basename "$0")" >&2
	printf '  -y  no pedir confirmación\n' >&2
	printf '  -n  solo listar lo que se borraría (dry-run)\n' >&2
	printf '  DTERMNU_CONFIG_DIR  directorio alternativo\n' >&2
	exit 1
}

YES=0
DRY=0
while getopts hyn opt; do
	case "${opt}" in
		h) usage ;;
		y) YES=1 ;;
		n) DRY=1 ;;
		*) usage ;;
	esac
done

KNOWN=(
	"${DIR}/.initialized"
	"${DIR}/config.conf"
	"${DIR}/stats.conf"
)

existing=()
for f in "${KNOWN[@]}"; do
	if [[ -e "${f}" ]]; then
		existing+=("${f}")
	fi
done

if [[ ! -d "${DIR}" ]] && [[ ${#existing[@]} -eq 0 ]]; then
	printf 'No existe %s ni archivos conocidos (nada que borrar).\n' "${DIR}"
	exit 0
fi

if [[ ${#existing[@]} -eq 0 ]]; then
	printf 'En %s no hay archivos conocidos de dtermnu (.initialized, config.conf, stats.conf).\n' "${DIR}"
	exit 0
fi

printf 'Directorio dtermnu: %s\n' "${DIR}"
printf 'Archivos a eliminar:\n'
printf '  %s\n' "${existing[@]}"

if [[ "${DRY}" -eq 1 ]]; then
	printf '(dry-run: no se borró nada)\n'
	exit 0
fi

if [[ "${YES}" -ne 1 ]]; then
	read -r -p "¿Continuar? [s/N] " ans || true
	case "${ans,,}" in
		s|si|y|yes) ;;
		*) printf 'Cancelado.\n'; exit 1 ;;
	esac
fi

for f in "${existing[@]}"; do
	rm -f -- "${f}"
	printf 'Eliminado: %s\n' "${f}"
done

if [[ -d "${DIR}" ]]; then
	if rmdir "${DIR}" 2>/dev/null; then
		printf 'Directorio vacío eliminado: %s\n' "${DIR}"
	else
		printf 'Directorio conservado (puede haber otros archivos): %s\n' "${DIR}"
	fi
fi

printf 'Listo. La próxima ejecución de dtermnu tratará como primera vez (first run).\n'
