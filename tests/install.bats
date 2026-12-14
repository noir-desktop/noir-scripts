#!/usr/bin/env bats

# install.sh copies bin/ into a prefix and removes it again.

load test_helper

INSTALL="$PROJECT_ROOT/install.sh"

setup() {
    TEST_DIR="$(temp_make)"
    export XDG_DATA_HOME="$TEST_DIR/xdg"
}

teardown() {
    temp_del "$TEST_DIR"
}

@test "install puts every script in bin and the titled ones in the scripts dir" {
    run sh "$INSTALL" --prefix "$TEST_DIR/prefix"
    assert_success
    for name in clip-clear clip-pick obsidian-note translate; do
        [ -x "$TEST_DIR/prefix/bin/$name" ] || { echo "missing: bin/$name"; return 1; }
        [ "$(stat -c '%a' "$TEST_DIR/prefix/bin/$name")" = "755" ] || return 1
    done
    for name in clip-clear translate; do
        [ -x "$TEST_DIR/xdg/noir-launcher/scripts/$name" ] || { echo "missing: scripts/$name"; return 1; }
    done
    [ ! -e "$TEST_DIR/xdg/noir-launcher/scripts/clip-pick" ]
    [ ! -e "$TEST_DIR/xdg/noir-launcher/scripts/obsidian-note" ]
}

@test "uninstall removes the installed files and a second run exits 0" {
    sh "$INSTALL" --prefix "$TEST_DIR/prefix"
    run sh "$INSTALL" --prefix "$TEST_DIR/prefix" --uninstall
    assert_success
    [ ! -e "$TEST_DIR/prefix/bin/clip-clear" ]
    [ ! -e "$TEST_DIR/xdg/noir-launcher/scripts/translate" ]
    run sh "$INSTALL" --prefix "$TEST_DIR/prefix" --uninstall
    assert_success
}

@test "an unknown option prints the usage to stderr and exits 2" {
    run sh "$INSTALL" --bogus
    assert_failure
    [ "$status" -eq 2 ]
    [[ "$output" == *"Usage:"* ]]
}

@test "-h prints the usage and exits 0" {
    run sh "$INSTALL" -h
    assert_success
    [[ "$output" == *"Usage:"* ]]
}

@test "no HOME and no prefix exits 1 with a message" {
    run env -u HOME XDG_DATA_HOME="$TEST_DIR/xdg" sh "$INSTALL"
    assert_failure
    [ "$status" -eq 1 ]
}
