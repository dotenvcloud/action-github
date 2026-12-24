#!/usr/bin/env bash
# Runs scripts/validate-inputs.sh against valid and invalid inputs and checks
# the exit status and message of each case.
set -uo pipefail

script="$(dirname "$0")/../scripts/validate-inputs.sh"
failures=0

valid=(
  INPUT_PROJECT=app INPUT_TARGET=production INPUT_ENVIRONMENT=api
  INPUT_ORGANIZATION=01JTESTORGANIZATION0000000 INPUT_FORMAT=env INPUT_OUTPUT_FILE=.env
  INPUT_CLI_VERSION=latest INPUT_API_URL=
)

check() {
  local expected="$1"
  shift
  local output status
  output="$(env -i PATH="$PATH" "${valid[@]}" "$@" bash "$script" 2>&1)"
  status=$?
  if [[ -z "$expected" ]]; then
    if [[ $status -ne 0 ]]; then
      echo "❌ expected success for: $* (got: $output)"
      failures=$((failures + 1))
    fi
  elif [[ $status -eq 0 || "$output" != *"$expected"* ]]; then
    echo "❌ expected '$expected' for: $* (status $status, got: $output)"
    failures=$((failures + 1))
  fi
}

check ""
check "" INPUT_API_URL=https://api.example.test/v1
check "organization is required" INPUT_ORGANIZATION=
check "project is required" INPUT_PROJECT=
check "Project name contains invalid characters" 'INPUT_PROJECT=a;b'
check "Project name contains invalid characters" 'INPUT_PROJECT=invalid/../../path'
# shellcheck disable=SC2016
check "Target name contains invalid characters" 'INPUT_TARGET=$(id)'
check "Environment name is too long" "INPUT_ENVIRONMENT=$(printf 'a%.0s' {1..101})"
check "Project name contains invalid path characters" INPUT_PROJECT=a..b
check "Invalid format" INPUT_FORMAT=xml
check "output-file must be a relative path" INPUT_OUTPUT_FILE=/etc/passwd
check "output-file must be a relative path" INPUT_OUTPUT_FILE=../.env
check "cli-version must be latest, nightly or a version number" 'INPUT_CLI_VERSION=1.2; id'
check "api-url must be an http(s) URL" 'INPUT_API_URL=ftp://example.test'

if [[ $failures -gt 0 ]]; then
  echo "❌ $failures validation case(s) failed"
  exit 1
fi
echo "✅ All validation cases passed"
