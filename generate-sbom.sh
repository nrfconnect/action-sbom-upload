#!/usr/bin/env bash
# Runs inside the NCS toolchain image: fetch the workspace, generate the SPDX
# report, sign it and verify the signature.
#
# Expects: NAME (report file name), SPDX_VERSION, COSIGN_PASSWORD (optional),
# the workspace mounted at /work (with the release checked out in ncs/nrf),
# and the keys mounted at /keys.
set -euo pipefail
set -x

: "${NAME:?}" "${SPDX_VERSION:?}" "${NRF_PATH:?}"

git config --global --add safe.directory '*'

cd /work/workspace
pip3 install -r ${NRF_PATH}/scripts/requirements-west-ncs-sbom.txt

report="/work/sbom/$NAME"

# The input is every file of the workspace, except the data of git and west.
west ncs-sbom \
  --processes 16 \
  --input-files '**/*' '!**/.git' '!**/.git/**/*' '!.west/**/*' \
  --spdx-version "$SPDX_VERSION" \
  --output-spdx "$report" \
  --sign-key /keys/sbom-signing.key

west ncs-sbom \
  --verify-spdx "$report" \
  --verify-key /keys/sbom-signing.pub

test -s "$report"
echo "SBOM report written: $report"
