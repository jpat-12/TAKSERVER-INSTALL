# TAKSERVER-INSTALL

Older scripts that install **TAK Server** on CentOS 7 or Ubuntu 20.04, and make connection packages for its users.

> **Setting up a new server? Use [infra-TAK](https://github.com/takwerx/infra-TAK) instead.** It installs TAK Server on
> current Ubuntu and Rocky Linux. The systems these scripts were written for no longer get free security updates:
> CentOS 7 ended in June 2024 and Ubuntu 20.04 in 2025.

**What is TAK Server?** TAK (Team Awareness Kit) is a family of map apps that show a team where everyone is. TAK
Server is the program that connects those apps to each other. You download it from [tak.gov](https://tak.gov) with a
free account. It isn't in this repository.

## What's here

| Folder | For | What it does |
|---|---|---|
| [`takserver-deb-installer/`](takserver-deb-installer/README.md) | Ubuntu 20.04 | Installs TAK Server from the `.deb` file, sets up certificates, and can add a domain name and video streaming |
| [`takserver-rpm-installer/`](takserver-rpm-installer/README.md) | CentOS 7 | Installs TAK Server 4.9 from the `.rpm` file, with certificates and firewall |
| `centos-install/` | CentOS 7 | A longer guided install that uses the [centos-scripts](https://github.com/jpat-12/centos-scripts) repository |
| `Package-Creation/` | A server that already runs | Makes a certificate and a zip package for each user |

## Before you start

- Use a new, empty machine or virtual machine. The scripts change system settings and have no undo.
- Have an account that can use `sudo`.
- Download the TAK Server installer for your system from tak.gov, and note the SHA-256 checksum shown there.
- Read the script you're about to run.

## Run an installer

Get the files first:

```bash
cd /tmp
git clone https://github.com/jpat-12/TAKSERVER-INSTALL.git
cd TAKSERVER-INSTALL
```

If `git` is missing, install it with `sudo apt install git -y` (Ubuntu) or `sudo yum install git -y` (CentOS). Then
choose **one**:

**Ubuntu, `.deb` installer.** The script downloads your `.deb` from Google Drive, so read
[its README](takserver-deb-installer/README.md) first. When you're done, stop sharing the file.

```bash
cd takserver-deb-installer
chmod +x install-deb.sh
. install-deb.sh
```

**CentOS 7, `.rpm` installer.** Put `takserver-4.9-RELEASE23.noarch.rpm` in the same folder as the script. See
[its README](takserver-rpm-installer/README.md).

```bash
cd takserver-rpm-installer
chmod +x installTakServer.sh
./installTakServer.sh
```

**CentOS 7, guided install.** The first script installs tools and the second installs TAK Server. When it asks, copy
your RPM into `/home/atak/Downloads` and enter its name and checksum. It must be
`takserver-4.8-RELEASE31.noarch.rpm`, because the script it calls installs that file by name.

```bash
cd centos-install
chmod +x depend-rpm.sh centos.sh
./depend-rpm.sh
./centos.sh
```

## Check that it worked

```bash
sudo systemctl status takserver
```

It should say `active (running)`. Then open `https://<your-server>:8443` in a browser that has the admin certificate
installed (`/opt/tak/certs/files/admin.p12`).

## Make packages for users

On a CentOS server that already runs TAK Server, from the cloned folder in `/tmp/TAKSERVER-INSTALL`:

```bash
cd Package-Creation
chmod +x setup.sh variable.sh create.sh
sudo ./setup.sh
```

Then, for each user, run `cd /opt/tak/certs/files/packages && sudo bash create.sh`. It asks for a Civil Air Patrol ID (5
to 7 digits) and makes that person's certificate and package. A package lets its holder connect to your server, so send it only to that person.
`webui.sh` is an unfinished web page for the same job and doesn't work as it is.

## If something goes wrong

- **"Could not get lock /var/lib/dpkg/lock-frontend"**: Ubuntu is updating itself. Wait a few minutes and try again.
- **"Checksum does not match"**: the download is damaged or is a different file. Download it from tak.gov again.
- **TAK Server doesn't start**: look at the log with `sudo tail -100 /opt/tak/logs/takserver-messaging.log`.
