{
  lib,
  callPackage,
  ...
}:
lib.pipe ./. [
  (lib.fileset.fileFilter (file: file.name == "package.nix"))
  (lib.fileset.toList)
  (map (file: {
    name = lib.baseNameOf (lib.dirOf file);
    value = callPackage file { };
  }))
  (lib.listToAttrs)
]
