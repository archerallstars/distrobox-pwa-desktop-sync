#!/bin/bash
# watch_browser_desktop.sh — rewrite Chromium/Brave PWA .desktop files from a
# Distrobox Desktop directory onto the host applications directory.
#
# Default trigger is the systemd .path unit (host inotify). The script only
# reads files and writes ~/.local/share/applications. It does not need the
# container to be running.
#
# Existing-file refresh (copy when rewritten content differs) is part of this
# template and is not live-tested on the author's machine.

set -euo pipefail

# =============================================================================
# CONFIGURATION
# =============================================================================

# Substring that must appear in the .desktop filename (brave, chromium, chrome).
BROWSER_NAME_SUBSTRING="${BROWSER_NAME_SUBSTRING:-brave}"

# Host .desktop for the browser itself. Never delete this as an "orphan".
BROWSER_DESKTOP_FILENAME="${BROWSER_DESKTOP_FILENAME:-brave-browser.desktop}"

# Host wrapper that goes through the Distrobox readiness gate, then the browser.
# Example: a one-line script that execs email-dbx-start /usr/bin/brave-browser ...
HOST_BROWSER_WRAPPER="${HOST_BROWSER_WRAPPER:-${HOME}/.local/bin/brave-with-video-accelerated}"

# Where the host desktop environment looks for user .desktop files.
HOST_APPLICATIONS_DIRECTORY="${HOST_APPLICATIONS_DIRECTORY:-${HOME}/.local/share/applications}"

# Host path of the container Desktop. Distrobox bind-mounts the box home.
# Custom --home example: ${HOME}/distrobox/email-dbx/Desktop
# Host-home box: ${HOME}/Desktop
CONTAINER_DESKTOP_DIRECTORY="${CONTAINER_DESKTOP_DIRECTORY:-${HOME}/distrobox/email-dbx/Desktop}"

# Suffix Distrobox export appends to Name=. Strip it so the host launcher is clean.
DISTROBOX_NAME_SUFFIX_MARKER="${DISTROBOX_NAME_SUFFIX_MARKER:- (}"

# =============================================================================
# REWRITE ONE DESKTOP FILE
# =============================================================================

# rewrite_desktop_file_to_temporary
# Read one container .desktop file, rewrite Exec=/Name=/StartupWMClass=, write
# a temporary file. Prints the temporary path. Caller must remove it.
rewrite_desktop_file_to_temporary() {
	local source_desktop_file="$1"
	local temporary_desktop_file
	local icon_value=""
	local source_line=""
	local rewritten_line=""
	local exec_value=""
	local exec_argument_suffix=""
	local current_startup_wm_class=""

	if [[ ! -f "${source_desktop_file}" ]]; then
		return 1 # missing source; caller skips this file
	else
		:
	fi

	temporary_desktop_file="$(mktemp)"

	while IFS= read -r source_line; do
		if [[ "${source_line}" =~ ^Icon= ]]; then
			icon_value="${source_line#Icon=}"
		else
			:
		fi
	done <"${source_desktop_file}"

	while IFS= read -r source_line; do
		rewritten_line="${source_line}"
		if [[ "${source_line}" =~ ^Name= ]]; then
			if [[ "${source_line}" == *"${DISTROBOX_NAME_SUFFIX_MARKER}"* ]]; then
				rewritten_line="${source_line%% (*}"
			else
				:
			fi
		elif [[ "${source_line}" =~ ^Exec= ]]; then
			exec_value="${source_line#Exec=}"
			if [[ "${exec_value}" == *" --"* ]]; then
				exec_argument_suffix="${exec_value#* --}"
				rewritten_line="Exec=${HOST_BROWSER_WRAPPER} --${exec_argument_suffix}"
			else
				rewritten_line="Exec=${HOST_BROWSER_WRAPPER}"
			fi
		elif [[ "${source_line}" =~ ^StartupWMClass= ]] && [[ -n "${icon_value}" ]]; then
			current_startup_wm_class="${source_line#StartupWMClass=}"
			if [[ "${current_startup_wm_class}" != "${icon_value}" ]]; then
				rewritten_line="StartupWMClass=${icon_value}"
			else
				:
			fi
		else
			:
		fi
		printf '%s\n' "${rewritten_line}" >>"${temporary_desktop_file}"
	done <"${source_desktop_file}"

	printf '%s\n' "${temporary_desktop_file}" # path of the rewritten temporary file
}

# install_rewritten_desktop_file_if_changed
# Copy the rewritten file onto the host when the host copy is missing or differs.
install_rewritten_desktop_file_if_changed() {
	local source_desktop_file="$1"
	local host_desktop_file="${HOST_APPLICATIONS_DIRECTORY}/$(basename "${source_desktop_file}")"
	local temporary_desktop_file=""

	temporary_desktop_file="$(rewrite_desktop_file_to_temporary "${source_desktop_file}")" || return 0 # skip when rewrite produced no file

	mkdir -p "${HOST_APPLICATIONS_DIRECTORY}"
	if [[ ! -f "${host_desktop_file}" ]] || ! cmp -s "${temporary_desktop_file}" "${host_desktop_file}"; then
		cp "${temporary_desktop_file}" "${host_desktop_file}"
	else
		:
	fi
	rm -f "${temporary_desktop_file}"
}

# remove_orphaned_host_desktop_files
# Delete host copies whose matching file is gone from the container Desktop.
# Keep BROWSER_DESKTOP_FILENAME.
remove_orphaned_host_desktop_files() {
	local host_desktop_file=""
	local desktop_basename=""
	local container_desktop_file=""

	find "${HOST_APPLICATIONS_DIRECTORY}" -name "*${BROWSER_NAME_SUBSTRING}*.desktop" 2>/dev/null | while read -r host_desktop_file; do
		desktop_basename="$(basename "${host_desktop_file}")"
		if [[ "${desktop_basename}" == "${BROWSER_DESKTOP_FILENAME}" ]]; then
			continue
		else
			container_desktop_file="${CONTAINER_DESKTOP_DIRECTORY}/${desktop_basename}"
			if [[ ! -f "${container_desktop_file}" ]]; then
				rm -f "${host_desktop_file}"
			else
				:
			fi
		fi
	done
}

# =============================================================================
# MAIN
# =============================================================================

if [[ ! -d "${CONTAINER_DESKTOP_DIRECTORY}" ]]; then
	exit 0 # Desktop path missing; nothing to copy
else
	:
fi

find "${CONTAINER_DESKTOP_DIRECTORY}" -name "*${BROWSER_NAME_SUBSTRING}*.desktop" 2>/dev/null | while read -r source_desktop_file; do
	install_rewritten_desktop_file_if_changed "${source_desktop_file}"
done

remove_orphaned_host_desktop_files
