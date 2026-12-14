#!/usr/bin/env bash
set +x
set -euo pipefail

: "${R2_PROFILE:?Set the AWS CLI profile for R2}"
: "${R2_ENDPOINT:?Set the R2 S3 endpoint}"
: "${R2_BUCKET:?Set the private bucket name}"
[[ "$R2_ENDPOINT" =~ ^https://[a-f0-9]{32}(\.(eu|fedramp))?\.r2\.cloudflarestorage\.com$ ]] || {
  echo 'R2_ENDPOINT must be the HTTPS Cloudflare R2 S3 origin.' >&2
  exit 1
}
[[ "$R2_BUCKET" =~ ^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$ ]]

temp_dir=$(mktemp -d)
key="_multition-smoke/$(date -u +%Y%m%dT%H%M%SZ)-$(basename "$temp_dir").txt"
aws=(aws --profile "$R2_PROFILE" --endpoint-url "$R2_ENDPOINT" --region auto --no-cli-pager)
uploaded=false
cleanup() {
  local status=$?
  if [[ "$uploaded" == true ]]; then
    if "${aws[@]}" s3api delete-object --bucket "$R2_BUCKET" --key "$key" >/dev/null; then
      echo 'Synthetic object removed.'
    else
      echo "Cleanup failed for synthetic key $key" >&2
      status=1
    fi
  fi
  rm -rf -- "$temp_dir"
  exit "$status"
}
trap cleanup EXIT

printf 'Multition R2 storage check\n' > "$temp_dir/source.txt"
"${aws[@]}" s3api put-object --bucket "$R2_BUCKET" --key "$key" \
  --body "$temp_dir/source.txt" --content-type text/plain >/dev/null
uploaded=true
echo 'Synthetic upload passed.'

http_status=$(curl --silent --show-error --max-time 15 --output /dev/null \
  --write-out '%{http_code}' "$R2_ENDPOINT/$R2_BUCKET/$key")
if [[ "$http_status" != 403 ]]; then
  echo "Expected unsigned GET to return HTTP 403, received $http_status." >&2
  exit 1
fi
echo 'Unsigned GET returned HTTP 403.'

signed_url=$("${aws[@]}" s3 presign "s3://$R2_BUCKET/$key" --expires-in 120)
curl --fail --silent --show-error --max-time 20 --output "$temp_dir/download.txt" "$signed_url"
cmp "$temp_dir/source.txt" "$temp_dir/download.txt"
echo 'Signed GET returned the original bytes.'
