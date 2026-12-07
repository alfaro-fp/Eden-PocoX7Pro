#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later

set -euo pipefail

eden_dir="${1:?Pass the path to an Eden checkout.}"
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
v1_script="${script_dir}/apply_x7pro_v1.sh"
patch_file="${script_dir}/../patches/0002-x7pro-mali-g720-descriptor-budget.patch"

if [[ ! -d "$eden_dir/src/android" || ! -x "$eden_dir/.ci/android/build.sh" ]]; then
  echo "The target is not a complete Eden Android checkout: $eden_dir" >&2
  exit 1
fi

if [[ ! -f "$v1_script" || ! -f "$patch_file" ]]; then
  echo "The X7Pro V2 build files are incomplete." >&2
  exit 1
fi

bash "$v1_script" "$eden_dir"
git -C "$eden_dir" apply --check "$patch_file"
git -C "$eden_dir" apply "$patch_file"

printf '%s\n' \
  'Eden-X7Pro V2: applying the experimental Mali-G720 descriptor-ring budget adjustment.' \
  'The renderer adjustment is gated to the proprietary ARM Mali-G720 device path; Eden still checks descriptor-buffer and buffer-device-address support before initializing the ring.' \
  'It raises the configured per-frame descriptor-ring budget from 2 MiB to 3 MiB (8 frames in flight). This is an experimental allocation change, not a proven FPS improvement, and it does not bypass Eden synchronization safeguards.'
