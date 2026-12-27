{
  lib,
  pkgs,
  default,
  ...
}:

let
  plugins = lib.filterAttrs (_: lib.isDerivation) default.plugins;

  versionSuffix = version: lib.replaceStrings [ "." ] [ "_" ] version;

  godotForVersion =
    version:
    let
      attr = "godot_${versionSuffix version}";
    in
    pkgs.${attr} or null;

  specFor =
    name: plugin:
    let
      hasGodot = version: godotForVersion version != null;
      supported = plugin.godotVersions or [ ];
      supportedHasGodot = lib.partition hasGodot supported;
    in
    {
      inherit
        name
        plugin
        supported
        ;
      testCheck = plugin.godotTestCheck or null;
      tested = supportedHasGodot.right;
      skipped = supportedHasGodot.wrong;
      broken = plugin.meta.broken or false;
    };

  specs = lib.mapAttrs specFor plugins;
in

{
  inherit
    specs
    godotForVersion
    versionSuffix
    ;
}
