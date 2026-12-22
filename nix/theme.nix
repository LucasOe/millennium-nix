{
  stdenvNoCC,
  fetchzip,
  theme,
}:

stdenvNoCC.mkDerivation {
  pname = theme.name;
  version = theme.version;

  src = fetchzip {
    url = theme.url;
    sha256 = theme.hash;
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall
    cp -r . $out
    runHook postInstall
  '';

  meta = {
    homepage = theme.homepage;
    platforms = [ "x86_64-linux" ];
  };
}
