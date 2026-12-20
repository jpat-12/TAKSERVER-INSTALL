#!/bin/bash
echo "THIS SCRIPT WILL USE THE INSTRUCTIONS PROVIDED BY ATAK HQ" 
echo ""
echo "IT WILL AUTOMATICALLY DO EVERYTHING FOR YOU" 

echo ""
echo ""
sleep 2
echo "STARTING SCRIPT" 
sleep 2
clear 

echo "Setting Up Firewalld" 
echo ""
sudo yum install firewalld -y
sudo systemctl start firewalld
sudo systemctl enable firewalld
sudo firewall-cmd --add-forward-port=port=443:proto=tcp:toport=8446
sudo firewall-cmd --runtime-to-permanent
echo "Firewalld Setup Complete" 
sleep 2
clear 

cd /tmp
echo "Moved to tmp directory; cloning required repos" 
sleep 2
echo ""
echo ""
echo ""
git clone https://github.com/jpat-12/centos-scripts.git && cd centos-scripts
clear

echo "Creating ATAK user" 
sudo useradd -m atak
clear 

# Each server gets its own password for the atak account; never a published one.
echo "Choose a unique password for the local 'atak' account (use a password manager)."
sudo passwd atak

clear 
# sudo rights are opt-in: the account doesn't need them to run TAK Server.
read -p "Give the atak account sudo rights (wheel group)? (y/N) " atak_sudo
if [[ "$atak_sudo" =~ ^[Yy]$ ]]; then
    sudo usermod -aG wheel atak
fi

echo "Creating ATAK Directory" 
sudo mkdir /home/atak/Downloads


echo "Copying files to new directory" 
cd /home/atak/Downloads 
cp /tmp/centos-scripts/Centos7_tak4.9_install.sh /home/atak/Downloads
cp /tmp/centos-scripts/createTakCerts.sh /home/atak/Downloads
cp /tmp/centos-scripts/takserver_createLECerts.sh /home/atak/Downloads
cp /tmp/centos-scripts/takserver_renewLECerts.sh /home/atak/Downloads
cp /tmp/centos-scripts/takUserCreateCerts_doNotRunAsRoot.sh /home/atak/Downloads

# TAK Server is licence-restricted: download it yourself from https://tak.gov (never a
# re-hosted copy) and check it against the SHA-256 that tak.gov publishes.
echo "Copy the TAK Server RPM you downloaded from tak.gov into /home/atak/Downloads."
cd /home/atak/Downloads
read -p "RPM file name (in /home/atak/Downloads): " tak_rpm
read -p "SHA-256 published on tak.gov for that file: " tak_rpm_sha
if ! echo "$tak_rpm_sha  $tak_rpm" | sha256sum -c -; then
    echo "Checksum does not match: not installing that file."
    exit 1
fi
clear


echo "Please Make Sure The Files Are In The /atak/home/Downloads Directory" 
ls -la /home/atak/Downloads
echo "please hit enter to continue" 
read enter

echo "Changing Perms For Install File" 
sudo chmod +x Centos7_tak4.9_install.sh
wait 2
echo "running install file" 
./Centos7_tak4.9_install.sh

clear
service takserver restart
sleep 2

clear
echo "Setting up for extracted war" 
cd /opt/tak
./setup-for-extracted-war.sh

# Icon sets and a custom WebTAK manifest were pulled from shared Drive links. Copy them in
# from a source you control if you need them:
#   unzip 'Incident Icons.zip' -d /opt/tak/extract/webtak/iconsets/
#   cp webtak-manifest.json /opt/tak/extract/webtak/webtak-manifest.json
echo "___________________________________________"
echo "To enable lets encrypt please allow port 80" 
echo "__when post 80 is added and you have an A__"
echo "record in your DNS to point to this machine" 
echo "cd /home/atak/Downloads && ./takserver_createLECerts.sh "

# Admin account: name and password are asked for here, never stored in this script or printed.
read -p "TAK admin user name: " tak_admin
while true; do
    read -s -p "TAK admin password (15+ characters, unique to this server): " tak_admin_pw; echo
    read -s -p "Repeat it: " tak_admin_pw2; echo
    if [ "$tak_admin_pw" = "$tak_admin_pw2" ] && [ ${#tak_admin_pw} -ge 15 ]; then break; fi
    echo "Passwords differ or are shorter than 15 characters; try again."
done
java -jar /opt/tak/utils/UserManager.jar usermod -A -p "$tak_admin_pw" "$tak_admin"
unset tak_admin_pw tak_admin_pw2
echo ""
echo "Admin user $tak_admin created. If WebTAK rejects it, open WebTAK once and re-run:"
echo "  java -jar /opt/tak/utils/UserManager.jar usermod -A -p '<password>' $tak_admin"
echo ""
echo ""
echo "___________TAKSERVER INSTALL DONE__________" 
echo "___________________________________________"



