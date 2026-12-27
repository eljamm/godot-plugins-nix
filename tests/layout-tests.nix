{
  lib,
  pkgs,
  specs,
}:
let
  mkLayoutTest =
    spec:
    pkgs.runCommand "${spec.name}-layout"
      {
        nativeBuildInputs = with pkgs; [
          glibc.bin
          python3
        ];
      }
      ''
        python3 ${./scripts/layout-check.py} \
          --pname ${lib.escapeShellArg spec.plugin.pname} \
          ${lib.escapeShellArg (toString spec.plugin)}
        echo "layout ok" > "$out"
      '';
in
lib.mapAttrs' (name: spec: lib.nameValuePair "${name}-layout" (mkLayoutTest spec)) specs
