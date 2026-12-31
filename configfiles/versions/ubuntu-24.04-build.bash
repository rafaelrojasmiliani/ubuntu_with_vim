# Ubuntu 24.04 (Noble) build-layer configuration
USE_KITWARE_REPO=true
INSTALL_GNU_GLOBAL=true
CLANG_APT_VERSION=""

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
    pydriller
)
