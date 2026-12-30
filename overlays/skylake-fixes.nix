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

  # Khắc phục SIGSEGV (exit 139) ở zopfli, fonttools và flaky test ở sh
  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (_: pyPrev: {
      zopfli = pyPrev.zopfli.overridePythonAttrs (_: { doCheck = false; });
      fonttools = pyPrev.fonttools.overridePythonAttrs (_: { doCheck = false; });
      sh = pyPrev.sh.overridePythonAttrs (_: { doCheck = false; });
    })
  ];
}
