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
  format = name: p: "- [${name}](${source p}) (${p.version or "unknown"})";
in
lib.concatStringsSep "\n" (lib.mapAttrsToList format plugins)
