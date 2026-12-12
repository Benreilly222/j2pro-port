#!/bin/bash
# J2 Pro camera: at boot the sensors probe before their power is ready
# (s5k5e3yx -110) and camss never completes. Keep the camera modules from
# loading on their own and load them late, in order. libcamera's software
# ISP picks the tiny "reserved" dma-heap first and fails: hide it.
cat > /etc/modprobe.d/j2-camera.conf <<'EOF'
# loaded in order by j2-camera.service
blacklist i2c_qcom_cci
blacklist qcom_camss
blacklist hi846
blacklist s5k5e3yx
EOF
cat > /usr/local/sbin/j2-camera-load <<'EOF'
#!/bin/sh
sleep 5
rm -f /dev/dma_heap/reserved
for m in gpio_shared_proxy i2c_qcom_cci qcom_camss hi846 s5k5e3yx; do
	modprobe $m
	sleep 1
done
EOF
chmod 755 /usr/local/sbin/j2-camera-load
cat > /etc/systemd/system/j2-camera.service <<'EOF'
[Unit]
Description=Load J2 Pro camera drivers in order
After=multi-user.target
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/local/sbin/j2-camera-load
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable j2-camera.service
systemctl restart j2-camera.service
systemctl is-active j2-camera.service
ls /dev/dma_heap
dmesg | grep -e hi846 -e s5k5e3yx | tail -2
echo CAMERA-SETUP-DONE
