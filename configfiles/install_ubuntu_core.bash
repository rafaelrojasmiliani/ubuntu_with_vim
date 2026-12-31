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
    if [[ "${DISTRIB_RELEASE%%.*}" -lt 24 ]]; then
        INSTALL_VIM_PPA=true
        CORE_APT_PACKAGES=(lsb-core netcat vim-gtk)
    else
        INSTALL_VIM_PPA=false
        CORE_APT_PACKAGES=(netcat-openbsd ncat vim-gtk3)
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

    # Keep the man directories: update-alternatives (e.g. openjdk) fails without them
    find /usr/share/man ! -type d -delete
    rm -rf /usr/share/doc/* /usr/share/local/*
    apt-get clean
    rm -rf /var/lib/apt/lists/*
}

main
