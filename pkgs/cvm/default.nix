{ lib, stdenv, fetchurl, libtool, bglibs, libxcrypt-legacy }:

let
  pkg = "cvm";
  ver = "0.97";
  homepage = http://untroubled.org/cvm;
in stdenv.mkDerivation rec {
  name = "${pkg}-${ver}";

  src = fetchurl {
    url = "${homepage}/archive/${name}.tar.gz";
    sha256 = "0iqc1akzzidazps9a1jg5l41vssvi0k572z2awafjancccfpbrw2";
  };

  buildInputs = [libtool bglibs libxcrypt-legacy];

  inherit bglibs;

  NIX_CFLAGS_COMPILE = [
    # Modern GCC (C23 defaults) rejects bglibs' K&R-style "extern int select();"
    # declaration as conflicting with glibc's full prototype.
    "-std=gnu89"
  ];

  patches = [
    # fix missing main() - can't find in .a lib.
    ./link-main.patch
    # fix dangling symlink for libcvm-client.a
    ./insthier.patch
    # crypt() returns NULL for hash formats the linked libxcrypt can't
    # verify; both modules compared/strcmp'd against it unconditionally,
    # segfaulting via strcmp(NULL, ...).
    ./crypt-nullcheck.patch
  ];

  configurePhase = ''
    echo $out/bin > conf-bin
    echo "gcc -W -Wall -Wshadow -O -g -I$bglibs/include" > conf-cc
    echo $out/include > conf-include
    echo "gcc -g -L$bglibs/lib -lcrypt" > conf-ld
    echo $out/lib > conf-lib
    #echo $bglibs/lib/libvmailmgr.la > vmailmgr.lib
  '';

  meta = {
    description = "Credential Validation Modules";
    homepage = homepage;
    license = lib.licenses.gpl2Plus.fullName;
    platforms = lib.platforms.gnu;
    maintainers = with lib.maintainers; [ tzeman ];
  };

}

# vim: et ts=2 sw=2 

