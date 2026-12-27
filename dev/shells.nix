{
  pkgs,
  default,
  formatter,
  ...
}:
{
  default = pkgs.mkShellNoCC {
    inputsFrom = [
      formatter.shell
    ];

    packages = with pkgs; [
      formatter.package
      gitMinimal
      mdsh
    ];

    shellHook = # bash
      ''
        export PROJECT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

        # better compat with certain IDEs
        ln -sf "${formatter.configFile}" "$PROJECT_ROOT/treefmt.toml"
      '';
  };
}
