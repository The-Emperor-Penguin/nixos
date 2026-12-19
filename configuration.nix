# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, lib, pkgs-unstable, ... }:
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  services.bootvine.enable = true;

  boot.zswap = {
    enable = true;
    compressor = "zstd";
    maxPoolPercent = 25;
    shrinkerEnabled = true;
    acceptThresholdPercent = 90;
  };

  services.harmonia.cache = {
    enable = false;
    signKeyPaths = [ "/var/lib/secrets/harmonia.secret" ];
  };

  systemd.oomd = {
    enable = true;
    enableUserSlices = true;
  };

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  security.rtkit.enable = true;
  
  fileSystems."/mnt/games" = {
    device = "/dev/disk/by-uuid/946991b9-31b9-45c2-8c9f-edb587802d13";
    fsType = "btrfs";
    options = [
      "nofail"
    ];
  };

  # Set your time zone.
  services.timesyncd.enable = true;
  time.timeZone = "America/Chicago";
  time.hardwareClockInLocalTime = false;

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."josiah" = {
    isNormalUser = true;
    description = "Josiah Snyder";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
      vintagestory
    ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
    flake = "/etc/nixos/";
  };

  programs.nano.enable = false;
  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  services.xserver.enable = true;
  programs.hyprland.enable = true;

  services.displayManager.regreet = {
    enable = true;
    settings = {
      skip_selection = true;
      background = {
        path = "/share/wallpapers/penguins.jpg";
        fit = "Cover";
      };
      GTK = {
        application_prefer_dark_theme = true;
      };
      commands = {
        reboot = [ "systemctl" "reboot" ];
        poweroff = [ "systemctl" "poweroff" ];
      };
      widget.clock = {
        format = "%A, %B %d, %Y - %I:%M %p";
        resolution = "1s";
      };
    };    
  };
  services.greetd = {
    settings = {
      default_session = {
        # Launch Hyprland with an inline configuration using the -c flag
        command = "${pkgs.hyprland}/bin/Hyprland -c ${pkgs.writeText "greetd-hyprland-config.lua" ''
          hl.config({
            misc = {
              disable_hyprland_logo = true,
              disable_splash_rendering = true,
              disable_hyprland_guiutils_check = true,
              disable_watchdog_warning = true,
            }
          })

          -- Wrap in bash to wait for regreet to close before triggering exit
          hl.on("hyprland.start", function()
            hl.exec_cmd("${pkgs.bash}/bin/bash -c '${pkgs.regreet}/bin/regreet; ${pkgs.hyprland}/bin/hyprctl dispatch exit'")
          end)
          ''}";
        user = "greeter";
      };
    };
  };
  

  services.flatpak.enable = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    git
    playerctl
    keepassxc
    mpv
    hyprpaper
    calibre
    grim
    wl-clipboard
    slurp
  ];

  environment.pathsToLink = [ "/share/applications" "/share/xdg-desktop-portal" ];

  fonts.packages = with pkgs; [
    font-awesome
    font-awesome_4
    terminus_font_ttf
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
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # to enable cache open port 5000
  networking.firewall.allowedTCPPorts = [ 22000 ];
  networking.firewall.allowedUDPPorts = [ 22000 ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?
  system.autoUpgrade.enable = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
}
