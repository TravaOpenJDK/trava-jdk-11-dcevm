#!/usr/bin/env bash
# Builds a DCEVM JDK from a source checkout and bundles HotswapAgent.
#
# Usage: scripts/build.sh <source-dir> <output-dir>
# Environment:
#   BOOT_JDK               JDK used to run the build (required)
#   CACERTS_FILE           keystore with the CA certificates to bundle (required)
#   VERSION_BUILD          build number, the part after "+" (default: 1)
#   HOTSWAP_AGENT_VERSION  HotswapAgent release on Maven Central (default: 2.0.5)
#   ARCHIVE_NAME           name of the package without extension
set -euo pipefail

mkdir -p "$2"
src=$(cd "$1" && pwd)
out=$(cd "$2" && pwd)
: "${BOOT_JDK:?BOOT_JDK is not set}"
: "${CACERTS_FILE:?CACERTS_FILE is not set}"
version_build=${VERSION_BUILD:-1}
ha_version=${HOTSWAP_AGENT_VERSION:-2.0.5}
archive=${ARCHIVE_NAME:-Openjdk11u-dcevm-linux-x64}

# Fetch the agent first: a wrong version should fail now, not after the long build.
agents=$(mktemp -d)
trap 'rm -rf "$agents"' EXIT
maven=https://repo1.maven.org/maven2/org/hotswapagent
for artifact in hotswap-agent hotswap-agent-core; do
  url=$maven/$artifact/$ha_version/$artifact-$ha_version.jar
  curl -fsSL --retry 3 -o "$agents/$artifact.jar" "$url"
  sha1=$(curl -fsSL --retry 3 "$url.sha1")
  echo "${sha1%% *}  $agents/$artifact.jar" | sha1sum -c -
done

cd "$src"
bash configure \
  --with-boot-jdk="$BOOT_JDK" \
  --with-debug-level=release \
  --with-native-debug-symbols=none \
  --with-freetype=bundled \
  --with-stdc++lib=static \
  --with-cacerts-file="$CACERTS_FILE" \
  --disable-warnings-as-errors \
  --with-vendor-name=TravaOpenJDK \
  --with-vendor-url=https://github.com/TravaOpenJDK \
  --with-vendor-bug-url=https://github.com/TravaOpenJDK/trava-jdk-11-dcevm/issues \
  --with-vendor-vm-bug-url=https://github.com/TravaOpenJDK/trava-jdk-11-dcevm/issues \
  --with-version-pre= \
  --with-version-opt= \
  --with-version-build="$version_build"
make images

image=$(echo "$src"/build/*/images/jdk)
if [ ! -x "$image/bin/java" ]; then
  echo "Expected exactly one built JDK, found: $image" >&2
  exit 1
fi
if ! cmp "$CACERTS_FILE" "$image/lib/security/cacerts"; then
  echo "The JDK does not contain the CA certificates from $CACERTS_FILE" >&2
  exit 1
fi
version=$(sed -n 's/^JAVA_VERSION="\(.*\)"$/\1/p' "$image/release")
name="dcevm-$version+$version_build"

rm -rf "${out:?}/$name"
cp -a "$image" "$out/$name"
# Sample applications, which the earlier releases did not include either.
rm -rf "$out/$name/demo"
# The JVM looks for exactly these file names.
mkdir -p "$out/$name/lib/hotswap"
cp "$agents"/hotswap-agent.jar "$agents"/hotswap-agent-core.jar "$out/$name/lib/hotswap/"
chmod 644 "$out/$name"/lib/hotswap/*.jar

tar -C "$out" -czf "$out/$archive.tar.gz" "$name"
(cd "$out" && sha256sum "$archive.tar.gz" > "$archive.tar.gz.sha256")
echo "Built $out/$archive.tar.gz ($name, HotswapAgent $ha_version)"
