#!/usr/bin/env bash
# PreToolUse guard: block Write/Edit on protected paths.
# Reads a gitignore-style path list (project-local override preferred, else plugin default).
# Exit 2 blocks the tool call and sends the stderr message back to Claude as feedback.

# Read the target path from the PreToolUse JSON on stdin.
input="$(cat)"
target="$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')"
[ -z "$target" ] && exit 0

# Prefer the project-local list, fall back to the plugin default.
paths_file=".claude/fable-conductor/guarded-paths.txt"
[ -f "$paths_file" ] || paths_file="${CLAUDE_PLUGIN_ROOT}/guarded-paths.txt"
[ -f "$paths_file" ] || exit 0

# Normalize backslashes to forward slashes for matching (Windows paths).
norm_target="${target//\\//}"

while IFS= read -r pattern || [ -n "$pattern" ]; do
  # Trim whitespace.
  pattern="${pattern#"${pattern%%[![:space:]]*}"}"
  pattern="${pattern%"${pattern##*[![:space:]]}"}"
  [ -z "$pattern" ] && continue
  case "$pattern" in \#*) continue ;; esac      # skip comments
  # shellcheck disable=SC2254
  case "$norm_target" in
    $pattern|*/$pattern)
      echo "Protected path blocked by fable-conductor: $target (matched: $pattern)" >&2
      exit 2
      ;;
  esac
done < "$paths_file"

exit 0
