{ config, pkgs, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./packages.nix
    ./antigravity-profiles.nix
    ./shellApplications.nix
    ./keepassxc.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 15;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.tmp.cleanOnBoot = true;

  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
      extraPackages = with pkgs; [
        mesa.opencl
      ];
    };

    bluetooth = {
      enable = true;
      powerOnBoot = false;
    };
  };

  networking.hostName = "nixos";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager = {
    enable = true;
  };

  networking.nftables.enable = true;
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [
      25565
      4242
      4568
      5000
      5173
      6768
      8000
      8080
      8081
      8181
      8889
      8989
      8384
      51000
    ];
    allowedUDPPorts = [
      25565
      4242
      5000
      5173
      6768
      8189
      8384
    ];
  };

  # Virtualisation
  virtualisation.docker = {
    enable = true;
  };

  nix.settings = {
    auto-optimise-store = true;
    trusted-users = [
      "root"
      "juliano"
    ];
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  services.journald.extraConfig = ''
    SystemMaxUse=500M
  '';

  systemd.coredump.settings.Coredump = {
    MaxUse = "500M";
  };

  # Set your time zone.
  time.timeZone = "America/Sao_Paulo";
  services.chrony.enable = true;

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "br";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "br-abnt2";

  environment.sessionVariables = {
    # Enable AMD OpenCL devices through Mesa Rusticl for DaVinci Resolve.
    RUSTICL_ENABLE = "radeonsi";

    # X11 Cursor
    XCURSOR_THEME = "catppuccin-mocha-mauve-cursors";
    XCURSOR_SIZE = "20";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.defaultUserShell = pkgs.zsh;
  users.users."juliano" = {
    isNormalUser = true;
    description = "juliano";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "video"
      "input"
      "kvm"
    ];
    packages = with pkgs; [ ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.hyprland.enable = true;
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      # Terminal / curses
      ncurses
      ncurses5

      # C/C++ runtimes essenciais
      stdenv.cc.cc.lib
      glibc
      zlib
      openssl
      curl
      icu

      # Graphics and windows
      libGL
      vulkan-loader
      freetype
      fontconfig

      # X11 extensions
      xorg.libX11
      xorg.libXrandr
      xorg.libXcursor
      xorg.libXi
      xorg.libXext
      xorg.libXrender
      xorg.libXtst
      xorg.libXfixes

      # Audio and utility
      libpulseaudio
      alsa-lib
    ];
  };

  programs.tmux = {
    enable = true;
    extraConfig = ''
      unbind r
      bind r source-file ~/.config/tmux/tmux.conf

      set -g prefix C-s

      set -g mouse on

      set -g base-index 1
      setw -g pane-base-index 1

      set -s escape-time 0 

      bind-key C-f new-window "sessionizer"
    '';
  };

  environment.variables = {
    EDITOR = "nvim";
    SUDO_EDITOR = "nvim";

    DOTNET_ROOT = "${pkgs.dotnetCorePackages.sdk_10_0}/share/dotnet";
    DOTNET_ROOT_X64 = "${pkgs.dotnetCorePackages.sdk_10_0}/share/dotnet";
  };

  services.jellyfin = {
    enable = true;
    openFirewall = true;
    user = "juliano";
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    jack.enable = true;
  };

  fonts.packages = with pkgs; [
    nerd-fonts.caskaydia-mono
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  programs.ssh.startAgent = true;

  # Keyring (Secret Service)
  services.gnome.gnome-keyring.enable = true;
  services.gnome.gcr-ssh-agent.enable = false;
  security.pam.services.login.enableGnomeKeyring = true;

  # Vial
  services.udev = {
    packages = with pkgs; [
      qmk
      qmk-udev-rules
      qmk_hid
      vial
    ];
  };

  systemd.tmpfiles.rules = [
    "d /tmp/agents        0700 juliano users 7d -"
    "d /tmp/agents/codex  0700 juliano users 7d -"
    "d /tmp/agents/gemini 0700 juliano users 7d -"
  ];

  system.stateVersion = "26.05"; # Did you read the comment?

}
