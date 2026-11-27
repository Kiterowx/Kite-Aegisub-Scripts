# Motion

English | [Español](es/AutoMotion.md) | [Index](../README.md#documentation)

Part of [Hephaestus Fansubber](Hephaestus.md).

Motion tracks a region of the video and applies the motion to selected lines. It shares MotionEngine with [Moka Motion](MokaMotion.md): Moka imports tracking data, while Motion calculates it from the video.

## Track and apply

1. Save the ASS so its library can be created beside the project, then load the corresponding video.
2. Select the sign lines. The range must cover **2–5000 frames**; split longer tracking jobs by scene.
3. Open **Hephaestus Fansubber → Automata → Motion → Track and apply**.
4. Drag the four corner handles around the surface, or select **Pick four corners** and click around it in order. Right-click to remove the last point or press Escape to discard the new outline.
5. Choose **Transform** for position, scale and rotation, or **Corner pin** for perspective. **Track** previews the result. Check the corners in the magnified views and scrub the timeline to inspect frames with few tracked points.
6. To correct a frame, adjust its corners, choose **Set reference frame** and track again. **Exclude region** keeps an obstructing area out of the tracker. Choose **Apply** to write the result to the selected lines.

**Hephaestus Fansubber → Configure → Settings** selects the processing device. Transform offers stabilization at 0.25 or 0.5 px, or you can use the unfiltered track.

The result contains continuous samples for the selected interval. Original lines are recorded for restoration. Authored `\fax`, `\fay`, `\frx` and `\fry` perspective values keep their original values. `\pos` and `\org` follow the calculated motion.

## Project library

`AutoMotion Library.index.json` and an `AutoMotion Library` folder are created beside the ASS. Keep them with the project: each tracking JSON contains AE data, its reference and original lines.

In **Project history**, select a record and use **Reapply**:

| Mapping | Behavior |
| --- | --- |
| Original frames | Reuse the original frame interval and check the source video reference. |
| Align to selection start | Align the saved track to the selected interval for explicit reuse elsewhere. |

Destination lines must fit inside the track. Reapplication uses the saved samples and avoids recalculating motion.

## Restore

**Remove track from selection** restores originals from one tracking record. Select every fragment of each line you intend to restore.

**Delete and restore** restores linked lines in the project and deletes the tracking JSON. Restoration replaces edits made after application. Undo restores the subtitle lines. Recovering a deleted track requires a copy of its JSON file.
