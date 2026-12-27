# Agent Guidelines

- **Host layout:** Put each machine's NixOS config in `hosts/nixos/<host>/configuration.nix` (alongside `hardware-configuration.nix` and host-specific assets) and its Home Manager profile in `hosts/home-manager/<host>/home.nix`. Wire hosts and Home Manager together in `flake.nix`.
- **LLM-authored modules:** Put every new module written by an agent in `modules/nixos/llm/<name>/default.nix` or `modules/home-manager/llm/<name>/default.nix` (using kebab-case for folder and file names), with opt-in options under `cetti.llm.<name>` (`mkEnableOption`) and imported from `modules/{nixos,home-manager}/llm/default.nix`.
- **Human-owned modules:** Modules promoted out of `llm/` live directly in `modules/{nixos,home-manager}/<name>/default.nix` under `cetti.<name>`.
- **NixOS vs. host config:** Only extract a NixOS module when the configuration is non-trivial and reusable across hosts. Keep simple toggles and hardware-specific configuration directly in `hosts/nixos/<host>/configuration.nix`.
- **Home Manager granularity:** Keep Home Manager modules per-program (`cetti.llm.<program>.enable = true;`), with cross-cutting helpers limited to `terminalTools`, `theme`, and `xdgMime`. Put plain unconfigured packages directly in `home.packages` in `hosts/home-manager/<host>/home.nix`.
- **No `specialArgs` bloat:** Keep `specialArgs` / `extraSpecialArgs` to `{ inherit inputs; }`. Pass host- and user-specific settings through typed module options, and import static theme tokens from `lib/palette.nix`.
- **Validation:** Format Nix files with `nix fmt` and verify builds with `nix build .#nixosConfigurations.<host>.config.system.build.toplevel --no-link`.
