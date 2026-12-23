#!/usr/bin/env bash
# Called for a new release and when finishing a staged release.
set -euo pipefail

metadata=$1
checksum=$(jq -er --arg version "$TAG" --arg package "$PACKAGE" '
  select(.version == $version and
    .package_url == ("https://hex.pm/api/packages/" + $package))
  | .checksum | strings | select(test("^[a-fA-F0-9]{64}$"))
' "$metadata")
run="$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID/attempts/$GITHUB_RUN_ATTEMPT"
{
  printf '## Verified Hex release\n\n'
  printf '| Package | Version | Tag | Commit | Workflow | Hex checksum |\n'
  printf '| --- | --- | --- | --- | --- | --- |\n'
  printf '| %s | %s | %s | <code>%s</code> | [Run](%s) | <code>%s</code> |\n' \
    "$PACKAGE" "$TAG" "$TAG" "$RELEASE_COMMIT" "$run" "$checksum"
  printf '\nHex publishing key custodian — [@dcrockwell](https://github.com/dcrockwell)\n'
} >> "$GITHUB_STEP_SUMMARY"
