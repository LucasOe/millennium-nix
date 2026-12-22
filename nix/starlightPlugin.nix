{
  stdenvNoCC,
  fetchurl,
  plugin,
}:

stdenvNoCC.mkDerivation {
  pname = plugin.name;
  version = plugin.version;

  src = fetchurl {
    url = plugin.url;
    sha256 = plugin.hash;
  };

  dontBuild = true;
  # A .star file is one packaged file, so there is nothing to extract
  dontUnpack = true;

  installPhase = ''
    runHook preInstal
    mkdir -p "$out/share/millennium/plugins/"
    cp "$src" "$out/share/millennium/plugins/${plugin.name}.star"
    runHook postInstall
  '';

  meta = {
    homepage = plugin.homepage;
    platforms = [ "x86_64-linux" ];
  };
}
