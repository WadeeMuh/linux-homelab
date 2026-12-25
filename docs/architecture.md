# Architecture & Operational Notes

## Backup Strategy (Syncthing)
* **Topology:** Windows Workstation (`Send Only`) -> Ubuntu Server (`Receive Only`) over Tailscale.
* **Versioning:** Staggered File Versioning enabled on the server to protect against accidental deletions or file corruption.
* **Exclusions (`.stignore`):** Excludes OS-locked registry hives (`NTUSER.DAT*`, `ntuser.ini`), application caches (`AppData`, `.ollama`, `.conda`, `.jdks`, `.vscode`), cloud sync folders (`OneDrive`), and large installer binaries (`Downloads/*.exe`, `*.msi`, `*.iso`) to preserve SSD capacity.

## Out-of-Band Monitoring (Uptime Kuma + ntfy)
* Hosting Uptime Kuma on a separate converted Chromebook (`bloog`) rather than on the primary Lenovo server ensures alerts still fire if the primary compute node loses power, Wi-Fi, or hangs.
* Monitors host reachability over Tailscale along with HTTP endpoints for Dockge (`:5001`) and Syncthing (`:8384`), dispatching instant mobile push alerts via `ntfy`.
