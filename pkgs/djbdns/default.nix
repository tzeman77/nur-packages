{ lib, stdenv, fetchurl, glibc, dns-root-data } :

let
  version = "1.05";

  manSrc = fetchurl {
    url = "http://smarden.org/pape/djb/manpages/djbdns-${version}-man-20031023.tar.gz";
    sha256 = "0sg51gjy6j1hnrra406q1qhf5kvk1m00y8qqhs6r0a699gqmh75s";
  };

in

stdenv.mkDerivation {
  pname = "djbdns";
  inherit version;

  src = fetchurl {
    url = "https://cr.yp.to/djbdns/djbdns-${version}.tar.gz";
    sha256 = "0j3baf92vkczr5fxww7rp1b7gmczxmmgrqc8w2dy7kgk09m85k9w";
  };

  patches = [ ./hier.patch ./fix-nix-usernamespace-build.patch
    # Cache CNAME record sets.
    ./dnscache-cname-handling.patch
  ];

  NIX_CFLAGS_COMPILE = [
    "-Wno-error=implicit-function-declaration"
    "-Wno-error=incompatible-pointer-types"
    # Modern GCC (C23 defaults) treats old K&R-style "T f()" declarations as
    # "takes zero parameters" instead of "unspecified parameters", so calls
    # like djbdns's own `_exit(0);` against its K&R `exit.h` prototype become
    # a hard argument-count-mismatch error. -std=gnu89 restores the old
    # semantics djbdns was written against.
    "-std=gnu89"
  ];

  postPatch = ''
    echo gcc -O2 -include ${glibc.dev}/include/errno.h > conf-cc
    echo $out > conf-home
    # djbdns ships with an outdated list of root servers
    awk '/^.?.ROOT-SERVERS.NET/ { print $4 }' ${dns-root-data}/root.hints > dnsroots.global
    sed -i "s|/etc/dnsroots.global|$out/etc/dnsroots.global|" dnscache-conf.c
  '';

  installPhase = ''
    mkdir -pv $out/etc;
    make setup
    cd $out;
    tar xzvf ${manSrc};
    for n in 1 5 8; do
      mkdir -p man/man$n;
      mv -iv djbdns-man/*.$n man/man$n;
    done;
    rm -rv djbdns-man;
  '';

  meta = with lib; {
    description = "A collection of Domain Name System tools";
    longDescription = "Includes software for all the fundamental DNS operations: DNS cache: finding addresses of Internet hosts; DNS server: publishing addresses of Internet hosts; and DNS client: talking to a DNS cache.";
    homepage = https://cr.yp.to/djbdns.html;
    license = licenses.publicDomain;
    maintainers = with maintainers; [ jerith666 ];
  };
}
