#!/usr/bin/env bash
# SessionEnd: preserve the transcript so /reflect has a basis later.
# Copies the current transcript into the project-local fable-conductor dir.

input="$(cat)"
transcript="$(printf '%s' "$input" | jq -r '.transcript_path // empty')"
[ -z "$transcript" ] && exit 0
[ -f "$transcript" ] || exit 0

dest_dir=".claude/fable-conductor/transcripts"
mkdir -p "$dest_dir" 2>/dev/null || exit 0

session_id="$(printf '%s' "$input" | jq -r '.session_id // "session"')"
cp "$transcript" "$dest_dir/${session_id}.jsonl" 2>/dev/null || true

exit 0
