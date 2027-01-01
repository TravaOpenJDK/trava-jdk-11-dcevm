#!/usr/bin/env bash
# Installs what building JDK 11 needs on AlmaLinux 8.
set -euo pipefail
# The image may be older than the current CA certificates, which end up in the JDK.
dnf upgrade -y -q ca-certificates
# PowerTools has libstdc++-static.
dnf install -y -q --enablerepo=powertools \
  git tar gzip zip unzip which file diffutils findutils make autoconf gcc gcc-c++ libstdc++-static \
  ca-certificates \
  java-11-openjdk-devel \
  alsa-lib-devel cups-devel fontconfig-devel \
  libX11-devel libXext-devel libXrender-devel libXrandr-devel libXtst-devel libXt-devel libXi-devel
