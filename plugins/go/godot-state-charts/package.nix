{
  lib,
  stdenv,
  fetchFromGitHub,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "godot_state_charts";
  version = "0.22.5";

  src = fetchFromGitHub {
    owner = "derkork";
    repo = "godot-statecharts";
    tag = "v${finalAttrs.version}";
    hash = "sha256-siEqOoOsBWKeOM+GnRDJRGYAAkAkqwWtO56UR5nzZWU=";
  };

  installPhase = ''
    runHook preInstall

    mv addons/godot_state_charts $out

    runHook postInstall
  '';

  meta = {
    description = "Simple, yet powerful state charts library for Godot";
    homepage = "https://github.com/derkork/godot-statecharts";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eljamm ];
  };

  passthru = {
    # NOTE:
    # - Upstream supports Godot 4.0.4 or later, but only versions available in
    #   the pinned nixpkgs are listed.
    # - Godot 4.3 fails to load preloaded SVG icons when the plugin is enabled
    #   during the first editor scan.
    # - Godot 4.4 reports leaked objects and resources at editor exit.
    godotVersions = [
      "4.5"
      "4.6"
      "4.7"
      "4.8"
    ];
  };
})
