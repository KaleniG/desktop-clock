# Home Manager module: installs the extension and turns it on.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.desktop-clock;
  defaults = lib.importJSON ../extension/config.json;

  color =
    what:
    lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "#ffffff";
      description = "Color of ${what}, as in CSS. White by default.";
    };
in
{
  options.programs.desktop-clock = {
    enable = lib.mkEnableOption "the clock on the GNOME desktop";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { }";
      description = "The extension package to install. The options below are applied to it.";
    };

    position = lib.mkOption {
      type = lib.types.numbers.between 0 1;
      default = defaults.position;
      description = "Where the clock starts, as a part of the screen height: 0 is the top.";
    };

    colors = {
      time = color "the time";
      date = color "the date";
    };
  };

  config = lib.mkIf cfg.enable (
    let
      package = cfg.package.override {
        settings = { inherit (cfg) position; };
        colors = lib.filterAttrs (_: value: value != null) cfg.colors;
      };
    in
    {
      home.packages = [ package ];
      # Lists from several modules are concatenated, so this adds to the others.
      dconf.settings."org/gnome/shell".enabled-extensions = [ package.extensionUuid ];
    }
  );
}
