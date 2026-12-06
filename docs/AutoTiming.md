# Audio

English | [Español](es/AutoTiming.md) | [Hephaestus](Hephaestus.md)

Open **Automation → Hephaestus → Automata → Audio**.

## Timing

Select dialogue with a positive duration. Empty text is allowed. **Full Timing** detects voice and adjusts padding and keyframe alignment. **Raw Timing** uses voice boundaries. **Post-Timing** adjusts existing times. For voice detection, choose **Lazy** for a waveform or **Busy** for signals. Generate them from the selected track or import existing files.

Aegisub waits while Timing is open. Choose **Preview timing** and review the changes before **Apply to selection**. **Back** returns to the settings. **Manual correction** opens the timeline. Text length affects the reading speed warning.

## Tools

Export waveforms, signals, vocals or keyframes while editing in Aegisub. Selected ranges use the times captured when Tools opened. **All files** includes vocal separation. Audio includes Silero VAD for generating speech signals. Add Fast or Quality when installing vocal separation.

## Keyframes

Full and Post can use Aegisub keyframes, detect cuts or import a v1 log. To display an exported log, load it from the Video menu in Aegisub.

## Detect loud lines

Select a range or all dialogue and choose **Analyze**. Review and apply the [SCREAM] markers in Effect. Times and text stay unchanged. After retiming, run the analysis again with **Replace previous flags** enabled.
