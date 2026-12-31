# Ubuntu 22.04 (Jammy) build-layer configuration
USE_KITWARE_REPO=true
INSTALL_GNU_GLOBAL=true
CLANG_APT_VERSION=""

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
    pydriller
)
