{ pkgs, ... }:
{

  home.packages = with pkgs; [
    # Dconf editor
    dconf-editor

    # Gnome Extensions
    gnomeExtensions.vitals
    gnomeExtensions.advanced-media-controller

  ];

  # Configure Gnome
  dconf = {
    enable = true;
    settings = {
      # Dark mode, teal accent, show weekday in top bat
      "org/gnome/desktop/interface" = {
        accent-color = "teal";
        color-scheme = "prefer-dark";
        clock-show-weekday = true;
      };
      # Add maximize and minimize buttons to windows
      "org/gnome/desktop/wm/preferences" = {
        button-layout = "appmenu:minimize,maximize,close";
      };
      "org/gnome/shell" = {
        # Set which apps show up in the dock
        favorite-apps = [
          "google-chrome.desktop"
          "slack.desktop"
          "org.gnome.Calendar.desktop"
          "org.gnome.Nautilus.desktop"
          "dev.zed.Zed.desktop"
          "code.desktop"
        ];
        # disable-user-extensions must be false to run external extensions
        disable-user-extensions = false;

        # Array of extension UUIDs you want to be turned on
        enabled-extensions = [
          "Vitals@CoreCoding.com"
          "advanced-media-controller@sanjai.com"
        ];

      };

      # Configure stats for Vitals extension
      "org/gnome/shell/extensions/vitals" = {
        hot-sensors = [
          "_processor_usage_"
          "_memory_usage_"
          "__network-rx_max__"
        ];
      };

      # Configure settings for Advanced Media Controller extension
      "org/gnome/shell/extensions/advanced-media-controller" = {
        panel-index = 1;
        panel-position = "left";
      };

      # GnuCash: open account registers in the "Auto-split Ledger" view
      # ("Libro General Auto-Desglosado") by default.
      "org/gnucash/GnuCash/general/register" = {
        default-style-ledger = false;
        default-style-autoledger = true;
        default-style-journal = false;
      };

    };
  };
}
