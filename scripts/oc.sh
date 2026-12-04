# autoload throw catch

export OC_OPENCODE_CONFIG="$HOME/.config/opencode/opencode.jsonc"
export OC_AWS_PROFILE="bedrock"
export OC_AWS_CREDENTIAL_FILE="$HOME/.aws.sandbox"

oc() {
  local ocimage
  ocimage="oc-${PWD:t}"

  # check for aws creds and logs in
  aws sts get-caller-identity --profile "$OC_AWS_PROFILE" &>/dev/null \
    || aws sso login --profile "$OC_AWS_PROFILE"
  # Bedrock-only credentials
  aws_export $OC_AWS_PROFILE $OC_AWS_CREDENTIAL_FILE
  # in case we can ever use a bedrock token
  # get bedrock token
  # local brtoken
  # brtoken="$(bedrock-token)" || { echo "bedrock-token failed (aws sso login?)"; return 1; }
  # export AWS_BEARER_TOKEN_BEDROCK="$brtoken"

  local ocdbdir
  ocdbdir="${HOME}/.local/share/${PWD:t}"
  mkdir -p $ocdbdir

  # create or login to opencode sandbox
  # :t expands to all levels
  if ! {
    msb create --conf ~/.config/msb/opencode-sb.yaml \
      --volume "$PWD:/home/aiuser/${PWD:t}:rw" \
      --volume "$ocdbdir:/home/aiuser/.local/share/opencode:rw" \
      --mount-owned "/var/lib/pixi:kind=disk,size=10G" \
      --root-disk 16G \
      --mount-file "$OC_AWS_CREDENTIAL_FILE:/home/aiuser/.aws/credentials" \
      --name $ocimage && \
    # Change ownership disk
    echo "created sandbox" && \
    msb exec -u root oc-lfn-bergermeer -- chown -R 1001:1001 /var/lib/pixi && \
    msb exec -u root oc-lfn-bergermeer -- chown -R 1001:1001 /home/aiuser/.local && \
    echo "changed permissions at /var/lib/pixi"
    # run local entrypoint
    if [[ -z .dev ]]; then
      msb run $ocimage -- cd "${PWD:t}" && .dev/entrypoint.sh
    fi
    echo "initialized sandbox using entrypoint"
    } ; then
    echo "sandbox already exists, refreshing token"
    msb stop $ocimage # restart so the fresh token is re-injected
    msb start $ocimage
  fi
  msb exec $ocimage -- "opencode"
}
