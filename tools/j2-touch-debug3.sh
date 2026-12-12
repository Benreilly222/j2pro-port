#!/bin/sh
# Android ulli-il sharikkum enthanu screen-il ullathu ennu kaanan
W="waydroid shell --"
$W screencap -p > /tmp/android-1.png
echo ">>> Android-il BACK amarthunnu (dialog undenkil adayum)"
$W input keyevent 4
sleep 3
$W screencap -p > /tmp/android-2.png
echo ">>> Android-il screen-nte naduvil swipe (mukalilekku)"
$W input swipe 360 900 360 300 300
sleep 3
$W screencap -p > /tmp/android-3.png
chmod 644 /tmp/android-*.png
ls -l /tmp/android-*.png
echo "ready"
