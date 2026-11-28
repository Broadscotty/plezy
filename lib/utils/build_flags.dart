import 'package:flutter/foundation.dart' show kReleaseMode;

/// Build-time switch for the Stremio-focused fork.
///
/// When enabled, the active-profile binder ignores Plex and Jellyfin
/// connections as soon as the profile also has a Stremio/debrid connection.
/// That keeps an unreachable legacy media server from holding the startup
/// splash open for its connect timeout. The connections are not deleted; they
/// stay in the database and can be used again by a build that does not set
/// this flag.
///
/// Defaults to on for release builds. Pass
/// `--dart-define=STREMIO_ONLY=false` to keep Plex/Jellyfin binding in a
/// release build (for example when testing the upstream behaviour).
const bool stremioOnlyBuild = bool.fromEnvironment('STREMIO_ONLY', defaultValue: kReleaseMode);
