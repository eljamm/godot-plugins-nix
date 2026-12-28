{
  lib,
  stdenv,
  fetchFromGitHub,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "gdlogger";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "Burloe";
    repo = "GDLogger";
    tag = finalAttrs.version;
    hash = "sha256-7mG8ixKnhbxFc1iNySK4Xit9Lw7YKWeHEOpKoe6GP2o=";
  };

  patches = [
    # Upstream's dock scene has a stale, unused reference to the theme at its
    # old path, which makes the first editor load report missing-resource
    # errors.
    ./remove-stale-theme-reference.patch
  ];

  installPhase = ''
    runHook preInstall

    mv addons/gdlogger $out

    runHook postInstall
  '';

  meta = {
    description = "File-based logging plugin with categories and an editor log viewer";
    homepage = "https://github.com/Burloe/GDLogger";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eljamm ];
  };

  passthru = {
    godotVersions = [
      "4.7"
      "4.8"
    ];
  };
})
