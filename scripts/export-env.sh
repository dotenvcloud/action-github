#!/usr/bin/env bash
# Exports the variables in a .env file (as written by `dotenv pull --format=env`)
# to $GITHUB_ENV, masking every value.
set -euo pipefail

env_file="$1"

echo "Exporting variables to GitHub environment..."

while IFS= read -r line; do
  if [[ -z "$line" ]] || [[ "$line" =~ ^[[:space:]]*# ]]; then
    continue
  fi

  if [[ "$line" =~ ^[[:alnum:]_]+= ]]; then
    key="${line%%=*}"
    value="${line#*=}"

    if [[ "$value" == \"*\" ]]; then
      value="${value:1:${#value}-2}"
      value="${value//\\\\/$'\x01'}"
      value="${value//\\\"/\"}"
      value="${value//\\n/$'\n'}"
      value="${value//\\r/$'\r'}"
      value="${value//\\t/$'\t'}"
      value="${value//$'\x01'/\\}"
    fi

    while IFS= read -r part; do
      [[ -n "$part" ]] && echo "::add-mask::$part"
    done <<< "$value"

    delimiter="DOTENV_$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')"
    {
      echo "$key<<$delimiter"
      printf '%s\n' "$value"
      echo "$delimiter"
    } >> "$GITHUB_ENV"

    echo "✅ Exported: $key"
  fi
done < "$env_file"
