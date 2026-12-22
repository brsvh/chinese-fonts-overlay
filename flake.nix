{
  description = "Chinese fonts collection overlay";

  inputs = {
    nixpkgs = {
      url = "git+https://github.com/NixOS/nixpkgs.git?ref=nixpkgs-unstable";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      self,
      ...
    }:
    let
      inherit (nixpkgs)
        lib
        ;

      inherit (lib)
        mapAttrsToList
        ;

      inherit (lib.systems)
        flakeExposed
        ;

      projectRoot = ./.;

      chinese-fonts-overlay-lib =
        import (projectRoot + /lib)
          {
            inherit
              lib
              ;
          };

      inherit (chinese-fonts-overlay-lib)
        mkFlake
        ;
    in
    mkFlake
      {
        inherit
          inputs
          ;

        specialArgs = {
          inherit
            projectRoot
            ;

          packageNixpkgs = nixpkgs;
        };
      }
      {
        flake = {
          lib = chinese-fonts-overlay-lib;

          overlays = {
            default =
              final: prev:
              import (projectRoot + /overlays/default.nix) {
                inherit
                  chinese-fonts-overlay-lib
                  projectRoot
                  ;
              } final prev;
          };
        };

        perSystem =
          {
            pkgs,
            system,
            ...
          }:
          let
            inherit (pkgs)
              linkFarm
              ;

            fonts = {
              inherit (pkgs)
                alibaba-fonts
                alimama-fonts
                amorepacific-fonts
                apple-fonts
                ayaka14732-fonts
                babelstone-fonts
                babelstone-han-fonts
                babelstone-jurchen-fonts
                babelstone-khitan-fonts
                babelstone-ogham-fonts
                babelstone-phagspa-fonts
                babelstone-runic-fonts
                babelstone-symbols-fonts
                babelstone-tangut-fonts
                bookk-fonts
                buttaiwan-bpmf-fonts
                buttaiwan-fonts
                buttaiwan-taigi-fonts
                buttaiwan-vf-fonts
                bytedance-fonts
                chenyu-fonts
                chill-jinshu-fonts
                chill-movable-type-fonts
                chilltype-fonts
                chilltype-vf-fonts
                chiron-fonts
                chiron-vf-fonts
                chncwk-fonts
                chosun-fonts
                ctex-fonts
                cubic11-fonts
                cwtex-fonts
                dingtalk-fonts
                douyu-fonts
                fancytype-fonts
                fontdasu-fonts
                foundertype-ctex-fonts
                foundertype-fonts
                foundertype-gcu-fonts
                foundertype-gpu-fonts
                foundertype-paid-fonts
                fusion-pixel-fonts
                fusion-poke-pixel-fonts
                gyeonggi-fonts
                hankyoreh-fonts
                hanwang-fonts
                hanyi-fonts
                harmonyos-sans-fonts
                harmonyos-sans-vf-fonts
                huawei-fonts
                huayuan-fonts
                huozicool-fonts
                ichitenfont-fonts
                ito-fonts
                jasonhandwriting-fonts
                jikasei-fonts
                justfont-fonts
                kinghwa-oldsong-fonts
                kingnam-fonts
                kopus-fonts
                kpipa-fonts
                line-fonts
                lingdong-fonts
                lxgw-fonts
                maoken-fonts
                maoken-vf-fonts
                miiiller-fonts
                naver-fonts
                naver-handwriting-fonts
                oppo-fonts
                projectccs-fonts
                retro-pixel-fonts
                ridi-fonts
                slidefont-fonts
                takushun-fonts
                takushun-vf-fonts
                takwolf-fonts
                tanuki-fonts
                taobao-fonts
                tianheng-fonts
                trionestype-fonts
                tsangertype-fonts
                tsangertype-gcu-fonts
                tsangertype-gpu-fonts
                wenquanyi-fonts
                windows-fonts
                xiaomi-fonts
                yoondesign-fonts
                zcool-fonts
                zevacode-fonts
                zevacode-vf-fonts
                ;
            };

            all-fonts = linkFarm "all-fonts" (
              mapAttrsToList (name: path: {
                inherit
                  name
                  path
                  ;
              }) fonts
            );
          in
          {
            _module = {
              args = {
                pkgs = import nixpkgs {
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
              };
            };

            packages = fonts // {
              inherit
                all-fonts
                ;
            };
          };

        private = {
          directory = projectRoot + /tools;

          modules = [
            (projectRoot + /tools)
            (projectRoot + /ci/hercules.nix)
            (projectRoot + /pages)
          ];

          outputs = [
            "apps"
            "checks"
            "devShells"
            "formatter"
            "herculesCI"
          ];
        };

        systems = flakeExposed;
      };
}
