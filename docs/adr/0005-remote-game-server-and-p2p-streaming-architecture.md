# Remote Game Server & P2P Streaming Architecture

## Context & Decision
To enable remote multiplayer matches between Flutter companion apps across distinct physical locations, we decided to implement a dedicated Go game server (`game_server/`) providing server-authoritative game logic (501, Cricket), player authentication (extensible to Google and Apple federated logins), and persistent statistics via GORM (SQLite with pure Go for self-contained execution, switchable to PostgreSQL). Live match synchronization, uncommitted throw staging, and WebRTC signaling are coordinated over bidirectional gRPC streaming using a distinct protobuf definition (`proto/remote_game.proto`), preserving `service.proto` as the single source of truth for local board hardware. High-bandwidth video (Player Stream and Board Stream from the Raspberry Pi) and Hit Zoom Snapshots are transmitted directly peer-to-peer over a dual-track WebRTC Peer Session bridged by the local Flutter companion app.

## Status
Accepted

## Considered Options
- **Monolithic / Single-Proto Server**: Rejected because coupling remote game coordination, user accounts, and WebRTC signaling into the local Raspberry Pi vision service (`service/service.proto`) introduces unnecessary cloud/network exposure to edge hardware and violates separation of concerns.
- **Server-Side Video SFU / Media Relay**: Rejected because routing multiple continuous HD video feeds through the central game server incurs significant bandwidth, cloud hosting costs, and latency compared to a direct P2P WebRTC mesh for 1v1 and small-group matches.
- **Direct WebRTC on the Raspberry Pi**: Rejected because managing NAT traversal, STUN/TURN, ICE candidate gathering, and multi-peer signaling directly inside the Raspberry Pi vision process complicates edge deployment, whereas the local Flutter companion app already maintains a local gRPC link to the Pi and can aggregate the local board camera alongside its own front-facing camera.
- **Client-Authoritative Game Logic**: Rejected because relying on client scoring invites split-brain desynchronization and cheating; a server-authoritative engine in Go ensures deterministic validation while still broadcasting live throw staging before turn finalization.
- **Direct Database Coupling**: Rejected raw SQL or SQLite-only drivers in favor of GORM to allow frictionless migration from embedded SQLite to hosted PostgreSQL in production without modifying business queries.

## Consequences
- A new, lightweight protobuf definition (`proto/remote_game.proto`) is established for the game server, leaving `service/service.proto` intact as the single source of truth for board computer vision.
- The Go game server in `game_server/` implements the authoritative rules engine for X01 and dynamic Cricket (custom targets and configurable `needed_to_open` hit thresholds), match lobby management with 6-character Match Codes supporting 2–8 players, live bidirectional lobby streaming via `WatchLobby`, host-controlled launch, same-lobby rematches, and a 60-second disconnect Grace Window with full `MatchSnapshot` recovery.
- Live statistical aggregations (3-dart average, first 9 average, checkout percentage, scoring milestones 60+/80+/100+/140+/180, and all coordinate-recorded throws for heatmaps) are continuously computed server-side and distributed in player snapshots.
- The Flutter companion app guards remote routes with authentication verification, integrates multi-peer WebRTC mesh streaming, unifies local Dart detection and turn input (`TurnDialogSelect`), auto-commits turns upon dart retrieval (`OVERMOTION_DETECTED`), and provides an interactive in-match statistics sheet and post-match rematch workflows.
- The Raspberry Pi board server exposes continuous video streaming and event-driven Hit Zoom Snapshots over local LAN to the companion Flutter app.

