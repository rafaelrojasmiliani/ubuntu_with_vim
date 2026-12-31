#!/bin/bash

main() {
    set -xeu
    echo 'Etc/UTC' >/etc/timezone &&
        ln -sf /usr/share/zoneinfo/Etc/UTC /etc/localtime &&
        apt-get update &&
        DEBIAN_FRONTEND=noninteractive apt-get install \
            -y --no-install-recommends -o Dpkg::Options::="--force-confnew" \
            apt-rdepends \
            apt-transport-https \
            bat \
            ca-certificates \
            curl \
            dialog \
            dirmngr \
            fd-find \
            git \
            git-lfs \
            gitk \
            gnupg \
            gnupg2 \
            iproute2 \
            iputils-ping \
            jq \
            less \
            locales \
            lsb-base \
            net-tools \
            pciutils \
            ripgrep \
            screen \
            silversearcher-ag \
            software-properties-common \
            subversion \
            sudo \
            terminator \
            tmux \
            tzdata \
            unzip \
            usbutils \
            wget \
            zenity

    DISTRIB_RELEASE=$(lsb_release -sr 2>/dev/null)
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    VERSION_FILE="${SCRIPT_DIR}/versions/ubuntu-${DISTRIB_RELEASE}.bash"
    if [[ -f "$VERSION_FILE" ]]; then
        source "$VERSION_FILE"
    else
        echo "Warning: $VERSION_FILE not found, falling back to ubuntu-20.04.bash" >&2
        source "${SCRIPT_DIR}/versions/ubuntu-20.04.bash"
    fi

    # --------------------
    # Install version-specific core apt packages
    # --------------------
    if [[ ${#CORE_APT_PACKAGES[@]} -gt 0 ]]; then
        DEBIAN_FRONTEND=noninteractive apt-get install \
            -y --no-install-recommends -o Dpkg::Options::="--force-confnew" \
            "${CORE_APT_PACKAGES[@]}"
    fi

    # --------------------
    # Install latest vim from PPA (older Ubuntu releases)
    # --------------------
    if [[ "$INSTALL_VIM_PPA" == "true" ]]; then
        echo -ne '\n' | apt-add-repository ppa:jonathonf/vim
        apt-get update &&
            DEBIAN_FRONTEND=noninteractive apt-get install \
                -y --no-install-recommends -o \
                Dpkg::Options::="--force-confnew" vim
    fi

    # ----------------------
    # Configure git
    # ----------------------
    cd /
    git config --global merge.tool vimdiff
    git config --global merge.conflictstyle diff3

    # ----------------------
    # Allow to install firefox
    # ----------------------
    echo -ne '\n' | add-apt-repository ppa:mozillateam/ppa
    echo '
    Package: *
    Pin: release o=LP-PPA-mozillateam
    Pin-Priority: 1001
    ' | tee /etc/apt/preferences.d/mozilla-firefox

    echo 'Unattended-Upgrade::Allowed-Origins:: "LP-PPA-mozillateam:${distro_codename}";' |
        tee /etc/apt/apt.conf.d/51unattended-upgrades-firefox

    apt-get clean
    rm -rf /var/lib/apt/lists/*
}

main
