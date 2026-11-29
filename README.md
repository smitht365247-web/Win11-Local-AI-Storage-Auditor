# Windows 11 Local AI Storage Auditor (Portable)

> **Prefer a 1-click `.zip` with verified SHA-256 checksums?**
> Download the free portable launcher package (`$0+`) on [Gumroad](https://smitht365.gumroad.com/l/zhagpn?utm_source=github&utm_medium=readme&utm_campaign=storage_auditor) — includes `.bat` launcher, offline README, and SHA-256 verification.
> Want to safely move `OLLAMA_MODELS` off C: with preflight checks, or unlock all 6 Pro Windows 11 PowerShell toolkits? Use code **`GITHUB20`** at checkout for **20% off** the [Complete 6-in-1 PowerShell Suite](https://smitht365.gumroad.com/l/pkbvs?utm_source=github&utm_medium=readme&utm_campaign=storage_auditor) (`$49` -> `$39.20`).

**Free, 100% offline, zero-install Windows 10/11 PowerShell utility** that audits SSD space used by Ollama, HuggingFace, Whisper, PyTorch, and pip caches and flags oversized or orphaned model blobs - strictly read-only, no Python or Docker required (Windows PowerShell 5.1 compatible).

- **Verified Release ZIP (Gumroad `$0+`):** https://smitht365.gumroad.com/l/zhagpn
- **GitHub Releases:** https://github.com/smitht365247-web/Win11-Local-AI-Storage-Auditor/releases

## Quick Start
1. Download the latest verified ZIP from [GitHub Releases](https://github.com/smitht365247-web/Win11-Local-AI-Storage-Auditor/releases) or [Gumroad](https://smitht365.gumroad.com/l/zhagpn).
2. Right-click the `.zip` -> **Properties** -> check **Unblock** -> **Apply / OK**, then extract.
3. Double-click `RUN_STORAGE_AUDITOR.bat` (or run `Audit-AI-Storage.ps1` in PowerShell) to generate console + Excel-ready UTF-8 CSV reports (`ai_storage_audit_*.csv` and `ai_storage_flagged_*.csv`).

## Free Scanner vs. Paid Pro Toolkit
| Capability | Storage Auditor (`$0+` Free) | [Ollama 1-Click Command Center (`$19`)](https://smitht365.gumroad.com/l/lfbyfh) | [3-in-1 Local AI Suite (`$29`, Save `$28`)](https://smitht365.gumroad.com/l/pfsgkz) |
| :--- | :---: | :---: | :---: |
| Audit Ollama, HF, Whisper, PyTorch & pip cache sizes | Yes | - | - |
| Flag `>= 2 GB` blobs & partial/orphaned downloads | Yes | - | - |
| Safe, reversible `OLLAMA_MODELS` drive mover with rollback | - | Yes | Yes |
| Ollama health wizard, tokens/sec benchmark & model manager | - | Yes | Yes |
| Plus Local Whisper Studio + MCP Config Manager | - | - | Yes |

## Windows SmartScreen Unblock Note
Because `.bat` and `.ps1` scripts downloaded from the internet are unsigned, Windows SmartScreen may show *"Windows protected your PC"* on first run:
- **Option A:** Click **More info** -> **Run anyway**.
- **Option B:** Right-click the `.zip` before extracting -> **Properties** -> check **Unblock** -> **Apply / OK** -> extract.
## More Free Windows 11 PowerShell Tools (100% Offline, Zero-Install)
- **Ollama Hardware & Model Fit Checker** - [GitHub](https://github.com/smitht365247-web/windows11-ollama-hardware-fit-checker) | [Gumroad ($0+)](https://smitht365.gumroad.com/l/rkhkom)
- **Local AI Storage Auditor** - [GitHub](https://github.com/smitht365247-web/Win11-Local-AI-Storage-Auditor) | [Gumroad ($0+)](https://smitht365.gumroad.com/l/zhagpn)
- **MCP Config Health Scanner** - [GitHub](https://github.com/smitht365247-web/windows11-mcp-agent-config-scanner) | [Gumroad ($0+)](https://smitht365.gumroad.com/l/ofxozx)
- **Secret & Hardcoded Path Leak Scanner** - [GitHub](https://github.com/smitht365247-web/Win11-Secret-Path-Leak-Scanner) | [Gumroad ($0+)](https://smitht365.gumroad.com/l/aaymt)
- **Local Whisper Preflight Checker** - [GitHub](https://github.com/smitht365247-web/windows11-whisper-preflight-checker) | [Gumroad ($0+)](https://smitht365.gumroad.com/l/inttob)
- **Single-Folder SHA-256 Hash Checker** - [GitHub](https://github.com/smitht365247-web/windows11-sha256-hash-checker) | [Gumroad ($0+)](https://smitht365.gumroad.com/l/olkmxs)
- **Bloat, Telemetry & Privacy Scanner** - [GitHub](https://github.com/smitht365247-web/windows11-bloat-privacy-scanner) | [Gumroad ($0+)](https://smitht365.gumroad.com/l/fydryu)

Browse all 15 portable Windows 10/11 toolkits & bundles: https://smitht365.gumroad.com
