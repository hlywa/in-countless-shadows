# Prototype validation

The GitHub Pages workflow runs the headless suites before export and reports exported file sizes.

## Run locally with Godot 4

From the project directory:

```sh
godot --headless --path . --editor --quit
godot --headless --path . --script res://tests/test_poem_data.gd
godot --headless --path . --script res://tests/test_composition.gd
godot --headless --path . --script res://tests/test_puzzle_levels.gd
godot --headless --path . --script res://tests/test_scene_smoke.gd
godot --headless --path . --script res://tests/test_navigation.gd
```

If your executable is called `godot4`, substitute that name. The project currently declares Godot 4.7 features. An older Godot 4 release may not import it.

## Earlier local refactor checks

Godot **4.7.2 stable** passed all five headless suites on the local working tree and on a temporary copy imported without the Godot cache. The navigation test sends mouse press and release events through the viewport to check Begin, Level Select, both puzzle destinations, and Back. Scene smoke and puzzle data tests retain coverage of the earlier teaching scenes.

A separate headless input pass checked an invalid drop, rebuilt One Line in order, followed Set the whole sonnet, then placed a tile, moved it between lines, rejected an off-page drop, and checked undo, redo, marks, and reading view. The off-page drop restored the tile to its last line, and undo restored its preceding line. The initial import also reported macOS system certificate and editor settings messages in the sandbox. Godot emitted an ObjectDB warning on exit from the separate input pass, after its assertions passed. A graphical launch from the sandbox aborted. Visual appearance, audio, browser behavior, and physical touch remain unverified.

## Desktop playthrough, December 14

Rachel rebuilt the featured line in the local Godot build. The screen showed “The line is set,” “10 of 10 syllables,” and the **Set the whole sonnet** button. She followed the button into The Whole Sonnet and observed all fourteen lines in their original order before the words scattered.

Rachel then placed “The” from the word bank onto the page. The sidebar showed “1 of 14 lines contain words” and zero connected rhyme pairs. The screenshot captures the placement and count. The brief placement message still needs a visual check.

## Consolidated checks, December 14

Codex ran all five headless suites and the active play path on a temporary copy imported with Godot 4.7.2. All passed. A separate input check compared the insertion marker’s horizontal position with the tile’s final position when moving a word earlier and later in the same line. Both matched. Placing the first word on line 1 produced the rhyme prompt for lines 1 and 3.

With the save file redirected into the temporary directory, Codex saved an arrangement, changed it, loaded the saved order, and used undo to recover the later edit. Loading a file with a duplicate word ID or an unsupported version preserved the arrangement and both history stacks. A version stored as the string `"1"` initially caused a GDScript type error. The loader now rejects it with the same message as an unsupported numeric version. The composition suite covers numeric, string, and null versions that should be rejected.

The extra input runs reported audio objects still in use when they exited immediately after the last interactions. Both passed without that warning when the harness allowed playback to finish before shutdown. The Pages workflow uses Godot 4.7 stable. The desktop and headless checks used 4.7.2 stable.

## Web export, December 14

Codex exported the game with Godot 4.7.2 and its matching release template. In desktop Chrome at 1280 × 720, the check opened One Line from Level Select, dragged all eight words into order, and opened The Whole Sonnet. The browser reported no runtime errors on that path. Some poetry marks and the back arrow in the full editor appeared as boxes. Audio, touch, and rotation still need a device check.

## Manual pass for the submission build

- [ ] Start from a fresh checkout of the submission revision in Godot 4.7.2 stable.
- [ ] Tab through title controls and Level Select. Check mouse routes, keyboard activation, Back, and Main menu in both encounters.
- [ ] Reassemble and reorder One Line. Inspect the drop indicator, pause and stress marks, syllable count, and transition to The Whole Sonnet.
- [ ] Inspect the intro, page controls, snapping, rejected drops, reading view, and H overlay. Check save, load, export, undo, and redo.
- [ ] Check the title reveal, sound toggle, paper audio, and layout at the default and a smaller size.
- [ ] Verify the exported browser build, including refresh and iPad Safari touch and rotation.

## Known limits

The headless checks exercise data, scene loading, and synthetic input. Browser rendering and audio require the exported build. Touch uses Godot’s mouse emulation. The editor uses a scaled 1280 × 720 drawing area. Its editorial rhyme and meter data are provisional.
