# @playwright/cli (playwright-cli): nixpkgs には (2026-09 時点で) 存在しない
# 依存は playwright / playwright-core の 2 つだけなので、buildNpmPackage ではなく tarball を直接展開する。
#
# 更新手順: `npm view @playwright/cli version dependencies dist.integrity` と
#           `npm view playwright@<ver> dist.integrity` / `npm view playwright-core@<ver> dist.integrity`
#           で version / hash を差し替える。
{
  lib,
  stdenvNoCC,
  fetchurl,
  nodejs,
  makeWrapper,
}:
let
  version = "0.1.25";
  playwrightVersion = "1.66.0-alpha-2026-11-18";

  cli = fetchurl {
    url = "https://registry.npmjs.org/@playwright/cli/-/cli-${version}.tgz";
    hash = "sha512-v1qjq3/ssK2lf9z/+Cu0gHGXm2uDgAQwq5fWPCBM1SxkJqcB0FOyvbbsTrpPn4j4WJey8bLTYT4tEB8o4FbwBw==";
  };
  playwright = fetchurl {
    url = "https://registry.npmjs.org/playwright/-/playwright-${playwrightVersion}.tgz";
    hash = "sha512-otQ+PFujQwUSpcLjoZ1zocwpEEF/5WhsBKaOuZeRhJ3ifjyRJJskKeosaw55WYdJzwlmfugK7OMX/tey1ExhWQ==";
  };
  playwrightCore = fetchurl {
    url = "https://registry.npmjs.org/playwright-core/-/playwright-core-${playwrightVersion}.tgz";
    hash = "sha512-VQ60tKPjqhf/3tHJGKuQ8Qn6e28Ziorhpmh4DGBZThgQp5geZeyKmuoJF2o/OwQBs5K7LNkhxNbOclBoAicqPg==";
  };
in
stdenvNoCC.mkDerivation {
  pname = "playwright-cli";
  inherit version;

  dontUnpack = true;
  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    nm=$out/lib/node_modules
    mkdir -p $nm/@playwright/cli $nm/playwright $nm/playwright-core
    tar -xzf ${cli} -C $nm/@playwright/cli --strip-components=1
    tar -xzf ${playwright} -C $nm/playwright --strip-components=1
    tar -xzf ${playwrightCore} -C $nm/playwright-core --strip-components=1

    mkdir -p $out/bin
    makeWrapper ${lib.getExe nodejs} $out/bin/playwright-cli \
      --add-flags "$nm/@playwright/cli/playwright-cli.js"
    runHook postInstall
  '';

  passthru.skillsDir = "lib/node_modules/playwright-core/lib/tools/skills";

  meta = {
    description = "Playwright CLI for coding agents (playwright-cli)";
    homepage = "https://github.com/microsoft/playwright-cli";
    license = lib.licenses.asl20;
    mainProgram = "playwright-cli";
    platforms = lib.platforms.unix;
  };
}
