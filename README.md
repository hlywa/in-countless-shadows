# In Countless Shadows

I am interested in sonnets as engines of possibility. In the same way that a deckbuilder derives its possibility space from the relationships between individual cards, a sonnet derives its possibilities from the relationships between individual words, rhythmic patterns, rhyme, and rhetorical structure.

In the first puzzle, the player rebuilds one line of Shakespeare’s Sonnet 17. In the full poem, the same words can move between lines. Moving a word changes what the player hears when they read the poem back.

[Play on itch.io](https://hlywa.itch.io/in-countless-shadows) · [Play on GitHub Pages](https://hlywa.github.io/in-countless-shadows/) · [Trailer](https://drive.google.com/file/d/1g7Ng8FZfSUidRgrssU54-0LM8FsB1Svd/view?usp=drive_link) · [Press kit](#press-kit) · [Initial plan](https://docs.google.com/document/d/1fWs5TibhDMsqMZSN_KGolOYsSrSLM5gt8ZdnQY0NIK0/edit?usp=drive_link)

## Play

1. Choose **Begin**. Read the line, then drag the eight words back into place. You can pick them up again to change their order. When the line is set, choose **Set the whole sonnet**.
2. In **The Whole Sonnet**, wait for the words to scatter or click to release them. Drag words from the bank onto the page. Use the arrows or scroll over the bank for more words. Press **H** for poetic marks and **R** to read your arrangement.
3. **Level Select** opens either puzzle directly. **Settings** toggles sound.

In the full editor, **Ctrl/Cmd+Z** undoes a move. **Ctrl/Cmd+Shift+Z** or **Ctrl/Cmd+Y** redoes it. **S** saves, **L** loads, and **E** exports the poem as plain text to the game’s user data folder.

To run locally, open `project.godot` in **Godot 4.7.2 stable**, let the assets import, and press **F5**.

## A word is a unit of play

In “The age to come,” the speaker imagines his future readers. Two lines later, his papers are “yellow’d with their age.” Move that second *age* into the middle of its line. The syllable count stays the same, but when you reach *rage* two lines later, you hear a different ending.

Drawing on Simon Palfrey's account of poetic form and existing practices of sonnet pedagogy, I want to explore these relationships through puzzle design. In one of Anjali Kamat’s lessons, students put fourteen strips of verse back in order. I wanted to see what happens when the piece you can move is a word. My early word tray accepted any arrangement that filled ten syllable positions. Playing *Knotwords* made me reconsider a menu that asked players to choose between rhyme, meter, and the turn. My December plan opened with the couplet. I chose line 9 for the opening so the player could learn one move before setting the whole poem. [Letterpress prototype](https://github.com/hlywa/in-countless-shadows/commit/ff538dcf91b9ca417ace86c86cf04dd7e21085c4) · [Word tray experiment](https://github.com/hlywa/in-countless-shadows/commit/bee525258685e13d3d1ad675c501442cae48407c)

Each copy of *age* has its own ID. Each line stores those IDs in reading order. Dropping a word updates the order. Dropping it outside the page restores its previous place. The editor counts the syllables in each line and compares the last words of paired lines. Stress, historical rhymes, and possible turns are provisional readings. [October word-order commit](https://github.com/hlywa/in-countless-shadows/commit/402bd197ff78bcf71d5744b4ba82d975544d9fae) · [Word placement](scripts/sonnet_player.gd#L643) · [Poem rules](scripts/poem_data.gd#L234)

On a hand press, a compositor set letters and spaces into lines. Here the pieces are whole words set in EB Garamond. A word settles when you release it. The darker impression comes when you press **R** to read.

## Contributions and testing

Rachel Heleva, solo project. My main role was Gameplay Systems Programmer and my sub-role was User Experience. I also took responsibility for the web build. I chose the poem, the word pieces, and the one-line opening. I changed the placement prompt from “Try another arrangement” to “Try another word.” [One Line](scripts/movable_type_lab.gd) · [Placement prompt](scripts/sonnet_player.gd#L668)

In Godot I rebuilt the eight-word line, checked that it counted ten syllables, and opened the full editor. In the browser I placed “And,” “The,” and “Such” on separate lines and checked that the sidebar counted three occupied lines and zero rhyme pairs. The December 14 build passed all five automated test suites. iPad touch and rotation still need a playthrough. [Tested game revision](https://github.com/hlywa/in-countless-shadows/commit/7c316947226939691c4010ec04af68a765926b86) · [Test results and limits](tests/VALIDATION.md)

I consulted Codex about how to organize the editor and used its code suggestions and test cases for menu navigation and word placement.

## Rachel Heleva’s competency claims

### Game Design Reasoning — Mastered

I wanted to see what a reader could learn about a sonnet by moving one word. My first tray accepted anything that filled ten syllable slots. Ten syllables told you the words fit. I was more interested in what happened when the same ten syllables could be read two ways. After playing *Knotwords*, I reconsidered opening with a menu of poetic concepts. I chose line 9 because I could ask the player to set eight words, then give them the whole poem and let them use that move again. In Godot I rebuilt the line, checked that it reached ten syllables, and placed “The” in the full editor. Codex helped with editor organization, word-placement code suggestions, test cases, and drafting these claims. The choice of poem, word pieces, and opening line was mine. [Early word tray](https://github.com/hlywa/in-countless-shadows/commit/bee525258685e13d3d1ad675c501442cae48407c) · [One-line opening](https://github.com/hlywa/in-countless-shadows/commit/b01b5d09ae0fa9f5fa26ba0aea1d04f66af82307) · [Playthrough](tests/VALIDATION.md)

### Game Systems — Developed

I wanted each word tile to stay identifiable when it moved. Sonnet 17 has two copies of *age*, so the composition stores a separate ID for each copy and keeps the IDs in reading order on each line. This lets a drop change the position of one tile without changing the other copy. In the browser build I placed “And,” “The,” and “Such” on separate lines and checked that the editor counted three occupied lines. The composition tests provide evidence for word order and undo. Codex supplied word-placement code suggestions and test cases. [Word-order revision](https://github.com/hlywa/in-countless-shadows/commit/402bd197ff78bcf71d5744b4ba82d975544d9fae) · [Composition tests](tests/test_composition.gd) · [Playthrough](tests/VALIDATION.md)

### Interaction Design — Developed

I wanted the opening to teach drag and drop on one line before the player had to navigate a whole poem. The tray gives the loose words a place to start, and the count changes as words are placed. I also changed “Try another arrangement” to “Try another word” to make the next action clearer. I rebuilt the line in Godot and checked that the count reached ten and that I could continue into the full editor. Codex helped with placement code and checked intermediate counts in Chrome. [Tray and syllable count](https://github.com/hlywa/in-countless-shadows/commit/dbb5552) · [Placement prompt](scripts/sonnet_player.gd#L668) · [Playthrough](tests/VALIDATION.md)

### Engine Usage — Developed

The opening puzzle and the full editor are separate Godot scenes with different controls. I checked the handoff in Godot by completing the opening line, choosing **Set the whole sonnet**, and placing “The” after the editor loaded. The navigation tests check the scene transitions, and the web build runs those tests before exporting. Codex suggested navigation code and test cases and separately checked the transition in Chrome. [Scene change](scripts/movable_type_lab.gd#L144) · [Navigation tests](tests/test_navigation.gd) · [Web build workflow](.github/workflows/web.yml) · [Playthrough](tests/VALIDATION.md)

### System Interrelations — Developed

Moving a tile changes both its position in the composition and what the poem rules can detect. A word can move within a line without changing its syllable count, while a change to the final word can change a rhyme with another line. In my browser playthrough I checked that three occupied lines showed zero rhyme pairs. Codex separately checked positive and negative examples in Chrome, including *eyes / high* and *eyes / lies*. I used Codex suggestions for editor organization and word placement. [Rhyme rules revision](https://github.com/hlywa/in-countless-shadows/commit/7c31694) · [Playthrough and rhyme checks](tests/VALIDATION.md)

### Design Context — Developed

Anjali Kamat’s sonnet lesson has students put fourteen strips of verse back in order. I chose a smaller piece for my game so players could change a line from within it. Setting the opening line and then placing a word in the full editor let me check that the same action works at both scales. The choice to use Shakespeare’s words as movable pieces was mine. Codex helped with word-placement code suggestions and with drafting this documentation. [Design notes](#a-word-is-a-unit-of-play) · [Kamat’s lesson](https://teachers.yale.edu/download/units/11_02_04.pdf#page=5) · [Opening puzzle](scripts/movable_type_lab.gd) · [Playthrough](tests/VALIDATION.md)

## Credits

The game uses a working modernized transcription of Shakespeare’s Sonnet 17. The typefaces are distributed under the SIL Open Font License. [UnifrakturCook license](assets/fonts/UnifrakturCook/OFL.txt) · [EB Garamond license](assets/fonts/EB_Garamond%2CUnifrakturCook/EB_Garamond/OFL.txt)

First shown at a session of the Computational Poetry Reading Group at tiat. [Game Poems](https://luma.com/gamepoems)

## Press kit

*In Countless Shadows* is a game by Rachel Heleva about what a word can do in a sonnet. Players set one line of Shakespeare’s Sonnet 17 in type, then rearrange all fourteen. Moving *age* to the middle of its line keeps all ten syllables and changes where you hear its rhyme with *rage*.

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
