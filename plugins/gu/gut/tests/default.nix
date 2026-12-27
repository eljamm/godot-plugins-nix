{
  lib,
  default,
  plugin,
  editorSettings,

  runCommand,
  coreutils,
  python3,
}:
let
  inherit (default)
    devLib
    ;

  availableVersions = lib.filter (
    version: devLib.godotForVersion version != null
  ) plugin.godotVersions;

  mkCheck =
    version:
    let
      godot = devLib.godotForVersion version;
      suffix = devLib.versionSuffix version;
    in
    runCommand "gut-cli-test-godot-${suffix}"
      {
        nativeBuildInputs = [
          coreutils
          python3
        ];
      }
      ''
        work="$(mktemp -d)"
        trap 'rm -rf "$work"' EXIT

        project="$work/project"
        mkdir -p "$project/addons"
        cp -r ${plugin} "$project/addons/gut"
        cp -r ${./fixtures}/. "$project/"
        chmod -R u+w "$project"

        export HOME="$work/home"
        export XDG_CONFIG_HOME="$work/config"
        export XDG_DATA_HOME="$work/data"
        export XDG_CACHE_HOME="$work/cache"
        mkdir -p "$HOME" "$XDG_CONFIG_HOME/godot" "$XDG_DATA_HOME" "$XDG_CACHE_HOME"
        cp ${editorSettings} \
          "$XDG_CONFIG_HOME/godot/editor_settings-${version}.tres"

        if ! timeout 60 ${godot}/bin/godot --headless --editor --quit \
          --path "$project" > "$work/import.log" 2>&1; then
          cat "$work/import.log" >&2
          echo "GUT project import failed" >&2
          exit 1
        fi

        run_gut() {
          local test_script="$1"
          local report="$2"
          local log="$3"
          timeout 60 ${godot}/bin/godot --headless --path "$project" \
            -s res://addons/gut/gut_cmdln.gd \
            "-gtest=$test_script" -gexit -gconfig= \
            "-gjunit_xml_file=$report" > "$log" 2>&1
        }

        if ! run_gut res://test/test_pass.gd "$work/pass.xml" "$work/pass.log"; then
          cat "$work/pass.log" >&2
          echo "GUT pass test exited unsuccessfully" >&2
          exit 1
        fi
        python3 ${./check-junit.py} "$work/pass.xml" 0 test_passes

        set +e
        run_gut res://test/test_fail.gd "$work/fail.xml" "$work/fail.log"
        fail_status=$?
        set -e
        if [ "$fail_status" -eq 0 ]; then
          cat "$work/fail.log" >&2
          echo "GUT failing test unexpectedly exited successfully" >&2
          exit 1
        fi
        python3 ${./check-junit.py} "$work/fail.xml" 1 test_fails

        echo "GUT CLI check passed" > "$out"
      '';
in
lib.listToAttrs (
  map (
    version: lib.nameValuePair "cli-godot-${devLib.versionSuffix version}" (mkCheck version)
  ) availableVersions
)
