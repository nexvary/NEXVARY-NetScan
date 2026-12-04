# NEXVARY NetScan 0.2.9

- Replace hand-built XAML icon drawings with bundled Icons8 Fluency PNG images. All icons work offline; attribution is available in About System.
- Add Arabic About System and About Developer tabs, readable feature descriptions and limitations, return navigation, company seal, website, Info@nexvary.com, Facebook, YouTube, X, and GitHub links.
- Keep external navigation restricted to the explicit company and attribution destinations.
- Protect corrupt or oversized device history against silent replacement, without blocking discovery or application startup.
- Scope new device-history records by adapter, subnet, gateway address and observed gateway MAC. Previous history remains separate. Without a usable gateway fingerprint, each scan stays separate rather than guessing network continuity. A fingerprint is observational, not cryptographic network identity.
- Catch CSV write failures, preserve cancellation through Ping and DNS operations, and bound concurrent hostname resolution.
- Extend Windows installed-startup verification to decode bundled image icons, render both About pages at normal and minimum window sizes, and exercise their return buttons.
- Add regression tests for history corruption, network separation, first-seen preservation and allowed navigation.

No integrated Nuclei runner or active vulnerability scanning is added. Real LAN coverage and adapter selection still require physical Windows testing. This update does not change the documented /24 sweep cap on large subnets.

## Windows installer

The x64 installer uses NSIS and installs for the current user. Close NetScan before upgrading. The installer migrates a registered per-user Inno Setup installation in the same folder. For a machine-wide or unregistered installation, remove the old application in Windows Apps before proceeding. Device history and saved security results remain in the user's local application data.
