{
  lib,
  stdenv,
  fetchFromGitHub,

  # tests
  callPackage,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "gut";
  version = "9.7.1";

  src = fetchFromGitHub {
    owner = "bitwes";
    repo = "Gut";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ml+GJgfxSn7paO7EM2ctJIQxpsJQkr1UjNL1Y8txldE=";
  };

  installPhase = ''
    runHook preInstall

    mv addons/gut $out

    runHook postInstall
  '';

  meta = {
    description = "Unit testing framework for Godot";
    homepage = "https://github.com/bitwes/Gut";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eljamm ];
  };

  passthru = {
    # GUT release lines are tied to Godot minor versions:
    #
    #   9.7.1 -> Godot 4.7.x
    #   9.6.1 -> Godot 4.6.x
    #   9.5.0 -> Godot 4.5.x
    #   9.4.0 -> Godot 4.3.x-4.4.x
    #
    # Until we can handle multi-version plugins with Nix, this derivation will
    # keep targeting the latest stable plugin version.
    godotVersions = [
      "4.7"
    ];

    tests = callPackage ./tests {
      plugin = finalAttrs.finalPackage;
      editorSettings = ../../../tests/fixtures/editor_settings.tres;
    };
  };
})
