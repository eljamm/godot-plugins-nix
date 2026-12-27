{
  default,
  pkgs,
  lib,
  ...
}:
let
  plugins = lib.filterAttrs (_: lib.isDerivation) default.plugins;

  versionPattern = "[0-9]+\\.[0-9]+";

  validate =
    name: p:
    let
      versions = p.godotVersions or null;
    in
    if versions == null then
      [ "${name}: missing passthru.godotVersions" ]
    else if !lib.isList versions || versions == [ ] then
      [ "${name}: passthru.godotVersions must be a non-empty list" ]
    else
      lib.optionals (lib.any (v: !lib.isString v || lib.match versionPattern v == null) versions) [
        "${name}: passthru.godotVersions entries must be major.minor strings"
      ]
      ++ lib.optionals (lib.length (lib.unique versions) != lib.length versions) [
        "${name}: passthru.godotVersions contains duplicate versions"
      ];

  errors = lib.concatLists (lib.mapAttrsToList validate plugins);

  report = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (name: p: "${name}: Godot ${lib.concatStringsSep ", " p.godotVersions}") plugins
  );
in
pkgs.runCommand "check-godot-plugin-compatibility" { } (
  if errors != [ ] then
    ''
      cat >&2 <<'EOF'
      ${lib.concatStringsSep "\n" errors}
      EOF
      exit 1
    ''
  else
    ''
      cat > $out <<'EOF'
      ${report}
      EOF
    ''
)
