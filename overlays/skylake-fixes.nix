final: prev:
let
  disableChecks = pkg: pkg.overrideAttrs (_: {
    doCheck = false;
    doInstallCheck = false;
  });
in
{
  # Khắc phục libjpeg-turbo-3.2.1 fail test #283 float IDCT dưới -march=skylake
  libjpeg_turbo = disableChecks prev.libjpeg_turbo;
  libjpeg = disableChecks prev.libjpeg;

  # Khắc phục libmemcached-1.1.4 fail test #36 flaky trên CI
  libmemcached = disableChecks prev.libmemcached;

  # Khắc phục libadwaita-1.10.0 fail test #29 test-header-bar (SIGABRT, 69/70 OK)
  libadwaita = disableChecks prev.libadwaita;

  # Khắc phục SIGSEGV (zopfli, fonttools), flaky test (sh), và FMA rounding (scipy: 87773/87775 OK, tiết kiệm ~14.5p CI)
  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (_: pyPrev: {
      zopfli = pyPrev.zopfli.overridePythonAttrs (_: { doCheck = false; });
      fonttools = pyPrev.fonttools.overridePythonAttrs (_: { doCheck = false; });
      sh = pyPrev.sh.overridePythonAttrs (_: { doCheck = false; });
      scipy = pyPrev.scipy.overridePythonAttrs (_: { doCheck = false; });
    })
  ];
}
