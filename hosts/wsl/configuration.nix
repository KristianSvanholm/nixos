{
  config,
  pkgs,
  inputs,
  ...
}: {
  imports = [
    inputs.nixos-wsl.nixosModules.default
    ../configuration.nix
    ../../modules/nixos/dev.nix
    ../../modules/nixos/docker.nix
    ../../modules/nix-cache.nix
  ];

  wsl.enable = true;
  wsl.defaultUser = config.user.name;

  home-manager.users.${config.user.name} = import ./home.nix;

  environment.systemPackages = with pkgs; [
  ];
}
