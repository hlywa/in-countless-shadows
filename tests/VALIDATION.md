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

## December 14 playthrough

[Game revision `b01b5d0`](https://github.com/hlywa/in-countless-shadows/commit/b01b5d09ae0fa9f5fa26ba0aea1d04f66af82307) · [GitHub Pages build and test run](https://github.com/hlywa/in-countless-shadows/actions/runs/49344399971)

| Build | Checked by | Result |
| --- | --- | --- |
| Godot 4.7.2 on macOS | Rachel | Rebuilt all eight words of One Line. The count reached ten syllables and **Set the whole sonnet** opened the full poem. Placing “The” filled one line. |
| Published browser game | Rachel | Placed “And,” “The,” and “Such” on three lines. The sidebar counted three occupied lines and zero connected rhyme pairs. |
| Desktop Chrome at 1280 × 720 | Codex | Opened One Line from Level Select, rebuilt the line, and opened the full poem. The path worked in the local web export and on GitHub Pages. Some poetry marks and the back arrow appeared as boxes. |
| Local Godot 4.7.2 build | Codex | Checked the title after each word appeared and opened One Line with Begin. Picking up and placing a word triggered the paper sound in both playable scenes. Captured audio from Godot’s mixer on both drops. Speaker volume still needs a listening check. |

In the local Chrome export, Codex placed “will” on line 1, saved it, moved it, and loaded the saved line. H showed the poetic marks and R opened the reading view. Tab and Enter returned to the title from The Whole Sonnet. A click returned to the title from One Line.

Codex rebuilt the eight-word line in Chrome with the new tray layout. “So should my papers, yellow’d” showed seven syllables, with a pause at the comma. The completed line showed ten syllables. **Set the whole sonnet** opened the full editor, where “will” appeared on line 1 in reading view.

Codex checked the Garamond poem in the local Chrome export. Line 8 showed a square for the period inside its closing quote. The right arrow opened page 2 of the word bank and the left returned to page 1. With marks on, placing “The” beside “the” showed an echo. Placing “will” beside “lies;” left the space between them unmarked.

Codex rebuilt the eight-word line in Chrome and opened The Whole Sonnet. Moving *time* from line 1 to line 13 paired it with *rhyme* on line 14. Dropping *time* below the page returned it to line 13. Pressing R showed both words in the couplet and one connected rhyme pair.

In Godot 4.7.2, Codex compared frames at release, halfway through the movement, and at rest. The word moved down three pixels in both scenes and could be picked up again immediately. The reading view's ink was darkest when it opened and lighter in each of the next two samples.

In Chrome, Codex changed the last words of lines 1 and 3. The editor counted one rhyme for *my / high*, zero for *eyes / high*, and one for *eyes / lies*. In Read, L showed “No saved composition yet” before the first save. S and E each showed a confirmation. After moving *eyes* to line 5, L restored it to line 1 and showed “Composition loaded.”

## Automated checks

All five suites passed on a clean import in Godot 4.7.2. The Pages workflow uses Godot 4.7 stable and runs the suites before exporting the game.

- **Navigation.** Mouse presses and releases opened Begin, both Level Select destinations, and Back. The scene-loading suite also covered the earlier Turn, Echo, and Measure scenes.
- **Word placement.** Moving a word earlier or later in a line put it at the insertion marker. A drop outside the page returned it to its previous line. Undo restored the preceding arrangement, and redo reapplied the move. The input check also opened the reading view and toggled the marks.
- **Save and load.** Loading a valid save restored the word order. Undo recovered the arrangement from before the load. The loader rejected duplicate word IDs and unsupported versions, including the string `"1"`, and preserved both the current poem and its undo history.
- **Existing saves in Garamond.** Using the tile widths from both versions, Codex checked that every line that fit in blackletter still fits in Garamond. A version 1 save with the tightest such line loaded, and undo and redo restored both arrangements.
- **Audio at shutdown.** The input checks reported audio objects still in use on immediate exit. Allowing playback to finish cleared the warning.

## Remaining device checks

Keyboard navigation through the title and Level Select, the sound toggle and audible playback, the layout at smaller window sizes, exported file contents, browser refresh, and iPad Safari touch and rotation still need a manual check. The game uses Godot’s mouse emulation for touch.
