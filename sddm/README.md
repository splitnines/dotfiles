# Install the custom SDDM theme (Arch Linux)

1. Clone the dotfiles repo if you have not already:

   ```sh
   git clone https://github.com/splitnines/dotfiles.git ~/.dotfiles
   ```

2. Install SDDM and the theme font:

   ```sh
   sudo pacman -S sddm
   ```

3. Install the wallpaper, theme, and SDDM config from the repo:

   ```sh
   cd ~/.dotfiles/sddm
   sudo install -Dm644 arch-ascii-wallpaper.png /usr/local/share/backgrounds/arch-ascii-wallpaper.png
   sudo install -d /usr/share/sddm/themes/onedarkdeep
   sudo install -m644 onedarkdeep/{Main.qml,SessionComboBox.qml,metadata.desktop,theme.conf} /usr/share/sddm/themes/onedarkdeep/
   sudo install -Dm644 sddm.conf /etc/sddm.conf.d/onedarkdeep.conf
   ```

4. Disable LightDM and enable SDDM as the display manager, then reboot:

   ```sh
   sudo systemctl disable lightdm.service
   sudo systemctl enable --force sddm.service
   sudo reboot
   ```

5. **After successfully logging in through SDDM**, remove LightDM and its greeters (omit package names that are not installed):

   ```sh
   sudo pacman -Rns lightdm lightdm-slick-greeter lightdm-gtk-greeter lightdm-gtk-greeter-settings
   ```

6. Remove any leftover LightDM config, state, and cache:

   ```sh
   sudo rm -rf -- /etc/lightdm /var/lib/lightdm /var/cache/lightdm
   rm -rf -- ~/.cache/slick-greeter
   ```

The old `/usr/local/share/backgrounds/arch-login.png` can also be removed if nothing else uses it. **Keep** `arch-ascii-wallpaper.png`; SDDM uses that file.

Do not launch `sddm-greeter --test-mode` from an active graphical session; it can grab the display/input.
