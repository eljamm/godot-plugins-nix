{
  lib,
  default,
  ...
}:

let
  inherit (default)
    devLib
    ;

  inherit (devLib)
    godotForVersion
    versionSuffix
    ;

  plugins = lib.filterAttrs (_: lib.isDerivation) default.plugins;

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
      allowShutdownLeaks = plugin.allowShutdownLeaks or false;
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
