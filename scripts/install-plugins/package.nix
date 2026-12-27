{
  lib,
  plugins,
  writeShellApplication,

  coreutils,
  gitMinimal,
  rsync,
}:

let
  plugin-derivations = lib.attrValues (lib.filterAttrs (_: lib.isDerivation) plugins);
  plugin-map = lib.concatMapStringsSep "\n  " (p: "['${p.pname}']='${p}'") plugin-derivations;

  available-plugins = lib.concatMapStringsSep "\n" (
    p: "  - ${p.pname} (${p.version or "unknown"})"
  ) plugin-derivations;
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

    for name in "$@"; do
      if [[ ! -v "PLUGINS[$name]" ]]; then
        echo "install-plugins: unknown plugin '$name'" >&2
        echo >&2
        usage >&2
        exit 1
      fi
      rsync --archive --copy-links --chmod=D755,F644 \
        "''${PLUGINS[$name]}/" "$ADDONS_DIR/$name"
    done
  '';
}
