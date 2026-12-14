# Testing

## December 14 playthrough

| Build | Checked by | Result |
| --- | --- | --- |
| Godot 4.7.2 on macOS | Rachel | Rebuilt the eight-word line. It showed ten syllables. **Set the whole sonnet** opened the editor, and placing “The” filled one line. |
| Published browser game | Rachel | Placed “And,” “The,” and “Such” on separate lines. The sidebar showed three occupied lines and zero connected rhyme pairs. |
| Desktop Chrome, 1280 × 720 | Codex | Reached the full editor from One Line in both the local export and the published build. Some poetic marks and the back arrow appeared as boxes in the earlier build. |

[Playthrough revision](https://github.com/hlywa/in-countless-shadows/commit/b01b5d09ae0fa9f5fa26ba0aea1d04f66af82307) · [Pages build](https://github.com/hlywa/in-countless-shadows/actions/runs/49344399971)

Codex checked the following changes during the December 14 revisions.

- **Word placement and controls.** In Chrome, the first five words in the opening line counted seven syllables and the completed line counted ten. Both word-bank arrows changed pages. A drop below the page returned the word to its line. **H** showed poetic marks, **R** opened the reading view, and the menu button returned to the title.
- **Rhyme and marks.** Moving *time* to line 13 paired it with *rhyme* on line 14. Changing the endings of lines 1 and 3 gave one rhyme for *my / high*, zero for *eyes / high*, and one for *eyes / lies*. “The” beside “the” showed an echo. An earlier Garamond build showed a square for the period inside line 8’s closing quote.
- **Save, load, and export.** In the reading view, loading before the first save showed “No saved composition yet.” Save and export showed confirmations. After *eyes* moved from line 1 to line 5, loading restored it to line 1.
- **Type and sound.** In Godot, a released word settled three pixels in both scenes and could be picked up immediately. The reading view opened at its darkest impression and then lightened. Both placement sounds reached Godot’s audio mixer.

[Tested game revision](https://github.com/hlywa/in-countless-shadows/commit/7c316947226939691c4010ec04af68a765926b86) · [Passing build](https://github.com/hlywa/in-countless-shadows/actions/runs/49371947441)

## Automated checks

The December 14 build cited above passed five suites with Godot 4.7.2. After the retired scenes were removed, Codex ran the four remaining suites on a clean import with Godot 4.7.2. Poem data, composition and undo, scene loading, and navigation all passed. This cleanup has not been played manually or deployed. The Pages workflow runs the four suites with Godot 4.7 stable before exporting. Save checks include duplicate IDs, unsupported versions, and word widths in older saves. Quitting during playback in an earlier check produced an audio warning that cleared when playback finished.

Run from the project directory with the Godot executable on your path.

```sh
godot --headless --path . --editor --quit
godot --headless --path . --script res://tests/test_poem_data.gd
godot --headless --path . --script res://tests/test_composition.gd
godot --headless --path . --script res://tests/test_scene_smoke.gd
godot --headless --path . --script res://tests/test_navigation.gd
```

## December 14 reading prompts

Codex checked the local copy changes based on `096aa0b` in Godot 4.7.2 on macOS. All four suites passed. In The Whole Sonnet at 1024 × 576, the drag instruction fit above the page. Pressing **R** with only *lies* on line 1 showed no commentary. Adding *time* to lines 1 and 13 displayed the question about elapsed time below the poem. The other six questions and the web export were not checked visually.

## Remaining device checks

The title and Level Select still need a keyboard-only playthrough. Other open checks are audible volume and the sound toggle, small windows, exported text contents, browser refresh, and touch and rotation in iPad Safari.
