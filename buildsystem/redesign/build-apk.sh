#!/bin/bash
# Builds the APK for every device as OUTDIR/vlc-redesign-android.apk,
# the name the app's update check looks for. It is signed with the release key
# when RD_KEYSTORE_FILE names one (RELEASE.md), and unsigned otherwise.
#
# Usage: buildsystem/redesign/build-apk.sh VERSION OUTDIR

set -eo pipefail

version=$1
out=$(mkdir -p "$2" && cd "$2" && pwd)
root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"

# The release compile.sh builds with.
gradle_version=$(sed -n 's/^GRADLE_VERSION=//p' buildsystem/compile.sh)
gradle_zip=gradle-$gradle_version-bin.zip
if [ ! -x "gradle-$gradle_version/bin/gradle" ]; then
    curl -fsSLO "https://services.gradle.org/distributions/$gradle_zip"
    echo "$(curl -fsSL "https://services.gradle.org/distributions/$gradle_zip.sha256")  $gradle_zip" | sha256sum -c -
    unzip -q "$gradle_zip"
    rm "$gradle_zip"
fi

# F-Droid builds the web interface from its source too, so both APKs match.
buildsystem/compile-remoteaccess.sh

"gradle-$gradle_version/bin/gradle" --no-daemon -PredesignVersion="$version" \
    :application:app:assembleRelease
cp "application/app/build/outputs/apk/release/VLC-Android-$version-all.apk" \
    "$out/vlc-redesign-android.apk"
