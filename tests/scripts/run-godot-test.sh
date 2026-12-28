#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: run-godot-test.sh --plugin DIR --pname NAME --godot BIN --godot-version VERSION [OPTIONS]

Options:
    --tests-dir DIR       Repository tests directory (default: parent of scripts/)
    --plugin DIR          Built plugin directory
    --pname NAME          Addon directory name under addons/
    --godot BIN           Godot executable
    --godot-version VER   Godot version (major.minor), used for editor settings
    --checks FILE         Optional GDScript checks file
    --allow-shutdown-leaks  Ignore leak diagnostics logged after PASS
EOF
}

die() {
    echo "godot plugin test failed: $*" >&2
    exit 1
}

show_log_and_die() {
    echo "godot plugin test failed: $*" >&2
    echo "--- Godot log ---" >&2
    cat "$log" >&2
    exit 1
}

default_tests_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tests_dir="$default_tests_dir"
plugin=""
pname=""
godot=""
godot_version=""
checks=""
allow_shutdown_leaks=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --tests-dir)
            tests_dir="$2"
            shift 2
            ;;
        --plugin)
            plugin="$2"
            shift 2
            ;;
        --pname)
            pname="$2"
            shift 2
            ;;
        --godot)
            godot="$2"
            shift 2
            ;;
        --godot-version)
            godot_version="$2"
            shift 2
            ;;
        --checks)
            checks="$2"
            shift 2
            ;;
        --allow-shutdown-leaks)
            allow_shutdown_leaks=true
            shift
            ;;
        --help | -h)
            usage
            exit 0
            ;;
        *)
            die "unknown argument: $1"
            ;;
    esac
done

[[ -n "$plugin" ]] || die "--plugin is required"
[[ -n "$pname" ]] || die "--pname is required"
[[ -n "$godot" ]] || die "--godot is required"
[[ -n "$godot_version" ]] || die "--godot-version is required"

work_base="${NIX_BUILD_TOP:-${TMPDIR:-/tmp}}"
work="$(mktemp -d "$work_base/godot-plugin-test.XXXXXX")"
trap 'rm -rf "$work"' EXIT

project="$work/project"
log="$work/godot.log"

create_project() {
    mkdir -p "$project/addons"
    cp -r "$plugin" "$project/addons/$pname"
    chmod -R u+w "$project"

    local harness_dir="$tests_dir/harness"
    mkdir -p "$project/addons/_test_harness"
    cp "$harness_dir/plugin.cfg" "$harness_dir/test_harness.gd" "$project/addons/_test_harness/"

    if [[ -n "$checks" ]]; then
        cp "$checks" "$project/test_checks.gd"
    fi

    local enabled='"res://addons/_test_harness/plugin.cfg"'
    if [[ -f "$project/addons/$pname/plugin.cfg" ]]; then
        enabled+=", \"res://addons/$pname/plugin.cfg\""
    fi

    sed "s|@ENABLED_PLUGINS@|$enabled|" \
        "$tests_dir/fixtures/project.godot" > "$project/project.godot"
}

setup_environment() {
    export HOME="$work/home"
    export XDG_CONFIG_HOME="$work/config"
    export XDG_DATA_HOME="$work/data"
    export XDG_CACHE_HOME="$work/cache"
    mkdir -p "$HOME" "$XDG_CONFIG_HOME/godot" "$XDG_DATA_HOME" "$XDG_CACHE_HOME"

    # Godot 4.5 can default this to boolean false and log an mbedTLS error.
    cp "$tests_dir/fixtures/editor_settings.tres" \
        "$XDG_CONFIG_HOME/godot/editor_settings-${godot_version}.tres"
}

run_godot() {
    set +e
    timeout 60 "$godot" --headless --editor --path "$project" > "$log" 2>&1
    local status=$?
    set -e

    if [[ "$status" -ne 0 ]]; then
        show_log_and_die "Godot exited with status $status ($pname, Godot $godot_version)"
    fi
}

check_log() {
    if ! grep -q "__GODOT_PLUGIN_TEST_PASS__" "$log"; then
        show_log_and_die "test harness did not report PASS ($pname, Godot $godot_version)"
    fi

    # Optionally ignore only leak diagnostics logged after PASS; all other
    # errors remain fatal.
    local errors
    errors="$(
        awk -v allow_shutdown_leaks="$allow_shutdown_leaks" '
            /__GODOT_PLUGIN_TEST_PASS__/ {
                passed = 1
                next
            }
            !/(^|: )(USER )?ERROR:|SCRIPT ERROR/ {
                next
            }
            allow_shutdown_leaks == "true" && passed &&
                /^ERROR: .*(were leaked at exit|still in use at exit)\.$/ {
                next
            }
            { print }
        ' "$log"
    )"

    if [[ -n "$errors" ]]; then
        show_log_and_die "Godot reported errors ($pname, Godot $godot_version)"
    fi
}

create_project
setup_environment
run_godot
check_log

# Preserve the Godot log in the caller's output even on success.
cat "$log"
