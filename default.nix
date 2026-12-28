{
  flake-inputs ? import (fetchTarball {
    url = "https://github.com/fricklerhandwerk/flake-inputs/tarball/4.1.0";
    sha256 = "1j57avx2mqjnhrsgq3xl7ih8v7bdhz1kj3min6364f486ys048bm";
  }),
  flakeSelf ? flake-inputs.import-flake { src = ./.; },
  inputs ? flakeSelf.inputs,
  system ? builtins.currentSystem,
  pkgs ? import inputs.nixpkgs {
    config = { };
    overlays = [ ];
    inherit system;
  },
  lib ? import "${inputs.nixpkgs}/lib",
}:
let
  devLib = import ./dev/lib.nix { inherit lib; };

  default = devLib.customScope pkgs.newScope (self: {
    inherit
      lib
      devLib
      pkgs
      flake
      flakeSelf
      system
      inputs
      default # recurse scope
      ;

    formatter = self.import ./dev/formatter.nix { };
    shells = self.import ./dev/shells.nix { };

    plugins = self.import ./plugins { };
    scripts = self.import ./scripts { };
    testLib = self.import ./tests/lib.nix { };
    tests = self.import ./tests { };

    devPkgs = {
      pluginCompat = self.import ./dev/plugin-compatibility.nix { };
    };

    overlays.default = final: prev: self.devPkgs;
  });

  flake = default.import ./dev/flake { };

  # return final scope, with computed and non-recursive attributes
  finalScope = default.fix default;
in
finalScope // default.plugins
