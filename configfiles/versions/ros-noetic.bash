# ROS 1 Noetic distro-specific configuration
DISTRO_EXTRA_PACKAGES=(
    python3-catkin-*
    ros-noetic-rqt-*
    ros-noetic-hpp-fcl
)

post_install_distro() {
    cd / && mkdir -p ws/src && cd ws/src &&
        git clone https://github.com/tork-a/rqt_joint_trajectory_plot.git &&
        cd .. && source /opt/ros/noetic/setup.bash &&
        catkin config --install -DCMAKE_BUILD_TYPE=Release -DCATKIN_SKIP_TESTING=ON --install-space /opt/ros/noetic &&
        catkin build && cd / && rm -rf /ws
}
