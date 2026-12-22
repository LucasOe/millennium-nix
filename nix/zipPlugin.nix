{
  stdenvNoCC,
  fetchzip,
  plugin,
}:

stdenvNoCC.mkDerivation {
  pname = plugin.name;
  version = plugin.version;

  src = fetchzip {
    url = plugin.url;
    sha256 = plugin.hash;
    stripRoot = false;
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share/millennium/plugins/$pname"
    cp -r . "$out/share/millennium/plugins/${plugin.name}/"
    runHook postInstall
  '';

  meta = {
    homepage = plugin.homepage;
    platforms = [ "x86_64-linux" ];
  };
}
