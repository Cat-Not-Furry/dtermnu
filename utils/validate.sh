#!/usr/bin/env bash

validate_command() {
	local cmd="$1"
	if [[ "$cmd" =~ (^|[[:space:]])sudo([[:space:]]|$) ]]; then
		notify_blocked "$(t ERR_SUDO_BLOCKED)"
		return 1
	fi
	if [[ "$cmd" =~ (^|[[:space:]])(rm|mv|cp)([[:space:]]|$) ]]; then
		notify_warning "$(t WARN_DESTRUCTIVE_CMD)"
	fi
	return 0
}
