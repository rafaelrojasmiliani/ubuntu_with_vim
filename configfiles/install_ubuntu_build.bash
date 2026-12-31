#!/bin/bash

main() {
    set -xeu
    export PIP_BREAK_SYSTEM_PACKAGES=1

    DISTRIB_RELEASE=$(lsb_release -sr 2>/dev/null)
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    VERSION_FILE="${SCRIPT_DIR}/versions/ubuntu-${DISTRIB_RELEASE}.bash"
    if [[ -f "$VERSION_FILE" ]]; then
        source "$VERSION_FILE"
    else
        echo "Warning: $VERSION_FILE not found, falling back to ubuntu-20.04.bash" >&2
        source "${SCRIPT_DIR}/versions/ubuntu-20.04.bash"
    fi

    apt-get update &&
        DEBIAN_FRONTEND=noninteractive apt-get install \
            -y --no-install-recommends -o Dpkg::Options::="--force-confnew" \
            build-essential \
            ccache \
            cmake \
            cmake-curses-gui \
            cmake-qt-gui \
            cppcheck-gui \
            cscope \
            default-jdk \
            exuberant-ctags \
            flawfinder \
            g++ \
            gdb \
            gfortran \
            golang \
            jsonlint \
            libegl1-mesa-dev \
            libfmt-dev \
            libgl1-mesa-dev \
            libglvnd-dev \
            libgtest-dev \
            libjpeg-dev \
            libncurses-dev \
            librange-v3-dev \
            librsvg2-dev \
            libsqlite3-dev \
            libsvgpp-dev \
            libxml2-utils \
            mono-complete \
            openjdk-21-jdk \
            patchelf \
            pkg-config \
            pylint \
            python3-argcomplete \
            python3-dev \
            python3-jira \
            python3-pip \
            python3-pygments \
            python3-setuptools \
            python3-venv \
            python3-virtualenv \
            tidy \
            universal-ctags \
            valgrind \
            yamllint

    # --------------------
    # Install version-specific build apt packages
    # --------------------
    if [[ ${#BUILD_APT_PACKAGES[@]} -gt 0 ]]; then
        DEBIAN_FRONTEND=noninteractive apt-get install \
            -y --no-install-recommends -o Dpkg::Options::="--force-confnew" \
            "${BUILD_APT_PACKAGES[@]}"
    fi

    # --------------------
    # Install latest cmake
    # --------------------
    if [[ "$USE_KITWARE_REPO" == "true" ]]; then
        test -f /usr/share/doc/kitware-archive-keyring/copyright ||
            wget -O - https://apt.kitware.com/keys/kitware-archive-latest.asc 2>/dev/null |
            gpg --dearmor - |
                sudo tee /usr/share/keyrings/kitware-archive-keyring.gpg >/dev/null

        echo "deb [signed-by=/usr/share/keyrings/kitware-archive-keyring.gpg] https://apt.kitware.com/ubuntu/ $(lsb_release -cs) main" |
            sudo tee /etc/apt/sources.list.d/kitware.list >/dev/null

        apt-get update
        DEBIAN_FRONTEND=noninteractive apt-get install \
            -y --no-install-recommends -o Dpkg::Options::="--force-confnew" \
            ccache \
            cmake \
            cmake-curses-gui \
            cmake-qt-gui

        test -f /usr/share/doc/kitware-archive-keyring/copyright ||
            rm /usr/share/keyrings/kitware-archive-keyring.gpg
        rm /etc/apt/sources.list.d/kitware.list
        apt-get update
    fi

    # -----------------------------
    # Install rust
    # -----------------------------
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs |
        sh -s -- --default-toolchain stable -y

    export PATH=/root/.cargo/bin:$PATH

    # -----------------------------
    # Install universal-ctags from source
    # -----------------------------
    git clone https://github.com/universal-ctags/ctags.git /ctags &&
        cd /ctags &&
        ./autogen.sh &&
        ./configure --prefix=/usr &&
        make -j$(nproc) &&
        make install
    rm -rf /ctags

    # -----------------------------
    # Install difftastic
    # -----------------------------
    mkdir /difftastic &&
        wget -q https://github.com/Wilfred/difftastic/releases/download/0.65.0/difft-x86_64-unknown-linux-gnu.tar.gz -O /difftastic/difftastic.tar.gz &&
        tar -xvf /difftastic/difftastic.tar.gz -C /difftastic/ &&
        mv /difftastic/difft /usr/local/bin/ &&
        rm -rf /difftastic

    # -----------------
    # Install hadolint: dockerfile linter
    # -----------------
    curl -LJ https://github.com/hadolint/hadolint/releases/download/v2.12.0/hadolint-Linux-x86_64 --output /usr/bin/hadolint
    chmod +x /usr/bin/hadolint

    # -----------------
    # Install actionlint: github action linter
    # -----------------
    cd /
    bash <(curl https://raw.githubusercontent.com/rhysd/actionlint/main/scripts/download-actionlint.bash) latest /usr/bin

    # -----------------
    # Install shfmt, bash formatter
    # -----------------
    curl -LJ https://github.com/patrickvane/shfmt/releases/download/master/shfmt_linux_amd64 --output /usr/bin/shfmt
    chmod +x /usr/bin/shfmt

    # ----------------------
    # Install latest clang
    # ----------------------
    if [[ -n "$CLANG_APT_VERSION" ]]; then
        clang_version="$CLANG_APT_VERSION"
        DEBIAN_FRONTEND=noninteractive apt-get install \
            -y --no-install-recommends -o Dpkg::Options::="--force-confnew" \
            clang-$clang_version \
            clang-format-$clang_version \
            clang-tidy-$clang_version \
            clang-tools-$clang_version \
            clangd-$clang_version \
            libclang-$clang_version-dev \
            libclang-common-$clang_version-dev:amd64 \
            libclang-cpp$clang_version \
            libclang-cpp$clang_version-dev \
            libclang-rt-$clang_version-dev:amd64 \
            libclang1-$clang_version \
            libomp-$clang_version-dev \
            lld-$clang_version \
            llvm-$clang_version \
            python3-clang-$clang_version
    else
        bash -c "$(wget -O - https://apt.llvm.org/llvm.sh)" -- all
        clang_version=$(dpkg -l | grep '\<clang\>-[0-9]\+' | awk '{print $2}' | sed -e 's/clang-//')
        DEBIAN_FRONTEND=noninteractive apt-get install \
            -y --no-install-recommends -o Dpkg::Options::="--force-confnew" \
            liblldb-$clang_version-dev \
            python3-clang-$clang_version \
            libomp-$clang_version-dev
    fi

    # Install OpenMP compatible with clang
    DEBIAN_FRONTEND=noninteractive apt-get install \
        -y --no-install-recommends -o Dpkg::Options::="--force-confnew" \
        "libomp-$clang_version-dev"

    echo "export PATH=/usr/lib/llvm-$clang_version/bin:$PATH" >>/etc/bash.bashrc

    # ----------------------
    # Install nodejs
    # ----------------------
    mkdir /opt/nvm
    export NVM_DIR=/opt/nvm
    cd /opt/nvm
    wget https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh
    bash install.sh
    source nvm.sh
    nvm install 22
    echo 'source /opt/nvm/nvm.sh' >>/etc/bash.bashrc
    npm install -g --save-dev --save-exact htmlhint prettier fixjson

    # ----------------------
    # Install version-specific Python build packages via pip
    # ----------------------
    if [[ ${#BUILD_PIP_PACKAGES[@]} -gt 0 ]]; then
        pip3 install --no-cache-dir "${BUILD_PIP_PACKAGES[@]}"
    fi

    # ----------------------
    # Install CLI-only Python tools in an isolated venv (/opt/python-tools)
    # ----------------------
    # On Ubuntu 24.04+ (PEP 668), Debian-managed Python packages (e.g.
    # typing_extensions) have no pip RECORD file, so installing pip-only CLI
    # tools directly into system Python either fails when pip tries to upgrade
    # a Debian-managed dependency or requires --ignore-installed (which leaves
    # duplicate shadowed packages under /usr/local/lib/). Keeping CLI tools
    # like rstcheck and rstfmt in /opt/python-tools and symlinking their
    # binaries into /usr/local/bin keeps system Python clean and conflict-free.
    python3 -m venv /opt/python-tools
    /opt/python-tools/bin/pip install --no-cache-dir \
        "rstcheck[sphinx]" \
        rstfmt \
        fortls
    ln -sf /opt/python-tools/bin/rstcheck /usr/local/bin/rstcheck
    ln -sf /opt/python-tools/bin/rstfmt /usr/local/bin/rstfmt
    ln -sf /opt/python-tools/bin/fortls /usr/local/bin/fortls

    # --------------------------
    # Install GNU GLOBAL tag finder
    # --------------------------
    if [[ "$INSTALL_GNU_GLOBAL" == "true" ]]; then
        cd /
        wget https://ftp.gnu.org/pub/gnu/global/global-6.6.14.tar.gz
        tar xzf global-6.6.14.tar.gz
        cd global-6.6.14
        ./configure --prefix=/usr
        make -j$(nproc)
        make install
        cd /
        rm -rf global-6.6.14 global-6.6.14.tar.gz
    fi

    apt-get clean
    rm -rf /var/lib/apt/lists/*
}

main
