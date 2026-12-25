# Linux Homelab Infrastructure

Architecture documentation, sanitized Docker Compose stacks, and hardening scripts for my two-node Linux homelab. Built on repurposed laptop hardware to host containerized services, automated cross-device backups, game servers, and out-of-band health monitoring with zero public port exposure.

## Hardware & Node Topology

| Node | Hardware | OS | Role & Running Services |
| :--- | :--- | :--- | :--- |
| **Primary Compute (`wadeemuh`)** | Lenovo 500w Yoga Gen 4 (Intel N100, 8 GB RAM, 128 GB SSD) | **Ubuntu Server 26.04.1 LTS** (Headless) | Runs core workloads via **Docker Compose**: **Dockge** (stack dashboard), **Syncthing** (automated Windows profile backups), **Minecraft Server**, and **Cloudflare Tunnel** (`wadeemu.me`). |
| **Monitor Node (`bloog`)** | HP Chromebook 14a (Converted via MrChromebox UEFI) | **Linux Mint XFCE** | Dedicated out-of-band monitoring node running **Uptime Kuma** over Tailscale with **ntfy** push alerts to mobile. |

## Network & Security Architecture

```mermaid
flowchart LR
    Client["Client Devices<br/>(Windows Laptop / Mobile)"]
    CF["Cloudflare Edge<br/>(wadeemu.me)"]
    TS["Tailscale Mesh VPN<br/>(WireGuard Encrypted Tunnel)"]

    subgraph Lenovo["Primary Server: Ubuntu Server (Headless)"]
        UFW1["UFW Firewall<br/>(Default Deny / tailscale0 Only)"]
        Dockge["Dockge<br/>(:5001)"]
        Syncthing["Syncthing<br/>(:8384)"]
        MC["Minecraft Server<br/>(:25565)"]
        CFD["Cloudflared Daemon<br/>(Outbound Tunnel)"]
    end

    subgraph Chromebook["Monitor Node: Linux Mint XFCE"]
        UFW2["UFW Firewall<br/>(tailscale0 Only)"]
        Kuma["Uptime Kuma<br/>(:3001)"]
    end

    Client -- "Encrypted VPN" --> TS
    TS --> UFW1
    TS --> UFW2
    UFW1 --> Dockge
    UFW1 --> Syncthing
    UFW1 --> MC
    CFD -- "Outbound-Only HTTPS" --> CF
    Kuma -- "Health Checks via Tailscale" --> UFW1
    Kuma -- "Push Alerts" --> Client
```

### Security & Reliability Controls
* **Zero-Trust Mesh Networking:** All administrative SSH sessions, web dashboards, Syncthing syncs, and Minecraft connections traverse **Tailscale** (`100.x.x.x` private mesh IPs). No router ports are forwarded.
* **Host-Level Firewall (`UFW`):** Configured with a strict `default deny incoming` policy, permitting traffic exclusively on the `tailscale0` virtual interface.
* **Outbound-Only Web Exposure:** Public web services (`wadeemu.me`) are routed via **Cloudflare Tunnel (`cloudflared`)**, eliminating inbound WAN port exposure.
* **Headless Laptop Hardening:** Masked `sleep.target`, `suspend.target`, `hibernate.target`, and `hybrid-sleep.target` in `systemd` so both nodes run continuously with their lids closed, alongside disabled Wi-Fi MAC randomization for static DHCP leases.
* **Staggered File Versioning:** Syncthing runs in `Send Only` mode from the Windows workstation to the Ubuntu Server with Staggered File Versioning and strict exclusion filters (`.stignore`) for build artifacts, caches, and locked OS files.

## Repository Structure
* `stacks/` — Sanitized Docker Compose definitions managed via Dockge (`dockge`, `syncthing`, `minecraft`, `uptime-kuma`)
* `scripts/server-hardening.sh` — Reproducible Ubuntu Server setup script (UFW rules, systemd sleep masking, SSH hardening, and scheduled `tar` volume backups)
* `docs/architecture.md` — Detailed notes on backup exclusions, monitoring checks, and node recovery
