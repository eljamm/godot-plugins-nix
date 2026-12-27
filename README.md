# Description

Declarative [Godot plugins](https://godotengine.org/asset-library/asset) with Nix.

# Setup

```sh
nix run github:eljamm/godot-plugins-nix#install-plugins -- <plugin>
```

## Available plugins

<!-- ```>
nix eval --raw --impure --file ./dev/plugin-list.nix --apply 'f: f { }'
``` -->

<!-- BEGIN mdsh -->
- [asset-drawer](plugins/as/asset-drawer/package.nix) (0-unstable-2024-09-20)
- [godot-git-plugin](plugins/go/godot-git-plugin/package.nix) (3.2.1)
<!-- END mdsh -->
