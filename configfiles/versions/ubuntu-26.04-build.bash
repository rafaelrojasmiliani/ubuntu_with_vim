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
    # PyPI 1.6.0 does not compile on Python 3.14. This upstream commit fixes it;
    # go back to plain "python-ctags3" once a newer version is released.
    "python-ctags3 @ https://github.com/jonashaag/python-ctags/archive/7bcdc59a31c16d4ed771f9ff18196dbd196d1acb.tar.gz"
    pydriller
)
