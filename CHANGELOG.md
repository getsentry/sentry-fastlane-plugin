# Changelog

## Unreleased

### Breaking Changes

The plugin now runs [Sentry CLI v4](https://cli.sentry.dev) instead of sentry-cli v3 ([#575](https://github.com/getsentry/sentry-fastlane-plugin/pull/575)). See the [migration guide](https://github.com/getsentry/sentry-fastlane-plugin#migrating-from-sentry-fastlane-plugin-v2-to-v3):

- **Sentry CLI is downloaded, not bundled**: The first action that needs Sentry CLI downloads the build for the host from `downloads.sentry-cdn.com`, checks its pinned SHA-256, and caches it in `${XDG_CACHE_HOME:-~/.cache}/fastlane-plugin-sentry/sentry-cli/<version>`. The gem no longer ships binaries. 32-bit Linux and Windows are no longer supported. Use `sentry_cli_path` on machines without internet access.
- **`sentry_cli_path` must point to Sentry CLI v4** (`sentry`), at least the pinned version. To keep using sentry-cli v3, stay on 2.x.
- **`sentry.properties` is not read**, and neither are the `[http]` proxy options of `.sentryclirc`. Use the action parameters, `SENTRY_*` environment variables, or `HTTPS_PROXY`.
- **`sentry_upload_sourcemap` uploads JS files only together with their sourcemaps**, which must be in the same directory. With `rewrite: true`, Sentry CLI v4 injects debug IDs into the files on disk.
- **Parameters without a Sentry CLI v4 equivalent are ignored with a warning**: `url_suffix`, `note`, `validate`, `decompress`, `no_sourcemap_reference`, `debug_id_reference`, `bundle`, `bundle_sourcemap`, and `strict` in `sentry_upload_sourcemap`, `symbol_maps` in `sentry_debug_files_upload`, and `ignore_missing` in `sentry_set_commits`.
- **The `bcsymbolmap` type of `sentry_debug_files_upload` has been removed**, and `dxil` has been added.

### Dependencies

- Bump CLI from v3.8.2 to v3.8.3 ([#573](https://github.com/getsentry/sentry-fastlane-plugin/pull/573))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#383)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.8.2...3.8.3)

## 2.8.2

### Fixes

- Pass `--wait=<seconds>` instead of `--wait-for` to sentry-cli v4, which replaces `--wait-for` with `--wait[=seconds]`. `wait_for: 0` passes no wait flag to `debug-files upload` and `--no-wait` to `sourcemaps upload` on v4 ([#571](https://github.com/getsentry/sentry-fastlane-plugin/pull/571))

## 2.8.1

### Dependencies

- Bump CLI from v3.8.0 to v3.8.2 ([#551](https://github.com/getsentry/sentry-fastlane-plugin/pull/551), [#555](https://github.com/getsentry/sentry-fastlane-plugin/pull/555))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#382)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.8.0...3.8.2)

## 2.8.0

### Dependencies

- Bump CLI from v3.7.0 to v3.8.0 ([#534](https://github.com/getsentry/sentry-fastlane-plugin/pull/534))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#380)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.7.0...3.8.0)

## 2.7.0

### Features

- Add dSYM support to IPA build uploads. Pass `dsym_path` to `sentry_upload_build` to include symbols in build analysis:

  ```ruby
  sentry_upload_build(
    ipa_path: "./build/MyApp.ipa",
    dsym_path: "./build/MyApp.app.dSYM.zip"
  )
  ```

  `dsym_path` accepts a path or array of paths to dSYM bundles, directories containing dSYMs, or ZIP archives. The dSYMs are also uploaded separately for event symbolication. Including dSYMs in IPA build analysis is supported when running on macOS with Apple silicon. ([#531](https://github.com/getsentry/sentry-fastlane-plugin/pull/531))

## 2.6.3

### Dependencies

- Bump CLI from v3.6.2 to v3.7.0 ([#532](https://github.com/getsentry/sentry-fastlane-plugin/pull/532))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#370)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.6.2...3.7.0)

## 2.6.2

### Dependencies

- Bump CLI from v3.6.1 to v3.6.2 ([#523](https://github.com/getsentry/sentry-fastlane-plugin/pull/523))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#362)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.6.1...3.6.2)

## 2.6.1

### Dependencies

- Bump CLI from v3.6.0 to v3.6.1 ([#519](https://github.com/getsentry/sentry-fastlane-plugin/pull/519))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#361)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.6.0...3.6.1)

## 2.6.0

### Features

- Add parameter `diff_threshold` to `sentry_upload_snapshots` ([#509](https://github.com/getsentry/sentry-fastlane-plugin/pull/509))

### Dependencies

- Bump CLI from v3.5.1 to v3.6.0 ([#504](https://github.com/getsentry/sentry-fastlane-plugin/pull/504))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#360)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.5.1...3.6.0)

## 2.5.8

### Dependencies

- Bump CLI from v3.5.0 to v3.5.1 ([#501](https://github.com/getsentry/sentry-fastlane-plugin/pull/501))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#351)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.5.0...3.5.1)

## 2.5.7

### Fixes

- Use `sentry-cli snapshots upload` instead of `build snapshots` (requires sentry-cli >= 3.5.0, already enforced by the bundled CLI version check) ([#493](https://github.com/getsentry/sentry-fastlane-plugin/pull/493))

## 2.5.6

### Dependencies

- Bump CLI from v3.4.3 to v3.5.0 ([#491](https://github.com/getsentry/sentry-fastlane-plugin/pull/491))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#350)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.4.3...3.5.0)

## 2.5.5

### Dependencies

- Bump CLI from v3.4.2 to v3.4.3 ([#484](https://github.com/getsentry/sentry-fastlane-plugin/pull/484))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#343)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.4.2...3.4.3)

## 2.5.4

### Dependencies

- Bump CLI from v3.4.1 to v3.4.2 ([#475](https://github.com/getsentry/sentry-fastlane-plugin/pull/475))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#342)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.4.1...3.4.2)

## 2.5.3

### Dependencies

- Bump CLI from v3.4.0 to v3.4.1 ([#474](https://github.com/getsentry/sentry-fastlane-plugin/pull/474))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#341)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.4.0...3.4.1)

## 2.5.2

### Dependencies

- Bump CLI from v3.3.5 to v3.4.0 ([#466](https://github.com/getsentry/sentry-fastlane-plugin/pull/466))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#340)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.3.5...3.4.0)

## 2.5.1

### Dependencies

- Bump CLI from v3.3.4 to v3.3.5 ([#458](https://github.com/getsentry/sentry-fastlane-plugin/pull/458))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#335)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.3.4...3.3.5)

## 2.5.0

### Dependencies

- Bump CLI from v3.3.3 to v3.3.4 ([#455](https://github.com/getsentry/sentry-fastlane-plugin/pull/455))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#334)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.3.3...3.3.4)

## 2.4.0

### New Features ✨

- (snapshots) Add VCS options to sentry_upload_snapshots action by @runningcode in [#444](https://github.com/getsentry/sentry-fastlane-plugin/pull/444)

### Internal Changes 🔧

#### Deps

- Bump ruby/setup-ruby from 1.290.0 to 1.294.0 by @dependabot in [#445](https://github.com/getsentry/sentry-fastlane-plugin/pull/445)
- Bump getsentry/craft from 2.23.2 to 2.24.2 by @dependabot in [#447](https://github.com/getsentry/sentry-fastlane-plugin/pull/447)
- Bump actions/create-github-app-token from 2.2.1 to 3.0.0 by @dependabot in [#448](https://github.com/getsentry/sentry-fastlane-plugin/pull/448)
- Bump getsentry/craft/.github/workflows/changelog-preview.yml from 2.23.2 to 2.24.2 by @dependabot in [#446](https://github.com/getsentry/sentry-fastlane-plugin/pull/446)

## 2.3.0

### Features

- Add experimental `sentry_upload_snapshots` action for uploading snapshot images ([#436](https://github.com/getsentry/sentry-fastlane-plugin/pull/436))

### Dependencies

- Bump CLI from v3.2.3 to v3.3.3 ([#435](https://github.com/getsentry/sentry-fastlane-plugin/pull/435), [#441](https://github.com/getsentry/sentry-fastlane-plugin/pull/441), [#442](https://github.com/getsentry/sentry-fastlane-plugin/pull/442), [#443](https://github.com/getsentry/sentry-fastlane-plugin/pull/443))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#333)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.2.3...3.3.3)

## 2.2.0

### Fixes

- Prefer explicit path params over SharedValues defaults ([#434](https://github.com/getsentry/sentry-fastlane-plugin/pull/434))
  - **Behavior change**: When both an explicit path param (e.g. `ipa_path`) and a SharedValue (e.g. `XCODEBUILD_ARCHIVE`) are set, the explicit param now correctly takes precedence. Previously, the first param in resolution order was used regardless of whether it was explicitly passed.

### Dependencies

- Bump CLI from v3.2.2 to v3.2.3 ([#430](https://github.com/getsentry/sentry-fastlane-plugin/pull/430))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#323)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.2.2...3.2.3)

## 2.1.1

### Dependencies

- Bump CLI from v3.2.0 to v3.2.2 ([#423](https://github.com/getsentry/sentry-fastlane-plugin/pull/423), [#424](https://github.com/getsentry/sentry-fastlane-plugin/pull/424))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#322)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.2.0...3.2.2)

## 2.1.0

### Features

- **`sentry_upload_build`**: Added `install_groups` option to specify one or more install groups for controlling update visibility between builds. Requires sentry-cli v3.2.0+. ([#414](https://github.com/getsentry/sentry-fastlane-plugin/pull/414))

### Dependencies

- Bump CLI from v3.1.0 to v3.2.0 ([#413](https://github.com/getsentry/sentry-fastlane-plugin/pull/413))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#320)
  - [diff](https://github.com/getsentry/sentry-cli/compare/3.1.0...3.2.0)

## 2.0.0

### Breaking Changes

Due to sentry-cli 3.0.0 upgrade, the following breaking changes have been made ([#370](https://github.com/getsentry/sentry-fastlane-plugin/pull/370)):

- **`sentry_upload_file` action has been removed**: The `releases files` commands were removed in sentry-cli 3.0.0. Users should migrate to `sentry_upload_sourcemap` for source maps or other specialized upload actions.
- **`android_manifest_path` parameter in `sentry_upload_proguard` has been removed**: The `--android-manifest` argument was removed in sentry-cli 3.0.0 and is no longer needed. Any Fastfiles still using this parameter will need to remove it.
- **`path` parameter default behavior changed in `sentry_debug_files_upload`**: The `path` parameter now defaults to `DSYM_OUTPUT_PATH` from fastlane's lane context if available (set by actions like `build_app` or `ipa`), otherwise falls back to `'.'` (current directory). This changes the default behavior when `DSYM_OUTPUT_PATH` is set, which may affect users who were relying on the previous behavior of always searching from the current directory. Users can explicitly specify `path: '.'` to maintain the previous behavior. This addresses issue [#377](https://github.com/getsentry/sentry-fastlane-plugin/issues/377).
- **`api_key` parameter has been removed**: The `api_key` parameter has been removed in favor of `auth_token`. All actions now require `auth_token` for authentication. Users should update their Fastfiles to use `auth_token` instead of `api_key`. ([#376](https://github.com/getsentry/sentry-fastlane-plugin/pull/376))
- **`force_foreground` parameter has been removed**: This parameter was deprecated as a no-op since v1.26.0 and has now been removed from `sentry_debug_files_upload`. Users should remove this parameter from their Fastfiles. ([#376](https://github.com/getsentry/sentry-fastlane-plugin/pull/376))
- **`sentry_upload_dsym` action has been removed**: This action has been deprecated in favor of `sentry_debug_files_upload`. Users should migrate to `sentry_debug_files_upload` with the appropriate `path` parameter. ([#375](https://github.com/getsentry/sentry-fastlane-plugin/pull/375))
- **`sentry_upload_dif` action has been removed**: This action has been deprecated in favor of `sentry_debug_files_upload`. Users should migrate to `sentry_debug_files_upload` with the appropriate `path` parameter. ([#375](https://github.com/getsentry/sentry-fastlane-plugin/pull/375))
- **`ids` parameter renamed to `id` in `sentry_debug_files_upload`**: The parameter has been renamed from `ids` to `id` to match sentry-cli v3. Users should update their Fastfiles to use `id` instead of `ids`.
- **Removed deprecated parameters from `sentry_debug_files_upload`**: The following parameters have been removed as they are no longer supported in sentry-cli v3: `info_plist`, `no_reprocessing`, `upload_symbol_maps`. Users should remove these parameters from their Fastfiles.

See the [sentry-cli 3.0.0 release notes](https://github.com/getsentry/sentry-cli/releases/tag/3.0.0) for more details on CLI changes.

### Features

- Set `SENTRY_PIPELINE` environment variable for all sentry-cli invocations to identify the plugin and version ([#365](https://github.com/getsentry/sentry-fastlane-plugin/pull/365))
- **Added missing sentry-cli v3 options to all actions**: All actions have been updated to support all available options from sentry-cli version 3.0.1:
  - **`sentry_debug_files_upload`**: Added `wait_for`, `no_upload`, `il2cpp_mapping` options. Fixed `id` parameter (was `ids`). Updated type validation to include `jvm`, `portablepdb`, and `wasm` types. Removed deprecated options (`info_plist`, `no_reprocessing`, `upload_symbol_maps`) that are no longer supported in sentry-cli v3. (#382)
  - **`sentry_upload_sourcemap`**: Added `url_suffix`, `note`, `validate`, `decompress`, `wait`, `wait_for`, `no_sourcemap_reference`, `debug_id_reference`, `bundle`, `bundle_sourcemap`, `ext` (array support), and `strict` options.
  - **`sentry_upload_proguard`**: Added `no_upload`, `write_properties`, `require_one`, and `uuid` options.
  - **`sentry_upload_build`**: Added `release_notes`, `force_git_metadata`, and `no_git_metadata` options.
  - **`sentry_create_release`**: Added `url` option.
  - **`sentry_finalize_release`**: Added `url` and `released` options.
  - **`sentry_set_commits`**: Added `local` and `initial_depth` options.
- Add support for uploading Android App Bundles (.aab), Android APK files (.apk) and iOS app bundles (.ipa) to `sentry_upload_build` action ([#397](https://github.com/getsentry/sentry-fastlane-plugin/pull/397))

### Improvements

- **`sentry_upload_sourcemap` internal command changed**: Now uses `sourcemaps upload --release <version>` instead of `releases files <version> upload-sourcemaps`. This is an internal change and should not affect users unless they are mocking or testing the CLI commands ([#370](https://github.com/getsentry/sentry-fastlane-plugin/pull/370)).

### Dependencies

- Bump CLI from v2.58.2 to v3.1.0 ([#366](https://github.com/getsentry/sentry-fastlane-plugin/pull/366), [#367](https://github.com/getsentry/sentry-fastlane-plugin/pull/367), [#369](https://github.com/getsentry/sentry-fastlane-plugin/pull/369), [#371](https://github.com/getsentry/sentry-fastlane-plugin/pull/371), [#378](https://github.com/getsentry/sentry-fastlane-plugin/pull/378), [#383](https://github.com/getsentry/sentry-fastlane-plugin/pull/383))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#310)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.58.2...3.1.0)

## 2.0.0-rc.3

### Breaking Changes

Due to sentry-cli 3.0.0 upgrade, the following breaking changes have been made ([#370](https://github.com/getsentry/sentry-fastlane-plugin/pull/370)):

- **`sentry_upload_file` action has been removed**: The `releases files` commands were removed in sentry-cli 3.0.0. Users should migrate to `sentry_upload_sourcemap` for source maps or other specialized upload actions.
- **`android_manifest_path` parameter in `sentry_upload_proguard` has been removed**: The `--android-manifest` argument was removed in sentry-cli 3.0.0 and is no longer needed. Any Fastfiles still using this parameter will need to remove it.
- **`path` parameter default behavior changed in `sentry_debug_files_upload`**: The `path` parameter now defaults to `DSYM_OUTPUT_PATH` from fastlane's lane context if available (set by actions like `build_app` or `ipa`), otherwise falls back to `'.'` (current directory). This changes the default behavior when `DSYM_OUTPUT_PATH` is set, which may affect users who were relying on the previous behavior of always searching from the current directory. Users can explicitly specify `path: '.'` to maintain the previous behavior. This addresses issue [#377](https://github.com/getsentry/sentry-fastlane-plugin/issues/377).
- **`api_key` parameter has been removed**: The `api_key` parameter has been removed in favor of `auth_token`. All actions now require `auth_token` for authentication. Users should update their Fastfiles to use `auth_token` instead of `api_key`. ([#376](https://github.com/getsentry/sentry-fastlane-plugin/pull/376))
- **`force_foreground` parameter has been removed**: This parameter was deprecated as a no-op since v1.26.0 and has now been removed from `sentry_debug_files_upload`. Users should remove this parameter from their Fastfiles. ([#376](https://github.com/getsentry/sentry-fastlane-plugin/pull/376))
- **`sentry_upload_dsym` action has been removed**: This action has been deprecated in favor of `sentry_debug_files_upload`. Users should migrate to `sentry_debug_files_upload` with the appropriate `path` parameter. ([#375](https://github.com/getsentry/sentry-fastlane-plugin/pull/375))
- **`sentry_upload_dif` action has been removed**: This action has been deprecated in favor of `sentry_debug_files_upload`. Users should migrate to `sentry_debug_files_upload` with the appropriate `path` parameter. ([#375](https://github.com/getsentry/sentry-fastlane-plugin/pull/375))
- **`ids` parameter renamed to `id` in `sentry_debug_files_upload`**: The parameter has been renamed from `ids` to `id` to match sentry-cli v3. Users should update their Fastfiles to use `id` instead of `ids`.
- **Removed deprecated parameters from `sentry_debug_files_upload`**: The following parameters have been removed as they are no longer supported in sentry-cli v3: `info_plist`, `no_reprocessing`, `upload_symbol_maps`. Users should remove these parameters from their Fastfiles.

See the [sentry-cli 3.0.0 release notes](https://github.com/getsentry/sentry-cli/releases/tag/3.0.0) for more details on CLI changes.

### Features

- Set `SENTRY_PIPELINE` environment variable for all sentry-cli invocations to identify the plugin and version ([#365](https://github.com/getsentry/sentry-fastlane-plugin/pull/365))
- **Added missing sentry-cli v3 options to all actions**: All actions have been updated to support all available options from sentry-cli version 3.0.1:
  - **`sentry_debug_files_upload`**: Added `wait_for`, `no_upload`, `il2cpp_mapping` options. Fixed `id` parameter (was `ids`). Updated type validation to include `jvm`, `portablepdb`, and `wasm` types. Removed deprecated options (`info_plist`, `no_reprocessing`, `upload_symbol_maps`) that are no longer supported in sentry-cli v3. (#382)
  - **`sentry_upload_sourcemap`**: Added `url_suffix`, `note`, `validate`, `decompress`, `wait`, `wait_for`, `no_sourcemap_reference`, `debug_id_reference`, `bundle`, `bundle_sourcemap`, `ext` (array support), and `strict` options.
  - **`sentry_upload_proguard`**: Added `no_upload`, `write_properties`, `require_one`, and `uuid` options.
  - **`sentry_upload_build`**: Added `release_notes`, `force_git_metadata`, and `no_git_metadata` options.
  - **`sentry_create_release`**: Added `url` option.
  - **`sentry_finalize_release`**: Added `url` and `released` options.
  - **`sentry_set_commits`**: Added `local` and `initial_depth` options.
- Add support for uploading Android App Bundles (.aab), Android APK files (.apk) and iOS app bundles (.ipa) to `sentry_upload_build` action ([#397](https://github.com/getsentry/sentry-fastlane-plugin/pull/397))

### Improvements

- **`sentry_upload_sourcemap` internal command changed**: Now uses `sourcemaps upload --release <version>` instead of `releases files <version> upload-sourcemaps`. This is an internal change and should not affect users unless they are mocking or testing the CLI commands ([#370](https://github.com/getsentry/sentry-fastlane-plugin/pull/370)).

### Dependencies

- Bump CLI from v2.58.2 to v3.1.0 ([#366](https://github.com/getsentry/sentry-fastlane-plugin/pull/366), [#367](https://github.com/getsentry/sentry-fastlane-plugin/pull/367), [#369](https://github.com/getsentry/sentry-fastlane-plugin/pull/369), [#371](https://github.com/getsentry/sentry-fastlane-plugin/pull/371), [#378](https://github.com/getsentry/sentry-fastlane-plugin/pull/378), [#383](https://github.com/getsentry/sentry-fastlane-plugin/pull/383))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#310)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.58.2...3.1.0)

## 2.0.0-rc.2

### Breaking Changes

Due to sentry-cli 3.0.0 upgrade, the following breaking changes have been made ([#370](https://github.com/getsentry/sentry-fastlane-plugin/pull/370)):

- **`sentry_upload_file` action has been removed**: The `releases files` commands were removed in sentry-cli 3.0.0. Users should migrate to `sentry_upload_sourcemap` for source maps or other specialized upload actions.
- **`android_manifest_path` parameter in `sentry_upload_proguard` has been removed**: The `--android-manifest` argument was removed in sentry-cli 3.0.0 and is no longer needed. Any Fastfiles still using this parameter will need to remove it.
- **`path` parameter default behavior changed in `sentry_debug_files_upload`**: The `path` parameter now defaults to `DSYM_OUTPUT_PATH` from fastlane's lane context if available (set by actions like `build_app` or `ipa`), otherwise falls back to `'.'` (current directory). This changes the default behavior when `DSYM_OUTPUT_PATH` is set, which may affect users who were relying on the previous behavior of always searching from the current directory. Users can explicitly specify `path: '.'` to maintain the previous behavior. This addresses issue [#377](https://github.com/getsentry/sentry-fastlane-plugin/issues/377).
- **`api_key` parameter has been removed**: The `api_key` parameter has been removed in favor of `auth_token`. All actions now require `auth_token` for authentication. Users should update their Fastfiles to use `auth_token` instead of `api_key`. ([#376](https://github.com/getsentry/sentry-fastlane-plugin/pull/376))
- **`force_foreground` parameter has been removed**: This parameter was deprecated as a no-op since v1.26.0 and has now been removed from `sentry_debug_files_upload`. Users should remove this parameter from their Fastfiles. ([#376](https://github.com/getsentry/sentry-fastlane-plugin/pull/376))
- **`sentry_upload_dsym` action has been removed**: This action has been deprecated in favor of `sentry_debug_files_upload`. Users should migrate to `sentry_debug_files_upload` with the appropriate `path` parameter. ([#375](https://github.com/getsentry/sentry-fastlane-plugin/pull/375))
- **`sentry_upload_dif` action has been removed**: This action has been deprecated in favor of `sentry_debug_files_upload`. Users should migrate to `sentry_debug_files_upload` with the appropriate `path` parameter. ([#375](https://github.com/getsentry/sentry-fastlane-plugin/pull/375))
- **`ids` parameter renamed to `id` in `sentry_debug_files_upload`**: The parameter has been renamed from `ids` to `id` to match sentry-cli v3. Users should update their Fastfiles to use `id` instead of `ids`.
- **Removed deprecated parameters from `sentry_debug_files_upload`**: The following parameters have been removed as they are no longer supported in sentry-cli v3: `info_plist`, `no_reprocessing`, `upload_symbol_maps`. Users should remove these parameters from their Fastfiles.

See the [sentry-cli 3.0.0 release notes](https://github.com/getsentry/sentry-cli/releases/tag/3.0.0) for more details on CLI changes.

### Features

- Set `SENTRY_PIPELINE` environment variable for all sentry-cli invocations to identify the plugin and version ([#365](https://github.com/getsentry/sentry-fastlane-plugin/pull/365))
- **Added missing sentry-cli v3 options to all actions**: All actions have been updated to support all available options from sentry-cli version 3.0.1:
  - **`sentry_debug_files_upload`**: Added `wait_for`, `no_upload`, `il2cpp_mapping` options. Fixed `id` parameter (was `ids`). Updated type validation to include `jvm`, `portablepdb`, and `wasm` types. Removed deprecated options (`info_plist`, `no_reprocessing`, `upload_symbol_maps`) that are no longer supported in sentry-cli v3. (#382)
  - **`sentry_upload_sourcemap`**: Added `url_suffix`, `note`, `validate`, `decompress`, `wait`, `wait_for`, `no_sourcemap_reference`, `debug_id_reference`, `bundle`, `bundle_sourcemap`, `ext` (array support), and `strict` options.
  - **`sentry_upload_proguard`**: Added `no_upload`, `write_properties`, `require_one`, and `uuid` options.
  - **`sentry_upload_build`**: Added `release_notes`, `force_git_metadata`, and `no_git_metadata` options.
  - **`sentry_create_release`**: Added `url` option.
  - **`sentry_finalize_release`**: Added `url` and `released` options.
  - **`sentry_set_commits`**: Added `local` and `initial_depth` options.

### Improvements

- **`sentry_upload_sourcemap` internal command changed**: Now uses `sourcemaps upload --release <version>` instead of `releases files <version> upload-sourcemaps`. This is an internal change and should not affect users unless they are mocking or testing the CLI commands ([#370](https://github.com/getsentry/sentry-fastlane-plugin/pull/370)).

### Dependencies

- Bump CLI from v2.58.2 to v3.1.0 ([#366](https://github.com/getsentry/sentry-fastlane-plugin/pull/366), [#367](https://github.com/getsentry/sentry-fastlane-plugin/pull/367), [#369](https://github.com/getsentry/sentry-fastlane-plugin/pull/369), [#371](https://github.com/getsentry/sentry-fastlane-plugin/pull/371), [#378](https://github.com/getsentry/sentry-fastlane-plugin/pull/378), [#383](https://github.com/getsentry/sentry-fastlane-plugin/pull/383))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#310)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.58.2...3.1.0)

## 2.0.0-rc.1

### Breaking Changes

Due to sentry-cli 3.0.0 upgrade, the following breaking changes have been made ([#370](https://github.com/getsentry/sentry-fastlane-plugin/pull/370)):

- **`sentry_upload_file` action has been removed**: The `releases files` commands were removed in sentry-cli 3.0.0. Users should migrate to `sentry_upload_sourcemap` for source maps or other specialized upload actions.
- **`android_manifest_path` parameter in `sentry_upload_proguard` has been removed**: The `--android-manifest` argument was removed in sentry-cli 3.0.0 and is no longer needed. Any Fastfiles still using this parameter will need to remove it.
- **`path` parameter default behavior changed in `sentry_debug_files_upload`**: The `path` parameter now defaults to `DSYM_OUTPUT_PATH` from fastlane's lane context if available (set by actions like `build_app` or `ipa`), otherwise falls back to `'.'` (current directory). This changes the default behavior when `DSYM_OUTPUT_PATH` is set, which may affect users who were relying on the previous behavior of always searching from the current directory. Users can explicitly specify `path: '.'` to maintain the previous behavior. This addresses issue [#377](https://github.com/getsentry/sentry-fastlane-plugin/issues/377).
- **`api_key` parameter has been removed**: The `api_key` parameter has been removed in favor of `auth_token`. All actions now require `auth_token` for authentication. Users should update their Fastfiles to use `auth_token` instead of `api_key`. ([#376](https://github.com/getsentry/sentry-fastlane-plugin/pull/376))
- **`force_foreground` parameter has been removed**: This parameter was deprecated as a no-op since v1.26.0 and has now been removed from `sentry_debug_files_upload`. Users should remove this parameter from their Fastfiles. ([#376](https://github.com/getsentry/sentry-fastlane-plugin/pull/376))
- **`sentry_upload_dsym` action has been removed**: This action has been deprecated in favor of `sentry_debug_files_upload`. Users should migrate to `sentry_debug_files_upload` with the appropriate `path` parameter. ([#375](https://github.com/getsentry/sentry-fastlane-plugin/pull/375))
- **`sentry_upload_dif` action has been removed**: This action has been deprecated in favor of `sentry_debug_files_upload`. Users should migrate to `sentry_debug_files_upload` with the appropriate `path` parameter. ([#375](https://github.com/getsentry/sentry-fastlane-plugin/pull/375))
- **`ids` parameter renamed to `id` in `sentry_debug_files_upload`**: The parameter has been renamed from `ids` to `id` to match sentry-cli v3. Users should update their Fastfiles to use `id` instead of `ids`.
- **Removed deprecated parameters from `sentry_debug_files_upload`**: The following parameters have been removed as they are no longer supported in sentry-cli v3: `info_plist`, `no_reprocessing`, `upload_symbol_maps`. Users should remove these parameters from their Fastfiles.

See the [sentry-cli 3.0.0 release notes](https://github.com/getsentry/sentry-cli/releases/tag/3.0.0) for more details on CLI changes.

### Features

- Set `SENTRY_PIPELINE` environment variable for all sentry-cli invocations to identify the plugin and version ([#365](https://github.com/getsentry/sentry-fastlane-plugin/pull/365))
- **Added missing sentry-cli v3 options to all actions**: All actions have been updated to support all available options from sentry-cli version 3.0.1:
  - **`sentry_debug_files_upload`**: Added `wait_for`, `no_upload`, `il2cpp_mapping` options. Fixed `id` parameter (was `ids`). Updated type validation to include `jvm`, `portablepdb`, and `wasm` types. Removed deprecated options (`info_plist`, `no_reprocessing`, `upload_symbol_maps`) that are no longer supported in sentry-cli v3. (#382)
  - **`sentry_upload_sourcemap`**: Added `url_suffix`, `note`, `validate`, `decompress`, `wait`, `wait_for`, `no_sourcemap_reference`, `debug_id_reference`, `bundle`, `bundle_sourcemap`, `ext` (array support), and `strict` options.
  - **`sentry_upload_proguard`**: Added `no_upload`, `write_properties`, `require_one`, and `uuid` options.
  - **`sentry_upload_build`**: Added `release_notes`, `force_git_metadata`, and `no_git_metadata` options.
  - **`sentry_create_release`**: Added `url` option.
  - **`sentry_finalize_release`**: Added `url` and `released` options.
  - **`sentry_set_commits`**: Added `local` and `initial_depth` options.

### Improvements

- **`sentry_upload_sourcemap` internal command changed**: Now uses `sourcemaps upload --release <version>` instead of `releases files <version> upload-sourcemaps`. This is an internal change and should not affect users unless they are mocking or testing the CLI commands ([#370](https://github.com/getsentry/sentry-fastlane-plugin/pull/370)).

### Dependencies

- Bump CLI from v2.58.2 to v3.1.0 ([#366](https://github.com/getsentry/sentry-fastlane-plugin/pull/366), [#367](https://github.com/getsentry/sentry-fastlane-plugin/pull/367), [#369](https://github.com/getsentry/sentry-fastlane-plugin/pull/369), [#371](https://github.com/getsentry/sentry-fastlane-plugin/pull/371), [#378](https://github.com/getsentry/sentry-fastlane-plugin/pull/378), [#383](https://github.com/getsentry/sentry-fastlane-plugin/pull/383))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#310)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.58.2...3.1.0)

## 1.36.0

### Dependencies

- Bump CLI from v2.57.0 to v2.58.2 ([#357](https://github.com/getsentry/sentry-fastlane-plugin/pull/357), [#359](https://github.com/getsentry/sentry-fastlane-plugin/pull/359), [#360](https://github.com/getsentry/sentry-fastlane-plugin/pull/360))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2582)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.57.0...2.58.2)

## 1.35.0

### Dependencies

- Bump CLI from v2.56.0 to v2.57.0 ([#349](https://github.com/getsentry/sentry-fastlane-plugin/pull/349), [#355](https://github.com/getsentry/sentry-fastlane-plugin/pull/355))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2570)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.56.0...2.57.0)

## 1.34.0

### Features

- Add `sentry upload build` action to upload iOS app archives (.xcarchive) to Sentry [#320](https://github.com/getsentry/sentry-fastlane-plugin/pull/320)
- Add git context parameters to `sentry_upload_build` action for enhanced context including commit SHAs, branch names, repository information, and pull request details [#335](https://github.com/getsentry/sentry-fastlane-plugin/pull/335)
- Add environment variable support for git parameters in `sentry_upload_build` action (SENTRY_HEAD_SHA, SENTRY_BASE_SHA, SENTRY_VCS_PROVIDER, SENTRY_HEAD_REPO_NAME, SENTRY_BASE_REPO_NAME, SENTRY_HEAD_REF, SENTRY_BASE_REF, SENTRY_PR_NUMBER, SENTRY_BUILD_CONFIGURATION) [#342](https://github.com/getsentry/sentry-fastlane-plugin/pull/342)

### Dependencies

- Bump CLI from v2.51.0 to v2.56.0 ([#331](https://github.com/getsentry/sentry-fastlane-plugin/pull/331), [#334](https://github.com/getsentry/sentry-fastlane-plugin/pull/334), [#343](https://github.com/getsentry/sentry-fastlane-plugin/pull/343), [#344](https://github.com/getsentry/sentry-fastlane-plugin/pull/344), [#347](https://github.com/getsentry/sentry-fastlane-plugin/pull/347))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2560)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.51.0...2.56.0)

## 1.33.0

### Dependencies

- Bump CLI from v2.50.0 to v2.51.0 ([#328](https://github.com/getsentry/sentry-fastlane-plugin/pull/328))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2510)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.50.0...2.51.0)

## 1.32.0

### Dependencies

- Bump CLI from v2.47.0 to v2.50.0 ([#325](https://github.com/getsentry/sentry-fastlane-plugin/pull/325))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2500)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.47.0...2.50.0)

## 1.31.0

### Dependencies

- Bump CLI from v2.46.0 to v2.47.0 ([#323](https://github.com/getsentry/sentry-fastlane-plugin/pull/323))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2470)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.46.0...2.47.0)

## 1.30.0

### Dependencies

- Bump CLI from v2.43.0 to v2.46.0 ([#314](https://github.com/getsentry/sentry-fastlane-plugin/pull/314), [#317](https://github.com/getsentry/sentry-fastlane-plugin/pull/317), [#319](https://github.com/getsentry/sentry-fastlane-plugin/pull/319))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2460)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.43.0...2.46.0)

## 1.29.0

### Dependencies

- Bump CLI from v2.42.4 to v2.43.0 ([#309](https://github.com/getsentry/sentry-fastlane-plugin/pull/309))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2430)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.42.4...2.43.0)

## 1.28.1

### Dependencies

- Bump CLI from v2.42.2 to v2.42.4 ([#305](https://github.com/getsentry/sentry-fastlane-plugin/pull/305), [#306](https://github.com/getsentry/sentry-fastlane-plugin/pull/306))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2424)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.42.2...2.42.4)

## 1.28.0

### Dependencies

- Bump CLI from v2.41.1 to v2.42.2 ([#303](https://github.com/getsentry/sentry-fastlane-plugin/pull/303))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2422)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.41.1...2.42.2)

## 1.27.1

### Dependencies

- Bump CLI from v2.41.0 to v2.41.1 ([#294](https://github.com/getsentry/sentry-fastlane-plugin/pull/294))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2411)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.41.0...2.41.1)

## 1.27.0

### Dependencies

- Bump CLI from v2.40.0 to v2.41.0 ([#293](https://github.com/getsentry/sentry-fastlane-plugin/pull/293))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2410)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.40.0...2.41.0)

## 1.26.0

### Dependencies

- Bump CLI from v2.36.3 to v2.40.0 ([#286](https://github.com/getsentry/sentry-fastlane-plugin/pull/286))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2400)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.36.3...2.40.0)

With this change, the force-foreground flag is no longer needed, since we always upload in the foreground. The flag is now a deprecated no-op.

## 1.25.1

### Dependencies

- Bump CLI from v2.36.1 to v2.36.3 ([#271](https://github.com/getsentry/sentry-fastlane-plugin/pull/271))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2363)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.36.1...2.36.3)

## 1.25.0

### Dependencies

- Bump CLI from v2.33.0 to v2.36.1 ([#269](https://github.com/getsentry/sentry-fastlane-plugin/pull/269))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2361)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.33.0...2.36.1)

## 1.24.0

### Dependencies

- Bump CLI from v2.32.1 to v2.33.0 ([#264](https://github.com/getsentry/sentry-fastlane-plugin/pull/264))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2330)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.32.1...2.33.0)

## 1.23.0

### Dependencies

- Bump CLI from v2.31.2 to v2.32.1 ([#261](https://github.com/getsentry/sentry-fastlane-plugin/pull/261))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2321)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.31.2...2.32.1)

## 1.22.1

### Dependencies

- Bump CLI from v2.31.0 to v2.31.2 ([#258](https://github.com/getsentry/sentry-fastlane-plugin/pull/258))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2312)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.31.0...2.31.2)

## 1.22.0

### Features

- Add option to control the log output ([#253](https://github.com/getsentry/sentry-fastlane-plugin/pull/253))

### Dependencies

- Bump CLI from v2.30.4 to v2.31.0 ([#252](https://github.com/getsentry/sentry-fastlane-plugin/pull/252))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2310)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.30.4...2.31.0)

## 1.21.0

### Dependencies

- Bump CLI from v2.29.1 to v2.30.4 ([#250](https://github.com/getsentry/sentry-fastlane-plugin/pull/250))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2304)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.29.1...2.30.4)

## 1.20.0

### Features

- Replace `upload-dif`/`upload-dsym` with `debug-files upload`(#234)

### Dependencies

- Bump CLI from v2.28.6 to v2.29.1 ([#246](https://github.com/getsentry/sentry-fastlane-plugin/pull/246))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2291)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.28.6...2.29.1)

## 1.19.0

### Dependencies

- Bump CLI from v2.25.3 to v2.28.6 ([#237](https://github.com/getsentry/sentry-fastlane-plugin/pull/237), [#243](https://github.com/getsentry/sentry-fastlane-plugin/pull/243))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2286)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.25.3...2.28.6)

## 1.18.0

### Fixes

- Don't upload code source if "include_source" is false (#231)

### Dependencies

- Bump CLI from v2.23.0 to v2.25.3 ([#236](https://github.com/getsentry/sentry-fastlane-plugin/pull/236))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2253)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.23.0...2.25.3)

## 1.17.0

### Dependencies

- Bump CLI from v2.21.2 to v2.23.0 ([#218](https://github.com/getsentry/sentry-fastlane-plugin/pull/218), [#219](https://github.com/getsentry/sentry-fastlane-plugin/pull/219), [#221](https://github.com/getsentry/sentry-fastlane-plugin/pull/221), [#222](https://github.com/getsentry/sentry-fastlane-plugin/pull/222), [#223](https://github.com/getsentry/sentry-fastlane-plugin/pull/223))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2230)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.21.2...2.23.0)

## 1.16.0

### Features

- Bump CLI from v2.10.0 to v2.21.2 ([#185](https://github.com/getsentry/sentry-fastlane-plugin/pull/185), [#187](https://github.com/getsentry/sentry-fastlane-plugin/pull/187), [#188](https://github.com/getsentry/sentry-fastlane-plugin/pull/188), [#198](https://github.com/getsentry/sentry-fastlane-plugin/pull/198), [#211](https://github.com/getsentry/sentry-fastlane-plugin/pull/211), [#214](https://github.com/getsentry/sentry-fastlane-plugin/pull/214))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2212)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.10.0...2.21.2)

### Dependencies

## 1.15.0

### Features

- Bump CLI from v2.7.0 to v2.10.0 ([#173](https://github.com/getsentry/sentry-fastlane-plugin/pull/173), [#175](https://github.com/getsentry/sentry-fastlane-plugin/pull/175), [#178](https://github.com/getsentry/sentry-fastlane-plugin/pull/178), [#181](https://github.com/getsentry/sentry-fastlane-plugin/pull/181))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#2100)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.7.0...2.10.0)
- Support multiple paths in `upload_dif` command (#177)
- `set_commits` supports `--ignore missing` ([#180](https://github.com/getsentry/sentry-fastlane-plugin/pull/180))

## 1.14.0

### Features

- Bump CLI from v2.5.2 to v2.7.0 ([#167](https://github.com/getsentry/sentry-fastlane-plugin/pull/167), [#170](https://github.com/getsentry/sentry-fastlane-plugin/pull/170))
  - [changelog](https://github.com/getsentry/sentry-cli/blob/master/CHANGELOG.md#270)
  - [diff](https://github.com/getsentry/sentry-cli/compare/2.5.2...2.7.0)

### Fixes

- No such file or directory (#168)

## 1.13.1

### Fixes

- fix: Bundle correct sentry-cli os/arch (#164)

## 1.13.0

### Features

- Enha: Pin/Bundle sentry-cli Version (#143)
- Bump CLI from v1.72.0 to v2.5.2 (#158)
- Enha: Support uploading multiple source map files simultaneously (#151)

## 1.12.3

### Fixes

- fix: Use threads to read `sentry-cli` output (#147)

## 1.12.2

### Fixes

- fix: Return output from `call_sentry_cli` to allow parsing in `fallback_sentry_cli_auth` (#140)

## 1.12.1

### Fixes

- fix: Prevent buffers deadlock by merging stdout and stderr (#138)

## 1.12.0

### Features

- feat: Add sentry cli path as parameter for actions (#97)

### Fixes

- Add missing mac supported platform to `sentry_upload_dsym` (#115)

## 1.11.1

### Fixes

- fix: Bug in upload process (#109)
- fix: Correct link to sentry docs in action description (#104)

## 1.11.0

We bumped the minimum sentry-cli version to `1.70.1` because it includes an essential fix for hanging dSYMs uploads.

### Fixes

- fix: Hanging dSYMs upload by setting min sentry-cli version to 1.70.1 (#102)

## 1.10.1

### Fixes

- fix: Upload Dif use '-' instead of '\_' ([#99](https://github.com/getsentry/sentry-fastlane-plugin/pull/99))

## 1.10.0

### Features

- feat: Add default value `.` for path param of `sentry_upload_dif` action ([#94](https://github.com/getsentry/sentry-fastlane-plugin/pull/94))
- feat: Add an action to check sentry-cli is installed([#78](https://github.com/getsentry/sentry-fastlane-plugin/pull/78))

### Fixes

- fix: sets `--finalize` CLI parameter when `finalize` option is set to `true` ([#40](https://github.com/getsentry/sentry-fastlane-plugin/pull/40))

## 1.9.0

### Features

- Add sentry-cli upload-dif action ([#89](https://github.com/getsentry/sentry-fastlane-plugin/pull/89))
- Support build numbers in versions ([#90](https://github.com/getsentry/sentry-fastlane-plugin/pull/90))

### Fixes

- Don't push value to non-value param for upload-sourcemaps ([#92](https://github.com/getsentry/sentry-fastlane-plugin/pull/92))

## 1.8.3

### Fixes

- Print sentry-cli level debug when verbose is set ([#88](https://github.com/getsentry/sentry-fastlane-plugin/pull/88))
- Fix action to allow stripping prefix ([#87](https://github.com/getsentry/sentry-fastlane-plugin/pull/87))

## 1.8.2

### Features

- Add Sentry Create Deploy Action ([#83](https://github.com/getsentry/sentry-fastlane-plugin/pull/83))
