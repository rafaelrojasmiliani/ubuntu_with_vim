# Ubuntu 22.04 (Jammy) version-specific configuration
USE_KITWARE_REPO=true
INSTALL_VIM_PPA=true
INSTALL_PINOCCHIO=false
INSTALL_PYTHON_TOOLS_VIA_PIP=true
INSTALL_GNU_GLOBAL=true
CLANG_APT_VERSION=""

CORE_APT_PACKAGES=(
    lsb-core
    netcat
    vim-gtk
)

BUILD_APT_PACKAGES=(
    libasan5
    kotlin
)

DEV_APT_PACKAGES=(
    libkdl-parser-dev
)
