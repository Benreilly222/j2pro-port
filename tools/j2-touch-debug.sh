#!/bin/sh
# Android app-il touch ethathathu enthu kondanu ennu nokkan
O=/root/touch-debug.txt
W="waydroid shell --"
{
echo "== props =="; grep -A20 '^\[properties\]' /var/lib/waydroid/waydroid.cfg
echo "== wm size/density =="; $W wm size; $W wm density
echo "== display viewports =="; $W dumpsys input | grep -iA6 'Viewport'
echo "== touch device =="; $W dumpsys input | grep -iB2 -A25 'wl_touch'
echo "== touchable windows =="; $W dumpsys input | grep -iA3 'name=.*frame=\|touchableRegion' | head -80
echo "== window frames =="; $W dumpsys window windows | grep -E 'Window #|mFrame=|mHasSurface|isVisible|mAttrs' | head -60
echo "== last touch log =="; $W logcat -d -t 400 | grep -iE 'InputDispatcher|InputReader|touch|motion' | tail -40
} > $O 2>&1
echo "ready: $O"
