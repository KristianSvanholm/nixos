# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  pkgs,
  config,
  ...
}: {
  imports = [
    ../configuration.nix
    ../../modules/nixos/dev.nix
    ../../modules/nixos/docker.nix
    ./disko.nix
    ../../modules/nixos/limine.nix
    ../../modules/nixos/localization.nix
    ../../modules/nixos/bluetooth.nix
    ../../modules/nixos/audio.nix
    ../../modules/nixos/noctalia-greeter.nix
    ../../modules/nixos/umbriel.nix
    #../../modules/nixos/niri.nix
    ../../modules/nixos/1pass.nix
    ../../modules/nixos/zsa.nix
    ../../modules/nixos/steam.nix
    ../../modules/nixos/tailscale.nix
    #../../modules/nixos/nautilus.nix
    ../../modules/nixos/luciole.nix
    ../../modules/nixos/jotta.nix
    #../../modules/nixos/virt.nix
    #../../modules/nixos/work.nix
    #../../modules/nixos/obs.nix
    #../../modules/nixos/homelab/ssh.nix
    ../../modules/nixos/homelab/nfs-client.nix
    ../../modules/nix-cache.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";
  hardware.enableRedistributableFirmware = true;

  boot.binfmt.emulatedSystems = ["aarch64-linux"];
  hardware.cpu.intel.updateMicrocode = true;

  networking = {
    hostName = "mini";

    firewall.enable = true;
    firewall.interfaces.tailscale0.allowedTCPPorts = [7297];
    enableIPv6 = true;
    networkmanager.enable = true;
  };

  services = {
    printing.enable = true;
  };

  nix.settings = {
    extra-substituters = ["https://rex-rune.cachix.org"];
    extra-trusted-public-keys = ["rex-rune.cachix.org-1:a4YAUumUdnqntmKL5x1x7tg5v6JQ7Th2S8oBIZlO71E="];
  };

  programs.nh = {
    enable = true;
    flake = "/home/${config.user.name}/repos/homelab/nixos";
    clean.enable = true;
  };

  users = {
    users.${config.user.name} = {
      isNormalUser = true;
      extraGroups = ["networkmanager" "wheel"];
      linger = true;
    };
  };

  home-manager.users.${config.user.name} = import ./home.nix;

  environment.systemPackages = with pkgs; [
    firefox
    librepods
    nvtopPackages.full
    # the rpc secret stays on hl-0
    (writeShellScriptBin "garage" ''
      exec ssh -t 192.168.3.112 sudo garage "$(printf '%q ' "$@")"
    '')
  ];
}
