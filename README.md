# In Countless Shadows

I am interested in sonnets as engines of possibility. In the same way that a deckbuilder derives its possibility space from the relationships between individual cards, a sonnet derives its possibilities from the relationships between individual words, rhythmic patterns, rhyme, and rhetorical structure.

Drawing on Simon Palfrey's account of poetic form and existing practices of sonnet pedagogy, I want to explore these relationships through puzzle design. I am interested in how players develop an understanding of a system through manipulating its constituent parts.

I am beginning with Shakespeare's Sonnet 17.

My development methodology is to examine existing exercises in sonnet pedagogy and explore how those exercises can become meaningful gameplay mechanics.

First shown at [Game Poems](https://luma.com/gamepoems), a session of the Computational Poetry Reading Group at tiat.

## Run the game

Open `project.godot` in **Godot 4.7.2 stable**, wait for the assets to import, and press **F5**. [Play in the browser](https://hlywa.github.io/in-countless-shadows/)

## Play

- Choose **Begin** to read and reassemble one line of Sonnet 17. Drag type from the tray to the line and drag placed words to reorder them. Restoring the original word order reveals **Set the whole sonnet**. Click it to enter the editor.
- Choose **Level Select** to open either encounter directly.
- In **The Whole Sonnet**, click to release the type early or wait for it to scatter. Drag words from the bank to a line. Click the page indicator or scroll over the bank to browse. Press **H** for formal marks and **R** to read the composition.
- Press **Ctrl/Cmd+Z** to undo and **Ctrl/Cmd+Shift+Z** or **Ctrl/Cmd+Y** to redo. In The Whole Sonnet, **S** saves, **L** loads, and **E** exports plain text to the Godot project’s user data folder. **Settings** toggles sound.

## Design and testing

- [Design notes and technical walkthrough](design/notes.md)
- [Validation results and known limits](tests/VALIDATION.md)
- [Movable Type Lab](MOVABLE_TYPE_LAB.md)
- [Research outline](research/paper.md) and [bibliography](research/bibliography.md)

Syllable counts and rhyme families reflect the current editorial rules. Stress, historical rhymes, and possible turns are provisional. The opening puzzle and its link to the full sonnet were checked in desktop Chrome. Some poetry marks appear as boxes in the browser. Touch controls still need a check on iPad.

## Credits and licenses

- Game and research by Rachel Heleva.
- Codex assisted with the menu and editor refactor, save loading, tests, and documentation. [Development contributions and playthrough evidence](design/notes.md#assistance-and-evidence)
- William Shakespeare, Sonnet 17, public-domain text with a working modernized transcription. See the [bibliography](research/bibliography.md) for edition and interpretation references.
- UnifrakturCook and EB Garamond are distributed under the SIL Open Font License. [UnifrakturCook license](assets/fonts/UnifrakturCook/OFL.txt) · [EB Garamond license](assets/fonts/EB_Garamond%2CUnifrakturCook/EB_Garamond/OFL.txt).

The course release identifier, current press kit and trailer links, and student-authored competency claims remain pending. [ECS 179 project requirements](https://github.com/dr-jam/GameplayProgramming/blob/master/GameProject.md)
