{ config, pkgs, ... }:

{
  networking.hostName = "nixos-desktop";

  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelModules = [ "ntsync" ];

}
