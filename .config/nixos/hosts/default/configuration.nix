{
  config,
  lib,
  pkgs,
  pkgs-stable,
  callPackage,
  inputs,
  ...
}:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./main-user.nix
  ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = [ pkgs.libvdpau-va-gl ];
  };

  nix.settings = {
    download-buffer-size = 2147483648; # 2 GB
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      "ben"
    ];
  };

  boot = {
    # Bootloader.
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;

    kernel.sysctl = {
      "kernel.sysrq" = 1; # Enable sysrq keys
      "vm.swappiness" = 180; # Favor swapping
    };
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
    priority = 100;
  };

  networking = {
    hostName = "T480";

    useDHCP = false;
    interfaces.enp0s31f6.useDHCP = true; # dhcpcd only for the Ethernet port

    dhcpcd.wait = "if-carrier-up";

    wireless.iwd = {
      enable = true;
      settings = {
        General.EnableNetworkConfiguration = true; # DHCP on Wi-Fi
        Network = {
          NameResolvingService = "resolvconf";
          EnableIPv6 = true;
        };
      };
    };
  };

  # Open ports in the firewall.
  networking.firewall = {
    # Calibre
    allowedTCPPorts = [
      9090
      54982
    ];
    allowedUDPPorts = [
      54982
    ];
  };
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  time.timeZone = "Europe/Budapest";

  main-user.enable = true;
  main-user.userName = "ben";

  security.sudo.wheelNeedsPassword = false;
  security.rtkit.enable = true; # Needed for sound?
  security.pam.services.i3lock.enable = true;

  services = {
    fwupd.enable = true;
    openssh.enable = true;
    dbus.enable = true;
    libinput.enable = true;
    udisks2.enable = true;

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;

      # disable X11 bell
      extraConfig.pipewire."90-no-x11-bell" = {
        "context.properties" = {
          "module.x11.bell" = false;
        };
      };
    };

    xserver = {
      enable = true;
      xkb.layout = "us";
      autoRepeatDelay = 250;
      autoRepeatInterval = 30;
      resolutions = [
        {
          x = 1920;
          y = 1080;
        }
      ];

      displayManager.startx.enable = true;

      windowManager.i3 = {
        enable = true;
        extraPackages = with pkgs; [
          i3blocks
          i3lock-color
        ];
      };
    };

    keyd = {
      enable = true;
      keyboards = {
        default = {
          ids = [ "*" ];
          settings = {
            main = {
              capslock = "overload(control, esc)";
            };
          };
        };
      };
    };
  };

  home-manager = {
    extraSpecialArgs = { inherit inputs pkgs-stable; };
    users = {
      "ben" = import ./home.nix;
    };
  };

  fonts.packages = with pkgs; [
    noto-fonts
    fira-code
    fira-code-symbols
    font-awesome
  ];

  environment.systemPackages = with pkgs; [
    vim
    wget
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  programs.zsh = {
    enableCompletion = false;
    enable = true;
  };
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  programs.fuse.enable = true;

  virtualisation = {
    libvirtd.enable = true;
    docker = {
      enable = true;
      enableOnBoot = false;
    };
  };

  programs.virt-manager.enable = true;

  services.earlyoom = {
    enable = true;
    reportInterval = 0;
    enableNotifications = true;
    freeMemThreshold = 10;
    freeSwapThreshold = 50;
    extraArgs = [
      "--prefer"
      "^(Isolated Web Co|Web Content)$"
      "--avoid"
      "^(X|xinit|i3|i3bar|pipewire|pipewire-pulse|wireplumber|sshd|systemd.*)$"
    ];
  };

  services.upower.enable = true;

  services.smartd = {
    enable = true;
    defaults.monitored = "-a -o on -s (S/../.././12|L/../../7/13)";
    notifications = {
      systembus-notify.enable = true;
      wall.enable = true;
    };
  };

  services.throttled = {
    enable = true;
    extraConfig = ''
      [GENERAL]
      Enabled: True
      Sysfs_Power_Path: /sys/class/power_supply/AC*/online
      Autoreload: True

      [BATTERY]
      Update_Rate_s: 30
      PL1_Tdp_W: 18
      PL1_Duration_s: 28
      PL2_Tdp_W: 30
      PL2_Duration_S: 0.002
      Trip_Temp_C: 85
      cTDP: 0
      Disable_BDPROCHOT: False

      [AC]
      Update_Rate_s: 5
      PL1_Tdp_W: 28
      PL1_Duration_s: 28
      PL2_Tdp_W: 44
      PL2_Duration_S: 0.002
      Trip_Temp_C: 90
      cTDP: 0
      Disable_BDPROCHOT: False

      [UNDERVOLT.BATTERY]
      CORE: -85
      GPU: -85
      CACHE: -85
      UNCORE: -85
      ANALOGIO: 0

      [UNDERVOLT.AC]
      CORE: -55
      GPU: -55
      CACHE: -55
      UNCORE: -55
      ANALOGIO: 0
    '';
  };

  # powerManagement.powertop.enable = true;
  # services.thermald.enable = true;
  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "powersave";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";

      CPU_ENERGY_PERF_POLICY_ON_AC = "balance_performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";

      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 0; # no turbo on battery

      CPU_MIN_PERF_ON_AC = 0;
      CPU_MAX_PERF_ON_AC = 100;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 100;

      START_CHARGE_THRESH_BAT0 = 75;
      STOP_CHARGE_THRESH_BAT0 = 80;

      START_CHARGE_THRESH_BAT1 = 75;
      STOP_CHARGE_THRESH_BAT1 = 80;
    };
  };

  environment.pathsToLink = [ "/libexec" ];

  systemd.oomd.enable = false; # Using earlyoom instead

  # TODO Use upower and powerManagement.resumeCommands?
  services.udev.extraRules =
    let
      # Only suspend if there is no ongoing tlp discharge/recalibration.
      lowbatSuspend = pkgs.writeShellScript "lowbat-suspend" ''
        set -eu
        lock=/run/tlp/lock_tlp_discharge
        if [ -e "$lock" ] && ! ${pkgs.util-linux}/bin/flock -n "$lock" true; then
          ${pkgs.systemd}/bin/systemd-cat -t lowbat-suspend \
            echo "tlp discharge/recalibrate in progress, skipping suspend"
          exit 0
        fi
        ${pkgs.systemd}/bin/systemd-cat -t lowbat-suspend \
          echo "low battery, suspending"
        exec ${pkgs.systemd}/bin/systemctl suspend
      '';
    in
    ''
      SUBSYSTEM=="power_supply", ATTR{status}=="Discharging", ATTR{capacity}=="[0-5]", RUN+="${lowbatSuspend}"
    '';

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "24.05"; # Did you read the comment?
}
