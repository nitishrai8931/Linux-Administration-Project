#!/usr/bin/env bash

set -o nounset
set -o pipefail

readonly SCRIPT_NAME="${0##*/}"

usage() {
  cat <<USAGE
Linux Administration Toolkit

Usage:
  ${SCRIPT_NAME} health
  ${SCRIPT_NAME} users
  ${SCRIPT_NAME} services
  ${SCRIPT_NAME} disk
  ${SCRIPT_NAME} backup SOURCE [DESTINATION]
  ${SCRIPT_NAME} help

Commands:
  health                  Show a read-only host health summary.
  users                   List accounts from the system account database.
  services                Show failed systemd units, when systemd is available.
  disk                    Show mounted filesystem usage.
  backup SOURCE [DEST]    Archive SOURCE into DEST (default: ./backups).
USAGE
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

health_report() {
  printf 'Linux host health report\n'
  printf '%s\n' '========================'
  printf 'Hostname: %s\n' "$(hostname 2>/dev/null || printf 'unknown')"
  printf 'Kernel:   %s\n' "$(uname -sr 2>/dev/null || printf 'unknown')"
  printf 'Time:     %s\n' "$(date -Is 2>/dev/null || date)"
  printf 'Uptime:   '
  if command_exists uptime; then
    uptime -p 2>/dev/null || uptime
  else
    printf 'unavailable\n'
  fi

  if command_exists nproc; then
    printf 'CPUs:     %s\n' "$(nproc)"
  fi

  if command_exists free; then
    printf '\nMemory:\n'
    free -h
  else
    printf '\nMemory:   free command unavailable\n'
  fi

  printf '\nFilesystem usage:\n'
  df -hT
}

list_users() {
  if ! command_exists getent; then
    printf 'Error: getent is required for this command.\n' >&2
    return 1
  fi
  printf 'Accounts from getent passwd (name, UID, home, shell)\n'
  getent passwd | awk -F: '{ printf "%-24s %-8s %-32s %s\n", $1, $3, $6, $7 }'
}

failed_services() {
  if ! command_exists systemctl; then
    printf 'systemctl is unavailable; this system may not use systemd.\n'
    return 0
  fi
  if ! systemctl is-system-running >/dev/null 2>&1 && [[ ! -d /run/systemd/system ]]; then
    printf 'systemd does not appear to be running.\n'
    return 0
  fi
  printf 'Failed systemd units (an empty list means none were reported):\n'
  systemctl --failed --no-legend --plain --no-pager || {
    printf 'Unable to query systemd units with the current permissions.\n' >&2
    return 1
  }
}

disk_report() {
  df -hT
}

backup_directory() {
  local source_path="$1"
  local destination_path="${2:-./backups}"
  local source_parent source_name timestamp archive_path

  if ! command_exists tar; then
    printf 'Error: tar is required for backups.\n' >&2
    return 1
  fi
  if [[ ! -d "$source_path" ]]; then
    printf 'Error: source must be an existing directory: %s\n' "$source_path" >&2
    return 1
  fi
  if [[ -L "$source_path" ]]; then
    printf 'Error: source must not be a symbolic link.\n' >&2
    return 1
  fi
  if ! mkdir -p -- "$destination_path"; then
    printf 'Error: cannot create destination directory: %s\n' "$destination_path" >&2
    return 1
  fi

  source_parent="$(cd -- "$(dirname -- "$source_path")" && pwd -P)" || return 1
  source_name="$(basename -- "$source_path")"
  timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
  archive_path="${destination_path%/}/${source_name}-${timestamp}.tar.gz"

  if [[ -e "$archive_path" ]]; then
    printf 'Error: refusing to overwrite existing archive: %s\n' "$archive_path" >&2
    return 1
  fi
  if tar -czf "$archive_path" -C "$source_parent" -- "$source_name"; then
    printf 'Created archive: %s\n' "$archive_path"
  else
    rm -f -- "$archive_path"
    printf 'Error: backup failed; incomplete archive removed.\n' >&2
    return 1
  fi
}

main() {
  local action="${1:-help}"
  case "$action" in
    health)
      health_report
      ;;
    users)
      list_users
      ;;
    services)
      failed_services
      ;;
    disk)
      disk_report
      ;;
    backup)
      if [[ "$#" -lt 2 || "$#" -gt 3 ]]; then
        usage >&2
        return 2
      fi
      backup_directory "$2" "${3:-./backups}"
      ;;
    help|-h|--help)
      usage
      ;;
    *)
      printf 'Unknown command: %s\n\n' "$action" >&2
      usage >&2
      return 2
      ;;
  esac
}

main "$@"

