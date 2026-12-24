# Desktop Clock

A GNOME Shell extension that puts a large clock with the date on the desktop,
behind the windows.

![The clock on a wallpaper](docs/preview.jpg)

It follows GNOME's 12/24-hour setting, shows the date in your language and grows
with the screen. Made for GNOME 51.

Goes well with [Desktop Music](https://github.com/KaleniG/desktop-music), which
shows the music that is playing right below it.

## Use with Home Manager (flakes)

```nix
# flake.nix
inputs.desktop-clock = {
  url = "github:KaleniG/desktop-clock";
  inputs.nixpkgs.follows = "nixpkgs";
};

# Home Manager (standalone: modules = [ ... ];
# inside NixOS: home-manager.sharedModules = [ ... ];)
inputs.desktop-clock.homeManagerModules.default
```

```nix
programs.desktop-clock.enable = true;
```

Log out and back in once, so GNOME Shell finds the extension.

All other options, with example values:

```nix
programs.desktop-clock = {
  position = 0.3; # where the clock starts: 0 is the top of the screen, 1 the bottom

  # Any CSS color; white if left out.
  colors = {
    time = "#ffffff";
    date = "rgba(255, 255, 255, 0.7)"; # 70% opaque
  };
};
```

## Without Nix

```sh
git clone https://github.com/KaleniG/desktop-clock
cp -r desktop-clock/extension ~/.local/share/gnome-shell/extensions/desktop-clock@kalenig.github.io
```

Log out and back in, and turn it on in the Extensions app. The position is in
`config.json`, the colors and sizes in `stylesheet.css`, both in that folder.

## License

MIT
