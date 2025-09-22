# ===============================
# Base image with ROS2
# ===============================
FROM ros:humble-ros-base   

# Avoid interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# ===============================
# Install dependencies
# ===============================
RUN apt-get update && apt-get install -y \
    ros-$ROS_DISTRO-rosidl-generator-dds-idl \
    git \
    python3-colcon-common-extensions \
    && rm -rf /var/lib/apt/lists/*

# ===============================
# Setup workspace & clone repo
# ===============================

WORKDIR /unitree_ws/src
RUN git clone https://github.com/unitreerobotics/unitree_ros2.git

WORKDIR /unitree_ws
# Install package dependencies with rosdep
RUN . /opt/ros/$ROS_DISTRO/setup.sh && \
    rosdep install --from-paths src --ignore-src -r -y
# ===============================
# Build
# ===============================

RUN . /opt/ros/$ROS_DISTRO/setup.sh && colcon build

# ===============================
# Setup environment
# ===============================
RUN echo "source /opt/ros/$ROS_DISTRO/setup.bash" >> /root/.bashrc \
    && echo "source /unitree_ws/install/setup.bash" >> /root/.bashrc

WORKDIR /unitree_ws
CMD ["bash"]
