{
  lib,
  stdenv,
  fetchFromGitHub,

  # tests
  callPackage,
}:

# NOTE:
# This package provides only the GDScript editor addon.
# Testing C# projects additionally requires the GdUnit4Net NuGet API and
# VSTest adapter, which are separate upstream projects and are not packaged
# here yet.

stdenv.mkDerivation (finalAttrs: {
  pname = "gdUnit4";
  version = "6.2.3";

  src = fetchFromGitHub {
    owner = "godot-gdunit-labs";
    repo = "gdUnit4";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Cxe71i9tu85Dtyy8G1xf/AU9g2/Zw/P5JAwzTtuHcso=";
  };

  installPhase = ''
    runHook preInstall

    mv addons/gdUnit4 $out

    runHook postInstall
  '';

  meta = {
    description = "Unit testing framework for Godot scripts and scenes";
    homepage = "https://github.com/godot-gdunit-labs/gdUnit4";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eljamm ];
  };

  passthru = {
    godotVersions = [
      "4.5"
      "4.6"
      "4.7"
    ];

    tests = callPackage ./tests {
      plugin = finalAttrs.finalPackage;
      editorSettings = ../../../tests/fixtures/editor_settings.tres;
    };
  };
})
