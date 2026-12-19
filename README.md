# CMDBoostech — All-in-One Windows PC Optimizer (Discord Safe)

A portable, single-file Windows 10/11 batch + PowerShell optimizer featured in **@CMDBoostech**'s tutorial Short.  
Trim background bloat, temporarily stop optional Windows services, clear gigabytes of temporary/shader caches, flush DNS, and unlock Ultimate Performance power mode—while **keeping Discord and core Windows processes protected**.

---

## Features

- **Single Portable File:** Copy `CMDBoost_AllInOne_Optimizer.bat` to any Windows 10/11 PC or USB drive and double-click.
- **Auto-Admin & ExecutionPolicy Bypass:** Uses `net session` to self-elevate via UAC and executes its embedded PowerShell payload with `-NoProfile -ExecutionPolicy Bypass`.
- **Discord & Core Windows Safelist:** Explicitly protects `Discord*`, `audiodg`, `explorer`, `dwm`, `svchost`, `csrss`, `wininit`, `services`, `lsass`, `smss`, `winlogon`, and your active shell.
- **Reversible Service Trimming:** Uses `Stop-Service` (without disabling services permanently), so rebooting restores all stopped Windows services automatically.
- **Built-in Dry-Run Preview:** Scan and inspect every target process, service, and cache folder before making any changes.

---

## 5 Built-In Modes

| Option | Mode | What It Does |
|---|---|---|
| `[1]` | **All-in-One Boost** *(default)* | Closes bloat apps + browsers (Discord safe), stops optional services, cleans temp & shader caches, flushes DNS, sets TCP auto-tuning to normal, and activates Ultimate/High Performance power mode. |
| `[2]` | **All-in-One Boost (Keep Browsers)** | Runs the full cleanup, DNS flush, and power plan boost while keeping Chrome, Edge, Firefox, Brave, and Opera open. |
| `[3]` | **Gaming / Discord Trim Only** | Stops bloat processes (keeping browsers & Discord open), stops optional services, and flushes DNS. |
| `[4]` | **Deep Repair** | Creates a System Restore Point (`CMDBoost_PreRepair`), runs `netsh winsock reset` & `netsh int ip reset`, and runs `sfc /scannow` + `DISM /Online /Cleanup-Image /RestoreHealth`. |
| `[5]` | **Dry-Run Preview** | Lists matching processes, services, and reclaimable MB in cache paths without modifying anything (`-DryRun` flag supported). |

---

## Quick Start

1. Download **`CMDBoost_AllInOne_Optimizer.bat`** from this repository (or the GitHub Pages download page).
2. *(Optional)* Inspect the full source in Notepad before running.
3. Double-click **`CMDBoost_AllInOne_Optimizer.bat`** and accept the UAC Administrator prompt.
   - If Windows SmartScreen appears on a downloaded `.bat` file, right-click → **Properties** → check **Unblock** (or click **More info → Run anyway**).
4. Choose option `1`–`5` (or run `CMDBoost_AllInOne_Optimizer.bat -DryRun` from Command Prompt to preview first).

---

## What Gets Cleaned & Stopped

- **Background Bloat Processes Stopped:** `OneDrive`, `Teams`, `ms-teams`, `Widgets`, `WidgetService`, `PhoneExperienceHost`, `YourPhone`, `GameBar*`, `Xbox*`, `Cortana`, `SearchApp`, `SearchHost`, `Spotify`, `Steam*`, `EpicGamesLauncher`, `Battle.net`, `RiotClient*`, `EA*`, `Origin*`, `Skype*`, `Adobe*`, `CCXProcess`, `CCLibrary` (plus `chrome`, `msedge`, `opera`, `brave`, `firefox` in Option `[1]`).
- **Optional Services Stopped (Restored on Reboot):** `DiagTrack`, `dmwappushservice`, `SysMain`, `WSearch`, `MapsBroker`, `Fax`, `RetailDemo`, `XblAuthManager`, `XblGameSave`, `XboxNetApiSvc`, `WMPNetworkSvc`.
- **Temp & Cache Paths Cleaned:** `%TEMP%`, `%WINDIR%\Temp`, `%LOCALAPPDATA%\D3DSCache`, `%WINDIR%\SoftwareDistribution\Download`.
- **Network & Power:** `ipconfig /flushdns`, `netsh int tcp set global autotuninglevel=normal`, and `powercfg` Ultimate Performance (`e9a42b02-d5df-448d-aa00-03f14749eb61`, falling back to High Performance `8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c`).

---

## Verify File Integrity (SHA-256)

```powershell
Get-FileHash "$env:USERPROFILE\Downloads\CMDBoost_AllInOne_Optimizer.bat" -Algorithm SHA256
```

Expected hash for `CMDBoost_AllInOne_Optimizer.bat`:
```text
7F5F8074251FBA438207D4BE546B43C402F678C06A9EFEA2CE6BB7569DA46D0B
```

---

## Disclaimer

Uses built-in Windows utilities only. Save any open work before running Option `[1]` (which closes web browsers), and use Option `[5]` (`Dry-Run`) or Option `[4]` (System Restore Point) if you want to preview or back up first.

**YouTube:** [@CMDBoostech](https://www.youtube.com/@CMDBoostech)
