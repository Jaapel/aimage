#!/usr/bin/env bash
set -euo pipefail

export_aws_profile="${1:-bedrock}"
output_credentials_file="${2:-$HOME/.aws.sandbox}"

# Export credentials as JSON
credentials=$(aws configure export-credentials \
    --profile "$export_aws_profile" \
    --format process)

# Extract fields
access_key=$(jq -er '.AccessKeyId' <<< "$credentials")
secret_key=$(jq -er '.SecretAccessKey' <<< "$credentials")
session_token=$(jq -r '.SessionToken // empty' <<< "$credentials")
expiration=$(jq -r '.Expiration // empty' <<< "$credentials")

if [[ -z "$access_key" || -z "$secret_key" ]]; then
    echo "Error: Missing required credentials" >&2
    exit 1
fi

# Create credentials directory
mkdir -p "$(dirname "$output_credentials_file")"
chmod 700 "$(dirname "$output_credentials_file")"

# Create temporary file in the same directory for atomic replacement
tmp_file=$(mktemp "${output_credentials_file}.tmp")
trap 'rm -f "$tmp_file"' EXIT

chmod 600 "$tmp_file"

# Preserve existing profiles, except the target profile
if [[ -f "$output_credentials_file" ]]; then
    awk -v profile="$export_aws_profile" '
        /^\[.*\]$/ {
            keep = ($0 != "[" profile "]")
        }
        keep { print }
    ' "$output_credentials_file" > "$tmp_file"
fi

# Append the new profile
{
    echo
    echo "[$export_aws_profile]"
    echo "aws_access_key_id = $access_key"
    echo "aws_secret_access_key = $secret_key"

    if [[ -n "$session_token" ]]; then
        echo "aws_session_token = $session_token"
    fi

    if [[ -n "$expiration" ]]; then
        echo "aws_security_token_expires = $expiration"
    fi
} >> "$tmp_file"

# Atomically replace credentials file
mv "$tmp_file" "$output_credentials_file"
trap - EXIT

chmod 600 "$output_credentials_file"

echo "Credentials exported:"
echo "  Profile: $export_aws_profile"
echo "  Expiration: ${expiration:-Not provided}"
echo "  File: $output_credentials_file"
