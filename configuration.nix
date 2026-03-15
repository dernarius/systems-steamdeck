{ pkgs, config, lib, ... }:
{
  hardware.graphics.enable32Bit = true;

  nixpkgs.config.allowUnfree = true;
  nix.settings.trusted-public-keys = [
    "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
    "pupa:YGCsma0iqJ5pRWp85aHsY2Vz2np8B/SVWpVe8KdMNBs="
  ];

  jovian.devices.steamdeck.enable = true;
  jovian.decky-loader.enable = true;

  services.desktopManager.plasma6.enable = true;

  jovian.steam = {
    enable = true;
    autoStart = true;
    user = "deck";
    desktopSession = "plasma";
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "steamdeck";

  networking.networkmanager = {
    enable = true;
  };

  time.timeZone = "Europe/Vilnius";

  users.users.deck = {
    isNormalUser = true;
    description = "Steam Deck User";
    extraGroups = [ "networkmanager" "render" ];
    packages = with pkgs; [ 
      firefox
      kdePackages.plasma-desktop
    ]; 
    initialPassword = "deck"; 
  };

  users.users.updater = {
    isNormalUser = true;
    hashedPassword = "!";
    description = "Remote update user";
    extraGroups = [ "networkmanager" "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDnikyii9BwB+mC11O/5IWB5cAM8EAod4CQB3yzR2j9zdx90uehdR9Nhuwm9PZgXznbnMHgf1pTLjyjkiYOOqdrv9xw3JgjoZvP7BuNDxqGBLRsjo9473GjJg2BkIcQWSQ99FhPPu2cb5aaLH3zG9ayiIR/1Zk9zUj7pf1ALoksUUdoDO42h9jSY6OxvutVKAvLRUnxa8x1doVs6+SC+Ott7zLrhjk9CLZgJpkjiExGxGYpw+/wbev3vc4aXB0PS0I2rvgeyXSkcMi+3AHuw8UrTq1ari8suAOpWBNbyN2g8hFO45gXc8R/hPF3hV1GIbScIjFZarKxqON8lhyTNdlWXjnYEaM6BCKicuzeKmUK2wfSV52ZYJE5gnutENqNi19dWOlxWltIWqO/ZcN1tBPbvsCyPUzD0fcHVqXhuX/JQMBpUYMCg4430Pb4KM/pP9WVNlPAeo1O/0BpvZkbnnjqkvKL3xaUC7P0vXvQ/txKqRDtQUgTy1tUc5mBPkWizFk= stk@sugoi"
    ];
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
    };
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  services.xserver.enable = true;

  # 2. Enable and configure Avahi
  services.avahi = {
    enable = true;
    openFirewall = true; 
    publish = {
      enable = true;
      addresses = true;
      workstation = true;
    };
  };

  security.sudo = {
    enable = true;
    extraRules = [
      {
        users = [ "updater" ];
        commands = [
          {
            command = "ALL";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
  };

  system.stateVersion = "24.05"; # did you read the comment?
}
