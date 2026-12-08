{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  # VSCodium is the community build of VS Code, without Microsoft telemetry.
  # It is not in nixpkgs as a module, but the package (`pkgs.vscodium`) is.
  #
  # Like vscode.nix, expose only the wrapped launcher plus the desktop entry
  # and icon: VSCodium shares VS Code's on-disk layout (`lib/vscode/...`), so
  # a full `symlinkJoin` would collide with the vscode module in the same
  # home-manager profile.
  #
  # Same as signal.nix: Electron doesn't know niri and would keep its
  # encryption key (GitHub login, ...) in plain text; use the Secret Service
  # (oo7) instead.
  vscodium =
    pkgs.runCommand "vscodium-wrapped"
      {
        nativeBuildInputs = [ pkgs.makeWrapper ];
        meta.mainProgram = "codium";
      }
      ''
        mkdir -p $out/bin $out/share/applications
        makeWrapper ${pkgs.vscodium}/bin/codium $out/bin/codium \
          --add-flags --password-store=gnome-libsecret

        cp ${pkgs.vscodium}/share/applications/*.desktop $out/share/applications/
        install -Dm644 ${pkgs.vscodium}/share/icons/hicolor/1024x1024/apps/vscodium.png \
          $out/share/icons/hicolor/1024x1024/apps/vscodium.png
      '';

  # Extensions installed from the Open VSX marketplace (VSCodium's default
  # gallery, see product.json) on activation, as pi.nix does for its own
  # extensions. `--install-extension` is idempotent but hits the network, so
  # only run it for the ones missing from `--list-extensions`.
  extensions = [
    "s-h-a-d-o-w.dev-containers-oss" # Dev Containers, OSS build (Docker/Podman)
  ];
in
{
  options.my.vscodium.enable = lib.mkEnableOption "VSCodium, the telemetry-free build of VS Code";

  config = lib.mkIf config.my.vscodium.enable {
    home.packages = [ vscodium ];

    # Extensions are installed imperatively (not declaratively by home-manager)
    # and live in the persisted .vscode-oss, so they survive rebuilds.
    # Dev Containers OSS also needs the proposed API explicitly enabled, which
    # goes in VSCodium's user-data dir (dataFolderName = .vscode-oss). argv.json
    # is merged rather than symlinked from the store: the editor writes to it
    # ("Configure Runtime Arguments") and a read-only symlink would break that.
    home.activation.vscodiumExtensions = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      export PATH="${pkgs.vscodium}/bin:${pkgs.jq}/bin:$PATH"

      argv="$HOME/.vscode-oss/argv.json"
      mkdir -p "$(dirname "$argv")"
      if [ ! -f "$argv" ]; then
        printf '%s\n' '{}' > "$argv"
      fi
      tmp="$(mktemp)"
      if jq --argjson api ${lib.escapeShellArg (builtins.toJSON extensions)} \
        '. + {"enable-proposed-api": ((.["enable-proposed-api"] // []) + $api | unique)}' \
        "$argv" > "$tmp"; then
        mv "$tmp" "$argv"
      else
        rm -f "$tmp"
        exit 1
      fi

      installed=$(run codium --list-extensions 2>/dev/null || true)
      ${lib.concatMapStringsSep "\n" (ext: ''
        if ! printf '%s\n' "$installed" | grep -qx ${lib.escapeShellArg ext}; then
          run codium --install-extension ${lib.escapeShellArg ext}
        fi
      '') extensions}
    '';

    home.persistence.${osConfig.my.impermanence.persistPath} = {
      directories = [
        ".config/VSCodium" # settings, keybindings, login, workspace state
        ".vscode-oss" # extensions, argv.json
      ];
    };
  };
}
