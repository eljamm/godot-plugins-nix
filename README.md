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
<details>
<summary><strong>asset-drawer</strong> - Converts the File dock to an Asset Drawer at the bottom of the editor</summary>

- **Version**: `0-unstable-2024-09-20`
- **Supported Godot versions**: `4.2, 4.3, 4.4, 4.5`
- **Homepage**: https://github.com/newjoker6/Asset-Drawer
- **Nix**: [plugins/as/asset-drawer/package.nix](plugins/as/asset-drawer/package.nix)

</details>

<details>
<summary><strong>gdlogger</strong> - File-based logging plugin with categories and an editor log viewer</summary>

- **Version**: `2.0.0`
- **Supported Godot versions**: `4.7, 4.8`
- **Homepage**: https://github.com/Burloe/GDLogger
- **Nix**: [plugins/gd/gdlogger/package.nix](plugins/gd/gdlogger/package.nix)

</details>

<details>
<summary><strong>gdunit4</strong> - Unit testing framework for Godot scripts and scenes</summary>

- **Version**: `6.2.3`
- **Supported Godot versions**: `4.5, 4.6, 4.7`
- **Homepage**: https://github.com/godot-gdunit-labs/gdUnit4
- **Nix**: [plugins/gd/gdunit4/package.nix](plugins/gd/gdunit4/package.nix)

</details>

<details>
<summary><strong>godoban</strong> - Advanced task manager for project task tracking</summary>

- **Version**: `1.6.0`
- **Supported Godot versions**: `4.7, 4.8`
- **Homepage**: https://github.com/Jael-G/Godoban
- **Nix**: [plugins/go/godoban/package.nix](plugins/go/godoban/package.nix)

</details>

<details>
<summary><strong>godot-git-plugin</strong> - Git implementation of the VCS interface in Godot</summary>

- **Version**: `3.3.0`
- **Supported Godot versions**: `4.3, 4.4, 4.5, 4.6, 4.7, 4.8`
- **Homepage**: https://github.com/godotengine/godot-git-plugin
- **Nix**: [plugins/go/godot-git-plugin/package.nix](plugins/go/godot-git-plugin/package.nix)

</details>

<details>
<summary><strong>godot-state-charts</strong> - Simple, yet powerful state charts library for Godot</summary>

- **Version**: `0.22.5`
- **Supported Godot versions**: `4.5, 4.6, 4.7, 4.8`
- **Homepage**: https://github.com/derkork/godot-statecharts
- **Nix**: [plugins/go/godot-state-charts/package.nix](plugins/go/godot-state-charts/package.nix)

</details>

<details>
<summary><strong>gut</strong> - Unit testing framework for Godot</summary>

- **Version**: `9.7.1`
- **Supported Godot versions**: `4.7`
- **Homepage**: https://github.com/bitwes/Gut
- **Nix**: [plugins/gu/gut/package.nix](plugins/gu/gut/package.nix)

</details>

<details>
<summary><strong>hanpeki-gdlogger-bridge</strong> - Hanpeki logger transport that forwards messages to GDLogger</summary>

- **Version**: `0.1.0`
- **Supported Godot versions**: `4.7, 4.8`
- **Homepage**: https://github.com/eljamm/godot-plugins-nix
- **Nix**: [plugins/ha/hanpeki-gdlogger-bridge/package.nix](plugins/ha/hanpeki-gdlogger-bridge/package.nix)

</details>

<details>
<summary><strong>hanpeki-godot-logger</strong> - Customizable logging system with transports and namespaces</summary>

- **Version**: `1.0.2`
- **Supported Godot versions**: `4.6, 4.7, 4.8`
- **Homepage**: https://github.com/hanpeki/hanpeki-godot-logger
- **Nix**: [plugins/ha/hanpeki-godot-logger/package.nix](plugins/ha/hanpeki-godot-logger/package.nix)

</details>

<details>
<summary><strong>kanban-tasks</strong> - Minimalistic kanban board addon for Godot</summary>

- **Version**: `2.3.0`
- **Supported Godot versions**: `4.8`
- **Homepage**: https://github.com/HolonProduction/godot_kanban_tasks
- **Nix**: [plugins/ka/kanban-tasks/package.nix](plugins/ka/kanban-tasks/package.nix)

</details>

<details>
<summary><strong>log-gd</strong> - Pretty-printing debug logger for GDScript</summary>

- **Version**: `0.3.1`
- **Supported Godot versions**: `4.8`
- **Homepage**: https://github.com/russmatney/log.gd
- **Nix**: [plugins/lo/log-gd/package.nix](plugins/lo/log-gd/package.nix)

</details>

<details>
<summary><strong>orchestrator</strong> - Visual scripting solution for Godot</summary>

- **Version**: `2.5`
- **Supported Godot versions**: `4.7`
- **Homepage**: https://github.com/CraterCrash/godot-orchestrator
- **Nix**: [plugins/or/orchestrator/package.nix](plugins/or/orchestrator/package.nix)

</details>
<!-- END mdsh -->

# Coding Policy

Contributions follow the [Responsible AI Guide](https://responsibleai.guide/ai-assisted-coding-guide/).

Humans remain accountable for review, tests, and disclosure (by use of the `Assisted-by:` trailer).
