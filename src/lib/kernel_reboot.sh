#!/bin/bash

# kernel_reboot.sh: Check if there's a pending kernel update requiring a reboot to be applied
# https://github.com/Antiz96/arch-update
# SPDX-License-Identifier: GPL-3.0-or-later

kernel_file="/usr/lib/modules/$(uname -r)/vmlinuz"

if ! [ -f "${kernel_file}" ]; then
	main_msg "$(eval_gettext "Reboot required:\nThere's a pending kernel update on your system requiring a reboot to be applied\n")"
	ask_msg "$(eval_gettext "select 0 to reboot, 1 to shutdown or press \"enter\" to skip")"

	# shellcheck disable=SC2154
	case "${answer}" in
		"$(eval_gettext "0")")
			# shellcheck disable=SC2034
			kernel_reboot="true"

			echo

			# shellcheck disable=SC2034
			for sec in {5..1}; do
				# shellcheck disable=SC2154
				tput civis ; echo -ne "${blue}==>${color_off}${bold} $(eval_gettext "Rebooting in \${sec}...\r")${color_off}"
				sleep 1
			done

			if ! systemctl reboot; then
				echo
				error_msg "$(eval_gettext "An error has occurred during the reboot process\nThe reboot has been aborted\n")" && quit_msg
				exit 6
			else
				exit 0
			fi
		;;
		
		"$(eval_gettext "1")")
			# shellcheck disable=SC2034
			kernel_shutdown="true"

			echo

			# shellcheck disable=SC2034
			for sec in {5..1}; do
				# shellcheck disable=SC2154
				tput civis ; echo -ne "${blue}==>${color_off}${bold} $(eval_gettext "Shutdown in \${sec}...\r")${color_off}"
				sleep 1
			done
			
			if ! systemctl poweroff; then
				echo
				error_msg "$(eval_gettext "An error has occurred during the shutdown process\nThe shutdown has been aborted\n")" && quit_msg
				exit 6
			else
				exit 0
			fi
		;;
		*)
			echo
			warning_msg "$(eval_gettext "The reboot hasn't been performed\nPlease, consider rebooting to finalize the pending kernel update\n")"
		;;
	esac
else
	info_msg "$(eval_gettext "No pending kernel update found\n")"
fi
