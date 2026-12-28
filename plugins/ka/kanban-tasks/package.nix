{
  lib,
  stdenv,
  fetchFromGitHub,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "kanban_tasks";
  version = "2.3.0";

  src = fetchFromGitHub {
    owner = "HolonProduction";
    repo = "godot_kanban_tasks";
    tag = "v${finalAttrs.version}";
    hash = "sha256-eANNpfUDnDaVTpFQ4cHscQM/hiUissthBhwbePsX9yI=";
  };

  patches = [
    # Upstream frees file_menu twice instead of help_menu on exit, leaves the
    # plugin singleton holder (and its UndoRedo, which is not refcounted) on the
    # scene root, leaking editor resources on shutdown.
    ./free-resources.patch
  ];

  installPhase = ''
    runHook preInstall

    mv addons/kanban_tasks $out

    runHook postInstall
  '';

  meta = {
    description = "Minimalistic kanban board addon for Godot";
    homepage = "https://github.com/HolonProduction/godot_kanban_tasks";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ eljamm ];
  };

  passthru = {
    # Godot 4.3-4.7 fail to parse/load the plugin (EditorDock and newer
    # syntax are only available in 4.8). The store metadata also requires 4.8.
    godotVersions = [
      "4.8"
    ];
  };
})
