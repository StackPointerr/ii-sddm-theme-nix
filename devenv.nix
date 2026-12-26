{
  pkgs,
  lib,
  ...
}:
let
  qmlPackages = with pkgs; [
    kdePackages.qtdeclarative
    kdePackages.qtmultimedia
    kdePackages.qt5compat
    kdePackages.qtvirtualkeyboard
    kdePackages.qtimageformats
  ];
  qmlImportPath = lib.makeSearchPath "lib/qt-6/qml" qmlPackages;
  qtPluginPath = lib.makeSearchPath "lib/qt-6/plugins" qmlPackages;
in
{
  packages = [
    pkgs.kdePackages.sddm
    pkgs.ffmpeg
  ]
  ++ qmlPackages;

  scripts.preview.exec = ''
    export QML_IMPORT_PATH="${qmlImportPath}''${QML_IMPORT_PATH:+:$QML_IMPORT_PATH}"
    export QML2_IMPORT_PATH="${qmlImportPath}''${QML2_IMPORT_PATH:+:$QML2_IMPORT_PATH}"
    export QT_PLUGIN_PATH="${qtPluginPath}''${QT_PLUGIN_PATH:+:$QT_PLUGIN_PATH}"

    # Fontconfig that includes the defaults plus the theme's Fonts dir
    FONTS_CONF="$(mktemp --suffix=.conf)"
    cat > "$FONTS_CONF" <<EOF
    <?xml version="1.0"?>
    <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
    <fontconfig>
      <include ignore_missing="yes">${pkgs.fontconfig.out}/etc/fonts/fonts.conf</include>
      <dir>''${DEVENV_ROOT:-$PWD}/Fonts</dir>
      <cachedir>/tmp/ii-sddm-fontconfig-cache</cachedir>
    </fontconfig>
    EOF
    export FONTCONFIG_FILE="$FONTS_CONF"

    sddm-greeter-qt6 --test-mode --theme .
  '';
}
