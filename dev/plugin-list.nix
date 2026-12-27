{
  root ? ./..,
  default ? import root { },
  lib ? default.lib,
}:
let
  plugins = lib.removeAttrs default.plugins [
    "override"
    "overrideDerivation"
  ];
  rootPath = toString root;
  source = p: lib.removePrefix "${rootPath}/" (lib.head (lib.split ":" p.meta.position));
  format =
    name: p:
    let
      path = source p;
      description = p.meta.description or null;
      summary = "<strong>${name}</strong>" + lib.optionalString (description != null) " - ${description}";
    in
    ''
      <details>
      <summary>${summary}</summary>

      - **Version**: `${p.version or "unknown"}`
      - **Supported Godot versions**: `${lib.concatStringsSep ", " (p.godotVersions or [ ])}`
      - **Homepage**: ${p.meta.homepage or "unknown"}
      - **Nix**: [${path}](${path})

      </details>
    '';
in
lib.concatStringsSep "\n" (lib.mapAttrsToList format plugins)
