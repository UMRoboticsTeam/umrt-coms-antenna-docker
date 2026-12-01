FROM ros:humble-ros-base

ENV ROS_DOMAIN_ID=0
ENV ROS_LOCALHOST_ONLY=0
ENV RMW_IMPLEMENTATION="rmw_fastrtps_cpp" 

# Public key has been downloaded using
#   curl -fsSL https://download.eclipse.org/zenoh/debian-repo/zenoh-public-key | gpg --dearmor --yes --output ./files/zenoh-public-key.gpg
# on October 31st, 2026
COPY ./files/zenoh-public-key.gpg /etc/apt/keyrings/zenoh-public-key.gpg

# Copy APT configuration files
COPY ./files/99parallel /etc/apt/apt.conf.d/99parallel

# Installing Packages
RUN mkdir -p /etc/apt/keyrings \
    && echo "deb [arch=amd64,arm64 signed-by=/etc/apt/keyrings/zenoh-public-key.gpg] https://download.eclipse.org/zenoh/debian-repo/ /" > /etc/apt/sources.list.d/zenoh.list \
    && echo "deb [arch=amd64,arm64 signed-by=/etc/apt/keyrings/umrt.asc] https://raw.githubusercontent.com/UMRoboticsTeam/umrt-apt-repo/main/ humble main" > /etc/apt/sources.list.d/umrt_source.list \
    && echo '#!/bin/sh\nexit 0' > /usr/local/bin/systemctl && chmod +x /usr/local/bin/systemctl
    
RUN --mount=type=secret,id=apt_auth_conf,target=/etc/apt/auth.conf.d/umrt.conf \
    --mount=type=secret,id=apt_pubkey,target=/etc/apt/keyrings/umrt.asc,mode=0644 \
    --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && apt-get install -y --no-install-recommends \
	gpiod \
	iputils-ping \
	less \
	libgpiod2 \
	nano \
	ros-humble-network-bridge \
	ros-humble-rclcpp \
	ros-humble-sensor-msgs \
	ros-humble-std-msgs \
	zenoh-bridge-ros2dds=1.3.4 \
	# Add umrt-antena stand when package is released
     && rm -rf /var/lib/apt/lists/* \
     && rm -f /etc/apt/sources.list.d/umrt_source.list \
     && rm -f /etc/apt/sources.list.d/*


COPY umrt_entrypoint.sh /umrt_entrypoint.sh
RUN chmod +x /umrt_entrypoint.sh

ENTRYPOINT ["/umrt_entrypoint.sh"]
