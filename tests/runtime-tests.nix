{
  lib,
  pkgs,
  specs,
  godotForVersion,
  versionSuffix,
}:
let
  mkTestName = name: godotVersion: "${name}-godot-${versionSuffix godotVersion}";

  # Result derivations always succeed so the report can collect failed tests.
  # The corresponding check derivation enforces pass/fail for each test.
  mkResult =
    spec: godotVersion:
    let
      name = mkTestName spec.name godotVersion;
      godot = godotForVersion godotVersion;
    in
    pkgs.runCommand "${name}-result"
      {
        nativeBuildInputs = with pkgs; [
          coreutils
          gawk
          gnugrep
        ];
      }
      ''
        mkdir -p "$out"

        set +e
        bash ${./scripts/run-godot-test.sh} \
          --tests-dir ${./.} \
          --plugin ${lib.escapeShellArg (toString spec.plugin)} \
          --pname ${spec.plugin.pname} \
          --godot ${godot}/bin/godot \
          --godot-version ${godotVersion} \
          ${lib.optionalString (spec.testCheck != null) "--checks ${spec.testCheck}"} \
          ${lib.optionalString spec.allowShutdownLeaks "--allow-shutdown-leaks"} \
          > "$out/godot.log" 2>&1
        status=$?
        set -e

        if [ "$status" -eq 0 ]; then
          state=passed
        else
          state=failed
        fi

        cat > "$out/result.json" <<EOF
        {
          "name": "${spec.name}",
          "version": "${godotVersion}",
          "status": "$state",
          "exitCode": $status,
          "log": "godot.log"
        }
        EOF
      '';

  mkResultEntry = spec: godotVersion: {
    name = mkTestName spec.name godotVersion;
    value = mkResult spec godotVersion;
  };

  results = lib.concatMapAttrs (
    _name: spec: lib.listToAttrs (map (mkResultEntry spec) spec.tested)
  ) specs;

  mkCheck =
    name: result:
    pkgs.runCommand name { nativeBuildInputs = [ pkgs.python3 ]; } ''
      python3 ${./scripts/check-runtime-result.py} ${result}
      echo "passed" > "$out"
    '';
in
{
  checks = lib.mapAttrs' (name: result: lib.nameValuePair name (mkCheck name result)) results;

  inherit
    results
    ;
}
