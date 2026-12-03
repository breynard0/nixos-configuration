{
  lib,
  appimageTools,
  fetchurl,
}:

let
  pname = "flectar-mail";
  version = "0.1.0-alpha.7";

  src = fetchurl {
    url = "https://github.com/flectar/mail/releases/download/v${version}/flectar-mail-${version}-linux-x64.AppImage";
    hash = "sha256-mv8NNbwC5nqT06FEJiSh+wdCs4/abRyCxDzMGl7ySQA=";
  };

  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraInstallCommands = ''
    install -Dm444 ${contents}/com.flectar.mail.desktop -t $out/share/applications
    install -Dm444 ${contents}/com.flectar.mail.svg -t $out/share/icons/hicolor/scalable/apps
  '';

  meta = {
    description = "Flectar Mail email client";
    homepage = "https://github.com/flectar/mail";
    license = lib.licenses.agpl3Only;
    mainProgram = "flectar-mail";
    platforms = [ "x86_64-linux" ];
  };
}
