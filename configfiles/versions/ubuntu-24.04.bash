# Ubuntu 24.04 (Noble) version-specific configuration
USE_KITWARE_REPO=true
INSTALL_VIM_PPA=false
INSTALL_PINOCCHIO=true
INSTALL_GNU_GLOBAL=true
CLANG_APT_VERSION=""

CORE_APT_PACKAGES=(
    netcat-openbsd
    ncat
    vim-gtk3
)

BUILD_APT_PACKAGES=(
    openjdk-21-jdk-headless
    libasan5
    kotlin
    python3-autopep8
    cmake-format
    flake8
    python3-pip-whl
    python3-pipdeptree
    python3-bashate
    libyaml-cpp-dev
)

BUILD_PIP_PACKAGES=(
    python-ctags3
)

DEV_APT_PACKAGES=(
    python3-sympy
    python3-pandas
    python3-tk
    python3-scipy
    python3-matplotlib
)

DEV_PIP_PACKAGES=()
