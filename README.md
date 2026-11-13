# NEXVARY NetScan

NEXVARY NetScan is a lightweight Windows desktop utility for discovering devices connected to the local network without requiring command-line tools.

## Goals
- One-click local network discovery
- Clear Windows-native graphical interface
- Show IP address, host name, MAC address, vendor hint and reachability
- Refresh, search, copy and export results
- Safe local-network operation only

Development happens on `dev/foundation`.

## Interface and reliability update (0.2.9)

Bundled color PNG icons, Arabic **عن النظام** and **عن المطور** tabs, company contact links,
protected device history, network-scoped observations and handled export errors.
See [release notes](docs/RELEASE-0.2.9.md) and [icon attribution](docs/ICONS.md).

An optional unsigned [Windows preview installer](docs/PREVIEW-INSTALLER.md) can be built with NSIS on Linux while Windows validation is unavailable.

Discovery, history and company-link regression tests run without Windows:

```text
dotnet test tests/NEXVARY.NetScan.Core.Tests -c Release
```

## Local security report analysis (0.2.8 development)

The **نتائج الأمان** tab imports existing Nuclei JSONL reports without executing
scans or templates. Correlation to the current LAN discovery snapshot is opt-in
and remains a candidate match. Reports and manual review decisions are stored
locally and independently of device history. See [usage, limits and scope](docs/RELEASE-0.2.8.md).

Analysis tests can run on .NET 8 without Windows:

```text
dotnet test tests/NEXVARY.NetScan.Analysis.Tests -c Release
```

WPF, startup and installer verification run on Windows through GitHub Actions.

