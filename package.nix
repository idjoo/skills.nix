{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  bun,
  git,
}: let
  version = "1.10.1";
in
  stdenv.mkDerivation {
    pname = "skills-cli";
    inherit version;

    src = fetchurl {
      url = "https://registry.npmjs.org/skills/-/skills-${version}.tgz";
      hash = "sha256-C4/gZl0nOoyKKGNx7VKBrfy39TEDw4UCfud8mp71/uE=";
    };

    nativeBuildInputs = [makeWrapper];

    dontBuild = true;

    unpackPhase = ''
      mkdir -p $out/lib/skills
      tar xzf $src --strip-components=1 -C $out/lib/skills
    '';

    installPhase = ''
      mkdir -p $out/bin

      # CLI wrapper
      makeWrapper ${bun}/bin/bun $out/bin/skills \
        --prefix PATH : ${lib.makeBinPath [git]} \
        --add-flags "run" \
        --add-flags "$out/lib/skills/bin/cli.mjs"
    '';

    meta = {
      description = "The open agent skills ecosystem CLI (skills.sh)";
      homepage = "https://skills.sh";
      license = lib.licenses.mit;
      mainProgram = "skills";
    };
  }
