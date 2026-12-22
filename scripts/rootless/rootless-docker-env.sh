# Rootless Docker environment (full subordinate UID/GID mapping via setuid newuidmap/newgidmap)
export PATH="$HOME/.local/rootless/bin:$HOME/.local/bin:$PATH"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/1000}"
export DOCKER_HOST="unix://$XDG_RUNTIME_DIR/docker.sock"
export DOCKERD_ROOTLESS_ROOTLESSKIT_STATE_DIR="$XDG_RUNTIME_DIR/dockerd-rootless"
export DOCKERD_ROOTLESS_ROOTLESSKIT_NET=slirp4netns
export DOCKERD_ROOTLESS_ROOTLESSKIT_PORT_DRIVER=builtin
export DOCKERD_ROOTLESS_ROOTLESSKIT_DETACH_NETNS="${DOCKERD_ROOTLESS_ROOTLESSKIT_DETACH_NETNS:-false}"
