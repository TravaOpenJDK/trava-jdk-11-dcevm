#!/usr/bin/env bash
# Installs what building JDK 11 needs on AlmaLinux 8.
set -euo pipefail
dnf install -y -q \
  git tar gzip zip unzip which file diffutils findutils make autoconf gcc gcc-c++ \
  java-11-openjdk-devel \
  alsa-lib-devel cups-devel fontconfig-devel \
  libX11-devel libXext-devel libXrender-devel libXrandr-devel libXtst-devel libXt-devel libXi-devel
