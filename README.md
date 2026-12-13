<div align="center">

# Custom Backup & Restore System using Cron Jobs

**An automated Linux backup, integrity verification, and point-in-time disaster recovery engine built in Bash.**

![Language](https://img.shields.io/badge/Language-Bash%20%2F%20Shell-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Ubuntu%20Linux-E95420?style=for-the-badge&logo=ubuntu&logoColor=white)
![Scheduler](https://img.shields.io/badge/Automation-Cron%20Jobs-0078D4?style=for-the-badge&logo=linux&logoColor=white)
![Security](https://img.shields.io/badge/Integrity-SHA--256%20Verified-8A2BE2?style=for-the-badge)

</div>

---

## Overview

**Custom Backup & Restore System** ek lightweight Linux system administration toolkit hai jo critical configuration files aur user data ka automated backup aur fast disaster recovery handle karta hai. Yeh GNU `tar` ke snapshot tracking (`snapshot.snar`), `gzip` compression, `SHA-256` cryptographic checksums, strict Unix file permissions, aur `cron` scheduling ko combine karta hai.

---

## System Architecture & Workflow

    +----------------------+       +----------------------------------------+
    |   Critical Source    |       |         Automated Backup Engine        |
    |  (Configs & Data)    |------>|              (backup.sh)               |
    +----------------------+       +-------------------+--------------------+
                                                       |
                        +------------------------------+------------------------------+
                        v                              v                              v
            +-----------------------+      +-----------------------+      +-----------------------+
            |   Full & Monthly      |      |  Incremental Backups  |      |   Logs & Alerts       |
            |   (.tar.gz + .sha256) |      |   (.tar.gz + .sha256) |      |   (backup.log / Mail) |
            +-----------+-----------+      +-----------+-----------+      +-----------------------+
                        |                              |
                        +--------------+---------------+
                                       v
                        +-----------------------------+
                        | Interactive Restore Console |
                        |        (restore.sh)         |
                        |  1. SHA-256 Checksum Audit  |
                        |  2. Gzip Archive Validation |
                        |  3. Point-in-Time Recovery  |
                        +-----------------------------+

---

## Key Features

| Feature | Implementation | Benefit |
| :--- | :--- | :--- |
| **Multi-Tier Backups** | GNU `tar --listed-incremental` (`snapshot.snar`) | Full, Incremental, aur Monthly archival backups ko support karta hai |
| **Space Optimization** | `gzip` compression (`-czpf`) | Disk storage bachata hai aur incremental runs mein sirf modified files capture karta hai |
| **Tamper Detection** | Per-archive `sha256sum` verification | Restore karne se pehle archive integrity aur corruption check karta hai |
| **Access Hardening** | `chmod 700` directories & `chmod 600` archives | Backup vault ko unauthorized non-owner users se lock rakhta hai |
| **Point-in-Time Recovery** | Interactive CLI Recovery Console (`restore.sh`) | Latest Full backup ke saath saare subsequent Incremental backups ko sequence mein restore karta hai |
| **Cron & Alerting** | Pre-configured `crontab` + timestamped logs | Unattended execution ke saath `backup.log`, `restore.log`, aur email notifications |

---

## Directory Structure

    Custom-Backup-Restore-System/
    ├── scripts/
    │   ├── backup.sh          # Automated Full, Incremental & Monthly backup engine
    │   └── restore.sh         # Interactive checksum verifier & disaster recovery console
    ├── backups/
    │   ├── full/              # Full & Monthly compressed archives (.tar.gz + .sha256)
    │   └── incremental/       # Incremental compressed archives (.tar.gz + .sha256)
    ├── logs/                  # Timestamped execution logs (backup.log, restore.log, cron.log)
    ├── documentation/
    │   └── USAGE.md           # Detailed operational commands & recovery procedures
    ├── screenshots/           # Live execution, cron & recovery verification captures
    ├── .gitattributes         # Repository language detection rules
    ├── .gitignore             # Excludes heavy archives & runtime logs from Git tracking
    └── README.md              # Project documentation

---

## Quick Start & Usage

### 1. Clone & Set Permissions

    git clone https://github.com/Prakhar04-cell/Custom-Backup-Restore-System.git
    cd Custom-Backup-Restore-System
    chmod +x scripts/*.sh

### 2. Run Manual Backups

    # Full Backup (Level-0 snapshot create karta hai)
    ./scripts/backup.sh --full ~/critical_data

    # Incremental Backup (Sirf last snapshot ke baad hue changes save karta hai)
    ./scripts/backup.sh --incremental ~/critical_data

    # Monthly Archival Full Backup
    ./scripts/backup.sh --monthly ~/critical_data

### 3. Interactive Disaster Recovery

    ./scripts/restore.sh

Console menu options:
* **`[1-N]`** — Kisi specific Full ya Incremental archive ko SHA-256 verification ke baad restore karein.
* **`[A]`** — **Full Point-in-Time Recovery** (Latest Full backup + uske baad ke saare Incrementals ek saath restore karein).
* **`[V]`** — Bina extract kiye saare stored backups ki SHA-256 aur `gzip` integrity audit karein.
* **`[0]`** — Console exit karein.

---

## Automated Cron Schedule

| Schedule | Cron Expression | Backup Mode | Purpose |
| :--- | :--- | :--- | :--- |
| **Daily (Mon–Sat, 02:00 AM)** | `0 2 * * 1-6` | `--incremental` | Rozana ke file changes ko fast aur low-storage mein capture karna |
| **Weekly (Sunday, 03:00 AM)** | `0 3 * * 0` | `--full` | Naya clean baseline snapshot (`snapshot.snar`) create karna |
| **Monthly (1st Day, 04:00 AM)** | `0 4 1 * *` | `--monthly` | Long-term compliance aur archival retention ke liye monthly backup |

---

## Execution & Verification Screenshots

Project ke live testing outputs (`backup.sh`, `crontab -l`, SHA-256 checksum validation, aur simulated data loss ke baad `restore.sh` recovery) [`screenshots/`](./screenshots) folder mein available hain.

---

## Author

**Prakhar Singh**  
GitHub: [@Prakhar04-cell](https://github.com/Prakhar04-cell)
