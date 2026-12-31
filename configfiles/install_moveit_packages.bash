#!/bin/bash
main() {
    set -xeu

    if [[ ! "${ROS_DISTRO}" =~ \
        ^(foxy|galactic|humble|kinetic|melodic|noetic|jazzy)$ ]]; then
        echo "Error: Distro \"${ROS_DISTRO}\" does not exists"
        exit 1
    fi

    # Remove last open mp version because of ompl.
    apt-get update &&
        DEBIAN_FRONTEND=noninteractive apt-get remove \
            -y -o Dpkg::Options::="--force-confnew" \
            $(dpkg -l | grep libomp | awk '{print $2}')

    # Install base packages
    apt-get update &&
        DEBIAN_FRONTEND=noninteractive apt-get install \
            -y --no-install-recommends -o Dpkg::Options::="--force-confnew" \
            ros-${ROS_DISTRO}-moveit-*


    if [[ "${ROS_DISTRO}" =~ \
        ^(kinetic|melodic|noetic)$ ]]; then
        # ROS1 case
        apt-get update &&
            DEBIAN_FRONTEND=noninteractive apt-get install \
                -y --no-install-recommends \
                -o Dpkg::Options::="--force-confnew" \
                ros-${ROS_DISTRO}-panda-moveit-config \
                ros-${ROS_DISTRO}-franka-gripper \
                ros-${ROS_DISTRO}-franka-msgs \
                ros-${ROS_DISTRO}-franka-gazebo
    else
        apt-get update &&
            DEBIAN_FRONTEND=noninteractive apt-get install \
                -y --no-install-recommends \
                -o Dpkg::Options::="--force-confnew" \
                ros-${ROS_DISTRO}-moveit-resources-panda-moveit-config
    fi

    apt-get clean
    rm -rf /var/lib/apt/lists/*
}

main $@
