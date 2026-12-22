# Changelog

## Unreleased

**Highlights:** Restore automatic tool updates and refresh the packaged releases.

- Defer AgentRinse when its GitHub release precedes the npm tarball by less than 30 minutes, and restore the previous package on build interruption.
- Reject blank publication targets before GitHub calls and add offline help and version reporting for maintenance commands.
- Wait seven days before Dependabot proposes routine GitHub Actions updates.
- Restore Discrawl skill updates from openclaw/discrawl and give Nix more time to recover from transient download failures within the existing deadline.
- Refresh nixpkgs across all fourteen plugins and use Go 1.27.5 for maintenance, CI and CodeQL, retaining the Go 1.22 module minimum.
- Package AgentRinse and its release-matched storage audit skill on Apple Silicon and x86_64/aarch64 Linux.
- Publish automated tool and skill updates through pull requests, requiring exact-head CI before squash merge and retaining CI after publication.
- Check out current main when queued maintenance jobs start, avoiding stale updates and rejected pushes after an earlier job publishes changes.
- Restore QMD updates with Nix's built-in archive prefetch, avoiding the failing `nix-prefetch-github` helper.
- Use Go 1.27.4 in CI, CodeQL, and maintenance automation to address GO-2026-6859 while retaining the Go 1.22 module minimum.
- Run CodeQL weekly and on pull requests or manual dispatch, retaining Actions and Go analysis without duplicate scans on every main push.
- Fix the macOS runtime check for imsg's resources inside `Contents/Resources` bundles (thanks @SebTardif, #41).
- Run all maintenance CI jobs with patched Go 1.27.3 while retaining the Go 1.22 module minimum.
- Run macOS package checks on Xcode 27 and use patched Go 1.27.3 for maintenance automation while retaining Go 1.22 compatibility coverage.
- Refresh the shared nixpkgs input to the October 7 snapshot across the root flake and all thirteen plugin locks.
- Package wacli 0.19.0 for Apple Silicon macOS and x86_64/aarch64 Linux, with plugin metadata, automated release and skill updates, and offline SQLite/FTS5 runtime checks (thanks @mavam, #33).
- Run the full CI matrix after automated tool and skill updates, which GitHub otherwise excludes from push-triggered workflows.
- Refresh the shared nixpkgs input to the September 28 snapshot across the root flake and all twelve plugin locks.
- Restore Peekaboo 4.5.0 for macOS 15 and skip the incompatible 4.6.0 release in automation; keep the native runtime check enabled.
- Match complete release archive names so tool updates cannot select checksum, signature, or prefixed assets in place of the package.
- Restore sag updates after the upstream archive rename and package 0.4.3 using its native Apple Silicon release.
- Refresh nixpkgs to the September 13 snapshot across the root flake and all twelve plugin locks.
- Make camsnap find its packaged ffmpeg when launched directly or through an OpenClaw plugin, without relying on the caller's PATH.
- Refresh nixpkgs, share its pin across all twelve plugins, and use pinned Go toolchains with serialized maintenance workflows and minimum-version CI coverage.
- Keep package expressions intact when an update fails, reject missing or duplicate source fields, and publish successful tool updates even if another upstream fails.
- Restore summarize updates with pnpm 11 lockfiles using the maintained reproducible dependency fetcher and Node 24, and show Nix diagnostics when hash discovery fails.
- Update summarize to 0.21.14, discrawl to 0.15.0, wacrawl to 0.3.12, gogcli to 0.40.0, Peekaboo to 4.3.4, poltergeist to 2.1.7, and imsg to 0.15.4.
- Preserve imsg's resource bundles and bridge helper, and Peekaboo's bundled Swift compatibility library when installing macOS release assets.
- Restore automatic goplaces and imsg skill updates from OpenClaw's current upstream paths (thanks @SebTardif, #20).
- Refresh discrawl and wacrawl skills from their maintained upstream sources, report missing skills, and clean temporary clones after failed or interrupted syncs.
- Bound Git and Nix maintenance commands, clean up their subprocesses on timeout or interruption, and allow deadline overrides or unlimited execution (thanks @SebTardif, #21; incorporates #22).
- Bound GitHub response-header waits while allowing valid slow response bodies to finish (thanks @SebTardif, #17).
- Refresh nixpkgs and the CI installer while preserving upstream Nix; build package checks on all supported systems and test summarize article extraction.
