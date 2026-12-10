{
  packageNixpkgs,
  self,
  ...
}:
{
  perSystem =
    {
      pkgs,
      system,
      ...
    }:
    let
      fontPkgs = import packageNixpkgs {
        inherit
          system
          ;

        config = {
          allowUnfree = true;
        };

        overlays = [
          self.overlays.default
        ];
      };

      daisyui = pkgs.fetchurl {
        sha256 = "69c0fd011966f12b1e3e9f8e43ebddaa937f6c3616f8cb292c2b2ca41a3e1677";
        url = "https://github.com/saadeghi/daisyui/releases/download/v5.7.39/daisyui.mjs";
      };

      daisyuiTheme = pkgs.fetchurl {
        sha256 = "feb72a4414716d3cf10f9e8c092285a3a8e3afa43c1269e752569734d1121f00";
        url = "https://github.com/saadeghi/daisyui/releases/download/v5.7.39/daisyui-theme.mjs";
      };

      interfaceFont =
        fontPkgs.tsangertypePackages.tsangeryuyangt;

      interfaceFontLicense = pkgs.fetchurl {
        sha256 = "dd032d62dc79a2b7b4e07b34ebd8e41c68ab943fa590f21a13fe9f649d0ae468";
        url = interfaceFont.meta.license.url;
      };

      interfaceAssets = {
        DAISYUI = daisyui;
        DAISYUI_THEME = daisyuiTheme;
        UI_FONT_LICENSE = interfaceFontLicense;
        UI_FONT_MEDIUM = "${interfaceFont}/share/fonts/truetype/tsangertype/TsangerYuYangT-W03.ttf";
        UI_FONT_REGULAR = "${interfaceFont}/share/fonts/truetype/tsangertype/TsangerYuYangT-W02.ttf";
      };

      pagesTools =
        pkgs.callPackage ./src/package.nix
          { };
    in
    {
      devShells = {
        manual = pkgs.mkShellNoCC {
          packages = with pkgs; [
            git
            gnumake
            guile
            guile-gcrypt
            guile-json
            nix
            texinfoInteractive
          ];
        };

        pages = pkgs.mkShell (
          interfaceAssets
          // {
            inputsFrom = [
              pagesTools
            ];

            packages = with pkgs; [
              git
              gnumake
              guile
              guile-gcrypt
              guile-hoot
              guile-json
              nix
              tailwindcss_4
              texinfo
            ];
          }
        );

        pages-publish = pkgs.mkShellNoCC (
          interfaceAssets
          // {
            packages = with pkgs; [
              awscli2
              git
              gnumake
              guile
              guile-gcrypt
              guile-hoot
              guile-json
              nix
              nodejs
              tailwindcss_4
              texinfo
            ];
          }
        );
      };
    };
}
