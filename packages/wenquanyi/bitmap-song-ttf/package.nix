{
  fetchurl,
  lib,
  stdenvNoCC,
  unzip,
  ...
}:
let
  inherit (lib)
    licenses
    maintainers
    platforms
    ;

  pname = "wenquanyi-bitmap-song-ttf";
  version = "1.0.0-rc1-build1";

  src = fetchurl {
    hash = "sha256-QqxSqy6PIk+KqlA8dJyeDaBMTw/AqriJO3d4zKTQtos=";
    url = "https://github.com/AmusementClub/WenQuanYi-Bitmap-Song-TTF/releases/download/v1.0.0-RC1-Build1/Wenquanyi-Bitmap-Song-TTF.Batch.zip";
  };

  licenseSrc = fetchurl {
    hash = "sha256-gXf5dRMhNSbfLPYYTY/5hsZ1r7UU1OaKQEAQUhuIBkM=";
    url = "https://raw.githubusercontent.com/AmusementClub/WenQuanYi-Bitmap-Song-TTF/v1.0.0-RC1-Build1/LICENSE";
  };

  meta = {
    description = "WenQuanYi Bitmap Song TrueType-converted pixel serif fonts";
    homepage = "https://github.com/AmusementClub/WenQuanYi-Bitmap-Song-TTF";
    license = licenses.gpl2Only;

    longDescription = ''
      Provides WenQuanYi Bitmap Song converted to TrueType outlines in
      12px, 13px, 14px, 15px, and 16px sizes by AmusementClub.

      Licensed under GNU GPL v2 with the WenQuanYi document embedding
      exception.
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
    src
    version
    ;

  nativeBuildInputs = [
    unzip
  ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    install -Dm444 -t $out/share/fonts/truetype/wenquanyi \
      "WenQuanYi Bitmap Song 12px.ttf" \
      "WenQuanYi Bitmap Song 13px.ttf" \
      "WenQuanYi Bitmap Song 14px.ttf" \
      "WenQuanYi Bitmap Song 15px.ttf" \
      "WenQuanYi Bitmap Song 16px.ttf"
    install -Dm444 ${licenseSrc} $out/share/doc/${pname}/LICENSE

    runHook postInstall
  '';

  passthru = {
    chinese-fonts-overlay-pages = {
      displayName = "文泉驿点阵宋体 TTF";

      languages = [
        "bem"
        "bg"
        "cmn"
        "fj"
        "hak"
        "ho"
        "ia"
        "io"
        "kj"
        "kum"
        "kwm"
        "lzh"
        "mhr"
        "ms"
        "ng"
        "nr"
        "om"
        "os"
        "rn"
        "ru"
        "rw"
        "sel"
        "sn"
        "ss"
        "st"
        "sw"
        "ts"
        "uz"
        "xh"
        "za"
        "zh-cn"
        "zh-sg"
        "zh-tw"
        "zu"
      ];

      licenseCost = "free";

      notices = [
        {
          level = "note";

          text = ''
            本字体为文泉驿点阵宋体的 TrueType 转换版，遵循 GNU GPL v2 许可，并保留文泉驿原项目的文档嵌入例外条款。
          '';
          url = "https://github.com/AmusementClub/WenQuanYi-Bitmap-Song-TTF/blob/v1.0.0-RC1-Build1/README.md";
        }
      ];

      styles = [
        "art"
        "serif"
        "song"
      ];

      vendor = "wenquanyi";
    };
  };
}
