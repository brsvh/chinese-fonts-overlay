{
  fetchurl,
  lib,
  stdenvNoCC,
  ...
}:
let
  inherit (lib)
    licenses
    maintainers
    platforms
    ;

  pname = "fancytype-tomato-emoji";
  version = "1.0";

  regularSrc = fetchurl {
    hash = "sha256-KjZElQxlC/yam8RSlPigLjFet371NVkbBrqkXbb2mkA=";
    url = "https://github.com/scott0107000/Tomato-Emoji/releases/download/Tomato_${version}/Tomato_Emoji.ttf";
  };

  whiteSrc = fetchurl {
    hash = "sha256-27yj7+VPpTxbAUKfoeuLb143bb8Y/X1npeXJ7NkdrYE=";
    url = "https://github.com/scott0107000/Tomato-Emoji/releases/download/Tomato_${version}/Tomato_Emoji_White.ttf";
  };

  licenseSrc = fetchurl {
    hash = "sha256-un0D0ViadYiEI0SsDbqRsI/AwJaHlXIdtyqLrMdWoI8=";
    url = "https://github.com/scott0107000/Tomato-Emoji/releases/download/Tomato_${version}/FCFL.txt";
  };

  meta = {
    description = "Tomato Emoji symbol and emoji display fonts";
    homepage = "https://github.com/scott0107000/Tomato-Emoji";
    license = licenses.fcfl-1-0;

    longDescription = ''
      Provides Tomato Emoji and Tomato Emoji White, emoji and symbol
      fonts by Cen-cyun Liu (Luke Liu).

      The Free For Commercial Use Font License 1.0 permits free
      personal and commercial use, document embedding, and bundling
      with software while preserving the license, but prohibits selling
      the font standalone or creating modified versions without written
      permission.
    '';

    maintainers = with maintainers; [ brsvh ];
    platforms = platforms.all;
    redistributable = true;
  };
in
stdenvNoCC.mkDerivation {
  inherit
    meta
    pname
    version
    ;

  dontUnpack = true;

  srcs = [
    regularSrc
    whiteSrc
  ];

  installPhase = ''
    runHook preInstall

    fontDir=$out/share/fonts/truetype/fancytype
    docDir=$out/share/doc/${pname}
    install -Dm444 ${regularSrc} $fontDir/Tomato_Emoji.ttf
    install -Dm444 ${whiteSrc} $fontDir/Tomato_Emoji_White.ttf
    install -Dm444 ${licenseSrc} $docDir/FCFL.txt

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "托碼頭表情包";

      languages = [
        "bem"
        "fj"
        "ho"
        "ia"
        "io"
        "kj"
        "kwm"
        "ms"
        "ng"
        "nr"
        "om"
        "rn"
        "rw"
        "sn"
        "ss"
        "st"
        "sw"
        "ts"
        "uz"
        "xh"
        "za"
        "zu"
      ];

      licenseCost = "gratisCommercialUse";

      notices = [
        {
          level = "note";

          text = ''
            本字体采用 Free For Commercial Use Font License 1.0，允许免费个人及商用、文档嵌入及随软件附带协议再分发，但禁止单独售卖，未经书面许可不得修改字体文件。
          '';

          url = "https://github.com/scott0107000/Tomato-Emoji/releases/tag/Tomato_1.0";
        }
      ];

      styles = [
        "symbol"
      ];

      vendor = "fancytype";
    };
  };
}
