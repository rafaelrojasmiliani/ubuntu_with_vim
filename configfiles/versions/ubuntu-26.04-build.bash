# Ubuntu 26.04 (Resolute) build-layer configuration
USE_KITWARE_REPO=false
INSTALL_GNU_GLOBAL=false
CLANG_APT_VERSION="22"

BUILD_APT_PACKAGES=(
    openjdk-21-jdk-headless
    libasan6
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
