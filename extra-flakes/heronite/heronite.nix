{
  lib,
  appimageTools,
  fetchurl,
}:

let
  version = "2.0.0";
  pname = "heronite";
  src = fetchurl {
    url = "https://github.com/RafaelGoulartB/Heronite/releases/download/v${version}/Heronite-x86_64.AppImage";
    hash = "sha256-Xv5aB1VCDAaqkGLqRnaaB18yGEnUKBVDsXmJfz1zM30=";
  };
  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;
  extraPkgs =
    pkgs: with pkgs; [
      gogdl
      legendary-gl
      ludusavi
    ];
  extraInstallCommands = ''
    install -m 444 -D ${contents}/app.heronite.Heronite.desktop $out/share/applications/app.heronite.Heronite.desktop
    install -m 444 -D ${contents}/app.heronite.Heronite.png \
      $out/share/icons/hicolor/256x256/apps/app.heronite.Heronite.png
    substituteInPlace $out/share/applications/app.heronite.Heronite.desktop \
      --replace-fail 'Exec=heronite-rs' 'Exec=heronite'
  '';
  meta = {
    description = "Fast, Beautiful game launcher for Windows and Linux, built in Rust. Steam, Epic, GOG and emulators in one library";
    homepage = "https://heronite.app/";
    downloadPage = "https://heronite.app/download";
    license = lib.licenses.gpl3Only;
  };
}
