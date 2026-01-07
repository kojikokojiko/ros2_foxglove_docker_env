FROM ros:humble

# 環境変数の設定
ENV DEBIAN_FRONTEND=noninteractive
ENV ROS_DOMAIN_ID=0

# 必要なパッケージのインストール
# Python開発用: python3-pip, python3-colcon-common-extensions
# C++開発用: build-essential, cmake, g++, gcc
# ROS2 C++クライアントライブラリ: ros-humble-rclcpp
# Foxglove Bridge: ros-humble-foxglove-bridge
RUN apt-get update && apt-get install -y \
    python3-pip \
    python3-colcon-common-extensions \
    build-essential \
    cmake \
    g++ \
    gcc \
    ros-humble-rclcpp \
    ros-humble-foxglove-bridge \
    git \
    wget \
    curl \
    vim \
    && rm -rf /var/lib/apt/lists/*

# ワークスペースディレクトリの作成
WORKDIR /workspace

# ROS2環境のセットアップスクリプト
RUN echo 'source /opt/ros/humble/setup.bash' >> ~/.bashrc

# デフォルトコマンド
CMD ["/bin/bash"]

