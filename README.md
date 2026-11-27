# Windows 11 Local AI Storage Auditor (v1.2)

Strictly read-only Windows 10/11 PowerShell utility that audits disk space consumed by local AI caches and model stores with zero installs and zero Python dependencies (Windows PowerShell 5.1 compatible).

## What It Scans
- **Ollama** (`%OLLAMA_MODELS%` or `%USERPROFILE%\.ollama`)
- **HuggingFace** (`%HF_HOME%` or `%USERPROFILE%\.cache\huggingface`)
- **Whisper** (`%USERPROFILE%\.cache\whisper`)
- **PyTorch** (`%TORCH_HOME%` or `%USERPROFILE%\.cache\torch`)
- **pip** (`%LOCALAPPDATA%\pip\Cache`)
- Any optional extra paths via `-ExtraPaths`

## Features
- Exact size totals in GB and file counts per cache directory.
- Flags large model blobs (default >= 2.0 GB, configurable via `-LargeFileThresholdGB`) and orphaned/incomplete downloads (`*.partial`, `*.tmp`, `*.incomplete`, `*-partial-*`).
- Exports Excel-ready UTF-8 (BOM) CSV reports (`ai_storage_audit_*.csv` and `ai_storage_flagged_*.csv`).
- Safe for spaces, `[brackets]`, bare drive roots, and UTF-8/CJK filenames (`-LiteralPath`).

## Quick Start
1. Unzip the archive.
2. Double-click `RUN_STORAGE_AUDITOR.bat`.
3. Press Enter to scan standard AI cache locations, or paste an extra folder path.

## Windows SmartScreen Unblock Instructions
Because `.bat` and `.ps1` files downloaded from the internet are unsigned, Windows SmartScreen may show "Windows protected your PC" on first run:
- **Option A:** Click **More info** -> **Run anyway**.
- **Option B:** Right-click the `.zip` before extracting -> **Properties** -> check **Unblock** -> **Apply / OK** -> extract.

## Gumroad Listing
- https://smitht365.gumroad.com/l/zhagpn
