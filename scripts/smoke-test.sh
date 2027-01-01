#!/usr/bin/env bash
# Checks enhanced class redefinition and the bundled HotswapAgent in a built JDK.
# Usage: scripts/smoke-test.sh <jdk-dir>
set -euo pipefail

jdk=$(cd "$1" && pwd)
tests=$(cd "$(dirname "$0")/../test/smoke" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

"$jdk/bin/java" -version

mkdir "$work/v1" "$work/v2"
"$jdk/bin/javac" -d "$work/v1" "$tests/v1/Target.java" "$tests/SmokeTest.java" "$tests/RedefineAgent.java"
"$jdk/bin/javac" -d "$work/v2" "$tests/v2/Target.java"
echo "autoHotswap=true" > "$work/v1/hotswap-agent.properties"
printf 'Premain-Class: RedefineAgent\nCan-Redefine-Classes: true\n' > "$work/manifest"
"$jdk/bin/jar" cfm "$work/redefine-agent.jar" "$work/manifest" -C "$work/v1" RedefineAgent.class

failed=0

# run <name> <mode> <jvm options...>
run() {
  local name=$1 mode=$2
  shift 2
  echo "::group::$name"
  # The agent mode overwrites a class file, so every run gets its own copy.
  rm -rf "$work/run"
  cp -r "$work/v1" "$work/run"
  if (cd "$work" && timeout 120 "$jdk/bin/java" "$@" -cp "$work/run" \
      SmokeTest "$mode" "$work/v2/Target.class" "$work/run/Target.class") > "$work/log" 2>&1 \
      && grep -q "SMOKE TEST PASSED" "$work/log" \
      && ! grep -q "HotswapAgent not found" "$work/log"; then
    result=PASS
  else
    result=FAIL
    failed=1
  fi
  cat "$work/log"
  # Keep the JVM crash report in the output: the work directory is removed at the end.
  for crash in "$work"/hs_err_pid*.log; do
    if [ -e "$crash" ]; then cat "$crash"; rm "$crash"; fi
  done
  echo "::endgroup::"
  echo "$result $name"
}

direct=(-javaagent:"$work/redefine-agent.jar")
for gc in UseG1GC UseSerialGC; do
  run "enhanced redefinition, $gc" direct "${direct[@]}" -XX:+AllowEnhancedClassRedefinition "-XX:+$gc"
done
run "standard redefinition rejects structural changes" standard "${direct[@]}" -XX:-AllowEnhancedClassRedefinition
for ha in fatjar core; do
  run "HotswapAgent=$ha" agent "-XX:HotswapAgent=$ha"
done

exit "$failed"
