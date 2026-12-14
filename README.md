# In Countless Shadows

*What if a reading of a poem were something you could try, like a solution to a puzzle?*

I made *In Countless Shadows* to see what you can learn about a sonnet by moving its words. Start with the eight words of one line from Shakespeare’s Sonnet 17. Once you’ve put them back in order, you can take apart all fourteen lines.

[Play on itch.io](https://hlywa.itch.io/in-countless-shadows) · [Play on GitHub Pages](https://hlywa.github.io/in-countless-shadows/) · [Trailer](https://drive.google.com/file/d/1g7Ng8FZfSUidRgrssU54-0LM8FsB1Svd/view?usp=drive_link) · [Press kit](#press-kit) · [Initial plan](https://docs.google.com/document/d/1fWs5TibhDMsqMZSN_KGolOYsSrSLM5gt8ZdnQY0NIK0/edit?usp=drive_link)

## Play

1. Choose **Begin**. Read the line, then drag the eight words back into place. You can pick them up again to change their order. When the line is set, choose **Set the whole sonnet**.
2. In **The Whole Sonnet**, wait for the words to scatter or click to release them. Drag words from the bank onto the page. Use the arrows or scroll over the bank for more words. Press **H** for poetic marks and **R** to read your arrangement.
3. **Level Select** opens either puzzle directly. **Settings** toggles sound.

In the full editor, **Ctrl/Cmd+Z** undoes a move. **Ctrl/Cmd+Shift+Z** or **Ctrl/Cmd+Y** redoes it. **S** saves, **L** loads, and **E** exports the poem as plain text to the game’s user data folder.

To run locally, open `project.godot` in **Godot 4.7.2 stable**, let the assets import, and press **F5**.

## Why move one word?

In “The age to come,” *age* means the future. Two lines later, the papers have “yellow’d with their age.” I wanted to be able to move one *age* and leave the other alone.

Simon Palfrey’s account of what a word can do at different points in a sonnet got me thinking about the size of a game piece. In my first word tray, any arrangement that filled ten syllable positions worked. My menu asked you to choose between rhyme, meter, and the turn. Playing *Knotwords* made me reconsider that division. [Letterpress prototype](https://github.com/hlywa/in-countless-shadows/commit/ff538dcf91b9ca417ace86c86cf04dd7e21085c4) · [Word tray experiment](https://github.com/hlywa/in-countless-shadows/commit/bee525258685e13d3d1ad675c501442cae48407c)

Each copy of *age* has its own ID. When you drag a word, the editor moves that ID in the line’s reading order. If you miss the page, the word goes back where it was. The marks for stress, historical rhymes, and possible turns reflect provisional readings of the poem. [October word-order commit](https://github.com/hlywa/in-countless-shadows/commit/402bd197ff78bcf71d5744b4ba82d975544d9fae) · [Word placement](scripts/sonnet_player.gd#L644) · [Poem rules](scripts/poem_data.gd#L234)

On a hand press, a compositor set letters and spaces into lines. Here the pieces are whole words set in EB Garamond. A word settles when you release it. The darker impression comes when you press **R** to read.

## Competency claims

### Design Context — Developed

Gina Bloom and Tiffany Werth encouraged me to look at sonnet pedagogy. I was interested in what a reader could learn by taking a poem apart and putting it back together. I made each word a piece so the reader could change a line from within. In Sonnet 17, the speaker imagines his papers “yellow’d with their age.” Two lines later he imagines a reader dismissing his verse as “a poet’s rage.” In the full editor you can move *age* earlier in its line and keep all ten syllables. When you get to *rage*, you’ve already heard its rhyme in a different place. I used Codex suggestions for placing the words. [Words of Sonnet 17](scripts/poem_data.gd) · [Line endings and rhyme pairs](scripts/poem_data.gd#L264)

### Game Design Reasoning — Developed

What interested me about *Knotwords* was that changing one letter could change two words. In my December plan, you chose between two endings for Shakespeare’s couplet. That gave you one rhyme to find, and I’d already picked both options. I chose line 9 for practice, then left all fourteen lines up to you. In Godot I set the eight words of line 9, opened the full poem, and placed a word on the page. I used Codex suggestions for the editor. [Initial plan](https://docs.google.com/document/d/1fWs5TibhDMsqMZSN_KGolOYsSrSLM5gt8ZdnQY0NIK0/edit?usp=drive_link) · [One-line opening](https://github.com/hlywa/in-countless-shadows/commit/b01b5d09ae0fa9f5fa26ba0aea1d04f66af82307)

### Interaction Design — Developed

In the opening puzzle, you can use all eight words and get ten syllables with two words still out of order. The count tells you the line is full. A prompt tells you that you can drag a word along the line to change its place. Once the words are in order, **Set the whole sonnet** appears. I rebuilt the line and checked that the button opened the editor. There I changed “Try another arrangement” to “Try another word” because one word is enough to make a move. I used Codex suggestions for placement and its browser checks for the count as the line fills. [Opening feedback](scripts/movable_type_lab.gd#L73) · [Word-placement feedback](scripts/sonnet_player.gd#L669)

### Game Systems — Developed

Sonnet 17 uses *age* twice. I wanted to be able to pick up the word in “The age to come” and leave the other copy where it was. Each tile has its own ID, and each line keeps those IDs in reading order. When a tile moves, its ID moves with it. In the browser I placed “And,” “The,” and “Such” on separate lines and checked that the editor counted three occupied lines. I used Codex suggestions for placement and test cases for restoring the word order. [Moving one tile](scripts/composition_state.gd#L23)

### System Interrelations — Developed

The editor counts every syllable in a line, but only its last word enters the rhyme comparison. In my browser playthrough, three lines held words and the rhyme count was still zero. Codex checked a second case for me. With *eyes* and *high* at the ends of lines 1 and 3, the editor found no rhyme. Replacing *high* with *lies* connected the lines. Both endings have one syllable. [Line counts](scripts/poem_data.gd#L214) · [Rhyme comparison](scripts/poem_data.gd#L264)

### Engine Usage — Developed

I wanted dragging a word to work the same way on one line and on the whole page. The opening scene uses the editor’s script and sets the active line to 9. When you finish that line and click **Set the whole sonnet**, Godot opens the full editor. I checked the change in Godot by placing “The” after the new scene loaded. I used Codex suggestions for the navigation code and its tests. [Opening scene](scenes/movable_type_lab.tscn#L15) · [Shared editor script](scripts/movable_type_lab.gd#L1) · [Scene change](scripts/movable_type_lab.gd#L144)

## Credits

I’m Rachel Heleva. I made this as a solo project. My main role was Gameplay Systems Programmer, my sub-role was User Experience, and I handled the web build. [One Line](scripts/movable_type_lab.gd) · [Placement prompt](scripts/sonnet_player.gd#L669)

I consulted Codex about how to organize the editor and used its code suggestions and test cases for menu navigation and word placement.

The game uses a working modernized transcription of Shakespeare’s Sonnet 17. The typefaces are distributed under the SIL Open Font License. [UnifrakturCook license](assets/fonts/UnifrakturCook/OFL.txt) · [EB Garamond license](assets/fonts/EB_Garamond%2CUnifrakturCook/EB_Garamond/OFL.txt)

I first showed the game at a session of the Computational Poetry Reading Group at tiat. [Game Poems](https://luma.com/gamepoems)

## Press kit

*In Countless Shadows* · Rachel Heleva · Browser puzzle game

Set a line of type. Move its last word and listen for what changes two lines later. Start with one line of Shakespeare’s Sonnet 17, then rearrange the whole poem.

| One Line | The Whole Sonnet |
| --- | --- |
| [![Five words set on the line, with seven of ten syllables filled.](press/one-line.png)](press/one-line.png) | [![Eight lines set in the editor, with four rhyme pairs connected.](press/whole-sonnet.png)](press/whole-sonnet.png) |

## References

- Boluk, Stephanie, and Patrick LeMieux. *Metagaming: Playing, Competing, Spectating, Cheating, Trading, Making, and Breaking Videogames*. University of Minnesota Press, 2017, p. 9. [Publisher](https://www.upress.umn.edu/9780816687169/metagaming/)
- Egan, Gabriel. “The Printing of the Shakespeare First Folio.” [Lecture](https://gabrielegan.com/publications/Egan2015c.htm)
- Gage, Zach, and Jack Schlesinger. *Knotwords*. 2022. [Game and credits](https://www.playknotwords.com/presskit/)
- Kamat, Anjali R. “Teaching History through Poetry.” *Love and Politics in the Sonnet*, Yale National Initiative, 2011. [Lesson 2](https://teachers.yale.edu/download/units/11_02_04.pdf#page=10)
- Palfrey, Simon. *Shakespeare’s Possible Worlds*. Cambridge University Press, 2014, p. 18. Palfrey considers what a single word can do within a line, a quatrain, and a sonnet. [“Purposes”](https://www.cambridge.org/core/books/shakespeares-possible-worlds/purposes/11B4D27B78622F9813E87287CDE335DF)
- Shakespeare, William. “Sonnet 17.” *Shakespeare’s Sonnets*. Folger Shakespeare Library. [Poem](https://www.folger.edu/explore/shakespeares-works/shakespeares-sonnets/read/17/)
- Vendler, Helen. *The Art of Shakespeare’s Sonnets*. Belknap Press of Harvard University Press, 1997, pp. 4–5, 116–118. [Introduction](https://www.jstor.org/stable/j.ctvjnrtwc.4) · [Sonnet 17](https://www.jstor.org/stable/j.ctvjnrtwc.21)
