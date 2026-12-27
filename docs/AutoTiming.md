# Audio

English | [Español](es/AutoTiming.md) | [Hephaestus](Hephaestus.md)

Open **Automation → Hephaestus → Automata → Audio**.

## Timing

Select dialogue lines with a positive duration. Empty lines are allowed. Choose a mode according to the timing you want to keep.

| Mode | Voice detection | Margins and keyframes |
| --- | --- | --- |
| Full Timing | Find the start and end of speech. | Adjust the detected boundaries. |
| Raw Timing | Find the start and end of speech. | Use the voice boundaries directly. |
| Post-Timing | Keep the existing times as the starting point. | Adjust those times without detecting speech. |

For **Full Timing** and **Raw Timing**, choose **Lazy** for a waveform or **Busy** for voice and energy signals. Select **Audio** or **Vocals** to generate the data from an available track. Choose **Import** for a Wave2json file or, with Busy, a set of signal files. If the waveform covers only part of a track, check that it includes the selected lines.

**Settings** controls the lead-in and lead-out, keyframe ranges, minimum duration, voice detection and **CPS limit**. Time values are in milliseconds. The CPS limit controls the reading speed warning.

Choose **Preview timing** to review changes. **Back** returns to the settings. **Apply to selection** writes the proposed times. **Manual correction** opens the timeline. Aegisub waits while Timing is open.

## Tools

Choose a task, select the input file and track, then choose **Output folder** and **Export**. Enable **Overwrite files** only to replace existing output. You can keep editing in Aegisub during export. The selection times come from the moment you opened Tools.

| Task | Output and options |
| --- | --- |
| Waveform | Export the full track with **Full audio**, one interval with **Selected span**, or a file for each selected event with **Each line**. |
| Separate vocals | Choose **Fast** or **Quality** and save as **Opus** or **WAV**. Fast is included. For Quality, use **Settings → Import model** with the original BS-RoFormer 317 checkpoint. |
| Signals | Generate voice and energy data for Busy. Audio includes Silero VAD. |
| Keyframes | Select the video track open in Aegisub and export a v1 log of scene cuts. |
| All files | Include waveforms, signals, vocals and keyframes. Select both the audio and video sources and a vocal profile. |

## Keyframes

In Full Timing or Post-Timing, select **Aegisub** for loaded keyframes, **Detect cuts** to analyze the video or **Import log** to read a v1 file. To display the exported keyframes in Aegisub, load the log from the Video menu.

## Detect loud lines

Choose **Selected lines** or **All dialogue**. Set **Average dB**, **Peak dB**, **Loud %**, **Samples** and **Min Z**, then click **Analyze**. Review the proposed `[SCREAM]` markers and select **Apply to selection** or **Apply to all dialogue**. The markers go in Effect. Text and timing stay unchanged.

After retiming, run the analysis again with **Replace previous flags** enabled. Aegisub waits while this window is open.
