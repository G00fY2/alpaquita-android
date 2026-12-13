#!/usr/bin/env bash
set -euo pipefail

device_name=$1
device_profile=$2
android_version=$3
image_variant=$4
image_arch=$5

# Set up virtual device
avdmanager create avd --name "${device_name}" \
    --package "system-images;android-${android_version};${image_variant};${image_arch}" \
    --device "${device_profile}"

# Lower resolution from 1080x2400 to 720x1600, density scaled to keep the same screen size in dp
config_ini="${ANDROID_AVD_HOME}/${device_name}.avd/config.ini"

replace_line() {
    local old=$1
    local new=$2

    if ! grep -qxF "${old}" "${config_ini}"; then
        echo "Error: line '${old}' not found in ${config_ini}" >&2
        exit 1
    fi

    sed -i "s/^${old}\$/${new}/" "${config_ini}"
}

replace_line "hw.lcd.height=2400" "hw.lcd.height=1600"
replace_line "hw.lcd.width=1080"  "hw.lcd.width=720"
replace_line "hw.lcd.density=420" "hw.lcd.density=280"
