{
  lib,
  stdenv,
  fetchzip,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "orchestrator";
  version = "2.5";

  # For now, using pre-built binaries is simpler than building from source and
  # it includes all platforms.
  src = fetchzip {
    url = "https://github.com/CraterCrash/godot-orchestrator/releases/download/v${finalAttrs.version}.stable/godot-orchestrator-v${finalAttrs.version}-stable-plugin.zip";
    hash = "sha256-sw79r1m1N5fWunpviooCeRv8ucuDzDSW/UIpOYZEN8k=";
  };

  installPhase = ''
    runHook preInstall

    mv orchestrator $out

    runHook postInstall
  '';

  meta = {
    description = "Visual scripting solution for Godot";
    homepage = "https://github.com/CraterCrash/godot-orchestrator";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ eljamm ];
  };

  passthru = {
    # Orchestrator release lines are tied to Godot minor versions:
    #
    # v2.6.x -> Godot 4.8.x
    # v2.5.x -> Godot 4.7.x
    # v2.4.x -> Godot 4.6.x
    #
    # Until we can handle multi-version plugins with Nix, this derivation will
    # keep targeting the latest stable plugin version.
    godotVersions = [
      "4.7"
    ];

    # The plugin leaks editor UI resources and RIDs at editor exit, but it
    # loads and works. Allow only those shutdown diagnostics in the runtime
    # test.
    allowShutdownLeaks = true;
  };
})
