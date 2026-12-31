# Multi-stage Dockerfile for the Ubuntu -> ROS -> MoveIt image stack.
#
# How it works:
#   Every stage starts from `FROM ${BASEIMAGE}` instead of chaining `FROM core`,
#   `FROM build`, etc. Each stage is built independently with `--target <stage>`
#   and `--build-arg BASEIMAGE=<parent-image>`.
#
#   With BuildKit (used by `docker/setup-buildx-action` and modern `docker build`),
#   `--target <stage>` only builds the requested stage and the stages it depends
#   on—all other stages in this file are completely skipped. Because no stage
#   here depends on another stage, each `docker build --target <stage>` builds
#   exactly one stage, never the whole file.
#
#   References:
#     - https://docs.docker.com/build/building/multi-stage/#stop-at-a-specific-build-stage
#     - https://docs.docker.com/build/buildkit/ (unused stages are skipped by BuildKit)
#
# Why it is structured this way for CI:
#   GitHub Actions (`push.yml` -> `build_stack.yml` -> `build_image.yml`) runs
#   each layer in its own job on a fresh runner. Because each stage uses
#   `FROM ${BASEIMAGE}`, CI can:
#     1. Check Docker Hub timestamps per image and skip unchanged layers.
#     2. Pull the already-published parent layer from Docker Hub as `BASEIMAGE`
#        (avoiding rebuilding earlier stages from scratch on every runner).
#     3. Build only the requested `--target` stage and push it to Docker Hub:
#          core          : ubuntu:<ver>               -> rafa606/ubuntu-core:<ver>
#          build         : rafa606/ubuntu-core:<ver>  -> rafa606/ubuntu-build:<ver>
#          dev           : rafa606/ubuntu-build:<ver> -> rafa606/cpp-vim:<ver>
#          ros           : rafa606/cpp-vim:<ver>      -> rafa606/ros-vim:<distro>
#          moveit        : rafa606/ros-vim:<distro>   -> rafa606/moveit-vim:<distro>
#          moveit_source : rafa606/ros-vim:<distro>   -> rafa606/moveit-source-vim:<distro>
#
# Local build example:
#   docker build -f stack.dockerfile --target core \
#     --build-arg BASEIMAGE=ubuntu:24.04 -t rafa606/ubuntu-core:24.04 .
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
    && bash /workspace/configfiles/install_ubuntu_build.bash \
    && bash /workspace/configfiles/install_vim_plugins_build.bash \
    && echo "kernel.yama.ptrace_scope = 0" >> /etc/sysctl.conf \
    && sysctl --system

# hadolint ignore=DL3006
FROM ${BASEIMAGE} AS dev
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN --mount=type=bind,source=./,target=/workspace,rw \
    set -xeu \
    && bash /workspace/configfiles/install_ubuntu_dev.bash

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
