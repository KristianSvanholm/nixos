{
  inputs,
  pkgs,
  ...
}: {
  imports = [inputs.rex.homeManagerModules.default];

  services.rex = {
    enable = true;
    extraListen = ["tailnet://:7297"];
  };

  home.packages = [inputs.rex-rune.packages.${pkgs.stdenv.hostPlatform.system}.default];
}
