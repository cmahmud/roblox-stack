
- [Resolved in v2.2] stats.totalClicks / stats.totalOpens stay 0 in saved records (seen in Hosted Test - Persistence 2026-12-20). Source: persistence test. Reason: analytics only, no gameplay impact; fix before launch if stats are shown.

- [Resolved in v2.2] Studio local-server fake players (UserId -1/-2) save to the real CC_Player_v1 store when API access is on (test universe only; negative IDs cannot occur live). Source: Studio Test v2.1.2 Local Multiplayer. Reason: test-only data; optional Studio-only guard.
- [Resolved in v2.2] Per-user QA override CC_QA_PassOverrides_<id> not pushed live until global attr toggles (Bootstrap:630). Source: same. Reason: QA hook only, removed in release pass.

- R6SpawnService _getSpawnCFrame falls back to any enabled pad (incl. opposing non-neutral) when no eligible pad exists (place_sources.luau:10216). Source: v2.1.4 round-2 review. Reason: place has 0 Teams and 1 neutral SpawnLocation, so unreachable today; fix if teams are ever added.

- Click totals count each accepted event. The unchanged click route validates optional client sequence numbers but does not use them as deduplication keys. No normal UI retry uses that sequence; revisit only if click retry/analytics idempotency is introduced. Open and Open Again already deduplicate by request ID.
