Installing ntp on myRIO

myRIO is a great device for academic use, but it has a known issue whenever you want to
connect it to the Internet. If you want to do IoT-like stuff with it, you must known
a couple of tricks.

The well-documented first steps are the following:

1) You need to configure WiFi on the myRIO in order to have Internet access, since
bridgeing the USB-LAN network interface to a WiFi is a nightmare. We have tried the
following technique without success:

https://knowledge.ni.com/KnowledgeArticleDetails?id=kA00Z000000P8aXSAS&l=en-US

Connecting to a WiFi is easier and it could fit most scenarios. You could use the
Hotspot of the host computer, for example, and it will work. You need NI-MAX for that.
Navigate to Remote systems, find your myRIO and change the Network settings.

2) You will need to install the "HTTP client with SSL support" library. Again, use NI-MAX
and find the software menu of your device. Add the mentioned software and it will be
nearly ready to use.

3) Secure Internet protocols (like HTTPS) do not admit devices with misadjusted clocks.
Therefore, you must check your date and time settings in NI-MAX everytime you reboot 
the myRIO. It is a bit annoying, since the settings tool itself is a bit tricky to use.

That is why we have tried to solve this problem from inside. We tried to solve it from LabVIEW,
but you need root privileges to modify the time settings (surprisingly, it works from NI-MAX).

The solution: installing ntpd in the operating system of our myRIO.

Step by step:

1) Enable ssh access to your myRIO and reboot.
2) From the command line (or PowerShell) run:
	ssh admin@172.22.11.2
and enter admin's password (it is empty out of the box, but it is recommended to set a new
password once you enable ssh access.
3) Once you are logged in, install ntpd:
	opkg update
	opkg install ntp ntp-tickadj ntp-utils nano
	
4) Unfortunately, we must change a couple of things if we want ntpd to work properly.
The service does not start during startup and we get an error in /var/messages saying
ntp user does not exist.

edit /etc/init.d/ntpd and change the following line (line 42 in this case):

	start-stop-daemon --start --quiet --oknodo --pidfile $PIDFILE --startas $DAEMON -- -u ntp:ntp -p $PIDFILE "$@"

and replace the name and group of the user:

	start-stop-daemon --start --quiet --oknodo --pidfile $PIDFILE --startas $DAEMON -- -u admin:administrators -p $PIDFILE "$@"

5) We also improve the synchronization changing the polling time units. Change the last lines of /etc/ntp.conf:


# Servers
server 0.natinst.pool.ntp.org iburst minpoll 3 maxpoll 6
server 1.natinst.pool.ntp.org iburst minpoll 3 maxpoll 6
server 2.natinst.pool.ntp.org iburst minpoll 3 maxpoll 6
server 3.natinst.pool.ntp.org iburst minpoll 3 maxpoll 6

server 127.127.1.0
fudge 127.127.1.0 stratum 14


6) You should reboot the myRIO after that. Remember that there is no way ntpd will synchronize the clock without Internet connection.

Automating the proccess a bit.

The RAD tool for making image copies from/to myRIO does not work properly. Given that,
we explain the complete process to configure myRIO in a semiautomatic fashion.

-Install LabVIEW myRIO 2021 on a local host and on the myRIO.
-Install "HTTP Client for SSL" and "System Configuration" on the myRIO.
-Connect the myRIO to your WiFi (in NI-MAX).

After that, run this command from the commandline (asumming you are in the same folder
as the three ntp* files provided):

scp .\ntp* admin@172.22.11.2:.

Then log into the myRIO:

ssh admin@172.22.11.2

And run ntpinstall.sh

Check the messages, since opkg fails from time to time.

You can use the "date" command to check if everything is OK.

date

Finally, you might test the datalogger project too, to check if everything works.
