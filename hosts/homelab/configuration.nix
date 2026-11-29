{
  config,
  pkgs,
  ...
}: {
  imports = [
    ../configuration.nix

    ../../modules/nixos/systemd-boot.nix
    ../../modules/nixos/localization.nix
    ../../modules/nixos/homelab/ssh.nix
    ../../modules/nixos/homelab/intel.nix
    ../../modules/nixos/homelab/longhorn.nix
    ../../modules/nixos/homelab/service-users.nix
    ../../modules/nixos/homelab/comin.nix
    ../../modules/nixos/homelab/smartd.nix
    ../../modules/nixos/jotta.nix
    ../../modules/nix-cache.nix
  ];

  # Lets wheel push closures with `nixos-rebuild --target-host`
  nix.settings.trusted-users = ["@wheel"];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  boot.loader.systemd-boot.configurationLimit = 10;

  systemd.tmpfiles.rules = ["d /var/lib/secrets 0700 root root -"];

  # Networking setup
  networking = {
    firewall.enable = true;
    nameservers = ["1.1.1.1" "8.8.8.8"];
    # else DHCP appends AdGuard and CoreDNS forwards back into the cluster
    dhcpcd.extraConfig = "nohook resolv.conf";
  };

  # For laptop hosts
  systemd.sleep.settings.Sleep = {
    AllowSuspend = false;
    AllowHibernation = false;
    AllowHybridSleep = false;
    AllowSuspendThenHibernate = false;
  };

  users = {
    users.${config.user.name} = {
      isNormalUser = true;
      uid = 1000; # owns existing files on /mnt/hdd
      extraGroups = ["networkmanager" "wheel"];
      # jottad is a user service; without this it only runs while someone is logged in
      linger = true;
    };

    defaultUserShell = pkgs.zsh;
  };

  home-manager.users.${config.user.name} = import ./home.nix;

  environment.systemPackages = with pkgs; [
    ethtool
    gptfdisk
    smartmontools
    ghostty.terminfo
  ];
}
