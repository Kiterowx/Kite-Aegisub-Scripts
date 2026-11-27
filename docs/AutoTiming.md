# Timing

English | [Español](es/AutoTiming.md) | [Index](../README.md#documentation)

Select the dialogue lines and choose **Hephaestus Fansubber → Automata → Timing → Open**. Review the waveform and frame boundaries, play the original audio or isolated vocals, and choose **Apply** to write the proposed intervals. **Timing modes** opens the detection and margin settings.

| Command | Use |
| --- | --- |
| Audio → Separate vocals | Export vocals using the fast or quality profile. |
| Audio → Signals | Export the timing set, silence and speech markers, the RMS envelope or spectral features from a vocal track. |
| Audio → Complete | Separate vocals, generate signals and optionally export keyframes from a video. |
| Scream Detector | Mark loud intervals for review. |
| Keyframes | Export a keyframe log with SCXvid. |
| Waveform | Export waveform data for the whole track, the selected span or each selected line. |

Timing measures waveform positions from the start of the decoded audio track. If a container delays that track, use an audio file with the delay included as leading silence to align the waveform with video time. Keep that silence when preparing a vocal track. [Tools and models](FansubAutomatons.md#tools-and-models)

In **Signals**, **Timing set** writes the waveform, RMS envelope, silence intervals, speech intervals and flux markers. **Spectrum** writes a separate TSV with frequency-band energy and a speech score for each analysis window. In **Audio → Complete**, choose **Clear video** to skip keyframes.

For vocal separation, **Auto** can continue on CPU if CUDA runs out of memory. It retries the current audio segment and keeps the segments already processed. Choose **CUDA** to require the GPU for the entire export.

## Timing

In **Timing modes**, choose **Lazy** to detect speech from waveform peaks in a JSON file. **Busy** uses the bundled `kite.Timing` module to combine silence intervals, voice activity detection (VAD), spectral flux, the RMS envelope and any available waveform data.

| Mode for Lazy and Busy | Effect |
| --- | --- |
| Full + polish | Detect speech, add margins, chain adjacent lines and snap their boundaries to video keyframes. |
| Raw voice | Set each line's start and end to the detected speech interval without adding margins. |
| Post current | Start from the current line times, then apply margins, chaining and keyframe snapping. |

Enter the path under **Waveform JSON** or choose the file with **Browse...**. Timing caches the peaks for the session. Choose **Reload waveform cache** to reread the file. **Full + polish** and **Post current** require keyframes from the video loaded in Aegisub. **Raw voice** uses the detected speech boundaries alone.

**Busy Files...** opens the signal files for Busy. If you run detection with neither a waveform nor signal files, Busy prompts for input. **Legacy...** lets you choose a legacy method and its silence files. Legacy aligns line boundaries to silence clusters without video keyframes and writes `[LZ ...]` markers in the Effect field.

Under **Style filter**, choose **All**, **All Default**, **Default + Alt** or an exact style name. The extra field accepts a second style name. Timing writes `[TM-...]` markers in the Effect field for missing speech, weak matches, overlaps, short lines and high reading speed. It clears previous timing markers on the next run.

## Detection and margins

Lazy smooths the peak envelope and applies a threshold to find the speech interval. Busy applies the same final margins to the interval it finds from its combined signals.

| Control | Effect |
| --- | --- |
| Search ± (ms) | Extends the search before and after the line. Set to 0 to search within the line. |
| Smoothing (ms) | Sets the width of the smoothing window. |
| Auto threshold (Otsu) | Sets the speech threshold automatically. Turn it off to use percentile-based sensitivity. |
| Bridge gaps ≤ (ms) / Drop islands < (ms) | Fills short silences within speech and discards isolated bursts before measuring the interval. |
| Trim small edge spill | Discards a faint burst near a line boundary when a gap separates it from the speech. |
| Margins · post-timing | Sets lead-in and lead-out, chaining and keyframe snap limits, the voice-cut limit, minimum duration and the reading-speed threshold in characters per second. |

## Keyframes

Choose the input video and output folder. FFmpeg decodes the video and SCXvid creates the log. Load that log in Aegisub before using modes that snap to keyframes. **Settings** controls the filename suffix, initially `_keyframes.log`.

**After Effects Keyframes**, for motion data, is available in [Rhea Signs](RheaSigns.md#after-effects-keyframes).

## Scream Detector

Scream Detector analyses the loaded media with FFmpeg's `astats` filter. It marks loud lines with `[SCREAM]` in the Effect field for review.

| Control | Effect |
| --- | --- |
| Average line dB | Sets the minimum average power for a line. A value closer to 0 requires louder audio. |
| Strong sample dB | Sets the level at which a sample counts as loud. |
| Strong sample ratio (%) | Sets the minimum percentage of the analysed interval at or above that level. |
| Minimum samples | Skips lines with fewer samples than the specified count. |
| Robust z-score | Applies an additional threshold based on the median and median absolute deviation of the line averages. Set to 0 to disable it. |
| Apply to | Analyses all dialogue or only the selected lines. |
| Clear previous SCREAM marks | Clears previous `[SCREAM]` markers in the chosen lines before writing new ones. |
| Reuse existing analysis log | Lets you adjust thresholds without rerunning FFmpeg when the log matches the current media path. |

## Waveform

| Command | Output |
| --- | --- |
| Full audio | One waveform file for the entire track. |
| Selected span | Earliest selected start to latest selected end, including gaps. |
| Each selected line | One waveform file per selected line. |

The exporter reads the loaded audio or the video's audio with the shared FFmpeg configuration. A full export for `Episode.ass` writes `Episode.waveform.json` beside the subtitle file. For an unsaved project, it uses the media filename and folder. Partial exports include the time range in milliseconds. **Each selected line** also adds a line number.

Each successful export replaces a previous file with the same name. With **Each selected line**, completed files remain if a later line fails.

Audio is decoded as mono, 48 kHz, 16-bit PCM. The base level stores one minimum/maximum pair for each millisecond; further levels combine neighbouring pairs. `sourceStartMs` places a partial export on the original timeline. Timing and Chrono's Smart Split respect this offset.

`peaks` contains integer min/max pairs and `pointMs` must be positive and finite. Amplitude helps locate activity; identifying speech content requires listening.

For lines at 10.0–11.5 s and 12.0–13.0 s, **Selected span** exports 10.0–13.0 s including the gap. **Each selected line** creates two independent files with their own offsets.
