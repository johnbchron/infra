{ lib, config, pkgs, dendrite, ... }: let
  cfg = config.graphical;
in {
  options = {
    graphical = {
      enable = lib.mkEnableOption "make this a graphical system";
    };
  };
  
  config = lib.mkIf cfg.enable {
    nixpkgs = {
      config = {
        allowUnfreePredicate = pkg: builtins.elem (pkgs.lib.getName pkg) [
          "obsidian" "claude-code" "steam-unwrapped" "crush"
        ];
      };

      overlays = let
        # fix jemalloc within difftastic
        difftastic-jemalloc-fixup-overlay = final: prev: {
          difftastic = prev.difftastic.overrideAttrs (
            prev.lib.optionalAttrs (final.stdenv.system == "aarch64-linux") {
              JEMALLOC_SYS_WITH_LG_PAGE = 16;
            }
          );
        };
        papercut-client-overlay = final: prev: {
          papercut-client = pkgs.callPackage ../../../packages/papercut.nix {};
        };
      in [
        difftastic-jemalloc-fixup-overlay
        dendrite.overlays.default
        papercut-client-overlay
      ];
    };

    fonts.packages = with pkgs; [
      iosevka-bin

      # for OS font
      roboto
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif

      # for various things
      inter

      # for obsidian body copy
      roboto-slab
      ibm-plex
      ia-writer-quattro ia-writer-duospace
    ] ++ (lib.optionals pkgs.stdenv.hostPlatform.isDarwin (with pkgs; [
      noto-fonts
    ]));
  };
}

