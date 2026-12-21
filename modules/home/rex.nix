{
  inputs,
  osConfig,
  ...
}: {
  imports = [inputs.rex.homeManagerModules.default];

  services.rex = {
    enable = true;
    tailscale = {
      enable = true;
      hostname = osConfig.networking.hostName;
    };
  };
}
