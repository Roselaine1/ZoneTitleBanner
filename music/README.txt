Put your own music files in this folder.

By default the addon looks for:  dune.mp3
It plays in Tanaris when the live weather reports a sandstorm, for 120 seconds.

- .mp3 and .ogg both work.
- After adding or renaming a file, fully restart WoW (a /reload won't see new files).
- Change the length in-game:   /zonebanner music time 180   (0 = until you leave Tanaris)
- Try it anywhere:             /zonebanner music test
- Stop it:                     /zonebanner music stop

To use a different file name or add more zones, edit MUSIC_TRIGGERS near the
"CUSTOM MUSIC" section of ZoneTitle.lua, e.g.
    { zone = "Silithus", weather = "sand", file = "spice.mp3", duration = 90 },
