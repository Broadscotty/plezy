/// Inclusive playback-rate bounds supported by every in-app player backend.
const double minimumPlaybackRate = 0.25;
const double maximumPlaybackRate = 8.0;

/// Inclusive audio-pitch bounds for the audiobook pitch control. Kept narrow:
/// beyond ±25% narration turns cartoonish and time-stretch artefacts dominate.
const double minimumPlaybackPitch = 0.75;
const double maximumPlaybackPitch = 1.25;

/// Clamp [pitch] to the supported audiobook pitch range. Non-finite values
/// fall back to normal pitch rather than poisoning a backend.
double clampPlaybackPitch(double pitch) =>
    pitch.isFinite ? pitch.clamp(minimumPlaybackPitch, maximumPlaybackPitch) : 1.0;
