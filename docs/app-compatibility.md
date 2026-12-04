# Application compatibility on PlainNix

PlainNix is Debian-based, so Linux applications can run directly when builds are available for the machine's CPU architecture and Debian release. Run the optional installer from the repository root:

```bash
sudo ./scripts/install-apps.sh --vscode --minecraft
```

Options can be selected independently:

- `--vscode` installs Microsoft's native Linux build of Visual Studio Code from Microsoft's signed APT repository.
- `--minecraft` installs Prism Launcher from Flathub. Prism Launcher is a third-party launcher for Minecraft: Java Edition; sign in with an account that owns the game. It is not Mojang's official launcher and does not provide a game license.
- `--windows-compat` installs Wine and Winetricks from the system's configured Debian/Ubuntu repositories. Wine can run some Windows programs, but compatibility is application-specific; it is not a full Windows environment. Some games work better with Steam's Proton, which must be installed and configured separately. Do not expect every Windows-only app, driver, DRM component, or game to work.

## macOS applications

This Debian system cannot natively run macOS `.app` bundles or Apple-silicon/Intel macOS binaries. Wine and Proton do not provide macOS compatibility. Use a Linux build or web version where available, or run the application on supported Apple hardware. PlainNix does not attempt to bypass Apple's licensing or platform protections.

## IronKey and other encrypted USB drives

“IronKey” covers multiple device models and generations. Linux unlock and management support depends on the exact model and its firmware; some models require vendor software that is only provided for Windows or macOS. This project cannot safely promise universal IronKey compatibility or unlock a device using generic packages. Check the drive's model-specific manufacturer documentation before installing anything, and keep a backup of important data. Never format or initialize a drive as a troubleshooting step unless you intend to erase it.

## Safety and scope

The installer requires root because it adds the official Microsoft APT signing key and repository for VS Code, installs Flatpak apps system-wide, or installs system packages. Review the script before running it. It does not modify the existing PlainNix bootstrap, configure Windows/macOS virtualization, or change APT repository components automatically.
