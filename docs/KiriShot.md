# Kiri-Shot 1.0.1

English | [Español](es/KiriShot.md) | [Index](../README.md#documentation)

Kiri-Shot saves PNG captures and sequences, crops clips and drawings, and exports video or subtitles from ASS masks. Install `automation/autoload/kite.KiriShot.lua` with its [dependencies](Dependencies.md#dependencies-by-script).

## Task interface

Open **Kiri-Shot**, choose a task and press **Abrir tarea**. The header shows the loaded video, resolution and selected dialogue count. Each panel displays the controls relevant to that task. The interface labels are Spanish.

| Task | Output |
| --- | --- |
| Capturas · líneas seleccionadas | PNG captures at each selected event's midpoint, start/end, start/middle/end or current video frame. |
| Capturas · lista de fotogramas | Capture specific frames, numbered from zero. For example, `120f, 130f` selects two frames. |
| Capturas · secuencia PNG | Entire selection interval, with clean video, burned subtitles and/or transparent subtitles. |
| Recorte · clip o dibujo | Clip rectangle or rendered clip/drawing alpha, cropped or full frame. |
| Recorte · rectángulo manual | X/Y/width/height crop in video pixels. |
| Captura · mayor superposición | First frame containing the highest selected-dialogue overlap. |
| Vídeo social | MP4/MKV or adapted ASS export, using the script's masks. |
| Preparar máscaras | Create masks, adjust their height, center subtitles horizontally or remove Y previews. |

**Cambiar tarea** returns to the task selector and retains the session draft. **Ajustes** opens shared configuration. Cancelling that dialog discards only its pending changes. **Cerrar** executes nothing. Captures leave subtitle events unchanged. You can undo mask and subtitle edits. If an edit fails, Kiri-Shot restores the original lines.

## Capture and video workflows

Use **Capturar PNG** for captures and sequences. Kiri-Shot writes to the project's `Snapshots` directory or uses the script or video folder if needed. Choose whether to include subtitle text in filenames. The frame list stays available while you switch tasks in the same session. For a sequence, enable at least one output.

See the [capture engine details](KiriShotCaptures.md) for timing, alpha, sequence coverage and cancellation behavior.

In **Preparar máscaras**, choose a task and click **Aplicar**. **Crear máscaras** uses the selected times and keeps the original events. **Corregir Y** and **Centrar subs X** edit the selection. **Limpiar vistas Y** removes only helper events marked `Kite Social Y Preview` and works without a video.

The mask and video panels share the output format. **Exportar vídeo** creates an MP4 with adapted dialogue or the original ASS composition, or an MKV with switchable ASS dialogue. **Solo ASS** saves adapted subtitles without encoding video. See [video profiles and masks](KiriShotVideo.md).

## Settings and shortcuts

**Ajustes** contains FFmpeg, FFprobe, the libx264 speed preset and AAC bitrate. One FFmpeg path serves both engines. FFmpeg must support PNG, libass and the operation's required filters; video encoding uses libx264 and AAC.

Kiri-Shot keeps separate capture, video and shared preferences. Running a task or pressing **Guardar** saves your choices. If the task selector reports two FFmpeg paths, check the shared path in **Ajustes**.

Assign shortcuts to `: Kite Hotkeys :/Kiri-Shot/Capturas` and `: Kite Hotkeys :/Kiri-Shot/Vídeo social`.
