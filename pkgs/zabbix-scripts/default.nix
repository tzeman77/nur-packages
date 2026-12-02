{ stdenv, fetchurl, unzip }:

stdenv.mkDerivation rec {
  pname = "zabbix-scripts";
  version = "2023-02-21";

  src = fetchMercurial {
    url = "https://hg.functionals.cz/zabbix-scripts";
    # Full 40-char rev (not the short form) so pure eval (flakes, `nix eval`/
    # `nixos-rebuild switch`) doesn't require --impure.
    rev = "8c421321123dfd162f114d29130d282a11a7d2a0";
  };

  buildInputs = [ unzip ];

  phases = "unpackPhase installPhase";

  installPhase = ''
    mkdir -p $out
    cp -prvd . $out
    patchShebangs $out
  '';
}

