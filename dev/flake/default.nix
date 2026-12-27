{
  lib,
  inputs,
  default,
  ...
}:
let
  flake-utils = inputs.flake-utils.lib;

  flattenFlakeAttrs =
    attrs:
    lib.pipe attrs [
      (flake-utils.flattenTree)
      (lib.filterAttrs (_: v: lib.isDerivation v && !v.meta.broken or false))
    ];

  flake.perSystem = {
    formatter = default.formatter.package;

    devShells = default.shells;
    packages = flattenFlakeAttrs (default.devPkgs // default.plugins // default.scripts);

    checks = flake.perSystem.packages;

    legacyPackages = {
      packages = default.devPkgs;
    };
  };

  flake.systemAgnostic = {
    inherit (default) overlays;
  };
in
flake
