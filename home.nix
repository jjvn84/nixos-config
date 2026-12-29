{ config, pkgs, ... }:
let
  # 1. Create a configured version of pkgs specifically for the Android builder
  configuredPkgs = import pkgs.path {
    system = pkgs.stdenv.hostPlatform.system;
    config = {
      allowUnfree = true;
      android_sdk.accept_license = true;
    };
  };

  # 2. Use that configured version here to build your global environment
  globalAndroidEnv = configuredPkgs.androidenv.composeAndroidPackages {
    includeEmulator = true;
    includeSystemImages = true;

    platformVersions = [ "34" ];
    buildToolsVersions = [ "34.0.0" ];

    systemImageTypes = [ "google_apis" ];
    abiVersions = [ "x86_64" ];
  };
in
{

  imports = [
    ./programs/gnome.nix
    ./programs/vscode.nix
    ./programs/zed.nix
  ];

  home.username = "juan";
  home.homeDirectory = "/home/juan";

  home.packages = with pkgs; [
    # Android emulator
    globalAndroidEnv.androidsdk # Android SDK including platform tools and emulator
    android-tools # Provides global command-line utilities like adb

    # Browsers
    brave # Privacy-focused web browser based on Chromium
    google-chrome # Google's Chromium-based web browser

    # Database clients
    dbeaver-bin # Universal database GUI client
    mongodb-compass # GUI client for MongoDB

    # Entertainment
    spotify # Music streaming service client
    guvcview # Webcam viewer and recorder

    # Messaging and communication tools
    discord # Voice, video, and text chat application
    openvpn # OpenVPN client and server
    slack # Team communication and collaboration platform
    zoom-us # Video conferencing client
    proton-vpn # Proton VPN client

    # Office tools
    drawing # Simple drawing and image editing application
    drawio # Diagramming and flowchart editor
    calibre # E-book library manager and converter
    gnucash # Personal and small-business accounting software
    libreoffice # Open-source office suite (Writer, Calc, Impress, etc.)
    lyx # LaTeX document processor with a graphical interface
    texliveMedium # TeX Live distribution for LaTeX typesetting
    librsvg # Library for rendering SVG files, useful for documentation and design work. Needed by LyX for rendering SVG images in documents.

    # Programming tools
    gh # GitHub CLI
    dioxus-cli # CLI tool for Dioxus, a Rust-based UI framework
    bruno # API client
    nil # LSP server for the nix language
    nixd # LSP server for the nix language
    nixfmt # Formatter for .nix files

  ];

  # Session variables so your terminal commands always know where to look
  home.sessionVariables = {
    ANDROID_HOME = "${globalAndroidEnv.androidsdk}/libexec/android-sdk";
    ANDROID_SDK_ROOT = "${globalAndroidEnv.androidsdk}/libexec/android-sdk";
    JAVA_HOME = "${pkgs.jdk17.home}";
  };

  # The AVD lives in ~/.android/avd, which is runtime state and not managed by
  # Nix, so recreate it automatically whenever it is missing.
  home.activation.createAndroidAvd = config.lib.dag.entryAfter [ "writeBoundary" ] ''
    # The activation service runs with a minimal PATH that lacks `which` and
    # `awk`, so avdmanager's Java detection fails with "JAVA_HOME is not set"
    # even though its wrapper puts java on PATH. Point it at the JDK and add
    # gawk so its Java version check works too.
    export JAVA_HOME="${pkgs.jdk17.home}"
    export PATH="${pkgs.gawk}/bin:${pkgs.jdk17.home}/bin:$PATH"

    AVD_NAME="Galaxy_A23"
    AVDMANAGER="$(${pkgs.coreutils}/bin/ls ${globalAndroidEnv.androidsdk}/libexec/android-sdk/cmdline-tools/*/bin/avdmanager | ${pkgs.coreutils}/bin/head -n1)"
    AVD_CONFIG="$HOME/.android/avd/$AVD_NAME.avd/config.ini"

    if ! "$AVDMANAGER" list avd -c | ${pkgs.gnugrep}/bin/grep -qx "$AVD_NAME"; then
      echo "Creating Android AVD '$AVD_NAME'..."
      echo "no" | "$AVDMANAGER" create avd \
        -n "$AVD_NAME" \
        -k "system-images;android-34;google_apis;x86_64" \
        -d pixel_7a \
        --sdcard 512M
    fi

    # Enforce the hardware profile on every activation, not just on creation.
    # GPU mode is forced to "host": with the default "auto" the emulator
    # blacklists the Mesa/i915 driver here and silently falls back to
    # lavapipe + swANGLE (CPU rendering), which freezes on this 4-core CPU.
    if [ -f "$AVD_CONFIG" ]; then
      ${pkgs.gnused}/bin/sed -i \
        -e 's/^hw\.lcd\.width=.*/hw.lcd.width=1080/' \
        -e 's/^hw\.lcd\.height=.*/hw.lcd.height=2408/' \
        -e 's/^hw\.lcd\.density=.*/hw.lcd.density=400/' \
        -e 's/^hw\.ramSize=.*/hw.ramSize=4G/' \
        -e 's/^hw\.gpu\.enabled=.*/hw.gpu.enabled=yes/' \
        -e 's/^hw\.gpu\.mode=.*/hw.gpu.mode=host/' \
        "$AVD_CONFIG"
    fi
  '';

  # Install and configure git
  programs.git = {
    enable = true;
    settings.user.name = "Juan Vásquez";
    settings.user.email = "jjvn84@gmail.com";
    # A `nix develop`/direnv environment can export a NIX_SSL_CERT_FILE that
    # points into /nix/store. If that store path is garbage-collected, git
    # fails HTTPS remotes with "unable to get local issuer certificate (20)".
    # Pin git to the stable system CA bundle so it keeps working regardless.
    settings.http.sslCAInfo = "/etc/ssl/certs/ca-certificates.crt";
  };

  # Load `use flake` dev shells automatically. nix-direnv caches each shell and
  # keeps it as a GC root, so `nix-collect-garbage` cannot delete the profile
  # out from under a running editor or terminal.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # Enable Nix Helper
  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep 5";
    flake = "/home/juan/.nixos-config";
  };

  # Enable and configure the Ollama service
  services.ollama = {
    enable = true;
  };

  # Enable and configure the Opencode
  programs.opencode = {
    enable = true;
  };

  # Let Home Manager manage shell/dotfiles natively
  programs.bash.enable = true;

  # Let Home Manager install and manage itself
  programs.home-manager.enable = true;

  # This value determines the Home Manager release that your configuration is
  # compatible with.
  home.stateVersion = "25.11";
}
