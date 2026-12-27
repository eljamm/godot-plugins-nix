{
  lib,
  default,
  ...
}:

let
  plugin-matrix = default.import ./plugin-matrix.nix { };
  activeSpecs = lib.filterAttrs (_: spec: !spec.broken) plugin-matrix.specs;

  tests = {
    layout = default.import ./layout-tests.nix {
      specs = activeSpecs;
    };

    runtime = default.import ./runtime-tests.nix {
      specs = activeSpecs;

      inherit (plugin-matrix)
        godotForVersion
        versionSuffix
        ;
    };

    passthru = lib.concatMapAttrs (
      name: plugin:
      lib.mapAttrs' (testName: lib.nameValuePair "${name}-${testName}") (plugin.tests or { })
    ) default.plugins;
  };
in

{
  install-plugins-e2e = default.import ./install-test.nix {
    specs = activeSpecs;
  };

  plugin-tests-report = default.import ./report.nix {
    specs = plugin-matrix.specs;

    inherit (tests.runtime)
      results
      ;
  };
}
// tests.layout
// tests.runtime.checks
// tests.passthru
