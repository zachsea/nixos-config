{
  # remove once nixpkgs fixes cmake-lint's metadata check
  nixpkgs.overlays = [
    (final: prev: {
      cmake-lint = prev.cmake-lint.overrideAttrs (_: {
        dontCheckPythonMetadata = true;
      });
      # clang 23 dropped a builtin that this Skia's skcms still calls
      skia-aseprite = prev.skia-aseprite.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace modules/skcms/src/Transform_inl.h \
            --replace-fail '__builtin_ia32_vcvtph2ps256((I16)half)' '(F)_mm256_cvtph_ps((__m128i)half)'
        '';
      });
    })
  ];
}
