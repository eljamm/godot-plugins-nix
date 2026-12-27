{
  lib,
  callPackage,
  ...
}:
lib.pipe ./. [
  (lib.fileset.fileFilter (file: file.name == "package.nix"))
  (lib.fileset.toList)
  (map (file: rec {
    name = value.name;
    value = callPackage file { };
  }))
  (lib.listToAttrs)
]
