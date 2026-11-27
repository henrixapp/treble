# Hybrid Match Statistics Persistence in DMatchStatistics

Status: accepted

## Context

`DMatchStatistics` in Drift (`schemaVersion = 7`) was originally designed exclusively for X01 (`ClassicalGameEngine`), storing typed columns for `average`, `firstNineAverage`, `checkoutPercentage`, `plus60`–`plus180`, `legStart`, `inType`, and `outType`. As additional game modes (Cricket, Checkout Practice, Half-It, and future modes) are added, each mode produces different metrics (such as Marks Per Turn, Hit Accuracy %, and High-Mark Turns in Cricket) and different mode settings (such as `neededToOpen` and `targets`).

## Decision

Keep the existing typed X01 columns on `DMatchStatistics` for backward compatibility and add two JSON-encoded TEXT columns in Drift `schemaVersion = 8`: `extraStats` (key-value metrics map) and `modeConfig` (mode-specific configuration map). Each `GameLogicEngine` declares its metrics via `StatDescriptor`s and constructs its `DMatchStatisticsCompanion` directly, while `GameStatRegistry` provides descriptor lookup by `gameType` for historical match and career analytics.

## Considered Options

- **Normalized key-value table (`DMatchStatisticEntries`)**: Clean relational design, but requires migrating existing X01 rows and rewriting all existing X01 queries and aggregations.
- **On-the-fly replay from `DMtchs` / `DThrws`**: Requires zero schema changes, but is too slow for career analytics across 100+ matches and lacks persisted engine configuration.

## Consequences

- Existing X01 `DMatchStatistics` rows remain valid with empty/default JSON in `extraStats` and `modeConfig` (`'{}'`).
- New game modes can persist and display arbitrary metrics across `PlayerStatsCard`, `SpecificMatchStatistics`, and `PlayerStatistics` without further database schema migrations.
- Cross-match SQL filtering on non-X01 `modeConfig` properties is performed in Dart after loading rows for a `gameType`, which is fast for typical per-player match counts (≤ 100–1000 rows).
