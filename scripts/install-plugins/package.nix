{
  lib,
  plugins,
  writeShellApplication,

  coreutils,
  gitMinimal,
  rsync,
}:

let
  plugin-derivations = lib.filterAttrs (
    _: p: lib.isDerivation p && !(p.meta.broken or false)
  ) plugins;

  format-versions = versions: lib.concatStringsSep ", " versions;

  plugin-map = lib.concatStringsSep "\n  " (
    lib.mapAttrsToList (name: p: "['${name}']='${p}'") plugin-derivations
  );
  plugin-dir-map = lib.concatStringsSep "\n  " (
    lib.mapAttrsToList (name: p: "['${name}']='${p.pname}'") plugin-derivations
  );
  plugin-godot-versions-map = lib.concatStringsSep "\n  " (
    lib.mapAttrsToList (
      name: p: "['${name}']='${format-versions (p.godotVersions or [ ])}'"
    ) plugin-derivations
  );

  available-plugins = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      name: p:
      "  - ${name} (${p.version or "unknown"}; Godot ${format-versions (p.godotVersions or [ ])})"
    ) plugin-derivations
  );
in

writeShellApplication {
  name = "install-plugins";

  runtimeInputs = [
    coreutils
    gitMinimal
    rsync
  ];

  text = ''
    usage() {
      cat <<'EOF'
    Usage: install-plugins <plugin>...

    Available plugins:
    ${available-plugins}
    EOF
    }

    if [[ $# -eq 0 ]]; then
      usage >&2
      exit 2
    fi

    PROJECT_ROOT=$(git rev-parse --show-toplevel)
    ADDONS_DIR="$PROJECT_ROOT/addons"

    if [[ ! -d "$ADDONS_DIR" ]]; then
      mkdir -p "$ADDONS_DIR"
    fi

    declare -A PLUGINS=(
      ${plugin-map}
    )

    declare -A PLUGIN_DIRS=(
      ${plugin-dir-map}
    )

    declare -A PLUGIN_GODOT_VERSIONS=(
      ${plugin-godot-versions-map}
    )

    for name in "$@"; do
      if [[ ! -v "PLUGINS[$name]" ]]; then
        echo "install-plugins: unknown plugin '$name'" >&2
        echo >&2
        usage >&2
        exit 1
      fi
      echo "install-plugins: installing $name (Godot ''${PLUGIN_GODOT_VERSIONS[$name]})"
      rsync --archive --copy-links --chmod=D755,F644 \
        "''${PLUGINS[$name]}/" "$ADDONS_DIR/''${PLUGIN_DIRS[$name]}"
    done
  '';
}
