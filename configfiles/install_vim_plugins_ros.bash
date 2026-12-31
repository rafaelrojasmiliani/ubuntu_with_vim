#!/bin/bash

plugins=(
    https://github.com/rafaelrojasmiliani/vim_snippets_ros.git       # snippets for ROS
)

main() {
    set -xeu
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

    for plugin in "${plugins[@]}"; do
        git clone --recurse-submodules -j8 "$plugin" \
            "/etc/vim/bundle/$(basename "$plugin" .git)"
    done

    if [[ "${ROS_DISTRO:-}" =~ ^(kinetic|melodic|noetic)$ ]]; then
        cp "${SCRIPT_DIR}/ycm_extra_conf_ros.py" /etc/vim/ycm_extra_conf.py
    else
        cp "${SCRIPT_DIR}/ycm_extra_conf_ros2.py" /etc/vim/ycm_extra_conf.py
    fi

    find /etc/vim/bundle/vim_snippets_ros -type d -name ".git" -exec rm -rf {} +
    chmod 777 /etc/vim/ /etc/vim/vimrc /etc/vim/bundle/
}

main
