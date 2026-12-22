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

    files=(*)
    source="."

    # Strip the root if it's a single directory
    if [ "''${#files[@]}" -eq 1 ] && [ -d "''${files[0]}" ]; then
      source="''${files[0]}"
    fi

    mkdir -p "$out/share/millennium/plugins/${plugin.name}"
    cp -r "$source/." "$out/share/millennium/plugins/${plugin.name}/"

    runHook postInstall
  '';

  meta = {
    homepage = plugin.homepage;
    platforms = [ "x86_64-linux" ];
  };
}
