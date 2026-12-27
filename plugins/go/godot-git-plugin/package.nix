{
  lib,
  stdenv,
  fetchFromGitHub,
  cmakeMinimal,
  perl,
  scons,
  cacert,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "godot-git-plugin";
  version = "3.3.0";

  src = fetchFromGitHub {
    owner = "godotengine";
    repo = "godot-git-plugin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-OBdykEyg600UXpVFgbHTpX+1dIFT+g2QrN8JS6+ZuWs=";
    fetchSubmodules = true;
  };

  postPatch = ''
    substituteInPlace tools/git2.py \
      --replace-fail \
        '"USE_HTTPS": "mbedTLS",' \
        '"USE_HTTPS": "mbedTLS",
        "CERT_LOCATION": "${cacert}/etc/ssl/certs/ca-bundle.crt",'
  '';

  dontUseCmakeConfigure = true;

  # Match upstream's release build flags so the binary stays compatible with
  # Godot 4.3+ instead of targeting godot-cpp's latest (currently 4.6) API.
  sconsFlags = [
    "api_version=4.3"
    "build_profile=build_profile.json"
  ];

  nativeBuildInputs = [
    cmakeMinimal
    perl
    scons
  ];

  buildInputs = [
    cacert
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out

    cp -R \
      LICENSE \
      THIRDPARTY.md \
      addons/godot-git-plugin/* \
      $out

    runHook postInstall
  '';

  meta = {
    description = "Git implementation of the VCS interface in Godot";
    homepage = "https://github.com/godotengine/godot-git-plugin";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eljamm ];
  };

  passthru = {
    # derived from `compatibility_minimum` in git_plugin.gdextension
    godotVersions = [
      "4.3"
      "4.4"
      "4.5"
      "4.6"
      "4.7"
      "4.8"
    ];
    godotTestCheck = ./tests/check.gd;
  };
})
