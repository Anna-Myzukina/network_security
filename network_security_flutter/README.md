# Home Network Sentinel — Flutter App (`network_security_flutter`)

Frontend application for **Home Network Sentinel** (`network_security`), featuring a **2026 Liquid Glass + Asymmetric Bento Grid** design across Web and native desktop/mobile targets.

> **Live Demo**: [gdg-munster-demo.serverpod.space](https://gdg-munster-demo.serverpod.space/) • For full architecture, API endpoints, and setup instructions, see the root [README.md](../README.md).

---

## Highlights

- **Adaptive Dark Void & Pearl-Light Glass**: Live `ValueNotifier<ThemeMode>` (`appThemeModeNotifier` in `lib/main.dart`) paired with a **`LIGHT` / `DARK`** toggle button in the top navigation bar.
- **Interactive Bento Dashboard (`HomeNetworkMonitorScreen`)**:
  - **Expandable Security Alerts Slot**: View and resolve active network alerts or quarantine flagged devices in one tap.
  - **Streaming AI Copilot Slot**: Renders real-time **A2UI v1.0** surfaces streamed from the Serverpod backend with human-in-the-loop quarantine approval buttons.
  - **6GHz Spatial Sonar Radar & Device Tiles**: Responsive 1-, 2-, and 3-column asymmetric mosaic with pull/tap-to-scan and swipe/tap-to-quarantine controls.
- **Cross-Platform Home Mesh Scanner (`lib/services/client_mesh_scanner.dart`)**:
  - **Web**: Compiles a safe no-op stub (`client_mesh_scanner_stub.dart`).
  - **Native (`macOS`, `Windows`, `Linux`)**: Discovers real home Wi-Fi hosts and paired Bluetooth devices (`client_mesh_scanner_io.dart`) and syncs them to PostgreSQL via `client.network.syncClientDiscoveredMesh(...)`.

---

## Running

Open the root `network_security` project in **Serverpod App Studio** to preview the app live alongside the backend, or see the root [README.md](../README.md#getting-started) for full instructions.

---

## Author & Collaboration

Created by **Anna Muzykina** • **Open Source** & **open to collaborators** ([Contributing Guide](../README.md#contributing--collaboration)).

