{
  lib,
  callPackage,
  ...
}:

let
  plugin-matrix = callPackage ./plugin-matrix.nix { };
  activeSpecs = lib.filterAttrs (_: spec: !spec.broken) plugin-matrix.specs;

  tests = {
    layout = callPackage ./layout-tests.nix {
      specs = activeSpecs;
    };

    runtime = callPackage ./runtime-tests.nix {
      specs = activeSpecs;

      inherit (plugin-matrix)
        godotForVersion
        versionSuffix
        ;
    };
  };
in

{
  install-plugins-e2e = callPackage ./install-test.nix {
    specs = activeSpecs;
  };

  plugin-tests-report = callPackage ./report.nix {
    specs = plugin-matrix.specs;

    inherit (tests.runtime)
      results
      ;
  };
}
// tests.layout
// tests.runtime.checks
