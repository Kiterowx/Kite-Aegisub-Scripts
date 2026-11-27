# Drawing

English | [Español](es/AutoDrawing.md) | [Index](../README.md#documentation)

**Hephaestus Fansubber → Automata → Drawing → Convert** converts images to ASS drawing events. Select an uncommented dialogue line to supply the style, timing and layer.

1. Choose a still image or an SVG. Drawing accepts PNG, JPEG, WebP, BMP, TIFF, GIF and TGA. Export animated or multipage inputs as separate stills.
2. Choose a mode. **Alpha** traces opacity. **White matte** and **Dark matte** trace the foreground by brightness. **Color** preserves multiple colors. Set the output position and compare **Original** with **ASS** in the preview.
3. Choose **Apply** to insert the drawing below the source line. Use Undo in Aegisub to remove the insertion.

For a sequence, select the destination lines and open the corresponding images in frame order. Load the video so Drawing can map the sequence to frame times. Check the preview when source dimensions and subtitle resolution differ.

[Hephaestus tools](Hephaestus.md)
