#!/bin/bash
# Settings for the macOS that stays next to Asahi Linux on my Mac: no Spotlight
# index, no downloaded updates, no Time Machine snapshots, no hibernation file,
# empty logs and user caches, and the host name. Run it as root:
#
#   curl --proto '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/mschabhuettl/macos-setup/main/macos-setup.sh | sudo bash
#
# Every error stops the run. It can be started again.
set -euo pipefail

NAME=MBA-Matthias

die() {
    echo "macos-setup: $*" >&2
    exit 1
}

step() {
    echo
    echo "==> $*"
}

trap 'echo "macos-setup: stopped in line $LINENO" >&2' ERR

[ "$(uname -s)" = Darwin ] || die "this is not macOS"
[ "$(id -u)" = 0 ] || die "run as root: sudo bash macos-setup.sh"
user=${SUDO_USER:-}
[ -n "$user" ] && [ "$user" != root ] || die "start it with sudo from your own account"
home=$(dscl . -read "/Users/$user" NFSHomeDirectory | awk '{print $2}')
[ -d "$home" ] || die "no home directory for $user"

free_space() {
    df -h /System/Volumes/Data | awk 'NR == 2 {print $4}'
}
before=$(free_space)

step "Spotlight: indexing off, index removed"
mdutil -a -i off
mdutil -X /System/Volumes/Data

step "Updates: no automatic download or installation"
defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticDownload -bool false
defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates -bool false

step "Downloaded macOS installers"
found=0
for app in /Applications/Install\ macOS*.app; do
    [ -e "$app" ] || continue
    found=1
    echo "removing $app"
    rm -rf "$app"
done
[ "$found" = 1 ] || echo "none"

step "Time Machine off, local snapshots deleted"
tmutil disable
snapshots=$(tmutil listlocalsnapshots / | grep -c 'com\.apple' || true)
if [ "$snapshots" -gt 0 ]; then
    tmutil deletelocalsnapshots /
else
    echo "no snapshots"
fi

step "No hibernation file"
# Without it, what is open in macOS is lost when the battery runs empty during sleep.
pmset -a hibernatemode 0
rm -f /private/var/vm/sleepimage

step "System logs"
log erase --all

step "Caches of $user"
# macOS protects some of these folders even from root. They stay and are listed.
kept=()
for entry in "$home/Library/Caches"/* "$home/Library/Caches"/.[!.]*; do
    [ -e "$entry" ] || continue
    rm -rf "$entry" 2> /dev/null || kept+=("$entry")
done
if [ "${#kept[@]}" -gt 0 ]; then
    echo "protected by macOS, left in place:"
    printf '  %s\n' "${kept[@]}"
fi

step "Host name $NAME"
scutil --set HostName "$NAME"
scutil --set LocalHostName "$NAME"
scutil --set ComputerName "$NAME"

step "DNS cache"
dscacheutil -flushcache
killall -HUP mDNSResponder

step "Done. Free space before: $before, now: $(free_space)"
