{
  lib,
  stdenv,
  fetchFromGitHub,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "hanpeki_godot_logger";
  version = "1.0.2";

  src = fetchFromGitHub {
    owner = "hanpeki";
    repo = "hanpeki-godot-logger";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qYkrYjofF9h9hS0bM4Qe9fptbeReoOiDMq6qEAsNLk4=";
  };

  installPhase = ''
    runHook preInstall

    mv addons/hanpeki_godot_logger $out

    runHook postInstall
  '';

  meta = {
    description = "Customizable logging system with transports and namespaces";
    homepage = "https://github.com/hanpeki/hanpeki-godot-logger";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eljamm ];
  };

  passthru = {
    godotVersions = [
      "4.6"
      "4.7"
      "4.8"
    ];
  };
})
