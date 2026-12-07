#!/usr/bin/env bats

setup() {
  set -eu -o pipefail
  export DIR="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." >/dev/null 2>&1 && pwd)"
  export PROJNAME=test-ddev-pi
  export TESTDIR=~/tmp/$PROJNAME
  mkdir -p "$TESTDIR"
  export DDEV_NONINTERACTIVE=true
  export DDEV_NO_INSTRUMENTATION=true
  ddev delete -Oy "$PROJNAME" >/dev/null 2>&1 || true
  cd "$TESTDIR"
  ddev config --project-name="$PROJNAME" --project-type=php --docroot=public
  ddev start -y >/dev/null
}

health_checks() {
  ddev exec "pi --version"
  ddev pi --version
  ddev exec "pi list" | grep -q "npm:pi-ask-user"
  ddev exec "grep -q '\"/var/www/html\": true' ~/.pi/agent/trust.json"
}

teardown() {
  set -eu -o pipefail
  ddev delete -Oy "$PROJNAME" >/dev/null 2>&1
  [ "$TESTDIR" != "" ] && rm -rf "$TESTDIR"
}

@test "install from directory" {
  set -eu -o pipefail
  echo "# ddev add-on get $DIR with project $PROJNAME in $TESTDIR ($(pwd))" >&3
  ddev add-on get "$DIR"
  ddev restart -y >/dev/null
  health_checks
}

@test "survives a restart" {
  set -eu -o pipefail
  ddev add-on get "$DIR"
  ddev restart -y >/dev/null
  ddev restart -y >/dev/null
  health_checks
}
