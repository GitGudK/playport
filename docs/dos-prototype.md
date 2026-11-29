# DOS compatibility prototype

Beacon Rescue is an original text adventure written for Playport in 16-bit x86 assembly. Its DOS COM file uses standard DOS console input, string output, and program exit calls. The guest program contains the puzzle, winning path, and losing path. PlayportCore interprets that binary with fixed instruction and output budgets. The guest runtime receives console keys and can return console text. The runtime has no native execution, host filesystem calls, or network interface.

The implemented instruction and DOS service subset covers the bundled fixture. The Elder Scrolls: Arena is a follow-up candidate. Its Steam minimum is an Intel 386 and MS-DOS 5.0, which calls for a fuller PC runtime and its own build qualification. [Arena on Steam](https://store.steampowered.com/app/1812290/The_Elder_Scrolls_Arena/)

## Reproduce and test

Use Xcode's cross-assembler tooling to verify the checked-in game binary. Set the two directories in these commands to locations on your work drive.

```sh
./scripts/build-dos-fixture.sh "$PLAYPORT_BUILD_DIR/BEACON.COM"
cmp "$PLAYPORT_BUILD_DIR/BEACON.COM" Sources/PlayportCore/Resources/BEACON.COM
swift test --scratch-path "$PLAYPORT_BUILD_DIR/swiftpm" --cache-path "$PLAYPORT_CACHE_DIR"
```
