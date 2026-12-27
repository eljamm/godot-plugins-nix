{
  lib,
  pkgs,
  specs,
  results,
}:
let
  reportSpecData = lib.mapAttrsToList (specName: spec: {
    name = specName;
    broken = spec.broken;
    supported = spec.supported;
    expected = if spec.broken then [ ] else spec.tested;
    skipped =
      if spec.broken then
        [ ]
      else
        map (version: {
          inherit version;
          reason = "no nixpkgs Godot";
        }) spec.skipped;
  }) specs;

  reportSpec = pkgs.writeText "report-spec.json" (lib.toJSON reportSpecData);

  resultArgs = lib.concatStringsSep " " (
    map (result: "--result ${lib.escapeShellArg (toString result)}") (lib.attrValues results)
  );
in
pkgs.runCommand "godot-plugin-test-report"
  {
    # Building the report builds every test result derivation first.
    nativeBuildInputs = [ pkgs.python3 ] ++ lib.attrValues results;
  }
  ''
    mkdir -p "$out"
    python3 ${./scripts/generate-report.py} \
      --spec ${reportSpec} \
      --output "$out" \
      ${resultArgs}
  ''
