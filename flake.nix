{
  description = "Nixos config flake";

  outputs = {self, ...} @ args: let
    inputs =
      (import ./.tack {
        overrides = args.tackOverrides or {};
        flakeInputs = args;
      })
      // {inherit self;};
    inherit (inputs) nixpkgs nix-darwin;
  in {
    nixosConfigurations = {
      mini = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs;};
        modules = [./hosts/mini/configuration.nix];
      };
      homelab-0 = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs;};
        modules = [./hosts/homelab/hl-0.nix];
      };
      homelab-1 = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs;};
        modules = [./hosts/homelab/hl-1.nix];
      };
      adguard-pi = nixpkgs.lib.nixosSystem {
        modules = [./hosts/adguard-pi/configuration.nix];
      };
      wsl = nixpkgs.lib.nixosSystem {
         system = "x86_64-linux";
         specialArgs = {inherit inputs;};
         modules = [./hosts/wsl/configuration.nix];
      };
    };

    darwinConfigurations.darwin = nix-darwin.lib.darwinSystem {
      system = "aarch64-darwin";
      specialArgs = {inherit inputs;};
      modules = [./hosts/darwin/configuration.nix];
    };
  };
}
