{
  lib,
  stdenv,
  fetchFromGitHub,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "Asset_Drawer";
  version = "0-unstable-2024-09-20";

  src = fetchFromGitHub {
    owner = "newjoker6";
    repo = "Asset-Drawer";
    rev = "f29aac8fb01cab02a76758aa49d355079ac99825";
    hash = "sha256-NVSrm0Ts+y6yQeOL5JVQTN0twy3Wzt0eK5E8D75g5Gw=";
  };

  installPhase = ''
    runHook preInstall

    mv addons/Asset_Drawer $out

    runHook postInstall
  '';

  meta = {
    description = "Converts the File dock to an Asset Drawer at the bottom of the editor";
    homepage = "https://github.com/newjoker6/Asset-Drawer";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eljamm ];
  };

  passthru = {
    godotVersions = [
      "4.2"
      "4.3"
      "4.4"
      "4.5"
    ];
  };
})
