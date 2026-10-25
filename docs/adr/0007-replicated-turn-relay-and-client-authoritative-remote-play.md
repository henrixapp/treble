# Replicated Turn Relay & Client-Authoritative Remote Play Architecture

## Context & Decision
In ADR 0005, the Go game server (`game_server/`) implemented server-authoritative game logic for X01 and Cricket (`engine/x01.go`, `engine/cricket.go`). However, hardcoding game rules into the Go server created substantial maintenance friction: introducing new game modes (e.g. Half-It, Checkout Practice, Around the Clock) required re-implementing rules in both the Dart companion app (`flutter/lib/engines/`) and the Go backend, as well as modifying the protobuf schemas.

To decouple remote multiplayer play from server-side game logic and allow arbitrary game modes to be created purely in Flutter without server code or protobuf changes, we decided to transition `game_server` from a server-authoritative engine to a **Replicated Turn Relay and Match Statistics Recorder**.

Under this architecture:
1. **Rule-Agnostic Game Configuration**: `proto/remote_game.proto` replaces mode-specific configuration messages with a generic `GameConfig` containing a `game_mode` identifier string (e.g., `"x01"`, `"cricket"`, `"half_it"`), `ruleset_version`, and a JSON-serialized `settings_json` payload.
2. **Replicated Deterministic Engines & State Hashing**: Each Flutter client runs the match locally via its native `GameLogicEngine`. Every committed turn transmits the darts thrown alongside a deterministic cryptographic `state_hash`. Peers verify this hash to confirm lockstep synchronization.
3. **Recovery & Disconnect Resynchronization**: The game server records an append-only log of committed turns in a `TurnRecord` table. Reconnecting clients replay this log to reconstruct state. If a state hash mismatch occurs between clients, the match Host acts as the tie-breaker and broadcasts a state recovery snapshot.
4. **Granular Turn Logging & Final Stats Summary**: The game server stores every committed turn with physical throw coordinates. Upon match conclusion, the Host submits a final `MatchStatsSummary` (averages, checkouts, MPR, and milestones), updating aggregate `PlayerStats` without requiring the server to evaluate mode-specific scoring rules.
5. **Local Drift Database & UI Remote Badge**: The Flutter local Drift database table `DMtchs` adds `isRemote` and `remoteMatchId` columns. The match overview (`RecentMatchesList`) renders a distinct **REMOTE** badge with a network/globe icon for all remote matches.

## Status
Accepted (supersedes the server-authoritative engine decisions in ADR 0005).

## Considered Options
- **Host-Authoritative Client Only**: The host acts as the single game engine and non-hosts await turn confirmation. Rejected in favor of replicated engines with state hashing because local engine execution provides zero-latency interactive scoring feedback to the throwing player, with the host acting solely as a fallback tie-breaker.
- **Server-Authoritative Game Logic (ADR 0005)**: Rejected due to duplicate engineering overhead whenever adding new game modes and coupling protobuf schema to game types.
- **Pure Server Stats Calculation from Raw Throws**: Rejected because calculating stats like checkout percentages or cricket MPR requires game-rule knowledge on the server, violating the rule-agnostic boundary.

## Consequences
- `game_server` is completely decoupled from game rules and no longer requires updates when adding new game modes.
- `proto/remote_game.proto` is updated with generic `GameConfig`, `TurnCommit`, `TurnBroadcast`, and `FinishMatch` messages.
- `game_server` GORM models add `TurnRecord` and update `MatchRecord` to persist turns and final stats.
- Flutter's `RemoteMatchBloc` coordinates local engine execution, turns commitment, state hash generation, event log replay, and host recovery tie-breaking.
- Flutter's local database and `RecentMatchesList` reflect whether a match was a Remote Match.
