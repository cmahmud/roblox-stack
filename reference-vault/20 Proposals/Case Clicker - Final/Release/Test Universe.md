# Case Clicker (Private Test) — Test Universe

- **Date:** 2026-12-19
- **Name:** `Case Clicker (Private Test)`
- **Universe ID (`game.GameId`):** `10791243107`
- **Place ID (`game.PlaceId`):** `133744165255328`
- **CreatorType:** `Enum.CreatorType.User`
- **CreatorId:** `876031042`
- **Published source:** copy of Case Clicker `v2.0.3` (`/private/tmp/cc-test-universe/Case Clicker - Private Test.rbxlx`)
- **Published source SHA-256:** `9fb1c6f84c33e14c9c07342f5e1b068053f17bce9ad13525311f41fb3ce8087d`
- **Create / Update time (UTC):** `2026-12-20T04:41:39.630Z` / `2026-12-20T04:41:43.711Z`

## Access & Visibility

- **Status:** Verified **`PRIVATE`** via read-only Open Cloud `GET /cloud/v2/universes/10791243107` (`visibility: "PRIVATE"`, `user: "users/876031042"`, `rootPlace: "universes/10791243107/places/133744165255328"`).
- **Platform settings observed (read-only):** `desktopEnabled: true`, `mobileEnabled: true`, `tabletEnabled: true`, `consoleEnabled: false`, `vrEnabled: true`, `voiceChatEnabled: true`, `ageRating: "AGE_RATING_13_PLUS"`.

## Studio Access to API Services

- **Status:** **DISABLED**
- **Server-side probe:** `DataStoreService:GetDataStore("cc_probe"):GetAsync("probe")` returned:
  - `ok = false`
  - `err = 502: API Services rejected request with error. Error code: 7 Reason: Studio access to APIs is not allowed.`
- **Action needed (owner):** Enable **Game Settings → Security → "Enable Studio Access to API Services"** in Studio for this private test universe, then re-run the persistence round-trip test.

## Persistence Round-Trip Results

- **Status:** **BLOCKED** (waiting for Studio Access to API Services to be enabled).
- **Observed console output during single Play check:**
  - `DataStoreService: StudioAccessToApisNotAllowed: Studio access to APIs is not allowed. API: GetAsync, Data Store: CC_Player_v1`
  - `[PlayerData] event=studio_memory_fallback notice=Saving is off in this test session`
  - `[PlayerData] event=load_new saveSeq=1 schemaVersion=1`
  - `EditableImage is not accessible. Go to the Security Tab in Experience Settings to enable this API.` (x2)
  - `Upgrade artwork unavailable: EditableImage is not accessible. Go to the Security Tab in Experience Settings to enable this API.`
  - `DataStoreService: StudioAccessToApisNotAllowed: Studio access to APIs is not allowed. API: GetAsync, Data Store: cc_probe`
  - `API_PROBE ok=false err=502: API Services rejected request with error. Error code: 7 Reason: Studio access to APIs is not allowed.`
- No click / save / reload round-trip was attempted because DataStore API access is disabled.

## What Was NOT Done

- Did not make the experience public or change visibility/privacy.
- Did not create gamepasses/developer products or enable sales.
- Did not upload assets, change maturity rating, invite anyone, publish again, or touch any other experience.
- Did not open, edit, or save the canonical `Case Clicker - Final.rbxlx` file or save the open Studio place locally.
- Did not attempt workarounds for disabled API services or `EditableImage`.
