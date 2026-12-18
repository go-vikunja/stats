{ pkgs, ... }:

{
  packages = [
    pkgs.gh
    pkgs.gnumake
    pkgs.gnuplot
    pkgs.jq
  ];
}
