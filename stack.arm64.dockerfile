# Multi-stage Dockerfile for the arm64 Ubuntu -> ROS -> MoveIt image stack.
#
# Kept separate from stack.dockerfile so arm64 changes never trigger amd64
# rebuilds. Reuses the arch-independent core, ros, and moveit install scripts,
# and uses arm64-specific build and dev scripts where upstream binaries/repos
# differ (difftastic, hadolint, shfmt, arduino-cli, and skipping amd64-only
# robotpkg/Pinocchio).
ARG BASEIMAGE=ubuntu:24.04

# hadolint ignore=DL3006
FROM ${BASEIMAGE} AS core
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN --mount=type=bind,source=./,target=/workspace,rw \
    set -xeu \
    && bash /workspace/configfiles/install_ubuntu_core.bash \
    && bash /workspace/configfiles/install_vim_plugins_core.bash

ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

# hadolint ignore=DL3006
FROM ${BASEIMAGE} AS build
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN --mount=type=bind,source=./,target=/workspace,rw \
    set -xeu \
    && bash /workspace/configfiles/install_ubuntu_build_arm64.bash \
    && bash /workspace/configfiles/install_vim_plugins_build.bash \
    && echo "kernel.yama.ptrace_scope = 0" >> /etc/sysctl.conf \
    && sysctl --system

# hadolint ignore=DL3006
FROM ${BASEIMAGE} AS dev
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN --mount=type=bind,source=./,target=/workspace,rw \
    set -xeu \
    && bash /workspace/configfiles/install_ubuntu_dev_arm64.bash

# hadolint ignore=DL3006
FROM ${BASEIMAGE} AS ros
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ARG DISTRO
ENV ROS_DISTRO=${DISTRO}

RUN --mount=type=bind,source=./,target=/workspace,rw \
    set -xeu \
    && bash /workspace/configfiles/install_ros_packages.bash \
    && bash /workspace/configfiles/install_vim_plugins_ros.bash

# hadolint ignore=DL3006
FROM ${BASEIMAGE} AS moveit
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ARG DISTRO
ENV ROS_DISTRO=${DISTRO}

RUN --mount=type=bind,source=./,target=/workspace,rw \
    set -xeu \
    && bash /workspace/configfiles/install_moveit_packages.bash

# hadolint ignore=DL3006
FROM ${BASEIMAGE} AS moveit_source
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ARG DISTRO
ENV ROS_DISTRO=${DISTRO}

RUN --mount=type=bind,source=./,target=/workspace,rw \
    set -xeu \
    && bash /workspace/configfiles/install_moveit_source_packages.bash
