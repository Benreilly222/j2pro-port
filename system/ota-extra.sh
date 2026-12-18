#!/bin/sh
# Runs on the phone during a System update (from ota-install.sh).
# The GitHub account moved from Benreilly222 to Kyoto-v1: point the update
# check at the new name (the old one only works while GitHub redirects it).
U=/etc/cheip/update.json
[ -f $U ] && sed -i 's#/Benreilly222/j2pro-port/#/Kyoto-v1/j2pro-port/#' $U
echo "update.json: $(cat $U 2>/dev/null)"
