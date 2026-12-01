# VIctory AMD: i5-14400F + RX 9060 XT edition

A fork of [eikkapine/victory-amd](https://github.com/eikkapine/victory-amd) (an AMD Radeon-focused fork of the VIctory Xbox Series compatibility layer) whose launcher is tuned for one PC: **Intel Core i5-14400F, AMD Radeon RX 9060 XT 16 GB, 16 GB of DDR5 in one stick (single channel)**. On any other AMD RX 6000 / 7000 / 9000 PC it behaves exactly like the parent project.

This repository and its releases contain no game content. You need your own copy of the game.

**Contents:** [What this fork changes](#what-this-fork-changes) · [What you need](#what-you-need) · [Step-by-step first launch](#step-by-step-first-launch) · [Best settings for this PC](#best-settings-for-this-pc) · [Check that it is working](#check-that-it-is-working) · [Compare settings yourself](#compare-settings-yourself) · [Upgrades that help most](#upgrades-that-help-most) · [Controls](#controls) · [Advanced switches](#advanced-switches) · [Troubleshooting](#troubleshooting) · [Building from source](#building-from-source-optional)

## What this fork changes

Only the launcher script, [`release/VIctory.ps1`](release/VIctory.ps1). The emulator itself (`victory.exe`) is the parent project's.

| Change | Why |
|---|---|
| The launcher reads P-cores and E-cores the way the emulator does (Windows CPU sets and their efficiency class) | An i5-14400F has 6 fast P-cores (12 threads) and 4 slower E-cores (4 threads). The launcher used to count all 16 threads as if they were alike. |
| The landing helpers (`VICTORY_LAND_THREADS`) are sized by the P-core threads: **3** on an i5-14400F instead of 4 | The emulator keeps these helpers on the P-cores (`VICTORY_FAST_CORES`, on by default), so on this CPU they compete for 12 threads, the same as on a 6-core / 12-thread CPU. That is the class of the project's reference PC (Ryzen 5 5600 + RX 9060 XT 16 GB + 16 GB RAM), where every profile uses 3. CPUs with one kind of core get exactly what they got before. |
| The launcher window shows `(6P+4E)`, the number of RAM sticks and their speed, and warns about single-channel RAM | So you can see at a glance what the launcher detected, and that one stick runs at half the memory bandwidth of two. |
| `logs\settings-*.txt` records the P/E cores, the threads on fast cores and the RAM sticks | For comparing runs and for bug reports. |
| New tool: **`Compare Runs.cmd`** ([`release/Compare-Runs.ps1`](release/Compare-Runs.ps1)) | Turns your last few sessions' frame logs into one table (average, median and 1% low fps of real gameplay frames, plus the switches that differed), so you can find the best settings for *your* PC. See [Compare settings yourself](#compare-settings-yourself). |

What was deliberately **not** changed, and why:

- **The emulator already does the hybrid-CPU work itself.** It keeps the threads every frame waits for on the P-cores, opts the game out of Windows' efficiency mode (EcoQoS), so its window being in the background does not move it to the E-cores or lower its clocks, and runs above normal priority.
- **The GPU and video-memory settings** were tuned by the parent project on a 16 GB RDNA4 card. The launcher already picks High quality and FSR 4 for an RX 9060 XT.
- **16 GB of RAM is already handled.** On PCs with under 24 GB the launcher backs the game's memory with a temporary file under `%LOCALAPPDATA%\victory\physical` (`VICTORY_FILE_PHYSICAL=1`), which the code notes removes about 4.7 to 6 GB of commit charge, and it uses smaller memory pools.
- **Helper priority and frames in flight** (`VICTORY_HELPER_PRIORITY=1`, `VICTORY_SUBMIT_FRAMES=2`) stay at what your CPU already got. Those are also the values of the FPS profile measured on the 6-core reference PC with the same graphics card.
- **Single-channel RAM is not something settings can fix.** The emulator's per-frame memory copies are limited by their own overhead, not by memory bandwidth. The fix is a second stick (see [Upgrades](#upgrades-that-help-most)).

Nothing here has been benchmarked on an i5-14400F yet. [Compare settings yourself](#compare-settings-yourself) shows how to check, and how to undo any of it.

## What you need

| | Minimum | This PC |
|---|---|---|
| Graphics card | AMD Radeon RX 6000 or newer (NVIDIA and Intel are not supported) | RX 9060 XT 16 GB |
| Video memory | 8 GB | 16 GB |
| RAM | 16 GB, page file on an SSD | 16 GB (one stick) |
| Windows | Windows 10 64-bit (Windows 11 is better for CPUs with P- and E-cores) | |
| Drives | SSDs for Windows (drive C:) and for the program folder | |
| Game | Your own copy of the game: the folder that contains `MicrosoftGame.config` and the game's `.exe` | |

## Step-by-step first launch

### Step 1: Prepare Windows (once)

1. Install the newest **AMD Software: Adrenalin Edition** driver from [amd.com](https://www.amd.com/en/support/download/drivers.html).
2. Install the **Microsoft Visual C++ 2015-2022 Redistributable (x64)** from [Microsoft](https://aka.ms/vs/17/release/vc_redist.x64.exe). `victory.exe` does not start without it.
3. Let Windows manage the page file. Press `Win+R`, type `sysdm.cpl`, press Enter. Then open **Advanced** → Performance **Settings** → **Advanced** → Virtual memory **Change**, and tick **Automatically manage paging file size for all drives**. With 16 GB of RAM the game needs it.
4. Keep plenty of free space on drive C:. On 16 GB PCs the game's memory is backed by a temporary file there (it is deleted when the game closes).

### Step 2: BIOS settings (once, recommended)

These make the game faster on this PC, but it also runs without them. Change only these two settings in the BIOS (usually opened by pressing `Del` while the PC starts).

1. **Resizable BAR** (AMD calls it Smart Access Memory). The emulator then writes some of each frame's data straight into video memory. Its code notes a captured frame taking 32 ms instead of 36 ms with it.
   - First check that Windows boots in UEFI mode: `Win+R` → `msinfo32` → **BIOS Mode** must say **UEFI**. If it says **Legacy**, skip this setting: turning off CSM would stop Windows from booting.
   - In the BIOS, enable **Above 4G Decoding** and **Re-Size BAR Support** (the names vary by board maker).
2. **XMP** (memory profile). Intel rates the i5-14400F for DDR5-4800. If your stick is rated faster and your motherboard allows memory overclocking (most B760 and Z790 boards do), enable **XMP Profile 1** so it runs at its rated speed.

To check the RAM afterwards, open Task Manager → **Performance** → **Memory**. **Speed** shows the memory speed, and **Slots used: 1 of N** means single channel.

### Step 3: Download the program

This fork does not publish its own downloads: the repository holds source code only, never `.exe` files. Take the program from the parent project and the launcher from this fork.

1. Open the parent project's releases: <https://github.com/eikkapine/victory-amd/releases>. Under the newest release, open **Assets** and download the program's `.zip`, **not** the "Source code (zip)" that GitHub adds to every release (that one holds no `victory.exe`).
2. Right-click the downloaded `.zip` → **Properties**. If there is an **Unblock** box at the bottom, tick it and click **OK**. Windows then does not block the files inside.
3. Extract the **whole** zip to a folder on an SSD with a short path, for example `C:\Games\VIctory`. Do not use `Program Files`, and do not extract it inside a downloaded copy of this source repository (the program refuses to write its caches there).
4. Put this fork's launcher in that folder:
   1. Open [`release/VIctory.ps1`](release/VIctory.ps1) and click the **Download raw file** button (the arrow icon above the code).
   2. Move the downloaded file into the folder from step 3 and replace the existing `VIctory.ps1`.
   3. Make sure it is named exactly `VIctory.ps1`, not `VIctory.ps1.txt`. To see extensions, open File Explorer → **View** → tick **File name extensions**.

   If you would rather keep the zip's own launcher (for example because the parent project has released a newer one), that works too. Type `VICTORY_LAND_THREADS=3` into **Advanced switches** in step 4 to get this fork's CPU setting. The hardware display is the only other difference.
5. Optional, for [comparing settings](#compare-settings-yourself): download [`release/Compare-Runs.ps1`](release/Compare-Runs.ps1) and [`release/Compare Runs.cmd`](<release/Compare Runs.cmd>) the same way into the same folder.
6. The folder should now contain `VIctory Launcher.cmd`, `VIctory.ps1` and `victory.exe`, plus the folders the zip brought. If `victory.exe` is missing, your antivirus removed it: restore it from quarantine, or extract the zip again.

### Step 4: First start

1. Double-click **`VIctory Launcher.cmd`**. A console window flashes and the **VIctory** launcher window opens.
2. Check the grey lines at the top. On this PC they should read like this:
   ```text
   AMD Radeon RX 9060 XT (RDNA4, 16 GB)
   Intel Core i5-14400F (6P+4E), 16 GB RAM (1 stick, 4800 MT/s)
   Warning: single-channel RAM (1 stick): half the memory bandwidth
   ```
   The warning is information, not an error.
3. **Game folder**: click `...` and choose the folder of your copy of the game (the one with `MicrosoftGame.config`). If you extracted the launcher folder directly inside the game folder, this is filled in for you.
4. Leave every other option at its default for now (see [Best settings](#best-settings-for-this-pc)).
5. Click **Warm Shaders**. A window titled "Preparing shaders" converts the game's shaders, which takes several minutes the first time. When it says **Done. You can close this window.**, close it.
6. Click **PLAY**. The launcher window hides, prepares any new shaders, and then the game starts. The first start can show no window for a few minutes. Wait, and do not start it twice (if you press PLAY again, the launcher offers to end the stuck one).
7. In the game, click inside the window to turn on mouse look. **F3** shows the FPS overlay. **Esc** frees the cursor.
8. During the first session a **COMPILING SHADERS: N LEFT** banner appears at the top, and the game stutters while it is there. That is normal: each shader is built once. When you quit and start again, the launcher builds everything the last session met **before** the game starts (**Compile shaders first** is On), so later sessions stutter much less.

Your settings are saved in `victory.ini`, and saves go to the `data` folder, both next to the launcher. **Import Save** takes a save `.zip`. A new release extracted beside an old one offers to copy your saves over.

## Best settings for this PC

| Setting | Use | Why |
|---|---|---|
| Quality | Auto (gives High) | 16 GB of video memory |
| Resolution | Auto | The Series S profile's own 1080p, made by FSR 4 from 720p |
| Console profile | Auto (gives Series S) | Series X needs 32 GB of RAM. The launcher notes it halves fps while driving |
| Frame rate | Locked 30 | Steady pacing. Uncapped is marked unstable |
| Upscaler | Auto (gives FSR 4) | FSR 4 runs natively on RX 9000 |
| Upscale quality | (greyed out) | Only used by the Series X profile |
| Frame generation | Off at first, then try **Auto (newest for this card)** | It doubles the frames you **see**, not the game's own frames. Below about 25 real fps it smears moving objects. Turn it on once F3 (with frame generation off) mostly shows 25 or more |
| Ray tracing | Off | Software ray tracing costs a lot of performance |
| Window | Borderless | F11 or Alt+Enter switches in game |
| Ultrawide | Off | Only for monitors wider than 16:9. It can break the pause map |
| Performance mode | Off | Turn it On only if the game exits with out-of-memory errors |
| Compile shaders first | On | Prevents most stutter after the first session |

## Check that it is working

After one game session, click **Logs** in the launcher.

1. Open the newest `settings-*.txt`. Its first line should include `(6P+4E) | 16 threads, 12 on fast cores | 16 GB RAM (1 stick, ...)`, and further down `VICTORY_LAND_THREADS=3` and `VICTORY_FILE_PHYSICAL=1`.
2. Open the newest `run-*.log` and search (Ctrl+F) for:
   - `our threads' processors`: the line should contain `fast=12 of=16`. That means the emulator keeps its frame-critical threads on the six P-cores. If no such line exists, Windows did not report P- and E-cores to programs. Update Windows (Windows 11 is built for these CPUs).
   - `card memory the CPU maps`: `supported=true` means Resizable BAR is in use. `supported=false` means it is not: see [Step 2](#step-2-bios-settings-once-recommended). The code notes that this path needs Windows 11.
   - `present pacing:`: written every 5 seconds, with the average fps and the 1% low of the game's own frames.

## Compare settings yourself

Nothing in this fork was benchmarked on an i5-14400F, so here is how to test it on yours. Every switch goes into the launcher's **Advanced switches** box (several are separated by `;`). Empty the box to go back.

1. Set **Frame generation** to **Off**, so every number below counts real frames only.
2. Load the same save, go to the same spot at the same time of day, and do the same thing (walk or drive the same route) for 3 minutes. Then **quit right away** (Alt+F4): the tool measures the last 3 minutes of gameplay in each session.
3. Play one session with the box empty and one with the switches you are testing. Repeat both, so you have 4 sessions.
4. Double-click **`Compare Runs.cmd`**. It shows one row per session (the last 4 by default) with average, median and 1% low fps, the number of frames over 100 ms, and which switches differed from the first session listed. Menus, loading screens and videos are left out. Use `Compare Runs.cmd -Runs 6` to include more sessions, or `-LastSeconds 120` for a shorter route.
5. Keep a setting only if its sessions beat the baseline's by more than the baseline's two sessions differ from each other. Smaller differences are noise.

Without the tool, compare the `present pacing:` lines of the `run-*.log` files instead (the same numbers, every 5 seconds).

Worth trying on this PC:

| Switches | What it tests |
|---|---|
| `VICTORY_LAND_THREADS=4` | The launcher's old value for this CPU, against this fork's 3 |
| `VICTORY_HEAP_RECHECK=0;VICTORY_PIPELINE_WAIT_MS=16;VICTORY_LANE_CORE=1` | The experimental FPS trio from this repository's notes ([docs/WAVE13-FPS.md](docs/WAVE13-FPS.md)). On the reference PC (Ryzen 5 5600, RX 9060 XT 16 GB, 16 GB RAM) it ran with lighting intact and no out-of-memory exits, but no run-for-run comparison against the defaults is recorded. Possible side effects: some animated surfaces update late, and objects can pop in while their shaders are still being built. `VICTORY_LANE_CORE=1` gives the thread that sends frames one P-core of its own |
| `VICTORY_HELPER_PRIORITY=0` | Helpers at normal priority. Try it if you hear audio stutter |

## Upgrades that help most

No setting can replace these. In order of effect:

1. **A second matching DDR5 stick** (same size and speed, ideally a 2 × 16 GB kit) in the two slots your motherboard manual names for dual channel (usually A2 and B2). This doubles the memory bandwidth. With 32 GB the launcher also stops backing the game's memory with a file on the disk, and the heavier Series X profile becomes an option.
2. **XMP** on, if the board allows it ([Step 2](#step-2-bios-settings-once-recommended)).
3. **Resizable BAR** on ([Step 2](#step-2-bios-settings-once-recommended)).
4. **Windows 11**, which schedules P- and E-cores better than Windows 10 and, per the code's notes, is needed for the video-memory path that Resizable BAR opens.

## Controls

Keyboard and mouse work when the launcher's **Mouse and keyboard** is On (the default). Click in the game window to turn mouse look on.

| Key | Action | Controller |
|---|---|---|
| W A S D | Move | Left stick |
| Mouse | Look (F2 or `~` toggles mouse look; Esc frees the cursor) | Right stick |
| Left mouse | Shoot / attack | RT |
| Right mouse | Aim | LT |
| Middle mouse, C, Caps Lock | Look behind / special | R3 |
| Mouse wheel | Weapon wheel (move the mouse to pick) | LB held |
| Tab | Weapon wheel | LB |
| Shift | Sprint | A |
| Space | Jump / climb / vault | X |
| R | Reload / melee | B |
| F | Enter / exit vehicle | Y |
| Q | Take cover / handbrake | RB |
| Ctrl | Crouch / stealth / horn | L3 |
| E, Right arrow | Interact / talk | D-pad right |
| M, Up arrow | Phone | D-pad up |
| Z, Down arrow | Minimap / character wheel | D-pad down |
| G, Left arrow | Throw / context | D-pad left |
| V | Change camera | View |
| Esc, P | Pause / map | Menu |
| Enter / Backspace | Confirm / back in menus | A / B |
| I J K L | Look (keys) | Right stick |
| F3 | FPS / stats overlay | |
| F11 or Alt+Enter | Borderless fullscreen on/off | |

**In a vehicle** (after F): W / S are gas and brake / reverse, hold right mouse to aim, left mouse shoots, Q is the handbrake. F again to get out.

A controller works as well (Xbox-type; PlayStation controllers through DS4Windows' Xbox emulation).

## Advanced switches

The launcher's **Advanced switches** box takes `KEY=value` pairs separated by `;`, for example `VICTORY_MOUSE_SENS=3;VICTORY_HELPER_PRIORITY=0`. Only names starting with `VICTORY_` or `MIMALLOC_` are used, and they override what the launcher sets. Useful ones:

| Switch | What it does |
|---|---|
| `VICTORY_MOUSE_SENS=2` | Mouse look speed (2 is the default) |
| `VICTORY_CAR_AIM=RB`, `VICTORY_CAR_FIRE=RT` | Buttons the mouse uses to aim and fire in a vehicle (LB, RB, LT, RT, A, B, X, Y) |
| `VICTORY_HELPER_PRIORITY=0` | Lower priority for the emulator's helper threads (may help audio stutter on 6-8 core CPUs) |
| `VICTORY_LAND_THREADS=3` | Threads that copy the graphics card's results back into game memory (this fork's value for an i5-14400F) |
| `VICTORY_CARD_WINDOW_IDLE_MS=30000` | How long unused GPU copies of game memory are kept (lower: less VRAM) |
| `VICTORY_TEXTURE_KEEP_PERCENT=70` | Keep fewer textures in VRAM (40-95) |
| `VICTORY_TEXTURE_MAX=512` | Texture size cap (512 or 1024) |
| `VICTORY_FIDELITYFX_FRAMEGEN=0` / `1` / `4` | Frame generation off / FSR 3 / FSR 4 |
| `VICTORY_FSR_VERSION=3` | FSR 3 instead of FSR 4 |

## Troubleshooting

- **The launcher does not open, or a console with red text stays open:** read the message. Usually `VIctory.ps1` is missing or has the wrong name (see [Step 3](#step-3-download-the-program)). Download it again.
- **"victory.exe is missing":** your antivirus removed it. Restore it from quarantine, or extract the zip again.
- **"Pick the game folder first":** the chosen folder is not the game's. Pick the one with `MicrosoftGame.config`. The message names the exact `.exe` it looks for.
- **No game window for minutes:** shaders are being prepared. Wait. If it never appears, press PLAY again and let the launcher end the stuck one.
- **Black screen or crash at start:** update the AMD driver and install the Visual C++ runtime ([Step 1](#step-1-prepare-windows-once)). Check the newest `logs\run-*.log`.
- **Stutter in new areas:** normal while the COMPILING SHADERS banner shows. Run **Warm Shaders** again after updates. If visuals are broken after an update, use **Fix Shaders** and then **Warm Shaders**.
- **Out of memory / exits mid-game:** close browsers and other big programs first (with 16 GB every gigabyte counts), make sure the page file is system managed on an SSD ([Step 1](#step-1-prepare-windows-once)), then try **Performance mode** On, then Quality **Medium**.
- **Textures load late or look wrong:** lower Quality one step, and close other programs that use the graphics card.
- **Audio stutter:** add `VICTORY_HELPER_PRIORITY=0` in Advanced switches.
- **PlayStation controller does nothing:** only Xbox-type (XInput) controllers are read. Use DS4Windows with its Xbox controller emulation.
- **Reporting a bug:** attach the `run-*.log` and `settings-*.txt` from the same launch (Logs button).

## Building from source (optional)

Players do not need this: the release zip from [Step 3](#step-3-download-the-program) has everything, and this fork changes only the launcher script. For developers on Windows:

1. Install [Rust](https://rustup.rs) and Visual Studio 2022 Build Tools with **Desktop development with C++** (the MSVC toolchain; `-gnu` is not supported).
2. In the repository folder:
   ```powershell
   cargo xtask agility
   cargo build --release --locked -p victory
   ```
   `cargo xtask agility` fetches Microsoft's D3D12 Agility SDK runtime (pinned and hash-checked), which Windows 10 needs. The i5-14400F supports AVX2, so you may set `$env:RUSTFLAGS = "-C target-cpu=x86-64-v3"` before building, as the release recipe in [AGENTS.md](AGENTS.md) does.
3. Copy `target\release\victory.exe` **and** the `target\release\D3D12` folder over the ones in your release folder. The two must match. The AMD FidelityFX DLLs (`fidelityfx` folder) still come from the release zip.
4. Before committing, run `cargo test --locked -p xtask` and `cargo xtask policy`. See [AGENTS.md](AGENTS.md) and [CONTRIBUTING.md](CONTRIBUTING.md).

## Credits

Built on [Marvisak/VIctory](https://github.com/Marvisak/VIctory), [eikkapine/victory-amd](https://github.com/eikkapine/victory-amd) and the community forks [RAZDA4A-XEN](https://github.com/crossducking/RAZDA4A-XEN), hazza, LibsMQG/hle-d3d12-amd, VIctory-RX7600 and OP-lite.

## License

GPL-3.0, see [LICENSE](LICENSE). Bundled third-party binaries keep their own licenses (see [`third_party/`](third_party/)). Not affiliated with or endorsed by Microsoft or AMD.
