#!/usr/bin/env bash
# Exports the variables in a .env file (as written by `dotenv pull --format=env`)
# to $GITHUB_ENV, masking every value.
set -euo pipefail

env_file="$1"

# Names that would change how later steps, shells, interpreters or the runner
# behave, in any letter case (Windows environment names are case-insensitive).
is_reserved() {
  case "$(printf '%s' "$1" | tr '[:lower:]' '[:upper:]')" in
    PATH | IFS | ENV | BASH_ENV | BASHOPTS | SHELLOPTS | PS4 | PROMPT_COMMAND | NODE_OPTIONS | \
      PYTHONPATH | PYTHONSTARTUP | PERL5OPT | PERL5LIB | RUBYOPT | RUBYLIB | \
      JAVA_TOOL_OPTIONS | _JAVA_OPTIONS | GIT_SSH | GIT_SSH_COMMAND) return 0 ;;
    LD_* | DYLD_* | GITHUB_* | RUNNER_* | ACTIONS_* | INPUT_*) return 0 ;;
  esac
  return 1
}

echo "Exporting variables to GitHub environment..."

while IFS= read -r line; do
  if [[ -z "$line" ]] || [[ "$line" =~ ^[[:space:]]*# ]]; then
    continue
  fi

  if [[ "$line" =~ ^[[:alnum:]_]+= ]]; then
    key="${line%%=*}"
    value="${line#*=}"

    if is_reserved "$key"; then
      echo "::warning::Skipped reserved variable: $key"
      continue
    fi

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
