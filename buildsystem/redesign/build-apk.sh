#!/bin/bash
# Builds the APK for every device as OUTDIR/vlc-redesign-VERSION-android.apk,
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

# Gradle includes libvlcjni's project even when libVLC comes from Maven, so
# the revision compile.sh tests with is checked out as it would be.
libvlcjni_hash=$(sed -n '/^else/,/^fi/s/^ *LIBVLCJNI_TESTED_HASH=//p' buildsystem/compile.sh)
if [ ! -d libvlcjni ]; then
    git init -q libvlcjni
    git -C libvlcjni fetch -q --depth=1 https://code.videolan.org/videolan/libvlcjni.git "$libvlcjni_hash"
    git -C libvlcjni checkout -q FETCH_HEAD
fi

buildsystem/compile-remoteaccess.sh --download

if [ -n "$RD_KEYSTORE_FILE" ]; then
    build_type=signedRelease
else
    build_type=release
fi
"gradle-$gradle_version/bin/gradle" --no-daemon -PredesignVersion="$version" \
    ":application:app:assemble${build_type^}"
cp "application/app/build/outputs/apk/$build_type/VLC-Android-$version-all.apk" \
    "$out/vlc-redesign-$version-android.apk"
