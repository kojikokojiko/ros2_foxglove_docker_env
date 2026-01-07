# ROS2 Foxglove Docker環境

## 要件定義

### 目的
Mac環境でROS2の開発・実行環境をDockerコンテナとして構築し、GUIツールとしてFoxgloveを使用するためのサンドボックス環境を作成する。

### 背景・制約
- **ホストOS**: macOS
- **制約**: macOSではLinuxのGUIツール（RViz、Gazebo等）が直接動作しない
- **解決策**: GUIツールとしてFoxglove Studioを使用（WebベースのためMacでも利用可能）

### 要件

#### 1. Docker環境
- ROS2（Humbleまたは最新のLTS版）が動作するDockerコンテナ
- コンテナ内でROS2ノードの実行が可能
- ネットワーク設定により、ホストマシンや他のコンテナと通信可能

#### 2. Foxglove統合
- ROS2のトピックをFoxglove Studioに接続可能
- Foxglove BridgeまたはFoxglove WebSocketサーバーを使用
- コンテナ内のROS2トピックを外部（Foxglove Studio）に公開

#### 3. 開発環境
- コードの編集・デバッグが容易
- ボリュームマウントにより、ホスト側のコードをコンテナ内で実行可能
- 必要に応じてVS Code Dev Containers対応

#### 4. ネットワーク設定
- ROS2のトピック/サービス/アクションを外部に公開
- Foxglove Bridgeとの通信を可能にするポート設定
- 必要に応じてROS_DOMAIN_IDの設定

### 技術スタック
- **ROS2**: Humble Hawksbill（推奨）または最新のLTS版
- **Docker**: Docker Desktop for Mac
- **GUIツール**: Foxglove Studio（Webアプリケーション）
- **通信**: Foxglove Bridge（ROS2 ↔ Foxglove Studio）

### 構成要素

#### Docker Compose構成
- ROS2コンテナ（ベースイメージ: `ros:humble`）
- Foxglove BridgeはROS2コンテナ内で直接実行
- ポート8765をホストに公開（Foxglove Studio接続用）
- `workspace/src`のみをホストと共有（build/install/logはコンテナ内のみ）

#### ファイル構成
```
.
├── README.md                 # このファイル
├── docker-compose.yml        # Docker Compose設定
├── Dockerfile                # ROS2 Dockerイメージ定義
├── .dockerignore            # Dockerビルド時の除外ファイル
├── .gitignore               # Git除外ファイル
└── workspace/               # ROS2ワークスペース
    └── src/                  # ソースコード（ホストと共有）
        ├── talker_py/       # Python Talkerノード
        ├── listener_py/     # Python Listenerノード
        └── cpp_talker/      # C++ Talkerノード
```

## セットアップ手順

### 前提条件
- Docker Desktop for Macがインストールされていること
- インターネット接続があること

### 1. 環境変数の設定（オプション）
`.env`ファイルを作成して、必要に応じて環境変数を設定します：

```bash
# .envファイルを作成（オプション）
cat > .env << EOF
ROS_DOMAIN_ID=0
EOF
```

**注意**: `ROS_DOMAIN_ID`はデフォルトで0が設定されているため、`.env`ファイルは必須ではありません。

### 2. Dockerイメージのビルドとコンテナの起動

```bash
# Docker Composeでコンテナをビルド・起動
docker-compose up -d --build

# ROS2コンテナに入る
docker-compose exec ros2 bash
```

### 3. ROS2ワークスペースのビルド

コンテナ内で以下のコマンドを実行：

```bash
# ワークスペースディレクトリに移動
cd /workspace

# ROS2環境をセットアップ
source /opt/ros/humble/setup.bash

# ワークスペースをビルド
colcon build
```

### 4. Foxglove Bridgeの起動

別ターミナルでFoxglove Bridgeを起動します：

```bash
docker-compose exec ros2 bash -c "source /opt/ros/humble/setup.bash && ros2 run foxglove_bridge foxglove_bridge"
```

### 5. サンプルノードの実行

#### Python Talkerノード
```bash
docker-compose exec ros2 bash
cd /workspace
source /opt/ros/humble/setup.bash
source install/setup.bash
ros2 run talker_py talker
```

#### C++ Talkerノード
```bash
docker-compose exec ros2 bash
cd /workspace
source /opt/ros/humble/setup.bash
source install/setup.bash
ros2 run cpp_talker talker
```

