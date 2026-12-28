{
  lib,
  stdenv,
  plugins,

  # tests
  callPackage,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "hanpeki_gdlogger_bridge";
  version = "0.1.0";

  src = ./addon;

  installPhase = ''
    runHook preInstall

    cp -r . $out

    runHook postInstall
  '';

  meta = {
    description = "Hanpeki logger transport that forwards messages to GDLogger";
    homepage = "https://github.com/eljamm/godot-plugins-nix";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eljamm ];
  };

  passthru = {
    # This bridge depends on APIs from both plugins.
    godotVersions = [
      "4.7"
      "4.8"
    ];

    tests = callPackage ./tests {
      plugin = finalAttrs.finalPackage;
      gdlogger = plugins.gdlogger;
      hanpeki = plugins.hanpeki-godot-logger;
    };
  };
})
