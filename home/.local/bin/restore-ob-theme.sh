#!/bin/bash
MODE=$(cat ~/.config/openbox/scripts/theme-mode 2>/dev/null || echo "dark")

if [[ "$MODE" == "dark" ]]; then
    kvantummanager --set MateriaDark
    sed -i "s/^icon_theme=.*/icon_theme=Papirus-Dark/" ~/.config/qt6ct/qt6ct.conf
    for GTK_DIR in ~/.config/gtk-3.0 ~/.config/gtk-4.0; do
        sed -i "s/^gtk-application-prefer-dark-theme=.*/gtk-application-prefer-dark-theme=1/" "$GTK_DIR/settings.ini"
        sed -i "s/^gtk-icon-theme-name=.*/gtk-icon-theme-name=Papirus-Dark/" "$GTK_DIR/settings.ini"
    done
    gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"
    gsettings set org.gnome.desktop.interface icon-theme "Papirus-Dark"
    cp ~/.config/gtk-3.0/gtk_dark.css ~/.config/gtk-3.0/gtk.css
    cp ~/.config/dunst/dunstrc_dark ~/.config/dunst/dunstrc
    sed -i "s/^Gtk\/ApplicationPreferDarkTheme.*/Gtk\/ApplicationPreferDarkTheme 1/" \
        ~/.config/xsettingsd/xsettingsd.conf
else
    kvantummanager --set MateriaLight
    sed -i "s/^icon_theme=.*/icon_theme=Papirus-Light/" ~/.config/qt6ct/qt6ct.conf
    for GTK_DIR in ~/.config/gtk-3.0 ~/.config/gtk-4.0; do
        sed -i "s/^gtk-application-prefer-dark-theme=.*/gtk-application-prefer-dark-theme=0/" "$GTK_DIR/settings.ini"
        sed -i "s/^gtk-icon-theme-name=.*/gtk-icon-theme-name=Papirus-Light/" "$GTK_DIR/settings.ini"
    done
    gsettings set org.gnome.desktop.interface color-scheme "prefer-light"
    gsettings set org.gnome.desktop.interface icon-theme "Papirus-Light"
    cp ~/.config/gtk-3.0/gtk_light.css ~/.config/gtk-3.0/gtk.css
    cp ~/.config/dunst/dunstrc_light ~/.config/dunst/dunstrc
    sed -i "s/^Gtk\/ApplicationPreferDarkTheme.*/Gtk\/ApplicationPreferDarkTheme 0/" \
        ~/.config/xsettingsd/xsettingsd.conf
fi
