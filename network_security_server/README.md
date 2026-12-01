# Home Network Sentinel — Serverpod Backend (`network_security_server`)

[![Serverpod](https://img.shields.io/badge/Serverpod-4.1.2-00B4D8?logo=dart&logoColor=white)](https://serverpod.dev)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-ORM-336791?logo=postgresql&logoColor=white)](https://www.postgresql.org)
[![Genkit](https://img.shields.io/badge/Google_Genkit-A2A_v1.0-6366F1)](#multi-agent-security-pipeline)
[![Live Demo](https://img.shields.io/badge/Live_Demo-Serverpod_Cloud-10B981)](https://gdg-munster-demo.serverpod.space/)
[![Open Source](https://img.shields.io/badge/Open_Source-Collaborators_Welcome-EC4899)](../README.md#contributing--collaboration)

Backend server for **Home Network Sentinel** (`network_security`)—powering dual-band Wi-Fi + Bluetooth/BLE telemetry persistence, per-user authentication, device quarantine policies, **Serverpod Cloud** synchronization, and the **A2A v1.0 / A2UI v1.0** AI Security Copilot.

> Looking for the full workspace overview and architecture diagram? See the root [README.md](../README.md).

---

## Responsibilities

- **Dual-Band Discovery & Cloud Sync (`NetworkEndpoint`)**:
  - Scans local Wi-Fi subnets (`LanScannerService`) and Classic/CoreBluetooth BLE nodes (`BluetoothScannerService`) during local development.
  - Exposes `syncClientDiscoveredMesh` so native Flutter clients (`macOS`, `Windows`, `Linux`) can sync real home devices directly into PostgreSQL on **Serverpod Cloud** while preserving quarantine state.
  - Automatically serves synced `live` home devices in production (`runMode != development`), or falls back cleanly to an 8-device **Demo Lab** dataset without scanning the isolated cloud container.
- **Multi-Agent Security Pipeline (`AgentEndpoint` + `lib/src/agents/`)**:
  - **`SnifferTriageAgent`**: Screens PostgreSQL `NetworkDevice` rows, filtering benign household devices (such as rotating private MACs and Apple Continuity BLE) from suspicious nodes.
  - **`ThreatAnalysisAgent`**: Evaluates delegated threats, persists `SecurityIncident` alerts, and pauses tasks in `TASK_STATE_AUTH_REQUIRED` for human-in-the-loop quarantine confirmation.
  - **A2UI v1.0 Streaming**: `streamAiCopilotSurface` streams progressive UI component trees (`SentinelStatusBanner`, `ThreatQuarantineCard`, `DeviceIdentityInsightCard`, `AllClearShieldCard`) to the Flutter client.
- **Multi-User Authentication**: Configured in `lib/server.dart` with `serverpod_auth_idp_server` so every signed-in operator's devices, incidents, and AI tasks are isolated by `ownerUserId`.

---

## Directory Layout

```text
network_security_server/
├── config/                 # Environment configs (development, staging, production, test)
├── lib/
│   ├── server.dart         # Serverpod bootstrap, Relic web server, and Auth IDP setup
│   └── src/
│       ├── agents/         # A2A v1.0 orchestrator, SnifferTriageAgent, ThreatAnalysisAgent
│       ├── auth/           # Email IDP endpoint wiring
│       ├── endpoints/      # NetworkEndpoint & AgentEndpoint RPCs
│       ├── models/         # .spy.yaml schema definitions (NetworkDevice, SecurityIncident, A2aTask)
│       └── services/       # Local LAN ARP/TCP scanner & Bluetooth/BLE scanner
├── migrations/             # Versioned PostgreSQL database migrations
├── scloud.yaml             # Serverpod Cloud deployment & Flutter web build hooks
└── test/integration/       # Integration tests for endpoints, Cloud sync, and A2A pipeline
```

---

## Running Locally

### In Serverpod App Studio

Open the root `network_security` workspace in **Serverpod App Studio**—it starts the database, server, and Flutter preview automatically. Use **Logs → Show Logs** to inspect server activity and **Server → Create/Apply Migrations** (`⌘M` / `Ctrl+M`) after model updates.

### Via CLI

```bash
cd network_security_server
serverpod start
```

Optional environment variable for live Gemini Genkit reasoning (falls back to deterministic analysis if omitted):

```bash
export GEMINI_API_KEY="your-api-key"
```

---

## Code Generation & Testing

```bash
# Regenerate protocol models and client bindings (automatic while runner is active)
serverpod generate

# Run static analysis and integration tests
dart analyze
dart test
```

---

## Author & Collaboration

Created by **Anna Muzykina**. This project is **open source** and **open to collaborators**—pull requests, issue reports, and new ideas are welcome! See [Contributing & Collaboration](../README.md#contributing--collaboration) in the root README for details.

