# Checkpoint 03 — Launcher tuning for i5-14400F + RX 9060 XT 16 GB + 16 GB single-channel DDR5

- **Date:** 2026-12-01
- **Target PC:** Intel Core i5-14400F (6 P-cores with Hyper-Threading + 4 E-cores = 16 threads, 12 of them on P-cores), AMD Radeon RX 9060 XT 16 GB (RDNA4), 16 GB DDR5 in one stick (single channel).
- **Scope:** `release/VIctory.ps1` only. No Rust source changed, so the shader cache and warmed pipelines stay valid.
- **Verdict:** **pending, not measured.** Nothing below was run on the target PC. The A/B plan is in section 4.

## 1. What changed

| Commit | Change | Behaviour |
|---|---|---|
| Launcher: detect P/E cores and RAM sticks | `Get-CoreKinds` reads the CPU sets of group 0 with `GetSystemCpuSetInformation` and their efficiency class, the same rule as `crates/victory-gpu/src/cores.rs` (fast = the highest class, when a lower one exists). `Get-RamSticks` counts `Win32_PhysicalMemory` modules and their configured speed. Both are inside `try`/`catch`: a failed read leaves `FastThreads = Threads`, as before. | Display and `logs\settings-*.txt` only. A single removable stick (FormFactor 8 or 12) shows a single-channel warning. |
| Launcher: land helpers by P-core threads | On CPUs with two core classes, `VICTORY_LAND_THREADS` follows the fast-core threads with the existing steps (16+: 4, 12+: 3, else 2). | i5-14400F: 4 -> 3. CPUs with one core class: unchanged. |

## 2. Why only this

- `victory-land` helpers call `keep_helper_on_fast_cores` (`land.rs`), so under the default `VICTORY_FAST_CORES=2` they share the 12 P-core threads with `victory-submit`, `victory-relay`, the six `victory-wide` threads and the others kept there. That is the 6-core / 12-thread case, where every profile in this repository (`presets/4_*`, `presets/5_*`, `tools/launcher/Services/EnvCatalog.cs`) uses 3.
- `victory-list` (THIN) workers and pipeline workers are not kept on the fast cores by default, so they still count all 16 threads (THIN 8, pipeline workers 4).
- `VICTORY_HELPER_PRIORITY` and `VICTORY_SUBMIT_FRAMES` were **not** moved to the 12-thread values (0 and 1). The FPS profile measured on the 6-core reference bench with the same GPU (`wave13_fps`, checkpoint 01/02) runs 1 and 2, which is what a 16-thread CPU already gets.
- Single-channel RAM: the reference bench copies about 50 MB in about 12 ms per frame (checkpoint 01), about 4 GB/s, far below one DDR5 channel. Copies are limited by overhead, not bandwidth, so no setting was changed for it.
- `VICTORY_MAP_THREADS=1` was checked and left alone: `xmem.rs` records 260 ms against 125 ms per frame with many mapping threads in one scene.

## 3. Verified (statically)

- `cargo test --offline --locked -p xtask`: 11 of 11 pass (`documented_switches_are_read` failed before this change because `README.md` named a placeholder switch).
- `cargo xtask policy`: all files ok.
- `cargo check --target x86_64-pc-windows-msvc -p victory --no-default-features`: clean (the workspace builds for Windows; no Rust changed).
- `SYSTEM_CPU_SET_INFORMATION` offsets (Group 12, CoreIndex 15, EfficiencyClass 18, 32 bytes) proven with compile-time `offset_of!` assertions against `windows-sys` 0.61.2 for the MSVC target.
- The PowerShell parsing and sizing logic ported to Python and run on synthetic CPU-set buffers: i5-14400F gives 12 fast threads, 6P+4E, land 3; uniform CPUs and failed reads are unchanged.
- `release/VIctory.ps1` stays pure ASCII with CRLF line endings; bracket and quote counts are unchanged against the original.
- **Not verified:** PowerShell itself was not run (no Windows in the environment). The first launch on the target PC is the real test.

## 4. A/B plan (to fill in)

Frame generation **off** (`VICTORY_FIDELITYFX_FRAMEGEN=0`), same save, same spot, 3 minutes, then quit; each run twice. `release/Compare Runs.cmd` (`Compare-Runs.ps1`) tabulates the last sessions' world frames from `logs\frames-*.csv` (at least 200 draws, last 180 s) with the runtime's own median and 1% low formulas, and the switches that differed. Without it, compare `present pacing:` lines in `logs\run-*.log`.

| Run | Advanced switches | Native FPS (avg / 1% low) | Verdict |
|---|---|---|---|
| A: this checkpoint | (empty) | | |
| B: old land count | `VICTORY_LAND_THREADS=4` | | |
| C: experimental trio | `VICTORY_HEAP_RECHECK=0;VICTORY_PIPELINE_WAIT_MS=16;VICTORY_LANE_CORE=1` | | |

Also record from the same `run-*.log`: `our threads' processors` (`fast=12 of=16` expected) and `card memory the CPU maps` (`supported=true` with Resizable BAR on).
