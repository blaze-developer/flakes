# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  pkgs,
  inputs,
  ...
}: {
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nix.gc = {
    automatic = true;
    dates = "daily";
    options = "--delete-older-than 30d";
  };

  nixpkgs.overlays = [
    inputs.nix-vscode-extensions.overlays.default
  ];

  nixpkgs.config.allowUnfree = true;

  nixpkgs.config.android_sdk.accept_license = true;

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Networking
  networking = {
    networkmanager.enable = true;
    firewall = {
      # allowedTCPPorts = [ ];
      # allowedUDPPorts = [ ];
      enable = true;
    };
  };

  time.timeZone = "America/Los_Angeles";
  i18n.defaultLocale = "en_US.UTF-8";

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.lia = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "input"
    ]; # Enable ‘sudo’ for the user.
    packages = with pkgs; [
      tree
    ];
  };

  security.polkit.enable = true;
  security.polkit.enablePkexecWrapper = true;

  # PROGRAMS

  programs.hyprland.enable = true; # Installs system-wide required stuff for hyprland to work.

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    libglvnd
    glib
    nspr
    nss_latest
    dbus
    atk
    cups
    cairo
    gtk3
    pango
    libgbm
    expat
    libxkbcommon
    alsa-lib
    libGL
    libx11
    libxrandr
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxcb
    libxrender
    libxtst
    libxi
    libxcursor
    libICE
    libSM
    SDL2

    (pkgs.runCommand "steamrun-lib" {} "mkdir $out; ln -s ${pkgs.steam-run.fhsenv}/usr/lib64 $out/lib")
  ];

  fonts.fontconfig.enable = true;

  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    kitty
    btop
    killall
    jq
    appimage-run
    mesa
    ffmpeg
    steam
    gsettings-desktop-schemas
    xdg-desktop-portal
    xdg-desktop-portal-gtk
    kdePackages.dolphin
    glib
    unzip

    wineWow64Packages.stable
    winetricks
  ];

  environment.variables = {
    GSETTINGS_SCHEMA_DIR = "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}/glib-2.0/schemas";
  };

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # SERVICES

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;

  services.tailscale = {
    enable = false;
    useRoutingFeatures = "client";
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # programs.mpv = {
  #   enable = true;
  #   package = pkgs.mpv.override { waylandSupport = true; };
  # };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Import all classwork-related udev rules
  # services.udev.packages = [
  #   (pkgs.runCommand "class-udev-rules" { } ''
  #     mkdir -p $out/lib/udev/rules.d
  #     cp ${./udevRules}/* $out/lib/udev/rules.d/
  #   '')
  # ];

  services.udev.extraRules = ''
    # USB-Blaster
    SUBSYSTEM=="usb", ATTRS{idVendor}=="09fb", ATTRS{idProduct}=="6001", MODE="0666", TAG+="uaccess"
    SUBSYSTEM=="usb", ATTRS{idVendor}=="09fb", ATTRS{idProduct}=="6002", MODE="0666", TAG+="uaccess"

    SUBSYSTEM=="usb", ATTRS{idVendor}=="09fb", ATTRS{idProduct}=="6003", MODE="0666", TAG+="uaccess"

    # USB-Blaster II
    SUBSYSTEM=="usb", ATTRS{idVendor}=="09fb", ATTRS{idProduct}=="6010", MODE="0666", TAG+="uaccess"
    SUBSYSTEM=="usb", ATTRS{idVendor}=="09fb", ATTRS{idProduct}=="6810", MODE="0666", TAG+="uaccess"
  '';

  programs.direnv.enable = true;

  services.fwupd.enable = true;
}
