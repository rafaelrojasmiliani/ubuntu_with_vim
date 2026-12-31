#!/bin/bash

main() {
    set -xeu
    export PIP_BREAK_SYSTEM_PACKAGES=1

    DISTRIB_RELEASE=$(lsb_release -sr 2>/dev/null)
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    VERSION_FILE="${SCRIPT_DIR}/versions/ubuntu-${DISTRIB_RELEASE}-dev.bash"
    if [[ -f "$VERSION_FILE" ]]; then
        source "$VERSION_FILE"
    else
        echo "Warning: $VERSION_FILE not found, falling back to ubuntu-20.04-dev.bash" >&2
        source "${SCRIPT_DIR}/versions/ubuntu-20.04-dev.bash"
    fi

    apt-get update &&
        DEBIAN_FRONTEND=noninteractive apt-get install \
            -y --no-install-recommends -o Dpkg::Options::="--force-confnew" \
            coinor-libipopt-dev \
            libatlas3-base \
            libboost-math-dev \
            libczmq-dev \
            libeigen3-dev \
            libgmp3-dev \
            libgsl-dev \
            liblapack-dev \
            liblapack3 \
            libmpc-dev \
            libopenblas-dev \
            liborocos-kdl-dev \
            libsuitesparse-dev \
            libtrilinos-trilinosss-dev \
            pybind11-dev

    # --------------------
    # Install version-specific scientific apt packages
    # --------------------
    if [[ ${#DEV_APT_PACKAGES[@]} -gt 0 ]]; then
        DEBIAN_FRONTEND=noninteractive apt-get install \
            -y --no-install-recommends -o Dpkg::Options::="--force-confnew" \
            "${DEV_APT_PACKAGES[@]}"
    fi

    # -----------------------------
    # Install arduino-cli
    # -----------------------------
    cd / &&
        wget -qO arduino-cli.tar.gz \
            https://downloads.arduino.cc/arduino-cli/arduino-cli_latest_Linux_64bit.tar.gz &&
        tar xf arduino-cli.tar.gz -C /usr/local/bin arduino-cli &&
        rm -rf /arduino-cli.tar.gz &&
        arduino-cli completion bash >/etc/bash_completion.d/arduino-cli.sh &&
        arduino-cli core install arduino:avr

    # ---------------------------------------------
    # Install pinocchio
    # ---------------------------------------------
    if [[ "$INSTALL_PINOCCHIO" == "true" ]]; then
        python_version=$(/usr/bin/python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')
        install -d -m 0755 /etc/apt/keyrings

        curl -fsSL http://robotpkg.openrobots.org/packages/debian/robotpkg.asc |
            tee /etc/apt/keyrings/robotpkg.asc >/dev/null

        echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/robotpkg.asc] http://robotpkg.openrobots.org/packages/debian/pub $(lsb_release -cs) robotpkg" |
            tee /etc/apt/sources.list.d/robotpkg.list >/dev/null

        apt-get update
        DEBIAN_FRONTEND=noninteractive apt-get install \
            -y --no-install-recommends \
            -o Dpkg::Options::="--force-confnew" \
            "robotpkg-py${python_version//./}-pinocchio"

        echo "export PYTHONPATH=/opt/openrobots/lib/python${python_version}/site-packages:\$PYTHONPATH" >>/etc/bash.bashrc
        echo 'export PATH=/opt/openrobots/bin:$PATH' >>/etc/bash.bashrc
        echo 'export PKG_CONFIG_PATH=/opt/openrobots/lib/pkgconfig:$PKG_CONFIG_PATH' >>/etc/bash.bashrc
        echo 'export LD_LIBRARY_PATH=/opt/openrobots/lib:$LD_LIBRARY_PATH' >>/etc/bash.bashrc
        echo 'export CMAKE_PREFIX_PATH=/opt/openrobots:$CMAKE_PREFIX_PATH' >>/etc/bash.bashrc
    fi

    # ----------------------
    # Install version-specific Python scientific packages via pip
    # ----------------------
    if [[ ${#DEV_PIP_PACKAGES[@]} -gt 0 ]]; then
        pip3 install --no-cache-dir "${DEV_PIP_PACKAGES[@]}"
    fi

    # ----------------------
    # Install ifopt
    # ----------------------
    git clone https://github.com/ethz-adrl/ifopt.git /ifopt
    cd /ifopt
    mkdir build
    cd build
    cmake .. -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release -DCMAKE_POLICY_VERSION_MINIMUM=3.5
    make -j$(nproc)
    make install
    cd /
    rm -rf /ifopt

    # --------------------------
    # Install just-in-time lua compiler
    # --------------------------
    cd /
    git clone https://luajit.org/git/luajit.git
    cd luajit
    make -j$(nproc) && make install PREFIX=/usr/
    cd /
    rm -rf /luajit

    # --------------------------
    # Install ruckig
    # --------------------------
    cd /
    git clone https://github.com/pantor/ruckig.git
    cd ruckig
    mkdir build
    cd build
    cmake .. -DBUILD_CLOUD_CLIENT=OFF -DBUILD_EXAMPLES=OFF -DBUILD_TESTS=OFF -DCMAKE_INSTALL_PREFIX=/usr
    make -j$(nproc) && make install
    cd /
    rm -rf /ruckig

    # Keep the man directories: update-alternatives (e.g. openjdk) fails without them
    find /usr/share/man ! -type d -delete
    rm -rf /usr/share/doc/*
    rm -rf /usr/share/local/*
    apt-get clean
    rm -rf /var/lib/apt/lists/*
}

main
