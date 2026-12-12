#!/bin/sh
# Runs on the phone from inside a System update package (as root, from the
# unpacked folder). Puts the new files in place; the shell then asks the
# user to restart.
set -e
cd "$(dirname "$0")"

# Cheip shell: the old one kept as .prev, the new one swapped in with a
# rename so the running shell is never half-written
cp -f /usr/local/bin/cheip-shell /usr/local/bin/cheip-shell.prev 2>/dev/null || true
install -m 755 cheip-shell /usr/local/bin/cheip-shell.new
mv -f /usr/local/bin/cheip-shell.new /usr/local/bin/cheip-shell

# Helper and the updater itself
install -m 755 cheip-helper /usr/libexec/cheip/cheip-helper
install -m 755 j2-update /usr/libexec/cheip/j2-update

# Anything else a release needs (new services, config): extra.sh
[ -f extra.sh ] && sh extra.sh

sync
echo "ota-install done"
