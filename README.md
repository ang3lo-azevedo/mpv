# Angelo's mpv config

Personal mpv configuration with scripts, shaders and VapourSynth frame interpolation. It targets Linux but the scripts also work on macOS and Windows.

## Setup

Clone this repo to `~/.config/mpv` (or `%APPDATA%\mpv` on Windows). On startup, `scripts/load-subdirs/main.lua` loads the `.conf` files under `conf/` and the scripts inside nested `scripts/` folders.

The core config needs no Nix. Only the binaries and optional GPU wrapper differ between setups.

### On NixOS and Home Manager

In the main dotfiles repo, `modules/home-manager/media/mpv/mpv.nix` symlinks this directory to `~/.config/mpv`. It also builds mpv with VapourSynth support, bundles `open-svpflow` and `vapoursynth-mvtools` into `vapoursynth.withPlugins` and puts `clinfo`, `ocl-icd` and `libstdc++` on the wrapper path. A small launcher script (`scripts/mpv-gpu.sh`) checks free VRAM on the eGPU and exports `MESA_VK_DEVICE_SELECT`, `LIBVA_DRIVER_NAME` and `SVP_GPU_VENDOR` before mpv starts.

Because the config is out-of-store symlinked, edits inside this repo apply on the next mpv launch. Changes to `mpv.nix` or `mpv-gpu.sh` need `hm`.

### Without Nix (Linux, macOS and Windows)

Install mpv built with VapourSynth support, then install the frame interpolation plugins:

```sh
pip install open-svpflow
```

If you prefer not to install `open-svpflow` into Python's VapourSynth environment, drop the release binaries (`libsvpflow1_vs.so` and `libsvpflow2_vs.so` on Linux, `svpflow1_vs.dll` and `svpflow2_vs.dll` on Windows, or `.dylib` on macOS) into `svp-plugins/` inside this config directory. The scripts check `core.svp1` and `core.svp2` first and load from `svp-plugins/` only if they are missing.

For fallback interpolation when `open-svpflow` is absent, install `vapoursynth-mvtools`. If neither plugin is present, playback falls back to the original frames without crashing.

If a system has more than one OpenCL GPU, set `SVP_GPU_VENDOR` (for example `amd` or `intel`) and keep `clinfo` on `PATH`. Both `svp_anime.vpy` and `svp_cinema.vpy` match that string against `clinfo -l` to pick the matching OpenCL `gpuid`. When `SVP_GPU_VENDOR` is unset, they default to `gpuid:0`.

Some helper scripts also use Python packages (`guessit`, `requests` and `subliminal`).

Note that `mpv.conf` sets `gpu-api=vulkan` and `hwdec=vaapi` as defaults for Linux. On Windows or macOS, change `hwdec=vaapi` to `hwdec=auto-safe`.

## Frame interpolation

`vapoursynth/svp_anime.vpy` and `vapoursynth/svp_cinema.vpy` use `open-svpflow` with `fast:true`. Motion search runs on an 8-bit copy of the frame (`SVSuper` requires 8-bit input) while 10-bit and 16-bit sources pass straight into `SmoothFps` to keep their bit depth. If OpenCL initialization fails, the scripts retry on CPU (`gpu:0`) and fall back to MVTools if that fails as well.

Press `F12` to toggle SVP (`svp_anime.vpy` for anime and `svp_cinema.vpy` for live action). `Shift+F12` toggles the anime script directly and `Ctrl+F12` toggles deinterlacing together with cinema SVP. Live-action SVP stays off by default (`svp_global = false` in `profile-manager.lua`).

## mpv Manager

`scripts/scripts-manager/mpv_manager` keeps third-party scripts, shaders and configs synced from upstream repositories listed in [`manager.json`](scripts/scripts-manager/mpv_manager/manager.json). Local changes to managed files should also go into `manager.json` replacements so updates do not overwrite them.

It can run manually from inside mpv with `Ctrl+Alt+u` or on a schedule through GitHub Actions.

## Core configs

- [`conf/video`](conf/video) for video quality settings
- [`conf/audio`](conf/audio) for audio defaults
- [`conf/subtitles/netflix-subtitles`](conf/subtitles/netflix-subtitles) for Netflix-style subtitles

## Scripts

System and management scripts:
- [`mpv_manager`](scripts/scripts-manager/mpv_manager) downloads and updates scripts from `manager.json`
- [`load-subdirs`](scripts/load-subdirs) loads `.conf` files from `conf/` and Lua scripts in nested `scripts/` folders while skipping top-level `scripts/*.lua` and helper subdirectories (`modules`, `elements`, `lib`, `lua`, `script-opts`, `imgs`)

UI scripts:
- [hayase-osc](https://github.com/nekoxuee/hayase-osc) replaces the default OSC
- [thumbfast](https://github.com/po5/thumbfast) generates seekbar thumbnails
- [pause-indicator](https://github.com/thisisshihan/mpv-player-config-snad/tree/mpv-config-snad-windows-ubuntu-linux-macos/removed_conf/scripts/pause-indicator.lua) shows a play and pause overlay
- [mpvcontextmenu](https://gitlab.com/carmanaught/mpvcontextmenu/) adds a right-click menu
- [mpv-interactive-video](https://github.com/mosquito-byte/mpv-interactive-video) supports branching videos

Playback and utility scripts:
- [notify_skip](https://github.com/allecsc/mpv-qol-scripts) handles intro and outro skip prompts
- [smart-track-selector](https://github.com/allecsc/Stremio-Kai) picks audio and subtitle tracks
- [profile-manager](https://github.com/allecsc/Stremio-Kai) applies anime, cinema, shader and SVP profiles
- [mpv-auto-chapters](https://github.com/po5/mpv-auto-chapters) detects chapters from silence and black frames
- [reactive_vf_bypass](https://github.com/allecsc/Stremio-Kai) bypasses SVP briefly during seeks
- [svp_cleanup](https://github.com/allecsc/Stremio-Kai) clears VapourSynth filters on unload
- [memo](https://github.com/po5/memo) tracks recently played files
- [autoload](https://github.com/mpv-player/mpv) loads neighboring files into the playlist
- [mpv-reload](https://github.com/4e6/mpv-reload) reloads stalled streams
- [mpv-autosub](https://github.com/davidde/mpv-autosub) downloads missing subtitles with Subliminal
- [mpv-anilist-updater](https://github.com/AzuredBlue/mpv-anilist-updater) updates AniList progress

## Shaders

- [Anime4K](https://github.com/bloc97/Anime4K) for real-time anime upscaling and restoration
- [NLMeans and denoise shaders](shaders/) for noise reduction
- [Tsubajashi shaders](https://github.com/Tsubajashi/mpv-settings/tree/master/shaders) for extra filtering presets

## Credits

Thanks to the upstream authors whose work is used here: [allecsc](https://github.com/allecsc), [nekoxuee](https://github.com/nekoxuee), [po5](https://github.com/po5), [bloc97](https://github.com/bloc97), [Z1xus](https://github.com/Z1xus) for `open-svpflow`, [Tsubajashi](https://github.com/Tsubajashi), [thisisshihan](https://github.com/thisisshihan), [carmanaught](https://gitlab.com/carmanaught), [mosquito-byte](https://github.com/mosquito-byte), [davidde](https://github.com/davidde), [4e6](https://github.com/4e6) and [AzuredBlue](https://github.com/AzuredBlue).

See [TODO.md](TODO.md) for planned changes.
