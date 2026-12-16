# The R2 bucket the ISOs are in; sourced by tools/upload-iso and tools/publish-iso, which define
# fail, not run. The credentials are read from ${MARS_R2_ENV:-~/.config/mars/r2.env}, a file
# outside any repository and readable only by its owner:
#   CF_R2_TOKEN=     an R2 API token with Object Read & Write on the bucket
#   CF_ACCOUNT_ID=   the Cloudflare account the bucket is in
#   R2_BUCKET=       the bucket
#   R2_PUBLIC_URL=   the bucket's public address, e.g. https://dl.example.org
#   R2_ENDPOINT=     optional: the S3 address, for a bucket in a jurisdiction (ACCOUNT.eu.r2...)
# R2's S3 key pair comes from the token: the key id is the token's id, the secret its SHA-256.
# R2_ACCESS_KEY_ID= and R2_SECRET_ACCESS_KEY= may be given instead of CF_R2_TOKEN.

env_file=${MARS_R2_ENV:-$HOME/.config/mars/r2.env}
[ -f "$env_file" ] || fail "no $env_file"
[ "$(stat -c %u "$env_file")" = "$(id -u)" ] || fail "$env_file isn't yours"
[ $(("0$(stat -c %a "$env_file")" & 077)) = 0 ] || fail "$env_file must be readable only by you"
. "$env_file"
: "${CF_ACCOUNT_ID:?missing in $env_file}"
: "${R2_BUCKET:?missing in $env_file}" "${R2_PUBLIC_URL=}"

token_id() {
  local url answer
  for url in "accounts/$CF_ACCOUNT_ID/tokens/verify" user/tokens/verify; do
    answer=$(curl -sS -H @- "https://api.cloudflare.com/client/v4/$url" <<<"Authorization: Bearer $CF_R2_TOKEN") ||
      fail "can't reach Cloudflare"
    python3 -I -c 'import json,sys; r=json.loads(sys.argv[1]); r.get("success") or sys.exit(1); print(r["result"]["id"])' \
      "$answer" 2>/dev/null && return 0
  done
  fail "Cloudflare doesn't accept the token"
}
unset AWS_SESSION_TOKEN AWS_SECURITY_TOKEN AWS_PROFILE AWS_DEFAULT_PROFILE AWS_CONFIG_FILE \
  AWS_SHARED_CREDENTIALS_FILE AWS_CA_BUNDLE AWS_ENDPOINT_URL
if [ -n "${R2_ACCESS_KEY_ID:-}" ] && [ -n "${R2_SECRET_ACCESS_KEY:-}" ]; then
  AWS_ACCESS_KEY_ID=$R2_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY=$R2_SECRET_ACCESS_KEY
else
  : "${CF_R2_TOKEN:?missing in $env_file (or give R2_ACCESS_KEY_ID and R2_SECRET_ACCESS_KEY)}"
  AWS_ACCESS_KEY_ID=$(token_id)
  AWS_SECRET_ACCESS_KEY=$(printf %s "$CF_R2_TOKEN" | sha256sum | cut -d' ' -f1)
fi
unset CF_R2_TOKEN R2_ACCESS_KEY_ID R2_SECRET_ACCESS_KEY
export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_DEFAULT_REGION=auto
export AWS_CONFIG_FILE=/dev/null AWS_SHARED_CREDENTIALS_FILE=/dev/null
export AWS_REQUEST_CHECKSUM_CALCULATION=when_required AWS_RESPONSE_CHECKSUM_VALIDATION=when_required
endpoint=${R2_ENDPOINT:-https://$CF_ACCOUNT_ID.r2.cloudflarestorage.com}
s3api() { aws --endpoint-url "$endpoint" s3api "$@"; }

# the size of KEY in the bucket, or nothing when the bucket has no KEY; any other error stops
published_size() {
  local out
  if out=$(s3api head-object --bucket "$R2_BUCKET" --key "$1" --query ContentLength --output text 2>&1); then
    echo "$out"
  elif ! grep -q '(404)\|Not Found' <<<"$out"; then
    fail "can't ask the bucket for $1: $out"
  fi
}
