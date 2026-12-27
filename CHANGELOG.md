# Changelog

## Latest — in production (`main`)
- Development tools updated to versions without known vulnerabilities (cross-spawn, zod, decode-uri-component). Nothing in the library itself changes.
- **Shared conformance cases:** `npm run conformance` answers the shared cases of the AppDimens family in brs-engine; CI runs it.
- `smallestWidth` and `landscape` in `AppDimens_Create` and `AppDimens_Metrics`, for a device that is not the window (they came from the window before, and still do by default); `ad.spaceSw`.
- New optional file `AppDimensMeasure.brs`: physical units (mm, cm, inches, with the `ppi` you give), radius, and automatic fitting (`AppDimens_ResizeSteps`, `AppDimens_LargestFitting`).
- Fixed: a negative aspect-ratio sensitivity was ignored by `AppDimens_ComputeFactor`; breakpoints with the same `at` could swap; documents with a blank `id` or a number too large (`1e999`) are rejected, as on every platform; formulas and JSON documents nested without end are refused with the normal error (more than 64 levels, or 300 operators in a formula).
- New example channel, `examples/gallery`: every strategy, axes and conditions, text and font size, custom strategies
  from JSON, code and a formula, modes and safe zones, physical units and text fitting, on five simulated screens. The
  tests open all its pages.
- Fixed the README and `examples/hello`: their text was invisible, because the fonts used an address
  (`font:…SystemFontFile`) that Roku does not document. They now set `label.font` and `label.font.size`.
- Global token functions, the AppDimens way (like `sdp(16)` on the Web / React Native): `sdp(720)`, `asdpa(24)`, `logssp(28)` … for all 432 tokens, over `AppDimens()`.
- Custom strategies: global `cdp(16, "brand")` / `csp(14, "brand")` and the `"16cdp-brand"` / `"14csp-brand"` literals in `ad.dimen` (like webdimens).

## 3.2.0 — first release

- BrightScript / SceneGraph port of AppDimens 3.2: 12 strategies, 11 axis variants, flags `a`/`i`/`ia`, kinds
  `dp`/`sp`/`em`, `Px`, the token grammar (`ad.resolve`, `ad.dimen`) and 432 generated token methods.
- Roku coordinate space from the manifest's `ui_resolutions` (single entry → firmware autoscale; several → the
  device's UI resolution); modes `reference` (px at 1920×1080 → coordinates), `tv` (Android TV 960×540 dp space)
  and `pixel`; safe zones, integer font sizes, translation/rect helpers.
- Custom strategies (`AppDimensCustom.brs`): shared JSON document, text formulas, code factors/formulas, rules,
  built-ins and presets.
- Tests in brs-engine: 10 560 parity factors from appdimens-dynamic, tokens, modes, the 540-case custom fixture and
  the SceneGraph example under two manifests; BrighterScript validation in CI.
