import 'package:flutter/foundation.dart' show kReleaseMode;

/// Build-time switch for the Stremio-focused fork.
///
/// When enabled, the active-profile binder leaves Plex and Jellyfin
/// connections out of the awaited startup pass as soon as the profile also has
/// a Stremio/debrid connection. That keeps an unreachable legacy media server
/// from holding the startup splash open for its connect timeout. The skipped
/// connections are then bound in the background and join the profile once
/// they connect.
///
/// Defaults to on for release builds. Pass
/// `--dart-define=STREMIO_ONLY=false` to keep Plex/Jellyfin binding in a
/// release build (for example when testing the upstream behaviour).
const bool stremioOnlyBuild = bool.fromEnvironment('STREMIO_ONLY', defaultValue: kReleaseMode);
