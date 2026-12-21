# VPX B2SLegacy plugin

A [Visual Pinball X](https://github.com/vpinball/vpinball) plugin that renders
`.directb2s` backglasses. It is a close port of the
[B2S Backglass Server](https://github.com/vpinball/b2s-backglass).

## Why

VPX used to ship this plugin next to its newer B2S plugin, which has replaced
it. B2S is the better choice for playing:

- it draws with VPX's renderer, where B2SLegacy composes the whole backglass on
  the CPU for every frame
- its bulbs fade with the lamp levels of the machine, where B2SLegacy only
  knows on and off
- it animates mechs and reels better, and its lights and DMD can be adjusted in
  the game

B2SLegacy stays available here for anyone who still wants it, for example to
compare a backglass with the original B2S Server.

## Install

Download the archive for your system from the
[releases](https://github.com/vpinball/vpx-b2slegacy-plugin/releases) and put
its `b2slegacy` folder in VPX's `plugins` folder:

| | |
|---|---|
| macOS | `~/Library/Application Support/VPinballX/10.9/plugins/b2slegacy` |
| Linux | `~/.local/share/VPinballX/10.9/plugins/b2slegacy` |
| Windows | `%AppData%\VPinballX\10.9\plugins\b2slegacy` |

Then enable it in `VPinballX.ini`, in the folder above `plugins`, and disable
B2S:

```ini
[Plugin.B2SLegacy]
Enable = 1

[Plugin.B2S]
Enable = 0
```

**B2S and B2SLegacy cannot be enabled at the same time.** Both provide the
`B2S.Server` object that tables create.

### iOS and Android

VPX cannot load plugins on mobile, so there the plugin is compiled into VPX.
Build this plugin for the platform (see [Building](#building)), then build VPX
with one more option that points at the resulting `b2slegacy` folder:

```sh
cmake -DPLATFORM=android -DARCH=arm64-v8a -DCMAKE_BUILD_TYPE=Release \
      -DVPX_EXTRA_STATIC_PLUGIN_DIRS=/path/to/b2slegacy -B build/android-arm64-v8a
```

The same option works with `-DPLATFORM=ios -DARCH=arm64`, and takes several
folders separated by `;`. The Gradle and Xcode steps after it are unchanged,
and the settings are the same as on desktop. It needs VPX at
[`4ae9a466e`](https://github.com/vpinball/vpinball/commit/4ae9a466e) or later.

## Building

```sh
BUILD_TYPE=Release ./platforms/macos-arm64/external.sh
cmake -DPLATFORM=macos -DARCH=arm64 -DCMAKE_BUILD_TYPE=Release -B build/Release
cmake --build build/Release
```

`external.sh` builds SDL3 and fetches the VPX and PinMAME plugin headers, at the
commits in `platforms/config.sh`. The result is the `b2slegacy` folder in the
build folder. The other platforms have their own script in `platforms/`:
`linux-x64`, `linux-aarch64`, `windows-x64`, `ios-arm64`, `ios-simulator-arm64`
and `android-arm64-v8a` (which needs `ANDROID_NDK_ROOT`, NDK 29, and
`-DCMAKE_ANDROID_NDK` with the same path for CMake). The
[workflow](.github/workflows/build.yml) has the exact commands for each.

Versions are listed in [CHANGELOG.md](CHANGELOG.md). The version itself is
only in `src/B2SLegacyVersion.h`. The plugin writes it to `vpinball.log` with
its commit; quote that line when reporting a problem:
`B2SLegacy plugin v0.5.0 (1a2b3c4) loaded`

Every push to `master` replaces the `latest` pre-release. To release a version,
edit that release on GitHub: change its tag to `v<version>`, give it a title
and untick *pre-release*. Its archives already carry the version and commit.
The next push makes a new `latest`.

## License

GPLv3+, see [LICENSE](LICENSE).
