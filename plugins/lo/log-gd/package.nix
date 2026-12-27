{
  lib,
  stdenv,
  fetchFromGitHub,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "log";
  version = "0.3.1";

  src = fetchFromGitHub {
    owner = "russmatney";
    repo = "log.gd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-x3kOONy0dxMyhTFX68nla6SmwmMVOUlztGnlssHdciU=";
  };

  patches = [
    # Upstream removes its toolbar control on plugin exit without freeing it.
    # Free it so the editor exits without leaked-object errors.
    ./free-toolbar-control.patch
  ];

  installPhase = ''
    runHook preInstall

    mv addons/log $out

    runHook postInstall
  '';

  meta = {
    description = "Pretty-printing debug logger for GDScript";
    homepage = "https://github.com/russmatney/log.gd";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eljamm ];
  };

  passthru = {
    # NOTE: Godot 4.5 to 4.7 report leaked resources at editor exit after
    # loading the plugin's static class state.
    godotVersions = [
      "4.8"
    ];
  };
})
