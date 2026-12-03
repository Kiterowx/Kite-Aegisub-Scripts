# Mask

English | [Español](es/AutoMask.md) | [Index](../README.md#documentation)

**Hephaestus Fansubber → Automata → Mask → Open** samples the open video frame to create a vector clip, inverse clip, drawing or repair patch. Position the playhead on the frame and select the dialogue line that will receive the result.

1. Mark the foreground and background with points or a box, then choose **Segment**. Check the boundary in the preview.
2. For a planar surface, use **Mask → Surface profiles**. A whole clip can define the surface, or an existing clip can limit the search. The ink tools control which marks are removed during reconstruction.
3. Choose **Clip**, **Inverse clip**, **Shape** or **Repair patch**. Use **Apply** to send the result to the subtitle grid.

**Repair patch** replaces each selected line with repair drawings on the same layer and with the same timing. **Shape** inserts the contour after each source line, one layer above it. Both clip modes keep the text and other tags. Use Undo in Aegisub to restore the original lines.

**Magnetic lasso** follows edges in the video frame. Click to place anchors. Hold Alt while placing an anchor to draw a straight segment. **Add** includes the enclosed area and **Subtract** cuts it out. For **Correct edge**, place the first and last anchors on the same boundary and trace the new edge between them. Press Enter to finish, Backspace to remove the last anchor, or Escape to discard the unfinished path. Each finished path takes one step to undo.

Use the wheel to zoom around the pointer and drag with the middle mouse button to pan. Drag a slider to change its value, hold Shift for finer movement, or click the number to type a value and press Enter.

Under **Advanced**, **Contour tolerance** controls the number of vertices in a clip or shape. Leave it at 0 px for the exact pixel outline. A higher tolerance can shorten the ASS drawing. When simplifying would merge regions or close a hole, Mask keeps the exact contour. **Patch tolerance** applies to repair drawings.

For **Find surface inside clip**, each selected line needs a top-level `\clip` and must be free of top-level `\iclip` tags. **Classic AutoGrask** requires exactly one such clip per line and uses the bright-paper profile. Installing Mask includes the segmentation and inpainting models.

During **Video / ASS patch** and **Apply**, Mask shows the current stage and a percentage when it can measure progress. When applying several regions, it also shows which one is in progress. Press Escape or **Cancel** to stop the operation. If a model or libass is processing an image, cancellation can take effect after that call finishes. **Close without applying** exits the session and discards its output.

**Apply** can reuse the drawing from **Video / ASS patch**. Editing the region or changing its repair settings clears that drawing.

[Hephaestus tools](Hephaestus.md)
