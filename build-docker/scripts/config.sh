#!/bin/bash

# --- Input Arguments ---
GATEWAY_GQL_URL="$2"
USERNAME="$3"
PASSWORD="$4"
LOGIN_URL="$5"

# --- Constants ---
REALM="sabay"
TOKEN_ENDPOINT="$LOGIN_URL/realms/$REALM/protocol/openid-connect/token"

# --- Helpers for Colored Output ---
# success() { echo -e "✅ \033[1;32m$1\033[0m"; }
error()   { echo -e "❌ \033[1;31m$1\033[0m"; }

# --- Request Access Token ---
get_access_token() {
  local body="client_id=mysabay_user&grant_type=password&username=$USERNAME&password=$PASSWORD&scope=openid"

  local response=$(curl -s -X POST "$TOKEN_ENDPOINT" \
    -H "Content-Type: application/x-www-form-urlencoded" \
    -d "$body")

  local token=$(echo "$response" | node -p "JSON.parse(require('fs').readFileSync(0)).access_token")

  if [[ -z "$token" || "$token" == "null" ]]; then
    error "Failed to retrieve access token"
    echo "$response" | node -p "JSON.stringify(JSON.parse(require('fs').readFileSync(0)), null, 2)"
    exit 1
  fi

  echo "$token"
}

# --- Decode JWT and extract mysabay_user_id ---
decode_jwt_payload() {
  local jwt="$1"
  local payload=$(echo "$jwt" | cut -d '.' -f2)

  # Add padding to base64 string
  local padded=$(printf "%s%s" "$payload" "$(printf '=%.0s' $(seq 1 $(( (4 - ${#payload} % 4) % 4 ))))")
  local base64_str=$(echo "$padded" | tr '_-' '/+')

  local decoded=$(echo "$base64_str" | base64 -d 2>/dev/null)
  local mysabay_user_id=$(echo "$decoded" | node -p "JSON.parse(require('fs').readFileSync(0)).mysabay_user_id")

  echo "$mysabay_user_id"
}

# --- Perform GraphQL Request ---
graphql_request() {
  local query="$1"
  curl -s -X POST "$GATEWAY_GQL_URL" \
    -H "Content-Type: application/json" \
    -H "service-code: mysabay_user" \
    -H "Authorization: Bearer $TOKEN" \
    -d "$query"
}

# --- Main Execution ---
TOKEN=$(get_access_token)
MYSABAY_USER_ID=$(decode_jwt_payload "$TOKEN")

# success "MYSABAY_USER_ID: $MYSABAY_USER_ID"
