#!/bin/sh
opkg update

opkg install nano ntp ntp-tickadj ntp-utils

date

/etc/init.d/ntpd stop

chmod +x ntpd

cp ntpd /etc/init.d/ntpd
cp ntp.conf /etc/ntp.conf

rm /etc/natinst/share/localtime
ln -s /usr/share/zoneinfo/Europe/Madrid /etc/natinst/share/localtime

/etc/init.d/ntpd start

date
