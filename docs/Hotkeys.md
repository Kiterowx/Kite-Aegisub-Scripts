# Hotkeys 2.0.6

English | [Español](es/Hotkeys.md) | [Index](../README.md#documentation)

Use Hotkeys to browse actions, manage favorites, migrate shortcuts and edit shared settings. The default entries are **: Kite Hotkeys :/Sync** and **: Kite Hotkeys :/Config**. A saved menu root or a custom DependencyControl menu can change where these entries appear. Hotkeys requires `kite.UI` 2.0.6 or later.

## Sync existing assignments

Sync reads the configured Aegisub hotkey JSON and DependencyControl configuration, then proposes command-path changes caused by known namespace/menu renames or a changed custom menu. It preserves each keyboard context and its assigned keys. Assign new keys in Aegisub's shortcut preferences. Sync leaves an unrecognized menu path intact when it cannot identify the start of the command.

Review the old and new paths. Choose **Apply** to update the shortcuts or **Close/Cancel** to leave them unchanged. Sync combines keys without duplicates when several paths lead to the same command. If A moves to B and B moves to C, the original keys for A go to B only.

If the hotkey file changes during review, run **Sync** again. Before applying changes, Sync creates a dated backup (`.bak-...`) and shows its location in the report. If the backup fails, the shortcuts stay unchanged. Restart Aegisub if the new shortcuts do not take effect right away.

Migration depends on DependencyControl records and recognized path conventions. The report is the place to review a proposed custom-menu relocation; a command absent from those records may require manual reassignment. The tool does not rewrite DependencyControl's customMenu preference itself.

## Configure paths and favorites

Config contains the hotkey file path, DependencyControl config path, menu root and favorites root. Defaults use Aegisub's user paths. **Registered** shows known commands collected from published script catalogs, existing assignments and saved favorites. A published catalog describes the last registered actions; it can remain after a script has been removed or before a source script reloads.

Choose a **Source**, enter a **Favorite path**, then use **Add Favorite**. The path is relative to the configured favorites root; `Timing/Join` creates a nested group. Leaving it empty uses the source action's final name. Adding an existing path updates its source. Full paths beginning with the configured menu/favorites roots are normalized without duplicating those roots, including custom multi-part roots.

Reload Automation to activate the favorite. If the source script is missing, the favorite stays saved and becomes available when you install and load that script.

**Remove Favorite** removes the saved mapping; reload to clear an already registered menu entry. **Save** persists path/root changes. **Registered** and **Settings** return to the current unsaved form, retaining the chosen source, paths and favorite name. Closing discards unsaved edits. Add/Remove persist their actions immediately; closing afterward does not undo an already saved favorite. Write errors return to the draft with an error report.

## Shared settings

**Settings** opens the shared store's section list. Select a namespace/section and Edit its JSON values. Keep the existing keys and value types; invalid JSON or structural changes are rejected while the draft stays available for correction. Save writes the selected section; Back returns without saving that draft. The owning script reads the updated values when its settings flow reloads them, so a script may need to be reopened/reloaded.

Hotkeys saves settings and favorites in `kite.settings.json`. When Hotkeys is installed, Hephaestus reads favorites from the Aegisub profile and shares its command list through `cache/kite.actions`. Each Hephaestus tool keeps its preferences in `Hephaestus/config`. You can use the other scripts without installing Hotkeys.
