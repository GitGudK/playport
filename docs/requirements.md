# Playport product requirements

**Status** Proposed · 2026-11-29

Playport lets a player transfer a supported Steam game build to their iPhone, install it inside Playport, and play it on the device. A player can launch an installed build offline when its license permits. The first release target is a small catalog validated one title and build at a time.

## Audience and first release

The first player already has legitimate access to a supported PC game and is willing to use the iPhone Files app for a one-time import. The first publisher wants to make one of its existing Steam titles available on iPhone under defined compatibility and distribution terms.

The prototype uses a small original or explicitly redistributable PC game fixture. The beta requires at least one actual Steam-listed title whose existing PC build is authorized for the proposed import and execution flow. Start with one lightweight, offline, single-player title, one desktop format, and one version per title. Prefer a publisher-approved DOS build if it is the fastest path to a representative interpreted runtime. Evaluate 32-bit Windows as a separate compatibility target. One retail title is sufficient to validate the beta workflow.

First-release scope covers Files import, a local library, play, input, saves, and removal. Broad library sync, downloading Steam depots directly, desktop installers, Steam Cloud, achievements, multiplayer, anti-cheat, DLC, mods, a storefront, iPad, and streaming are deferred.

## Player flow

1. The player installs Playport through the available distribution channel and checks whether their game and build are supported.
2. The player obtains the supported PC game files through the approved source. For a publisher-authorized Steam export, they download through the Steam desktop client and copy the supported files to a location visible in iPhone Files.
3. In Playport, the player selects the Files folder and sees the title, build, storage needed, and compatibility result. Successful import copies the approved payload into Playport's storage.
4. The player opens the title from their local library, plays using touch or a supported controller, saves, and resumes later. The player can free the game storage and choose whether to retain the saves.

## Functional requirements

| ID | Requirement | Acceptance |
| --- | --- | --- |
| PP-R01 | Install and open Playport on a stock iPhone through a supported signing and distribution path. | A developer installs a signed build on a physical phone during the prototype. A beta tester installs from the documented beta channel and opens it independently. |
| PP-R02 | Identify the approved title and build before offering installation. Show the supported source, expected game files, offline behavior, device requirements, and size. | The approved build matches the bundled catalog. A different build, a missing file, and an unsupported title each show a specific result and a next action. |
| PP-R03 | Import one supported file layout from Files with progress and cancellation. Validate file types, paths, hashes and total bytes before publishing the install. | Cancel, terminate mid-import, or simulate low storage. After the next launch there is no incomplete library entry, the original files are intact, and the previous playable install still works. |
| PP-R04 | Launch a verified PC build locally through its recorded compatibility profile. Support cold launch, exit, and actionable launch errors. | On a stock physical iPhone with airplane mode enabled and no desktop connected, reach gameplay, use the controls, exit, and relaunch a title authorized for offline play. |
| PP-R05 | Deliver game video, audio, and a mapped touch control scheme. Support one tested Bluetooth controller profile for beta. | Play a representative segment with touch and with the controller. Disconnect the controller and background the app during play. Playport recovers to the mapped touch controls and restores audio correctly on return. |
| PP-R06 | Give each title separate persistent save storage and preserve it during normal exit, relaunch, and reinstall when the player elects to retain saves. | Save progress, quit, reopen, and resume. Delete the install while retaining the save, reimport the same build, and continue from the save. Explicit save deletion removes it. |
| PP-R07 | Apply the access model documented for each title. Use a publisher-approved offline import or verify Steam access through an authorized integration when required. | The candidate's evidence records who can acquire and run the build. For an integrated entitlement, exercise valid, missing, and expired access. A Steam App ID or installed file alone serves as metadata. |
| PP-R08 | Keep a compatibility record by title, build, Playport version, iPhone model, and iOS version. | The app exposes the supported build and any known limitations before import. Each supported entry has a reproducible test record. Unknown builds display an unsupported status. |
| PP-R09 | Let the player remove game data and export a local support summary voluntarily. | Removal frees the game's installation storage. A user-selected support export contains version fields and typed error codes with credentials, personal paths, and game contents omitted. |

## Quality requirements

| ID | Requirement | Acceptance |
| --- | --- | --- |
| PP-Q01 | Define playable performance on physical hardware. | Initial beta targets for the reference game are first interactive frame within 10 seconds on at least 19 of 20 cold launches, and at least 30 FPS in 95% of one-second windows during each representative 20-minute run. Record memory high-water mark, thermal state, and battery change. Confirm the supported device floor from these results. |
| PP-Q02 | Constrain the game and imported files to their assigned storage and runtime resources. | Parser tests reject oversized, malformed, traversing, unexpected executable, and symbolic-link inputs. Runtime tests verify that guest file operations stay inside the mounted game and save locations and that the guest has no network access in the offline profile. |
| PP-Q03 | Keep the standalone beta local by default. | The offline flow works without a Playport account and emits no analytics traffic. Source files stay user-controlled. App-generated diagnostics remain local until manually shared. |
| PP-Q04 | Support common interruptions and basic launcher accessibility. | Test background and foreground, audio interruption, low storage, controller disconnect, and relaunch after termination. Use VoiceOver to find a game, read its status, and start or remove it from the library. |

## Distribution and content prerequisites

- Apple developer signing supports physical-device evaluation. TestFlight is a possible limited beta channel, subject to the relevant review and eligibility. App Store release requires review of the exact import and runtime behavior. Apple's guidelines address executable code in section 2.5.2 and allow qualifying PC emulator apps to offer downloadable games under section 4.7 and its conditions. If Playport offers a managed catalog, map the applicable content, index, age, and privacy requirements before submission. [Physical device testing](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices) · [TestFlight overview](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/) · [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- Regional alternative distribution is a potential channel for Playport's iOS binary. Validate geography, program eligibility, notarization, and the runtime rules for the selected route before committing to it. [Apple alternative distribution by region](https://developer.apple.com/documentation/marketplacekit/participating-in-alternative-distribution-for-specific-regions)
- Steam delivery uses platform-specific depots, and individual builds may have Steam client or other DRM dependencies. Confirm title-level permissions and the supported access model before offering a build. Valve's documented ownership interface is publisher-scoped. Keep any publisher credentials server-side if an integration is approved. [Steam depots](https://partner.steamgames.com/doc/store/application/depots) · [Steam DRM](https://partner.steamgames.com/doc/features/drm) · [Steamworks authentication and ownership](https://partner.steamgames.com/doc/features/auth) · [Steam Subscriber Agreement](https://store.steampowered.com/subscriber_agreement/)
