# Playport development plan

**Status** Proposed · 2026-11-29

Build a signed stock-iPhone prototype that runs a small desktop game locally. Use the device results and the authorization for a real Steam title to decide whether to proceed from prototype to beta.

## Technical direction

| Component | Initial design |
| --- | --- |
| iOS app | Swift and SwiftUI for Files import, library, progress, settings, and support information. Use a thin adapter to present frames and audio and read touch and Game Controller input. |
| PC compatibility | Evaluate an existing interpreter or emulation core for one narrowly defined desktop format. Audit the core's license and its dependencies before bundling it. Start with an interpreter on stock iOS and measure a release-like signed build launched without Xcode attached. |
| Import and storage | Use the system document picker. Stage and validate the selected files in the app container, then atomically publish a validated install. Keep game data read-only to the guest and mount a separate writable save directory. Clean incomplete staging areas on the next launch. |
| Bundled catalog | Use a versioned JSON manifest with a stable game ID, source instructions, optional Steam App ID, build identity and expected hashes, runtime profile, controls, expected disk use, and compatibility status. Keep permissions and fixture provenance with the test record. The App ID identifies a listing. |
| Runtime boundary | Give the runtime explicit access to only the selected game files, save directory, audio/video buffers, and mapped inputs. Keep the bridge independent of Steam identity and the Files picker. Record typed launch and import errors for the UI. |
| Steam access | Begin with a title whose publisher has authorized the proposed source and execution flow. Evaluate Steam sign-in and publisher-authorized entitlement separately if needed. Add a backend only if the approved access flow requires one. |

## Milestones and exit criteria

| Milestone | Work | Exit criteria |
| --- | --- | --- |
| M0 · Feasibility | Create a minimal Xcode project and device harness. Compare up to two compatible cores or profiles. Shortlist three lightweight Steam titles. Document publisher, licensing, expected dependencies, and distribution policy for the lead candidate. | An authorized desktop fixture runs in a release-like signed build on a stock physical iPhone, offline and debugger-free. Record reproducible commands, core license, audio/video/input results, and benchmark baselines. Identify a defensible path for at least one real Steam candidate or record the blocker. |
| M1 · Vertical slice | Join the chosen core to the launcher. Implement one local manifest, Files import, library, input, saves, and removal. Add synthetic corruption, cancellation, and low-storage fixtures. | A tester can transfer, import, launch, save, relaunch offline, and uninstall the validated fixture. Requirement checks cover both success and interrupted import. |
| M2 · First Steam title | Confirm written authorization or applicable published permissions for the precise build and access path. Import the actual PC build users will receive. Validate compatibility, controls, and saves on the reference iPhone and one additional supported model. | An end-to-end device test passes with the exact approved Steam-listed build. The title has a build identity, documented acquisition and access rules, and a compatibility record with performance data. |
| M3 · Limited beta | Test installation through the selected beta channel. Review the actual catalog, runtime, access, disclosures, and support flow against the channel's requirements. | An external tester can complete install, import, offline play where authorized, and save recovery from written instructions. Required distribution review and title permissions are in place. All beta acceptance criteria have attached results. |

M0 is time-boxed to one engineering week once the device and signing access are available. Title permission and channel review lead times depend on outside parties. After M0, estimate the remaining implementation using the chosen runtime and measured gaps.

## First agent tasks

| Task | Dependencies | Deliverable and acceptance |
| --- | --- | --- |
| PP-01 · Device harness | T7 worktree, Xcode, physical iPhone and signing team | Add the minimal app, simulator build command, and physical-device instructions. Capture device model, OS, build ID, and debugger-free launch result for PP-R01. |
| PP-02 · Runtime experiment | PP-01 device build for final validation | Compare a narrowly scoped interpreter candidate and a second candidate if warranted. Use an original or redistributable desktop fixture. Record core dependencies and license, cold launch, FPS, memory, thermal state, and functional input/audio. Covers PP-R04 and PP-Q01. |
| PP-03 · Title and distribution research | Can run alongside PP-01 and PP-02 | Shortlist three Steam builds with App ID, exact PC version, format, client and DRM dependencies, content rights, acceptable source, and iOS release route. Record evidence and open questions for PP-R01, PP-R07, and PP-R08. |
| PP-04 · Manifest and import | Shared manifest agreed with PP-02 and PP-03 | Implement PP-R02 and PP-R03 against generated fixtures. Exercise unsupported build, path boundaries, low storage, cancellation, and interruption under PP-Q02. |
| PP-05 · Launcher and save experience | PP-02 runtime interface and PP-04 import interface | Deliver launch, touch, controller, save, removal, and support summary for PP-R04, PP-R05, PP-R06, and PP-R09. Check offline behavior, lifecycle, and accessibility under PP-Q03 and PP-Q04. |
| PP-06 · Retail title qualification | M1 slice and PP-03 authorization evidence | Finish the exact-build record, run the full physical-device matrix, and document the beta install and play procedure for PP-R01 and PP-R08. |

Start PP-01 and PP-03 independently. PP-02 can run host or simulator checks while PP-01 is in progress. Agree on the runtime interface and manifest fields before assigning dependent implementation work. Each agent uses a separate worktree and hands off its branch, commands, evidence, and outstanding issues through the repo's contribution process.

## Evidence and decisions

- A physical-device test record includes the iPhone model, iOS version, Playport commit and signing channel, fixture or approved build hash, runtime configuration, install outcome, gameplay result, and measured performance. Keep game payloads, signing files, and identifiable device logs outside the public repository.
- If interpreted performance misses the feasibility target, test one smaller authorized desktop profile and document the measured trade-off. A publisher-provided native port is a separate product option that requires a scope decision.
- If the first Steam build depends on unsupported client or protection features, move to the next authorized candidate. Hold the beta until one real title passes the access and runtime gates.
- If the proposed import model is ineligible for the intended distribution channel, evaluate an eligible channel or a revised, publisher-approved content flow before committing to launch.
- Resolve beta geography, minimum supported iPhone/iOS, first authorized title, runtime and third-party notices, and any need for online entitlement after M0. The project owner approves the beta scope based on the evidence from M1 and M2.
