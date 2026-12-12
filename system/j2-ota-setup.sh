#!/bin/sh
# Puts System update (OTA from GitHub Releases) on the phone. Run as root
# from the folder holding cheip-helper-debian, j2-update and j2-ota.pub.
set -e
cd "$(dirname "$0")"
mkdir -p /etc/cheip
install -m 644 j2-ota.pub /etc/cheip/j2-ota.pub
printf '{"manifest":"https://raw.githubusercontent.com/Benreilly222/j2pro-port/main/ota/stable/manifest.json"}\n' > /etc/cheip/update.json
install -m 755 j2-update /usr/libexec/cheip/j2-update
install -m 755 cheip-helper-debian /usr/libexec/cheip/cheip-helper
command -v openssl >/dev/null || apt-get install -y openssl
python3 -c 'import tarfile; tarfile.data_filter' && echo "python ok"
echo "OTA ready:"; cat /etc/cheip/update.json
