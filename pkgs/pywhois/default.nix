{ lib, stdenv, fetchFromGitHub, buildPythonPackage, setuptools, future }:

buildPythonPackage rec {
  pname = "pywhois"; # -${version}";
  version = "2020-01-25";

  # Newer buildPythonPackage requires an explicit build backend declaration
  # (this package's setup.py is plain setuptools) - without it, eval fails
  # with "does not configure a `format`".
  pyproject = true;
  build-system = [ setuptools ];

  doCheck = false; # fails to pass because it tries to run in home directory

  src = fetchFromGitHub {
    owner = "richardpenman";
    repo = "pywhois";
    rev = "b9cf01fccef9bc5bbfd7b2ae6d4d37699a70bf78";
    sha256 = "0zjp2d1sqf5bi9s69afmjbm1z0w5mgkjxgji0nl5cbznpi7nq03w";
  };

  # Genuinely needed - whois/__init__.py does `from future import
  # standard_library`. nixpkgs' own `future` disables itself on
  # python >= 3.13 (real upstream bug, python-future/python-future#640),
  # so this must be built against an older python (see default.nix: uses
  # python312, not the top-level python3).
  propagatedBuildInputs = [ future ];

  meta = with lib; {
    description = "Python WHOIS library";
    homepage = https://github.com/richardpenman/pywhois;
  };
}

# vim: et ts=2 sw=2 
