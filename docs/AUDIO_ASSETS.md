# Audio assets

DavidKBD's *Lost Spaceship's Signal* is the single supplied Ogg music track. It loops across menus and gameplay without restarting for ordinary navigation. The released album lists it at 4:13. The game uses the supplied loop version. [Source pack](https://davidkbd.itch.io/pink-bloom-synthwave-music-pack) · [Author's usage terms](https://davidkbd.com/music-packs) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)

The source tree includes 111 Musical Effects WAVs and 30 UI WAVs. WAV configurations (sample rate in Hz, channels, count): 44100 / 2 / 141. No corresponding licensing notices were found in the supplied directories. The prototype uses them in development. The presentation playtest preset excludes the entire WAV collection and uses original synthesized cues. Keep the supplied source audio intact.

| Event | Development cue |
| --- | --- |
| Rack selection | UI/select_1.wav |
| Draft placement | UI/pop_2.wav |
| Successful word | UI/sci_fi_confirm.wav |
| Junction | Musical Effects/8_bit_chime_quick.wav |
| Nexus | Musical Effects/8_bit_positive_long.wav |
| Mastery threshold | Musical Effects/8_bit_level_complete.wav |

Master, Music, Gameplay, and Interface have separate saved gains. Zero mutes a bus. A bounded pair of reusable effect players prevents stack buildup. The music player is paused on application interruption and resumes at the same position. No gameplay random streams are used. Standalone listening, mix evaluation, separate outcome music, and broader individual event assignments remain open.

Alpha.3 preserves the music loop. Synthesized voices use short enveloped harmonics, with longer ascending sequences for high scores and a 65 ms identical-event cooldown. Added effects include draft removal, rearrangement, shuffle, rejection, rotation, Revelation delivery, rewards and stage results. The licensed soundtrack still ships; the supplied WAVs remain development-only.

Alpha.6 retains the verified soundtrack attribution and synthesized cues. No additional WAV rights were established. A human packaged listening pass remains open.
