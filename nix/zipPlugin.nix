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

    # Strip the root if it's a single directory
    files=(*)
    if [ "''${#files[@]}" -eq 1 ] && [ -d "''${files[0]}" ]; then
      cp -r "''${files[0]}"/* "$out/share/millennium/plugins/$pname/"
    else
      cp -r . "$out/share/millennium/plugins/$pname/"
    fi

    runHook postInstall
  '';

  meta = {
    homepage = plugin.homepage;
    platforms = [ "x86_64-linux" ];
  };
}
