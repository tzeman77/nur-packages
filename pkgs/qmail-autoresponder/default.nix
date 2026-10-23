{ lib, stdenv, fetchurl, bglibs }:

let
  pkg = "qmail-autoresponder";
  ver = "2.0";
  web = http://untroubled.org/qmail-autoresponder;
in stdenv.mkDerivation rec {
  name = "${pkg}-${ver}";

  src = fetchurl {
    url = "${web}/archive/${pkg}-${ver}.tar.gz";
    sha256 = "152kxz96binw480lf514wb0242xf0w91prx9ln4hbjjqjwqir0sv";
  };

  buildFlags = "qmail-autoresponder";

  buildInputs = [bglibs];

  inherit bglibs;

  NIX_CFLAGS_COMPILE = [
    # Modern GCC (C23 defaults) rejects bglibs' K&R-style "extern int select();"
    # declaration as conflicting with glibc's full prototype.
    "-std=gnu89"
  ];

  patches = [
    # don't use mysql.h
    ./options.patch
  ];

  configurePhase = ''
    echo $out/lib > conf-lib
    echo "gcc -g -L$bglibs/lib" > conf-ld
    echo $out/bin > conf-bin
    echo $out/man > conf-man
  '';

  installPhase = ''
    mkdir -p $out/bin
    install -m755 qmail-autoresponder $out/bin

    mkdir -p $out/man/man1
    install -m644 qmail-autoresponder.1 $out/man/man1
  '';

  meta = {
    description = "A secure, reliable, efficient, SMTP/POP3 server.";
    homepage = "${web}/${pkg}.html";
    license = lib.licenses.publicDomain.shortName;
    platforms = lib.platforms.gnu;
    maintainers = with lib.maintainers; [ tzeman ];
  };
}

# vim: et ts=2 sw=2 

