# Windows preview installer

`installer/NEXVARY-NetScan-preview.nsi` provides an optional native NSIS build when a Windows build host is unavailable. The existing Inno Setup script and Windows verification workflow remain the production path.

## Build

With .NET 8 and NSIS 3.11 installed, run from the repository root:

```sh
dotnet publish src/NEXVARY.NetScan/NEXVARY.NetScan.csproj -c Release -r win-x64 --self-contained true -p:EnableWindowsTargeting=true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -o artifacts/publish
mkdir -p artifacts/installer
makensis installer/NEXVARY-NetScan-preview.nsi
```

The installer embeds only the published application EXE. It installs for the current user, requires Windows x64 build 17763 or newer, creates a Start menu entry and an uninstaller, and leaves application history/security results intact on uninstall. It does not silently remove or overwrite an existing Inno Setup installation: remove the previous installation through Windows Apps before using this preview. Close NetScan before installing or uninstalling.

## Verification limits

The preview is unsigned. Compilation and extraction of the payload can be checked on Linux, but these checks do not validate installed Windows startup, WPF rendering, shortcuts, upgrade/uninstall behavior, or physical LAN discovery. The welcome screen clearly identifies this build as a preview. Do not label it as a verified production release until Windows acceptance checks execute successfully.
