# Validation — 2026-11-13

## Executed locally

- .NET SDK 8.0.428 on Linux.
- Application compilation with EnableWindowsTargeting=true: successful, zero warnings and zero errors.
- Analysis test suite: 25 passed, zero failed.
- Core-service test suite: 44 passed, zero failed. Links the actual production model and service files; does not invoke native discovery or WPF.
- Windows test assembly compiled with BuildProjectReferences=false after separately building the application; execution requires Windows.
- All referenced icon PNGs exist, and MainWindow XAML is well formed. Downloaded icon sheet visually inspected.

## Not verified on Windows

GitHub Actions run 43447339086 stopped before any step executed; runner_id was 0 and the job had no logs. The single retry also stopped with zero steps and no assigned runner. The available API did not provide a specific cause, so billing, runner availability, and code failures must not be inferred from this outcome.

Installed-startup rendering, the About pages, return buttons, installer repair/uninstall, and physical LAN discovery remain unverified for this revision. The workflow includes these checks but they must actually execute before claiming success. No new installer has been published as a verified release.
