{
  lib,
  pkgs,
  specs,
  scripts,
}:
let
  specData = lib.mapAttrsToList (specName: spec: {
    name = specName;
    pname = spec.plugin.pname;
    version = spec.plugin.version or "unknown";
    godotVersions = spec.supported;
  }) specs;

  specFile = pkgs.writeText "install-plugins-spec.json" (lib.toJSON specData);
in
pkgs.runCommand "install-plugins-e2e"
  {
    nativeBuildInputs = with pkgs; [
      gitMinimal
      python3
    ];
  }
  ''
    python3 ${./scripts/check-install-plugins.py} \
      --installer ${lib.escapeShellArg "${lib.getExe scripts.install-plugins}"} \
      --spec ${specFile}
    echo "passed" > "$out"
  ''
