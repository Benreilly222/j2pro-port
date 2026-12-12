#!/bin/sh
# Touch-nte coordinates Android-il enthaanu ethunnathu ennu nokkan
O=/tmp/touch-debug2.txt
W="waydroid shell --"
$W setprop log.tag.InputDispatcherInboundEvent DEBUG
$W setprop log.tag.InputDispatcherOutboundEvent DEBUG
$W logcat -c
echo ">>> ippol 20 second-inullil app-il 3 pravashyam tap cheyyuka, oru pravashyam swipe cheyyuka"
sleep 20
echo ">>> ini Android thanne tap cheyyum (360,600): screen-il enthenkilum maarunnundo ennu nokkuka"
$W input tap 360 600
sleep 3
{
echo "== cfg props =="; sed -n '/^\[properties\]/,$p' /var/lib/waydroid/waydroid.cfg
echo "== touch axes =="; $W dumpsys input | sed -n '/Device 1: wayland_touch/,/Device 2/p' | grep -iE 'Raw Touch Axes|X:|Y:|Slot|TrackingId|SurfaceWidth|SurfaceHeight|Viewport|DeviceMode|associatedDisplay|XScale|YScale|XTranslate|YTranslate' | head -30
echo "== events =="; $W logcat -d | grep -iE 'InputDispatcher' | tail -60
} > $O 2>&1
chmod 644 $O
$W setprop log.tag.InputDispatcherInboundEvent ""
$W setprop log.tag.InputDispatcherOutboundEvent ""
echo "ready: $O"
