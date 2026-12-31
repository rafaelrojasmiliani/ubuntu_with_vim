# Ubuntu 20.04 (Focal) build-layer configuration
USE_KITWARE_REPO=true
INSTALL_GNU_GLOBAL=true
CLANG_APT_VERSION=""

BUILD_APT_PACKAGES=(
    default-jdk-headless
    libasan5
    python3.8-venv
)

BUILD_PIP_PACKAGES=(
    autopep8
    cmake-format
    flake8
    flask
    pip
    bashate
    python-ctags3
    pydriller
)
