#!/usr/bin/env bash
# Connect MarkDShare to the user's account, so shared documents are saved there.
#
#   login.sh            start: opens the browser and waits for approval
#   login.sh --wait     keep waiting for a sign-in that was already started
#   login.sh --status   show which account is connected
#   login.sh --logout   disconnect
set -euo pipefail

api="${MARKDSHARE_API:-https://api.markdshare.com}"
dir="${XDG_CONFIG_HOME:-$HOME/.config}/markdshare"
token_file="$dir/token"
pending_file="$dir/pending"
wait_seconds="${MARKDSHARE_WAIT:-90}"

# request METHOD PATH [TOKEN] [JSON]  ->  sets $code and $body
# Secrets go through stdin, so they never show up in the list of processes.
request() {
  local out
  out=$(
    {
      printf 'header = "Content-Type: application/json"\n'
      [ -z "${3:-}" ] || printf 'header = "Authorization: Bearer %s"\n' "$3"
      [ -z "${4:-}" ] || printf 'data = "%s"\n' "$(printf '%s' "$4" | sed 's/["\\]/\\&/g')"
    } | curl -sS -m 20 -K - -X "$1" -w '\n%{http_code}' "$api/api$2"
  ) || { echo "Can't reach MarkDShare. Check the internet connection and try again." >&2; exit 1; }
  code="${out##*$'\n'}"
  body="${out%$'\n'*}"
}

# field a.b.c  ->  reads one value from $body
field() {
  printf '%s' "$body" | python3 -c '
import json, sys
try:
    v = json.load(sys.stdin)
    for k in sys.argv[1].split("."):
        v = v[k]
    print(v)
except Exception:
    print("")' "$1"
}

save() { # save FILE VALUE, readable only by this user
  mkdir -p "$dir" && chmod 700 "$dir"
  (umask 077 && printf '%s' "$2" > "$1")
}

show_status() {
  if [ -n "${MARKDSHARE_TOKEN:-}" ]; then
    token="$MARKDSHARE_TOKEN"
  elif [ -s "$token_file" ]; then
    token=$(cat "$token_file")
  else
    echo "Not logged in. Links are shared without an account and expire after 7 days."
    return 0
  fi
  request GET /auth/me "$token"
  case "$code" in
    200) echo "Logged in to MarkDShare as $(field data.email) ($(field data.plan) plan)." ;;
    401) echo "The saved login no longer works. Run login.sh to log in again."; return 1 ;;
    *)   echo "MarkDShare had a problem (error $code). Try again shortly." >&2; return 1 ;;
  esac
}

wait_for_approval() {
  [ -s "$pending_file" ] || { echo "No login in progress. Run login.sh to start." >&2; exit 1; }
  local secret deadline
  secret=$(cat "$pending_file")
  deadline=$((SECONDS + wait_seconds))
  while [ "$SECONDS" -lt "$deadline" ]; do
    request POST /connect/finish "" "{\"secret\":\"$secret\"}"
    case "$code" in
      200)
        save "$token_file" "$(field data.token)"
        rm -f "$pending_file"
        show_status
        return 0 ;;
      410)
        rm -f "$pending_file"
        echo "The login code expired. Run login.sh to start again." >&2
        exit 1 ;;
    esac
    # 202 means nobody has pressed Connect yet; anything else is worth a retry
    sleep 4
  done
  echo "Still waiting. Once the user has pressed Connect, run: login.sh --wait"
}

case "${1:-}" in
  "")
    request POST /connect
    [ "$code" = 200 ] || { echo "Couldn't start the login: $(field message) (error $code)" >&2; exit 1; }
    save "$pending_file" "$(field data.secret)"
    url=$(field data.url)
    echo "Open this page and press Connect: $url"
    echo "Check that it shows this code: $(field data.code)"
    if [ -z "${MARKDSHARE_NO_BROWSER:-}" ]; then
      case "$url" in
        https://*|http://localhost*)
          if command -v open >/dev/null; then open "$url" || true
          elif command -v xdg-open >/dev/null; then xdg-open "$url" >/dev/null 2>&1 || true
          fi ;;
      esac
    fi
    wait_for_approval ;;
  --wait) wait_for_approval ;;
  --status) show_status ;;
  --logout)
    if [ -s "$token_file" ]; then
      request DELETE /user/tokens/current "$(cat "$token_file")"
      # 401: it was already removed on the website
      [ "$code" = 200 ] || [ "$code" = 401 ] || { echo "Couldn't log out (error $code). Try again." >&2; exit 1; }
    fi
    rm -f "$token_file" "$pending_file"
    echo "Logged out of MarkDShare on this computer." ;;
  *) echo "usage: login.sh [--wait | --status | --logout]" >&2; exit 2 ;;
esac