#### Python Listenerノード（オプション）
```bash
docker-compose exec ros2 bash
cd /workspace
source /opt/ros/humble/setup.bash
source install/setup.bash
ros2 run listener_py listener
```

## Foxglove Studioとの接続

1. **Foxglove Bridgeが起動していることを確認**
   - 上記の手順4でFoxglove Bridgeを起動していることを確認

2. **Foxglove Studioを開く**
   - Webブラウザで [https://studio.foxglove.dev](https://studio.foxglove.dev) にアクセス
   - または、Foxglove Studioアプリをインストールして起動

3. **接続設定**
   - Foxglove Studioで「Open Connection」または「接続を開く」をクリック
   - 「Foxglove WebSocket」を選択
   - URL: `ws://localhost:8765` を入力
   - 「Open」または「開く」をクリック

4. **トピックの確認**
   - 左側のパネルで「Topics」を開く
   - `/chatter`トピックが表示されることを確認
   - `/chatter`トピックを選択して可視化パネルに追加
   - メッセージがリアルタイムで更新されることを確認

## 使用方法

### 基本的な使い方

1. **コンテナの起動**
   ```bash
   docker-compose up -d
   ```

2. **コンテナに入る**
   ```bash
   docker-compose exec ros2 bash
   ```

3. **ROS2ノードの実行**
   ```bash
   cd /workspace
   source install/setup.bash
   ros2 run <package_name> <executable_name>
   ```

4. **トピックの確認**
   ```bash
   ros2 topic list
   ros2 topic echo /chatter
   ```

5. **コンテナの停止**
   ```bash
   docker-compose down
   ```

### 開発のヒント

- `workspace/src/`ディレクトリのみがホストとコンテナで共有されています
- ホスト側でコードを編集すると、コンテナ内でも反映されます
- コードを変更した後は、コンテナ内で `colcon build` を実行してください
- `build/`、`install/`、`log/`ディレクトリはコンテナ内でのみ生成され、ホストには反映されません

### C++パッケージの作成

新しいC++パッケージを作成する場合：

```bash
docker-compose exec ros2 bash
cd /workspace/src
ros2 pkg create --build-type ament_cmake <package_name> --dependencies rclcpp std_msgs
```

### Pythonパッケージの作成

新しいPythonパッケージを作成する場合：

```bash
docker-compose exec ros2 bash
cd /workspace/src
ros2 pkg create --build-type ament_python <package_name> --dependencies rclpy std_msgs
```

## トラブルシューティング

### ROS2ノードが見つからない
- ワークスペースをビルドしたか確認: `colcon build`
- セットアップファイルをソースしたか確認: `source install/setup.bash`

### Foxglove Studioに接続できない
- Foxglove Bridgeが起動しているか確認（別ターミナルで実行中であることを確認）
- ポート8765が開いているか確認: `lsof -i :8765`（Macの場合）
- ROS_DOMAIN_IDが一致しているか確認（デフォルトは0）
- Foxglove BridgeとROS2ノードが同じROS_DOMAIN_IDを使用しているか確認

### ネットワークエラー
- Dockerネットワークが正しく設定されているか確認
- `docker-compose down` してから `docker-compose up -d` で再起動

## ファイル構成

```
.
├── README.md                 # このファイル
├── docker-compose.yml        # Docker Compose設定
├── Dockerfile                # ROS2 Dockerイメージ定義
├── .dockerignore            # Dockerビルド時の除外ファイル
├── .gitignore               # Git除外ファイル
└── workspace/               # ROS2ワークスペース
    └── src/                  # ソースコード（ホストと共有）
        ├── talker_py/       # Python Talkerノード
        ├── listener_py/     # Python Listenerノード
        └── cpp_talker/      # C++ Talkerノード
```

**注意**: `build/`、`install/`、`log/`ディレクトリはコンテナ内でのみ生成され、ホストには反映されません。これにより、ホスト側のディスク容量を節約できます。

## 技術詳細

### インストール済みパッケージ

- **ROS2 Humble**: 基本ROS2環境
- **Python開発環境**: python3-pip, python3-colcon-common-extensions
- **C++開発環境**: build-essential, cmake, g++, gcc
- **ROS2 C++ライブラリ**: ros-humble-rclcpp
- **Foxglove Bridge**: ros-humble-foxglove-bridge

### 環境変数

- `ROS_DOMAIN_ID`: ROS2のドメインID（デフォルト: 0）
  - 同じDOMAIN_IDを持つノード同士のみ通信可能
  - `.env`ファイルまたは`docker-compose.yml`で設定可能

