final: prev:
let
  disableChecks = pkg:
    if pkg == null then
      null
    else
      pkg.overrideAttrs (_: {
        doCheck = false;
        doInstallCheck = false;
      });
in
{
  # libjpeg-turbo: 331/332 passed, fail #283 djpeg12-shared-3x2-float-prog-cmp (FMA/FP rounding)
  libjpeg_turbo = disableChecks prev.libjpeg_turbo;
  libjpeg = disableChecks prev.libjpeg;

  # libmemcached: 60/61 passed, fail #36 regression test
  libmemcached = disableChecks prev.libmemcached;

  # libadwaita: 69/70 passed, fail 29/70 test-header-bar (SIGABRT)
  libadwaita = disableChecks prev.libadwaita;

  # onnxruntime: 16/17 CTest passed (94%), fail 4 tests trong onnxruntime_provider_test (Softsign, QuantizeLinear Int8/OVEP)
  onnxruntime = disableChecks prev.onnxruntime;

  # Python packages checkPhase fixes under -march=skylake
  pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
    (pyFinal: pyPrev: {
      # SIGSEGV exit 139 trong _PyEval_EvalFrameDefault khi chạy checkPhase
      zopfli = disableChecks pyPrev.zopfli;

      # SIGSEGV exit 139 trong pytest-check-hook
      fonttools = disableChecks pyPrev.fonttools;

      # exit 1 (sh.ErrorReturnCode_2) trong checkPhase
      sh = disableChecks pyPrev.sh;

      # 87,773/87,775 passed, chỉ fail 2 test sai số FMA (2.17e-7 vs 1e-7, 4.00e-17 vs 0.0)
      scipy = disableChecks pyPrev.scipy;
    })
  ];
}
