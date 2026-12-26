# Architecture & Operational Notes

## Hardware, Power & Memory Management (`wadeemuh`)
* **Host Platform:** Lenovo 500w Yoga Gen 4 (~6.81 GiB usable RAM, 127 GB NVMe SSD) running headless Ubuntu Server with sleep/suspend targets masked for 24/7 lid-closed operation.
* **Battery Conservation Mode (`tlp`):** Uses the `ideapad_laptop` ACPI driver (`STOP_CHARGE_THRESH_BAT0=1` in `/etc/tlp.conf`, `/sys/bus/platform/drivers/ideapad_acpi/VPC2004:00/conservation_mode = 1`) to cap battery charge around ~60% while continuously plugged in, preventing lithium-ion battery swelling and degradation.
* **Compressed RAM Swap (`zram`):** Configured via `systemd-zram-generator` (`/etc/systemd/zram-generator.conf`) with `zram-size = ram * 0.5` (~3.4 GiB) and `zstd` compression at priority `100` above a 4 GiB `/swap.img` disk fallback (priority `-1`), maximizing available memory for Docker workloads while minimizing SSD wear.

## Backup Strategy (Syncthing)
* **Topology:** Windows Workstation (`Send Only`) -> Ubuntu Server (`Receive Only`) over Tailscale.
* **Versioning:** Staggered File Versioning enabled on the server to protect against accidental deletions or file corruption.
* **Exclusions (`.stignore`):** Excludes OS-locked registry hives (`NTUSER.DAT*`, `ntuser.ini`), application caches (`AppData`, `.ollama`, `.conda`, `.jdks`, `.vscode`), cloud sync folders (`OneDrive`), and large installer binaries (`Downloads/*.exe`, `*.msi`, `*.iso`) to preserve SSD capacity.

## Out-of-Band Monitoring (Uptime Kuma + ntfy)
* Hosting Uptime Kuma on a separate converted Chromebook (`bloog`) rather than on the primary Lenovo server ensures alerts still fire if the primary compute node loses power, Wi-Fi, or hangs.
* Monitors host reachability over Tailscale along with HTTP endpoints for Dockge (`:5001`), Syncthing (`:8384`), and the Minecraft server (`:25565`), dispatching instant mobile push alerts via `ntfy`.
