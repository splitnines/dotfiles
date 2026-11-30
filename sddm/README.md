# OneDarkDeep SDDM theme

Arch ASCII wallpaper and a compact, Aerial-inspired login form. The keyboard-layout selector is intentionally hidden; the session selector remains available. Requires SDDM, its Qt/QML components, and the JetBrains Mono font.

These files live in a Stow repository, but SDDM needs system-wide paths. Install them explicitly rather than stowing into your home directory:

```sh
cd ~/.dotfiles/sddm
sudo install -Dm644 arch-ascii-wallpaper.png /usr/local/share/backgrounds/arch-ascii-wallpaper.png
sudo install -d /usr/share/sddm/themes/onedarkdeep
sudo install -m644 onedarkdeep/{Main.qml,metadata.desktop,theme.conf} /usr/share/sddm/themes/onedarkdeep/
sudo install -Dm644 sddm.conf /etc/sddm.conf.d/onedarkdeep.conf
```

The config selects the theme; it does not enable SDDM as the display manager. The login screen will use the installed files the next time SDDM starts. **Do not launch `sddm-greeter --test-mode` from your active graphical session**; it may grab the display or input.

To revert to SDDM's previous theme selection, remove `/etc/sddm.conf.d/onedarkdeep.conf` (and restore any earlier theme configuration if you had one). The theme files and wallpaper can remain installed harmlessly.
