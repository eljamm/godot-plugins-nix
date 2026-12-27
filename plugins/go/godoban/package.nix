{
  lib,
  stdenv,
  fetchFromGitHub,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "godoban";
  version = "1.6.0";

  src = fetchFromGitHub {
    owner = "Jael-G";
    repo = "Godoban";
    rev = "48da3d6857fea271b193057f4fd1392aa7cc4806";
    hash = "sha256-8S+BQ62rZxvkwyqLpxBMkT05i2+XaNLNM3RxSEtzHEg=";
  };

  patches = [
    # Upstream loads icon.svg before the first project import has created an
    # imported texture. Skip the load until the resource exists.
    ./first-launch-icon.patch
  ];

  installPhase = ''
    runHook preInstall

    mv addons/godoban $out

    runHook postInstall
  '';

  meta = {
    description = "Advanced task manager for project task tracking";
    homepage = "https://github.com/Jael-G/Godoban";
    license = [
      lib.licenses.mit
      lib.licenses.ofl # bundled Geist font
    ];
    maintainers = with lib.maintainers; [ eljamm ];
  };

  passthru = {
    godotVersions = [
      "4.7"
      "4.8"
    ];
  };
})
