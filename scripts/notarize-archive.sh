#!/bin/bash
# Runs after every archive (AutoApprove scheme, Archive post-action). Signs the archived app with
# Developer ID, has Apple notarize it, staples the ticket and leaves a disk image in dist/.
# The disk image itself is unsigned: Xcode's cloud-managed Developer ID only signs archives.
# disk-image-layout is the .DS_Store that places Auto Approve next to the Applications shortcut.
# Uses the Apple account signed in to Xcode, so there are no credentials here.
# Usage: notarize-archive.sh <path to .xcarchive>

set -euo pipefail

archive_path="$1"
project_dir="$(cd "$(dirname "$0")/.." && pwd)"
options_path="$project_dir/scripts/ExportOptions.plist"
team_id="$(/usr/libexec/PlistBuddy -c 'Print :teamID' "$options_path")"
dist_dir="$project_dir/dist"
log_path="$dist_dir/notarize.log"
work_dir="$(mktemp -d)"

mkdir -p "$dist_dir"
exec > "$log_path" 2>&1

notify() {
    osascript -e 'on run argv' \
        -e 'display notification (item 1 of argv) with title "Auto Approve"' \
        -e 'end run' "$1" || true
}

finish() {
    local status=$?
    rm -rf "$work_dir"

    if [ "$status" -ne 0 ]; then
        echo "FAILED"
        notify "Notarization failed. See dist/notarize.log."
        open "$log_path" || true
    fi
}
trap finish EXIT

# The build settings Xcode exports to post-actions would leak into this xcodebuild.
clean_xcodebuild() {
    env -i HOME="$HOME" USER="$USER" PATH="/usr/bin:/bin:/usr/sbin:/sbin" \
        ${DEVELOPER_DIR:+DEVELOPER_DIR="$DEVELOPER_DIR"} \
        xcodebuild "$@"
}

archive_value() {
    /usr/libexec/PlistBuddy -c "Print :ApplicationProperties:$1" "$archive_path/Info.plist"
}

version="$(archive_value CFBundleShortVersionString)"
build="$(archive_value CFBundleVersion)"
image_path="$dist_dir/Auto-Approve-$version-b$build.dmg"
rm -f "$image_path"

echo "Sending Auto Approve $version ($build) to Apple"
clean_xcodebuild -exportArchive -archivePath "$archive_path" -exportPath "$work_dir/upload" \
    -exportOptionsPlist "$options_path" -allowProvisioningUpdates

app_path="$work_dir/notarized/Auto Approve.app"
for _ in $(seq 60); do
    rm -rf "$work_dir/notarized"

    if clean_xcodebuild -exportNotarizedApp -archivePath "$archive_path" \
        -exportPath "$work_dir/notarized"; then
        break
    fi

    sleep 15
done

xcrun stapler validate "$app_path"
codesign --verify --deep --strict \
    -R="anchor apple generic and certificate leaf[subject.OU] = \"$team_id\"" "$app_path"
spctl --assess --type execute --verbose=2 "$app_path"

image_dir="$work_dir/image"
mkdir "$image_dir"
ditto "$app_path" "$image_dir/Auto Approve.app"
ln -s /Applications "$image_dir/Applications"
cp "$project_dir/scripts/disk-image-layout" "$image_dir/.DS_Store"
hdiutil create -volname "Auto Approve" -srcfolder "$image_dir" -fs HFS+ -format UDZO \
    "$work_dir/image.dmg"
hdiutil verify "$work_dir/image.dmg"
mv "$work_dir/image.dmg" "$image_path"

echo "DONE $image_path"
notify "Version $version ($build) is notarized and ready in dist."
