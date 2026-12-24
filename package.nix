{
  lib,
  stdenvNoCC,
  writeText,
  # Any of the values in extension/config.json.
  settings ? { },
  # Any of the colors below.
  colors ? { },
}:

let
  uuid = "desktop-clock@kalenig.github.io";
  config = lib.importJSON ./extension/config.json // settings;

  # The colors as they are written in extension/stylesheet.css. GNOME's CSS has
  # no variables, so another color replaces the text.
  defaultColors = [
    {
      name = "time";
      value = "#ffffff";
    }
    {
      name = "date";
      value = "rgba(255, 255, 255, 0.88)";
    }
  ];
  unknown = lib.subtractLists (map (c: c.name) defaultColors) (lib.attrNames colors);

  css = builtins.readFile ./extension/stylesheet.css;
  stylesheet =
    assert lib.assertMsg (unknown == [ ]) "desktop-clock: unknown colors: ${toString unknown}";
    assert lib.all (
      c: lib.assertMsg (lib.hasInfix c.value css) "desktop-clock: ${c.name} is not in stylesheet.css"
    ) defaultColors;
    builtins.replaceStrings (map (c: c.value) defaultColors) (map (
      c: colors.${c.name} or c.value
    ) defaultColors) css;
in
stdenvNoCC.mkDerivation {
  pname = "gnome-shell-extension-desktop-clock";
  version = "0.1.0";

  src = ./extension;

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    dir=$out/share/gnome-shell/extensions/${uuid}
    mkdir -p $dir
    cp metadata.json extension.js $dir/
    cp ${writeText "config.json" (builtins.toJSON config)} $dir/config.json
    cp ${writeText "stylesheet.css" stylesheet} $dir/stylesheet.css
    runHook postInstall
  '';

  passthru.extensionUuid = uuid;

  meta = {
    description = "A large clock with the date, on the GNOME desktop";
    homepage = "https://github.com/KaleniG/desktop-clock";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
