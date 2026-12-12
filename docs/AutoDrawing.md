# Drawing

English | [Español](es/AutoDrawing.md) | [Index](../README.md#documentation)

**Hephaestus → Automata → Drawing** converts images to ASS drawing events. Select an uncommented dialogue line to supply the style, timing and layer.

1. Choose a still image or an SVG. Drawing accepts PNG, JPEG, WebP, BMP, TIFF, GIF and TGA. Export animated or multipage inputs as separate stills.
2. Choose a mode. **Alpha** traces opacity. **White matte** and **Dark matte** trace the foreground by brightness. **Color** preserves multiple colors. Set the output position and compare **Original** with **ASS** in the preview.
3. For multicolor raster images, choose **Compact palette (lossy)** and choose **Light**, **Medium** or **Strong**. Drawing derives the palette from the image. This combines similar colors and opacities. Compare small details and edges with the original before applying. Use the size percentage to resize the output.
4. Choose **Apply** to insert the drawing below the source line. If the source belongs to Motion or Warp, the inserted drawing stays independent of that group. Use Undo in Aegisub to remove the insertion.

For a sequence, load the video and select the destination lines. Open one image per frame covered by those lines. Drawing sorts the images by filename, so `frame2.png` comes before `frame10.png`. Check the preview when source dimensions and subtitle resolution differ.

Use **First**, **Middle**, or **Last** to compare frames with the same settings. A two-frame sequence shows **First** and **Last**. Choose **Apply** to convert every frame. The progress bar counts completed frames. Choose **Cancel** during conversion to discard the drawings.

[Hephaestus tools](Hephaestus.md)
