# Ubuntu 24.04 (Noble) version-specific configuration
USE_KITWARE_REPO=true
INSTALL_VIM_PPA=false
INSTALL_PINOCCHIO=true
INSTALL_PYTHON_TOOLS_VIA_PIP=false
INSTALL_GNU_GLOBAL=true
CLANG_APT_VERSION=""

EXTRA_APT_PACKAGES=(
    libasan5
    kotlin
    netcat-openbsd
    ncat
    vim-gtk3
    python3-autopep8
    cmake-format
    flake8
    python3-pip-whl
    python3-pipdeptree
    python3-sympy
    python3-pandas
    python3-tk
    python3-scipy
    python3-matplotlib
    python3-bashate
    libyaml-cpp-dev
)
