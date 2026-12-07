# minimal finix live iso
#
# usage:
#   nix-build
#   qemu-system-x86_64 -m 2048 -cdrom result/iso/*.iso -nic user,model=virtio-net-pci
#
# 512MB of ram is enough to boot and reach the network, `nix run` and friends
# keep everything they download in ram and evaluating nixpkgs needs ~1GB+
{
  # finix provides the modules, and pins nixpkgs
  finix ? fetchTarball {
    url = "https://github.com/finix-community/finix/archive/0650c9446d55b36a52e762b05810ed3cf6938ff3.tar.gz";
    sha256 = "1yw9s2mxq5fz13c85vraxlhq3qvxbrflf3f82j13yfz024rc9ww7";
  },
  pkgs ? import (import "${finix}/lon.nix").nixpkgs { },
}:
let
  eval = pkgs.lib.evalModules {
    class = "nixos";
    specialArgs = { inherit finix; };
    modules = [
      ./configuration.nix
      { nixpkgs.pkgs = pkgs; }
    ];
  };
in
eval.config.system.build.isoImage
// {
  inherit (eval) config options;
}
