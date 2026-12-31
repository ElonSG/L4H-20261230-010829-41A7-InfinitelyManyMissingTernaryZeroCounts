#!/bin/sh
# SPDX-License-Identifier: CC-BY-4.0
set -eu

if [ "$#" -ne 1 ]; then
  printf 'Usage: %s PATH_TO_PINNED_LAKE_PROJECT\n' "$0" >&2
  exit 2
fi

environment_dir=$(CDPATH='' cd -- "$1" && pwd)
package_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
topic_dir=$(CDPATH='' cd -- "$package_dir/../../.." && pwd)
target_file="$topic_dir/lean/targets/proposition/Target.lean"

verify_digest() {
  expected=$1
  path=$2
  actual=$(LC_ALL=C shasum -a 256 "$path")
  if [ "${actual%% *}" != "$expected" ]; then
    printf 'Digest mismatch: %s\n' "$path" >&2
    exit 2
  fi
}

verify_digest 1bb9bfa56d042f2064d7a53a80f643e9cb1c9104bc1447a26153c267179922ed "$environment_dir/lake-manifest.json"
verify_digest 955328a13ab3502ad02eae34a5944807286d2cf003a6ae4b4930823759a7f39b "$environment_dir/lakefile.toml"
verify_digest ca5f1f601d34c49079e38d7e7041eb0f2a9c227fbc1df0f404820069a052330c "$environment_dir/lean-toolchain"
verify_digest 68fef299cf3cd39554d0f71df513edf5d26510bee4828d2e43a294009bc7b3c8 "$target_file"

output_dir=$(mktemp -d)
trap 'rm -rf "$output_dir"' EXIT
cp "$target_file" "$output_dir/TernaryTarget.lean"

lake_env() {
  LEAN_PATH="$output_dir" elan run leanprover/lean4:v4.35.0 lake -d "$environment_dir" env "$@"
}

lake_env lean --version
lake_env lean --trust=0 -j1 -DwarningAsError=true --root="$output_dir" \
  -o "$output_dir/TernaryTarget.olean" "$output_dir/TernaryTarget.lean"
for module in WilsonSuffix; do
  lake_env lean --trust=0 -j1 -DwarningAsError=true --root="$package_dir" \
    -o "$output_dir/$module.olean" "$package_dir/$module.lean"
done
lake_env leanchecker -v TernaryTarget WilsonSuffix
