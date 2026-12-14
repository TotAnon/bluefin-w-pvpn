#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

### Install packages

# Packages can be installed from any enabled yum repo on the image.
# RPMfusion repos are available by default in ublue main images
# List of rpmfusion packages can be found here:
# https://mirrors.rpmfusion.org/mirrorlist?path=free/fedora/updates/43/x86_64/repoview/index.html&protocol=https&redirect=1

# this installs a package from fedora repos
dnf5 install -y tmux

# Use a COPR Example:
#
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# Disable COPRs so they don't end up enabled on the final image:
# dnf5 -y copr disable ublue-os/staging

#### Example for enabling a System Unit File

systemctl enable podman.socket

# ProtonVPN (beta repo)
cp /ctx/protonvpn-beta.repo /etc/yum.repos.d/

# proton-vpn-daemon's %posttrans calls systemctl against a live systemd,
# which doesn't exist during a container build. Shim systemctl so it can't fail.
mv /usr/bin/systemctl /usr/bin/systemctl.real
printf '#!/bin/sh\n/usr/bin/systemctl.real "$@" || true\n' > /usr/bin/systemctl
chmod +x /usr/bin/systemctl

dnf5 install -y proton-vpn-gnome-desktop

# restore the real systemctl
mv -f /usr/bin/systemctl.real /usr/bin/systemctl

# make sure the daemon is enabled at boot
systemctl enable me.proton.vpn.split_tunneling.service
