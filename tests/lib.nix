{
  lib,
  pkgs,
}:
let
  editorSettings = ./fixtures/editor_settings.tres;
  checkJunit = ./scripts/check-junit.py;

  versionSuffix = version: lib.replaceStrings [ "." ] [ "_" ] version;

  godotForVersion =
    version:
    let
      attr = "godot_${versionSuffix version}";
    in
    pkgs.${attr} or null;

  availableGodotVersions =
    plugin: lib.filter (version: godotForVersion version != null) plugin.godotVersions;

  # Build a check that runs a test script against an imported Godot project.
  #
  # The script runs with `work`, `project`, `godot`, and `version` set, and can
  # use:
  #   run_expect_success LOG COMMAND...
  #   run_expect_failure LOG COMMAND...
  #
  # Both helpers apply the timeout and only print LOG when the exit status does
  # not match the expectation. A timeout is never accepted as an expected
  # failure.
  mkGodotProjectCheck =
    {
      name,
      version,
      godot ? godotForVersion version,
      plugin,
      extraPlugins ? [ ],
      fixtures,
      testScript,
      timeout ? 60,
    }:
    pkgs.runCommand name
      {
        nativeBuildInputs = [
          pkgs.coreutils
          pkgs.python3
        ];
      }
      ''
        work="$(mktemp -d)"
        trap 'rm -rf "$work"' EXIT

        project="$work/project"
        mkdir -p "$project/addons"
        cp -r ${plugin} "$project/addons/${plugin.pname}"
        ${lib.concatMapStrings (extra: ''
          cp -r ${extra} "$project/addons/${extra.pname}"
        '') extraPlugins}
        cp -r ${fixtures}/. "$project/"
        chmod -R u+w "$project"

        export HOME="$work/home"
        export XDG_CONFIG_HOME="$work/config"
        export XDG_DATA_HOME="$work/data"
        export XDG_CACHE_HOME="$work/cache"
        mkdir -p "$HOME" "$XDG_CONFIG_HOME/godot" "$XDG_DATA_HOME" "$XDG_CACHE_HOME"
        cp ${editorSettings} \
          "$XDG_CONFIG_HOME/godot/editor_settings-${version}.tres"

        godot="${godot}/bin/godot"
        version="${version}"

        if ! timeout ${toString timeout} "$godot" --headless --editor --quit \
          --path "$project" > "$work/import.log" 2>&1; then
          cat "$work/import.log" >&2
          echo "Godot project import failed" >&2
          exit 1
        fi

        run_command() {
          local expectation="$1"
          local log="$2"
          shift 2

          local status=0
          timeout ${toString timeout} "$@" > "$log" 2>&1 || status=$?

          if [ "$status" -eq 124 ]; then
            cat "$log" >&2
            echo "command timed out after ${toString timeout}s: $*" >&2
            exit 1
          fi
          if [ "$expectation" = success ] && [ "$status" -ne 0 ]; then
            cat "$log" >&2
            echo "command exited with status $status: $*" >&2
            exit 1
          fi
          if [ "$expectation" = failure ] && [ "$status" -eq 0 ]; then
            cat "$log" >&2
            echo "command unexpectedly succeeded: $*" >&2
            exit 1
          fi
        }

        run_expect_success() {
          local log="$1"
          shift
          run_command success "$log" "$@"
        }

        run_expect_failure() {
          local log="$1"
          shift
          run_command failure "$log" "$@"
        }

        ${testScript}

        echo "Godot project check passed" > "$out"
      '';

  # Build one CLI check per declared Godot version available in nixpkgs.
  #
  # Checks are exposed as `cli-godot-<version>` and run `testScript` against
  # each supported Godot version.
  mkGodotCliChecks =
    {
      name,
      plugin,
      extraPlugins ? [ ],
      fixtures,
      testScript,
      timeout ? 60,
    }:
    let
      mkCheck =
        version:
        let
          suffix = versionSuffix version;
        in
        mkGodotProjectCheck {
          name = "${name}-cli-test-godot-${suffix}";
          inherit
            version
            plugin
            extraPlugins
            fixtures
            testScript
            timeout
            ;
        };
    in
    lib.listToAttrs (
      map (version: lib.nameValuePair "cli-godot-${versionSuffix version}" (mkCheck version)) (
        availableGodotVersions plugin
      )
    );
in
{
  inherit
    availableGodotVersions
    checkJunit
    editorSettings
    godotForVersion
    mkGodotCliChecks
    mkGodotProjectCheck
    versionSuffix
    ;
}
