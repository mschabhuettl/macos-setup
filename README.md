# macos-setup

Settings for the macOS that stays next to Asahi Linux on my Mac. macOS is only
there for firmware updates, so it should stay small and quiet.

```sh
curl --proto '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/mschabhuettl/macos-setup/main/macos-setup.sh | sudo bash
```

What it does, in this order:

1. Turns Spotlight indexing off on all volumes and removes the index.
2. Turns the automatic download and installation of updates off.
3. Removes downloaded macOS installers from `/Applications`.
4. Deletes the local snapshots. Time Machine itself is not touched: macOS
   allows that only with Full Disk Access, and it is off unless set up.
5. Turns the hibernation file off and removes it. What is open in macOS is then
   lost when the battery runs empty during sleep.
6. Erases the system logs.
7. Empties `~/Library/Caches` of the user who started it. Folders that macOS
   protects stay and are listed.
8. Sets host name, local host name and computer name to `MBA-Matthias`.
9. Flushes the DNS cache.

It prints the free space before and after. Every error stops the run, and it
can be started again.

This is my own configuration, not a general tool. The name is set in the first
lines of the script.

## Undo

- Spotlight: `sudo mdutil -a -i on`
- Updates: System Settings, General, Software Update, Automatic Updates
- Hibernation file: `sudo pmset -a hibernatemode 3`

A macOS update can reset these settings. Then run the script again.
