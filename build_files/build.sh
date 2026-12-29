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
dnf5 install -y \
     fish \
     wl-clipboard \
     emacs \
     alacritty \
     udiskie \
     niri \
     xwayland-satellite \
     fuzzel \
     brightnessctl \
     playerctl \
     borgbackup \
     noctalia \
     libvterm \
     libvterm-devel \
     cmake \
     libtool \
     distrobox \
     NetworkManager-pptp \
     NetworkManager-pptp-gnome \
     NetworkManager-strongswan \
     NetworkManager-strongswan-gnome \
     network-manager-applet \
     nm-connection-editor

# Install Umbriel from the Terra repository
dnf5 install -y --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release
dnf5 install -y umbriel-nightly

# Remove base Firefox RPM in favor of the Flatpak
dnf5 remove -y firefox

# pptp creates /var/run/pptp directly instead of via tmpfiles.d, breaking the /var/run -> ../run symlink
if [ ! -L /var/run ]; then
    rm -rf /var/run/pptp
    rmdir /var/run
    ln -s ../run /var/run
fi
echo 'd /run/pptp 0750 root root -' > /usr/lib/tmpfiles.d/pptp.conf

# Use a COPR Example:
#
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# Disable COPRs so they don't end up enabled on the final image:
# dnf5 -y copr disable ublue-os/staging

#### Example for enabling a System Unit File

systemctl enable podman.socket
