#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  echo "Usage: log-archive <log-directory> [archive-directory]"
  exit 1
fi

LOG_DIR="$1"
if [[ ! -d "$LOG_DIR" ]]; then
  echo "Error: '$LOG_DIR' is not a valid directory."
  exit 1
fi

if [[ $# -eq 2 ]]; then
  ARCHIVE_DIR="$2"
else
  ARCHIVE_DIR="$PWD/archives"
fi

if ! mkdir -p "$ARCHIVE_DIR"; then
  echo "Error: cannot create archive directory '$ARCHIVE_DIR'. Try a writable path or use sudo."
  exit 1
fi

LOG_DIR_ABS="$(cd "$LOG_DIR" && pwd)"
ARCHIVE_DIR_ABS="$(cd "$ARCHIVE_DIR" && pwd)"

TS="$(date +%Y%m%d_%H%M%S)"
ARCHIVE_NAME="logs_archive_${TS}.tar.gz"
ARCHIVE_PATH="$ARCHIVE_DIR_ABS/$ARCHIVE_NAME"

# If archive dir is inside log dir, exclude it from the tar to avoid recursion.
TAR_EXCLUDE_ARGS=()
if [[ "$ARCHIVE_DIR_ABS" == "$LOG_DIR_ABS"/* ]]; then
  REL_ARCHIVE_DIR="${ARCHIVE_DIR_ABS#"$LOG_DIR_ABS"/}"
  TAR_EXCLUDE_ARGS+=(--exclude="./$REL_ARCHIVE_DIR")
fi

TAR_STDERR_FILE="$(mktemp)"
TAR_RC=0
if tar "${TAR_EXCLUDE_ARGS[@]}" -czf "$ARCHIVE_PATH" -C "$LOG_DIR_ABS" . 2>"$TAR_STDERR_FILE"; then
  TAR_RC=0
else
  TAR_RC=$?
fi

if [[ $TAR_RC -ne 0 ]]; then
  # /var/log is live; these warnings can happen during rotation and are safe to ignore.
  BENIGN_TAR_WARNINGS='file changed as we read it|File removed before we read it|Exiting with failure status due to previous errors'
  if [[ ! -s "$TAR_STDERR_FILE" ]] || grep -E -v "$BENIGN_TAR_WARNINGS" "$TAR_STDERR_FILE" | grep -q .; then
    echo "Error: failed to archive '$LOG_DIR_ABS'."
    echo "Hint: for system logs, run with sudo."
    echo "Example: sudo log-archive /var/log \"$ARCHIVE_DIR_ABS\""
    if [[ -s "$TAR_STDERR_FILE" ]]; then
      cat "$TAR_STDERR_FILE"
    fi
    rm -f "$TAR_STDERR_FILE"
    exit 1
  fi
  echo "Notice: archive completed with live-log change warnings."
fi

rm -f "$TAR_STDERR_FILE"

echo "$(date '+%Y-%m-%d %H:%M:%S') | $ARCHIVE_PATH" >> "$ARCHIVE_DIR_ABS/archive_history.log"
echo "Archive created: $ARCHIVE_PATH"
