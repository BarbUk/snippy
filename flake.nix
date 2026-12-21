{
  description = "Snippy Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    snippy-src = {
      url = "github:BarbUk/snippy";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      snippy-src,
    }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems =
        f: nixpkgs.lib.genAttrs supportedSystems (system: f nixpkgs.legacyPackages.${system});

      buildPackage =
        {
          pkgs,
          x11,
          wayland,
        }:
        let
          baseDeps = with pkgs; [
            rofi
            fzf
            jq
            gettext
            perl
            gawk
          ];
          deps =
            baseDeps
            ++ (
              with pkgs;
              lib.optionals wayland [
                wtype
                wl-clipboard
              ]
            )
            ++ (
              with pkgs;
              lib.optionals x11 [
                xdotool
                xclip
                xsel
              ]
            );
        in
        pkgs.stdenv.mkDerivation {
          pname = "snippy";
          version = "git";

          nativeBuildInputs = [ pkgs.makeWrapper ];

          src = snippy-src;

          installPhase = ''
            mkdir -p $out/share/doc/snippy
            cp LICENSE $out/share/doc/snippy/LICENSE

            mkdir -p $out/bin
            cp snippy $out/bin

            wrapProgram $out/bin/snippy\
              --prefix PATH : ${pkgs.lib.makeBinPath deps}
          '';
          meta.license = pkgs.lib.licenses.gpl3Plus;
        };
    in
    {
      packages = forAllSystems (pkgs: {
        default = buildPackage {
          inherit pkgs;
          x11 = true;
          wayland = true;
        };
        wayland = buildPackage {
          inherit pkgs;
          x11 = false;
          wayland = true;
        };
        x11 = buildPackage {
          inherit pkgs;
          x11 = true;
          wayland = false;
        };
      });

      homeManagerModule =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        let
          cfg = config.programs.snippy;
        in
        {
          options.programs.snippy = {
            enable = lib.mkEnableOption "Whether to enable snippy snippets manager.";

            enableWayland = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Enable wayland support";
            };

            enableX11 = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Enable x11 support";
            };

            package = lib.mkOption {
              type = lib.types.package;
              default =
                let
                  selectedPackage = {
                    "true-false" = self.packages.${pkgs.system}.wayland;
                    "false-true" = self.packages.${pkgs.system}.x11;
                    "true-true" = self.packages.${pkgs.system}.default;
                    "false-false" = self.packages.${pkgs.system}.default;
                  };
                  key = "${lib.boolToString cfg.enableWayland}-${lib.boolToString cfg.enableX11}";
                in
                selectedPackage.${key};

              description = "Snippy package to install. Defaults to wayland + x11 support";
            };

            snippets = lib.mkOption {
              type = lib.types.attrsOf lib.types.lines;
              default = { };
              description = ''
                Declaratively define your snippets as
                programs.snippy.snippets."path/to/snippet" = 'echo "Hello from snippet"';
              '';
            };
          };

          config = lib.mkIf cfg.enable {
            home.packages = [ cfg.package ];
            xdg.configFile."rofi/scripts/snippy".source = "${cfg.package}/bin/snippy";
            home.file = lib.mapAttrs' (path: text: {
              name = ".config/snippy/${path}";
              value = { inherit text; };
            }) cfg.snippets;
          };
        };
    };
}
