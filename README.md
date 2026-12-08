# Home Network Sentinel (`network_security`)

[![Flutter](https://img.shields.io/badge/Flutter-3.44+-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Serverpod](https://img.shields.io/badge/Serverpod-4.1.2-00B4D8?logo=dart&logoColor=white)](https://serverpod.dev)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Persistence-336791?logo=postgresql&logoColor=white)](https://www.postgresql.org)
[![A2A + A2UI](https://img.shields.io/badge/AI_Copilot-A2A_v1.0_%2B_A2UI_v1.0-6366F1)](#ai-security-copilot-a2a--a2ui)
[![Serverpod Cloud](https://img.shields.io/badge/Live_Demo-gdg--munster--demo.serverpod.space-10B981?logo=googlechrome&logoColor=white)](https://gdg-munster-demo.serverpod.space/)
[![freeCodeCamp](https://img.shields.io/badge/Tutorial-freeCodeCamp-0A0A23?logo=freecodecamp&logoColor=white)](https://www.freecodecamp.org/news/how-to-build-an-agentic-home-network-security-system)
[![Open Source](https://img.shields.io/badge/Open_Source-PRs_Welcome-EC4899)](#contributing--collaboration)

> **Live Demo**: Try **Home Network Sentinel** right now in your browser at **[gdg-munster-demo.serverpod.space](https://gdg-munster-demo.serverpod.space/)** (hosted on Serverpod Cloud).
>
> **Companion Tutorial**: This repository is the full source code for the freeCodeCamp hands-on guide — **[How to Build an Agentic Home Network Security System with A2A, A2UI, Flutter, Serverpod 4 and Antigravity](https://www.freecodecamp.org/news/how-to-build-an-agentic-home-network-security-system)**.

![How to Build an Agentic Home Network Security System — freeCodeCamp tutorial banner](screenshot/Screenshot%202026-12-08%20at%2023.24.04.png)

**Home Network Sentinel** (`network_security`) is an open-source, full-stack home Wi-Fi and Bluetooth security monitor created by **Anna Muzykina** and built with **Flutter**, **Serverpod**, **PostgreSQL**, and **Google Genkit**. It pairs a refractive **Liquid Glass + Asymmetric Bento Grid** interface with dual-band local device discovery, per-user PostgreSQL persistence, one-swipe device quarantine, and a streaming multi-agent **AI Security Copilot**.

---

## Table of Contents

- [Overview](#overview)
- [Key Features](#key-features)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [AI Security Copilot (A2A + A2UI)](#ai-security-copilot-a2a--a2ui)
- [Data Models & API Endpoints](#data-models--api-endpoints)
- [Getting Started](#getting-started)
- [Configuration & Permissions](#configuration--permissions)
- [Testing & Quality Checks](#testing--quality-checks)
- [Contributing & Collaboration](#contributing--collaboration)
- [Author & License](#author--license)

---

## Overview

Modern apartments are filled with phones, laptops, smart TVs, cameras, wearables, and IoT appliances—many using randomized private MAC addresses alongside devices that quietly expose insecure local ports (such as unencrypted RTSP `554` or Telnet `23`).

**Home Network Sentinel** gives homeowners a clear, real-time picture of every device in their home without false-positive noise:

1. **Discover** real Wi-Fi LAN and Bluetooth/BLE devices directly from the native desktop app or local Serverpod host—or explore immediately in the browser using the built-in 8-device **Demo Lab**.
2. **Audit** your network with a two-stage AI agent pipeline that separates harmless household devices (like rotating Apple Private Wi-Fi MACs) from genuine exposed-port or close-range BLE risks.
3. **Quarantine** suspicious devices with a tap, swipe, or human-in-the-loop AI confirmation—persisted per signed-in user in PostgreSQL.

---

## Key Features

- **Liquid Glass Asymmetric Bento UI**: Optical `BackdropFilter` blur cards, specular top-edge highlights, monospaced technical readouts, and an in-app **`LIGHT` / `DARK`** header toggle switching instantly between **Dark Void Glass** and **Pearl-Light Glass**.
- **6GHz Spatial Sonar Radar**: Interactive radar tile (tap, pull-to-refresh, or rescan) that sweeps your apartment mesh and stagger-animates discovered Wi-Fi and Bluetooth/BLE nodes across responsive mobile, tablet, and desktop layouts.
- **Hybrid Native Scanner + Serverpod Cloud Sync**:
  - **Native Desktop (`macOS` / `Windows` / `Linux`)**: Uses conditional `dart:io` imports (`client_mesh_scanner.dart`) to discover local Wi-Fi ARP hosts, open TCP ports, latency, and paired Bluetooth peripherals, then syncs them to PostgreSQL via `syncClientDiscoveredMesh`.
  - **Web & Serverpod Cloud**: Safely compiles a no-op web stub in the browser and serves your synced `live` home mesh from PostgreSQL when available—or falls back cleanly to the 8-device **Demo Lab** dataset.
- **One-Swipe Quarantine & Incident Tracking**: Isolate or restore any device and track live security alerts (`critical`, `warning`, `info`) in an expandable top Bento slot, with quarantine state preserved across subsequent rescans.
- **Multi-User Isolation**: Powered by `serverpod_auth_idp` so every signed-in operator manages their own isolated set of apartment devices, security incidents, and AI audit tasks.

---

## Architecture

```mermaid
flowchart LR
    subgraph Client["Flutter App (network_security_flutter)"]
        UI["Liquid Glass Bento UI\n(Light / Dark Theme)"]
        Scanner["ClientMeshScanner\n(Native Wi-Fi + BT / Web Stub)"]
        A2UIRenderer["A2UI v1.0 Surface\n(AI Copilot Slot)"]
    end

    subgraph Backend["Serverpod Server (network_security_server)"]
        NetEP["NetworkEndpoint\n(Live Sync, Demo Lab, Quarantine)"]
        AgentEP["AgentEndpoint\n(A2A v1.0 Orchestrator)"]
        Triage["SnifferTriageAgent\n(Fast Wi-Fi/BLE Triage)"]
        Threat["ThreatAnalysisAgent\n(Deep Risk + Auth Gate)"]
    end

    DB[("PostgreSQL\n(Devices, Incidents, A2A Tasks)")]

    Scanner -- "syncClientDiscoveredMesh()" --> NetEP
    UI -- "RPC (network_security_client)" --> NetEP
    A2UIRenderer <-- "streamAiCopilotSurface() (A2UI JSON)" --> NetEP
    A2UIRenderer -- "resolveAuthRequiredTask()" --> AgentEP
    AgentEP --> Triage --> Threat
    NetEP <--> DB
    Triage <--> DB
    Threat <--> DB
```

---

## Project Structure

This repository is organized as a Dart & Flutter workspace with three packages:

```text
network_security/
├── network_security_flutter/     # Cross-platform Flutter frontend (Web, macOS, Windows, Linux, Mobile)
│   ├── lib/
│   │   ├── a2ui/                 # Custom A2UI v1.0 component catalog for AI Copilot cards
│   │   ├── screens/              # HomeNetworkMonitorScreen (Asymmetric Bento Grid + Header Controls)
│   │   ├── services/             # Conditional-import native Wi-Fi & Bluetooth mesh scanner
│   │   ├── theme/                # Dark Void Glass & Pearl-Light Glass design tokens
│   │   └── widgets/              # Radar, Device, Security Alerts, and AI Copilot Bento tiles
│   └── macos/Runner/             # macOS Local Network & Bluetooth entitlements + usage descriptions
├── network_security_server/      # Serverpod backend, AI agents, and PostgreSQL ORM
│   ├── config/                   # Development, staging, production, and test configurations
│   ├── lib/src/
│   │   ├── agents/               # A2A v1.0 orchestrator, SnifferTriageAgent, ThreatAnalysisAgent
│   │   ├── endpoints/            # NetworkEndpoint & AgentEndpoint RPCs + A2UI streaming
│   │   ├── models/               # Serverpod .spy.yaml data models
│   │   └── services/             # Host LAN & CoreBluetooth/Classic Bluetooth scanners
│   ├── migrations/               # PostgreSQL schema migrations
│   └── test/integration/         # Serverpod integration tests
└── network_security_client/      # Generated type-safe Dart RPC client shared with Flutter
```

Package-specific guides:
- **Server Package**: [network_security_server/README.md](network_security_server/README.md)
- **Flutter App**: [network_security_flutter/README.md](network_security_flutter/README.md)
- **Generated Client**: [network_security_client/README.md](network_security_client/README.md)

---

## AI Security Copilot (A2A + A2UI)

Clicking **AI COPILOT** runs a two-stage **Agent-to-Agent (A2A v1.0)** pipeline on the backend while streaming **Agent-to-UI (A2UI v1.0)** components into the expandable Bento slot:

1. **Stage 1 — `SnifferTriageAgent`**: Rapidly screens all `NetworkDevice` rows in PostgreSQL, recognizing benign household behaviors (such as Apple Continuity BLE `0x004C` or randomized iOS/Android MACs) and flagging suspicious nodes.
2. **Stage 2 — `ThreatAnalysisAgent`**: Deep-analyzes flagged devices, records verified `SecurityIncident` entries, and pauses in **`TASK_STATE_AUTH_REQUIRED`** whenever isolating a device requires human approval—rendering interactive **Approve Quarantine / Dismiss** controls directly in the UI.
3. **Graceful Offline Fallback**: When no `GEMINI_API_KEY` is configured, both agents automatically fall back to deterministic rule-based analysis so the full A2A/A2UI workflow always functions out of the box.

---

## Data Models & API Endpoints

### Core PostgreSQL Tables

| Model (`table`) | Purpose |
| :--- | :--- |
| `NetworkDevice` (`network_device`) | Per-user Wi-Fi, Bluetooth, and BLE device telemetry, open ports summary, threat score, and quarantine status (`live` and `demo` modes). |
| `SecurityIncident` (`security_incident`) | Active and resolved network security alerts with severity (`critical`, `warning`, `info`) and remediation guidance. |
| `A2aTask` (`a2a_task`) | Persisted A2A v1.0 agent task states (`SUBMITTED`, `WORKING`, `AUTH_REQUIRED`, `COMPLETED`), JSON artifacts, and operator quarantine approvals. |

### Primary Serverpod Endpoints

| Endpoint & Method | Description |
| :--- | :--- |
| `network.getDashboardStatus({mode})` | Loads the current device & incident snapshot from PostgreSQL (auto-resolving `live` vs. `demo`). |
| `network.scanApartment({mode})` | Triggers a dual-band scan locally, serves synced home devices on Cloud, or refreshes the 8-device Demo Lab. |
| `network.syncClientDiscoveredMesh(...)` | Upserts Wi-Fi & Bluetooth devices discovered by a native Flutter client into PostgreSQL while preserving quarantine state. |
| `network.toggleQuarantine(deviceId, quarantine)` | Isolates or restores a device and updates linked security incidents in PostgreSQL. |
| `network.resolveIncident(incidentId)` | Marks an active security alert as resolved. |
| `network.streamAiCopilotSurface({mode})` | Streams progressive A2UI v1.0 JSON updates (`createSurface`, `updateComponents`) during an AI audit. |
| `agent.runSecurityPipeline({mode})` | Executes the full A2A v1.0 triage-to-threat pipeline and returns `AgentCard` manifests, tasks, and artifacts. |
| `agent.resolveAuthRequiredTask(taskId, approve)` | Completes a human-in-the-loop quarantine approval or dismissal. |

---

## Getting Started

### 1. Clone the Repository

If you just want to try or experiment with the project locally (no fork required):

```bash
git clone https://github.com/Anna-Myzukina/network_security.git
cd network_security
```

### 2. Run the App

#### Option A: Serverpod App Studio (Recommended)

1. Open the cloned **`network_security`** folder in **Serverpod App Studio**.
2. App Studio automatically installs dependencies, starts PostgreSQL, launches the Serverpod backend, and opens the live Flutter preview side by side.
3. Use the preview toolbar to switch between phone and desktop viewports, view live server logs (**Logs → Show Logs**), or click **Hot Restart** (⚡) after changes.

#### Option B: Command Line

**Prerequisites**: Flutter `^3.44.4`, Dart `^3.12.2`, and the Serverpod CLI (`4.1.2`).

```bash
# Install workspace dependencies
dart pub get

# Start the Serverpod development runner (database, server, codegen, and web app)
cd network_security_server
serverpod start
```

---

## Configuration & Permissions

- **AI Copilot (Optional Gemini Key)**: Set `GEMINI_API_KEY` in your environment or Serverpod passwords configuration to enable live Gemini Genkit reasoning (`SnifferTriageAgent` & `ThreatAnalysisAgent`). Without a key, deterministic security heuristics run automatically.
- **macOS Native Discovery**: `network_security_flutter/macos/Runner/` includes `NSLocalNetworkUsageDescription`, `NSBluetoothAlwaysUsageDescription`, and network/Bluetooth entitlements so the native macOS app can inspect your home router subnet and paired Bluetooth accessories.
- **Serverpod Cloud Deployment**: Configured in `network_security_server/scloud.yaml` to run code generation and build the Flutter web bundle automatically during pre-deploy.

---

## Testing & Quality Checks

Run static analysis across the workspace and execute the Serverpod integration test suite:

```bash
# Analyze all packages in the workspace
dart analyze

# Run backend & PostgreSQL integration tests
cd network_security_server
dart test
```

---

## Contributing & Collaboration

This is an **open-source project** and is **open to collaborators**! Contributions, feature ideas, bug reports, security heuristics, and UI enhancements are warmly welcome.

1. Fork the repository and create a feature branch (`git checkout -b feat/your-feature`).
2. Make your changes and verify everything passes (`dart analyze` and server tests).
3. Open a Pull Request describing what you built or improved—or open an Issue if you'd like to collaborate on new ideas first.

---

## Author & License

- **Author**: **Anna Muzykina**
- **License**: Open Source — free to use, study, modify, and contribute to.

