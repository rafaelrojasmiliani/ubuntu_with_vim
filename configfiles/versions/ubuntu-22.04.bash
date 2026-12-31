# Ubuntu 22.04 (Jammy) version-specific configuration
USE_KITWARE_REPO=true
INSTALL_VIM_PPA=true
INSTALL_PINOCCHIO=false
INSTALL_GNU_GLOBAL=true
CLANG_APT_VERSION=""

CORE_APT_PACKAGES=(
    lsb-core
    netcat
    vim-gtk
)

BUILD_APT_PACKAGES=(
    openjdk-21-jdk-headless
    libasan5
    kotlin
)

BUILD_PIP_PACKAGES=(
    autopep8
    cmake-format
    flake8
    flask
    pip
    bashate
    python-ctags3
)

DEV_APT_PACKAGES=(
    libkdl-parser-dev
)

DEV_PIP_PACKAGES=(
    sympy
    pandas
    tk
    scipy
    matplotlib
)
