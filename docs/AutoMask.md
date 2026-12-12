# Mask

English | [Español](es/AutoMask.md) | [Index](../README.md#documentation)

**Hephaestus → Automata → Mask** samples the open video frame to create a vector clip, inverse clip, drawing or repair patch. Position the playhead on the frame and select the dialogue line that will receive the result.

1. Mark the foreground and background with points or a box, then choose **Segment**. Check the boundary in the preview.
2. For a repair patch, choose **Painted mask** to use the area you marked or **Surface detection** to find a surface. **Use whole clip** uses the entire clipped area. **Find inside clip** limits detection to that area. Use **Surface profile** to adjust the reconstruction.
3. Choose **Clip**, **Inverse clip**, **Shape** or **Repair patch**. Use **Apply** to send the result to the subtitle grid.

**Clip** and **Inverse clip** keep the text and other tags. **Shape** inserts a contour one layer above each source. **Repair patch** replaces the source with drawings on the same layer and at the same times. If the source is linked to Motion or Warp, Mask keeps it and inserts the patch after it. The new drawings are independent of the link.

**Magnetic lasso** follows edges in the video frame. Click to place anchors. Hold Alt while placing an anchor to draw a straight segment. **Add** includes the enclosed area and **Subtract** cuts it out. For **Correct edge**, place the first and last anchors on the same boundary and trace the new edge between them. Press Enter to finish, Backspace to remove the last anchor, or Escape to discard the unfinished path. Each finished path takes one step to undo.

Use the wheel to zoom around the pointer and drag with the middle mouse button to pan. Drag a slider to change its value, hold Shift for finer movement, or click the number to type a value and press Enter.

Under **Advanced**, **Contour tolerance** controls the number of vertices in a clip or shape. Leave it at 0 px for the exact pixel outline. A higher tolerance can shorten the ASS drawing. When simplifying would merge regions or close a hole, Mask keeps the exact contour. **Patch tolerance** applies to repair drawings.

For **Find inside clip**, each selected line needs a top-level `\clip` and must be free of top-level `\iclip` tags. Installing Mask includes the segmentation and inpainting models.

During **Video / ASS patch** and **Apply**, Mask shows the current stage and a percentage when it can measure progress. When applying several regions, it also shows which one is in progress. Press Escape or **Cancel** to stop the operation. If a model or libass is processing an image, cancellation can take effect after that call finishes. **Close without applying** exits the session and discards its output.

**Apply** can reuse the drawing from **Video / ASS patch**. Editing the region or changing its repair settings clears that drawing.

[Hephaestus tools](Hephaestus.md)
