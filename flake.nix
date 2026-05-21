{
  description = "Teste Duvidoso";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.11";
  };


  outputs = { self, nixpkgs, nixpkgs-stable, ... }@inputs:
    {
      nixosConfigurations.NixOS = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs;};
        system = "x86_64-linux";
        modules = [
          ./configuration.nix
        ];
      };
    };
}
