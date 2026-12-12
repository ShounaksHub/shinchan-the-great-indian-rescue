# Audio production plan

No audio architecture or production audio is implemented. Use original or properly licensed recordings/compositions; no Shinchan film music or voice clips without express rights. Do not imitate actors' voices.

## Runtime architecture

Native AudioStreamPlayer2D handles position-bound footsteps, props, Shiro and ambience. Optional Sound Manager candidate is for pooled non-positional one-shots/music crossfades; wrap behind `AudioService` so buses/state remain project-owned. Planned buses: Master, Music, Dialogue, Combat, Environment, UI, Footsteps, Weather, with mute/volume persistence and sensible ducking. Establish pool caps and priority before adding high-density crowds.

Audio cues are typed events with stable cue IDs, resource reference, bus, spatial/2D policy, concurrency group, priority, pitch/volume range and pause behavior. Adaptive music responds to exploration, alert, combat, boss and resolution states with explicit transition/crossfade rules. Avoid rapid track restarts from repeated state signals.

## Asset plan

Vertical slice: authored ambient Kolkata bed, market/house variation, original music themes or cleared library, movement/footstep variants, Shiro movement/bark (licensed performer), interaction/puzzle cues, attack/dodge/boss tells, impacts, UI, cinematic transitions. Record creator, license, source file, mix stem, sample rate/format, loop points and use. Optional Bengali/Hindi phrases require native-language review. Dialogue can begin with captions and no voice if rights/production not ready.

## Acceptance

Check bus levels/clipping, mono compatibility, positional attenuation, loop seams, transition/ducking, rapid cue concurrency, pause and focus behavior, subtitles independent of voice, audio-device loss and save/restore settings. Listen on headphones/speakers and capture representative mix. Device-specific loudness target TBD; do not invent mastering numbers before assets and platform are chosen.
