#!/usr/bin/env bash

notify_warning() {
	local msg="${1:-warning}"
	if command -v notify-send &>/dev/null; then
		notify-send -a dtermnu "$(t UI_APP_NAME)" "$msg"
	else
		printf 'dtermnu: %s\n' "$msg" >&2
	fi
}

notify_blocked() {
	local msg="${1:-blocked}"
	if command -v notify-send &>/dev/null; then
		notify-send -u critical -a dtermnu "$(t UI_BLOCKED_TITLE)" "$msg"
	else
		printf 'dtermnu (bloqueado): %s\n' "$msg" >&2
	fi
}
