#!/usr/bin/env bash
# Validates the action inputs passed as INPUT_* environment variables.
set -euo pipefail

fail() {
  echo "❌ Error: $1"
  exit 1
}

validate_name() {
  local name="$1" field="$2"
  [[ -z "$name" ]] && return 0
  [[ ${#name} -le 100 ]] || fail "$field name is too long (max 100 characters)"
  [[ "$name" =~ ^[a-zA-Z0-9._-]+$ ]] || fail "$field name contains invalid characters (allowed: letters, numbers, dash, underscore, dot)"
  [[ "$name" != *..* ]] || fail "$field name contains invalid path characters"
}

[[ -n "$INPUT_ORGANIZATION" ]] || fail "organization is required (the organization ID shown in the dashboard)"
[[ -n "$INPUT_PROJECT" ]] || fail "project is required"

validate_name "$INPUT_PROJECT" "Project"
validate_name "$INPUT_TARGET" "Target"
validate_name "$INPUT_ENVIRONMENT" "Environment"
validate_name "$INPUT_ORGANIZATION" "Organization"

[[ "$INPUT_FORMAT" =~ ^(env|json|yaml|shell|dockerfile)$ ]] || fail "Invalid format (allowed: env, json, yaml, shell, dockerfile)"
[[ "$INPUT_OUTPUT_FILE" =~ ^[a-zA-Z0-9._/-]+$ && "$INPUT_OUTPUT_FILE" != *..* && "$INPUT_OUTPUT_FILE" != /* ]] || fail "output-file must be a relative path of letters, numbers, dot, dash, underscore and slash"
[[ "$INPUT_CLI_VERSION" =~ ^(latest|nightly|[0-9]+(\.[0-9]+){0,2})$ ]] || fail "cli-version must be latest, nightly or a version number"
[[ -z "$INPUT_API_URL" || "$INPUT_API_URL" =~ ^https?://[a-zA-Z0-9.:-]+(/[a-zA-Z0-9._/-]*)?$ ]] || fail "api-url must be an http(s) URL"

echo "✅ Input validation passed"
