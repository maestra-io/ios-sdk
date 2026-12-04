#!/usr/bin/env bash
# Picks an iOS simulator for `xcodebuild test` and exports its UDID as SIMULATOR_ID.
#
# Why: on GitHub macOS images the simulator runtimes are disk images that CoreSimulator
# mounts in the background after boot. A job that starts before that is done sees no
# iOS runtime, and xcodebuild fails with "Unable to find a device matching the provided
# destination specifier" (only "Any iOS Simulator Device" listed). So we wait for the
# runtime matching the selected Xcode's SDK, download it if it never appears, and pass
# the device by UDID instead of name + OS:latest.
#
# Env: SIMULATOR_NAME — preferred device (e.g. "iPhone 17"); any iPhone on the runtime
# is used if it is missing. GITHUB_ENV — set by Actions; without it the result is printed.
set -euo pipefail

: "${SIMULATOR_NAME:?SIMULATOR_NAME must be set}"
readonly WAIT_SECONDS=180
readonly POLL_SECONDS=10
readonly DOWNLOAD_ATTEMPTS=3

sdk_version=$(xcrun --sdk iphonesimulator --show-sdk-version)

# Newest available iOS runtime whose version is the SDK's (26.5 matches 26.5 and 26.5.1).
find_runtime() {
  xcrun simctl list runtimes -j | jq -r --arg v "$sdk_version" '
    [.runtimes[]
      | select(.platform == "iOS" and .isAvailable)
      | select(.version == $v or (.version | startswith($v + ".")))]
    | sort_by(.version | split(".") | map(tonumber))
    | last | .identifier // empty'
}

wait_for_runtime() {
  local deadline=$((SECONDS + WAIT_SECONDS)) runtime
  while true; do
    runtime=$(find_runtime)
    if [[ -n "$runtime" ]]; then
      echo "$runtime"
      return 0
    fi
    if ((SECONDS >= deadline)); then
      return 1
    fi
    echo "iOS $sdk_version runtime not available yet, waiting..." >&2
    sleep "$POLL_SECONDS"
  done
}

download_runtime() {
  local attempt
  for ((attempt = 1; attempt <= DOWNLOAD_ATTEMPTS; attempt++)); do
    echo "Downloading iOS platform (attempt $attempt/$DOWNLOAD_ATTEMPTS)..." >&2
    if xcodebuild -downloadPlatform iOS >&2; then
      return 0
    fi
    sleep "$POLL_SECONDS"
  done
  return 1
}

# Preferred device on the runtime, else the first available iPhone on it.
find_device() {
  local runtime=$1
  xcrun simctl list devices available -j | jq -r --arg rt "$runtime" --arg name "$SIMULATOR_NAME" '
    (.devices[$rt] // []) | map(select(.name | startswith("iPhone")))
    | (map(select(.name == $name)) + .) | first | .udid // empty'
}

create_device() {
  local runtime=$1 device_type
  device_type=$(xcrun simctl list runtimes -j | jq -r --arg rt "$runtime" --arg name "$SIMULATOR_NAME" '
    .runtimes[] | select(.identifier == $rt)
    | .supportedDeviceTypes[] | select(.name == $name) | .identifier')
  if [[ -z "$device_type" ]]; then
    echo "::error::$runtime does not support device type \"$SIMULATOR_NAME\"" >&2
    return 1
  fi
  xcrun simctl create "$SIMULATOR_NAME" "$device_type" "$runtime"
}

# The first simctl call also starts CoreSimulatorService if it is not running yet.
xcrun simctl list >/dev/null

if ! runtime=$(wait_for_runtime); then
  download_runtime || { echo "::error::Could not download the iOS platform" >&2; exit 1; }
  runtime=$(wait_for_runtime) || { echo "::error::No iOS $sdk_version runtime after download" >&2; exit 1; }
fi

udid=$(find_device "$runtime")
if [[ -z "$udid" ]]; then
  udid=$(create_device "$runtime")
fi

echo "Using simulator $udid on $runtime (SDK $sdk_version)" >&2
echo "SIMULATOR_ID=$udid" >>"${GITHUB_ENV:-/dev/stdout}"
