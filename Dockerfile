FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive
ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        clang \
        clang-format \
        clang-tidy \
        cmake \
        gdb \
        git \
        lldb \
        ninja-build \
    && rm -rf /var/lib/apt/lists/*

ENV CC=clang \
    CXX=clang++

# Replace the image's default "ubuntu" user so file ownership in the
# mounted source tree matches the host user. Reuse the group if the GID
# already exists (e.g. GID 20 on macOS).
RUN userdel -r ubuntu 2>/dev/null || true \
    && (getent group ${USER_GID} >/dev/null || groupadd --gid ${USER_GID} ${USERNAME}) \
    && useradd --uid ${USER_UID} --gid ${USER_GID} -m -s /bin/bash ${USERNAME}

USER ${USERNAME}
WORKDIR /workspace/CoreLM
