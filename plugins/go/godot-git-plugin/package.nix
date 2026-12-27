{
  lib,
  stdenv,
  fetchFromGitHub,
  cmakeMinimal,
  perl,
  scons,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "godot-git-plugin";
  version = "3.2.1";

  src = fetchFromGitHub {
    owner = "godotengine";
    repo = "godot-git-plugin";
    tag = "v${finalAttrs.version}";
    hash = "sha256-jRen0ZtjQDT81viB0IFO5RbTFEofeJV02HD35+pv/BY=";
    fetchSubmodules = true;
  };

  dontUseCmakeConfigure = true;

  nativeBuildInputs = [
    cmakeMinimal
    perl
    scons
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out

    cp -R \
      LICENSE \
      THIRDPARTY.md \
      addons/godot-git-plugin/* \
      $out

    cat > $out/plugin.cfg <<EOF
    [plugin]

    name="Godot Git Plugin"
    description="This plugin lets you interact with Git without leaving the Godot editor. More information can be found at https://github.com/godotengine/godot-git-plugin/wiki"
    author="twaritwaikar"
    version="v${finalAttrs.version}"
    script="godot-git-plugin.gd"
    EOF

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
      "4.2"
      "4.3"
      "4.4"
      "4.5"
      "4.6"
      "4.7"
      "4.8"
    ];
  };
})
