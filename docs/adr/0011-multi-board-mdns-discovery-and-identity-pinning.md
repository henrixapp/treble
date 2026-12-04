# Multi-Board mDNS Discovery and Identity-Pinned Reconnection

## Status
accepted

## Context
Multiple physical **Board Servers** and **Mock Boards** can now run on the same local network. Previously, `service/server.py` hardcoded `TrebleServer._grpc._tcp.local.`, causing mDNS instance collisions, and the Flutter app connected to the first responder whose name contained `"treble"` while persisting only host and port.

## Decision
- Each Board Server configures an explicit or hostname-derived display name (`TREBLE_BOARD_NAME`, defaulting to `TrebleServer (<hostname>)`) and continues advertising on `_grpc._tcp.local.` with `app=treble` in its mDNS TXT `properties` (the client accepts either `app=treble` or `"treble"` in the instance name for backward compatibility).
- The Flutter client persists the selected Board Server's mDNS identity alongside its host and port: auto-reconnect only silently reconnects to that same Board Server (updating its IP if DHCP changes it) and never silently switches to a different board mid-game.
- Cold-start discovery waits a short collection window (2.5s) when no saved board is reachable, auto-connecting when 1 board responds and prompting the user when 2+ boards respond; manual "Scan mDNS" always bypasses the saved IP and streams live discoveries into a Board Server picker.

## Considered Options
- **Dedicated `_treble._tcp.local.` service type**: Rejected to preserve compatibility with existing tools, docs, and deployed servers/mock boards already using `_grpc._tcp.local.`.
- **Host/IP-only persistence**: Rejected because a board rebooting with a new DHCP address or going offline while another board is active would fail to recover or silently connect to the wrong board.
