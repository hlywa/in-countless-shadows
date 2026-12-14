# In Countless Shadows

## A word is a unit of play

I am interested in sonnets as engines of possibility. The player picks up a whole word. What that word does depends on where it lands.

The opening puzzle uses line 9 of Sonnet 17. The speaker imagines his papers “yellow’d with their age.” Two lines earlier, “The age to come” names the future readers who will call him a liar. Now *age* belongs to the paper in their hands. At the end of the line it also rhymes with *rage*. Move *age* into the middle and the line still has ten syllables, but the rhyme with *rage* falls elsewhere. This is the kind of choice I want a player to hear.

## From one line to fourteen

The first letterpress studies let the player stretch *stretchèd* in line 12 across two syllable positions and follow *song* back to *tongue* in line 10. That rhyme was a choice I could make for those two lines. The full editor checks the endings again when the player moves either word. An early word tray also let the player print any arrangement that filled ten syllable positions. Counting syllables alone gave the player little reason to consider word order. [Letterpress prototype](https://github.com/hlywa/in-countless-shadows/commit/ff538dcf91b9ca417ace86c86cf04dd7e21085c4) · [Word tray and rhyme experiment](https://github.com/hlywa/in-countless-shadows/commit/bee525258685e13d3d1ad675c501442cae48407c)

An earlier menu offered separate puzzles for the turn, rhyme, and meter. Playing *Knotwords* helped me see a problem with that opening. It asked players to choose a term before they had done anything with a word. One Line now gives them a move they can use throughout the poem. The earlier scenes are still in the project. [Earlier design notes](https://github.com/hlywa/in-countless-shadows/blob/e96812b/design/notes.md)

In my December 2 plan, I wanted to begin with the last two lines. The player would try *lies* and *rhyme* against *time*. I chose the couplet because the word *rhyme* names one of the two ways the speaker imagines the young man living on. The opening I went on to use starts with the yellowed papers in line 9. A player learns to lift and reorder words there, then uses the same move across all fourteen lines.

## Type and ink

On a hand press, a compositor set letters and spaces into lines. The assembled type was locked into a frame before the printer took an impression on paper. I want the game to borrow the distinction between setting and printing. Its blocks are whole words because word order is what the player can change. The title uses blackletter. The movable words use EB Garamond so a player can read the line as they set it.

A thin line shows where a word will go. When I release it, the word settles into place and I can lift it again. The stronger ink impression comes when I press R to read the poem. Even then a line break can leave a thought unfinished. The opening line ends on *age*, but we have to read on to “Be scorn’d” to learn what the speaker fears will happen to those papers.

## What the game keeps track of

Each tile has a word ID, so two copies of *age* can move independently. Each line holds its word IDs in reading order. When a player releases a tile, the editor checks the line and available space, inserts the ID, and draws the words in their new order. An invalid drop restores the previous arrangement. Undo restores both the word order and the page of the word bank. [Word placement](../scripts/sonnet_player.gd) · [Line order and snapshots](../scripts/composition_state.gd)

One Line checks the order against Shakespeare’s line. The full editor counts syllables and checks the endings of paired lines against a small rhyme list. The list includes provisional readings. [One Line](../scripts/movable_type_lab.gd) · [Poem text and rules](../scripts/poem_data.gd)

Once a player has made a rhyme, I want to hear them read the two lines together and say what changed for the speaker.

## Development record

Rachel Heleva is developing the game solo and leads game and puzzle design. Her December 2 plan lists Gameplay Systems Programmer as her main role and User Experience as her sub-role. She also took responsibility for the web build and release as Technical Producer. She chose Sonnet 17, the one-line opening, and whole words as the pieces a player can move.

Rachel edited the default placement message from “Try another arrangement” to “Try another word.” She rebuilt the opening line in Godot and followed it into The Whole Sonnet. In the browser she put three words on separate lines and checked that the sidebar counted three occupied lines. [Placement message](../scripts/sonnet_player.gd)

Codex implemented the menu and editor refactor, fixed a save-loading error, extended the navigation and composition tests, and helped draft the documentation. A save with its version stored as text now leaves the current poem and its undo history intact. [Playable revision](https://github.com/hlywa/in-countless-shadows/commit/b01b5d09ae0fa9f5fa26ba0aea1d04f66af82307) · [Test results](../tests/VALIDATION.md)

Codex saved the original paper rustle as a WAV and changed the title to print one word at a time. In the editor, Codex separated keyboard shortcuts from word dragging and added the Main menu button shared with One Line. Codex also changed how One Line lays out its eight words. Both scenes now use the same function to count syllables and mark pauses within a line.

Rachel chose EB Garamond for the full poem. Codex set the font, fixed the word bank arrows, and updated the poetry marks. The editor now checks the poem when its words move and uses those results when it draws the page. Codex replaced the ink drips with the word settling on release and added the ink impression in the reading view.

Codex corrected the rhyme table and the reading view’s save, load, and export messages. The rhyme table groups *eyes* with *lies* because both end in a z sound. It groups *high* with *my* because both end on the vowel.

## References

Boluk, Stephanie, and Patrick LeMieux. *Metagaming: Playing, Competing, Spectating, Cheating, Trading, Making, and Breaking Videogames*. University of Minnesota Press, 2017.

Boluk and LeMieux describe how players make games of their own with the software they are given (p. 9). I’m interested in what someone sets out to make once all fourteen lines are theirs to rearrange. Which relationships in the poem will they pursue on their own? [Publisher](https://www.upress.umn.edu/9780816687169/metagaming/)

Egan, Gabriel. “The Printing of the Shakespeare First Folio.”

Egan follows a compositor from the typecase to the composing stick and then to the assembled page. Setting the type is the part of this process I want a player to feel when they pick up a word and change its place in a line. [Lecture](https://gabrielegan.com/publications/Egan2015c.htm)

Gage, Zach, and Jack Schlesinger. *Knotwords*. 2022.

One letter can belong to two crossing words. I wanted a player to be able to make a similarly small change in a sonnet and hear its effect several lines away. [Game and credits](https://www.playknotwords.com/presskit/)

Kamat, Anjali R. “Teaching History through Poetry.” *Love and Politics in the Sonnet*, Yale National Initiative, 2011.

In lesson 2, students read Sonnet 29 aloud and put fourteen strips of verse back in order. My opening puzzle changes the size of the piece. The player reads a single line, watches it scatter into eight words, and sets it again. [Lesson 2](https://teachers.yale.edu/download/units/11_02_04.pdf#page=10)

Palfrey, Simon. *Shakespeare’s Possible Worlds*. Cambridge University Press, 2014.

On page 18, Palfrey considers what a single word can do within a line, a quatrain, and a sonnet. The two appearances of *age* in Sonnet 17 give me a way to try that idea. What happens when the reader can pick up one of them? [“Purposes”](https://www.cambridge.org/core/books/shakespeares-possible-worlds/purposes/11B4D27B78622F9813E87287CDE335DF)

Shakespeare, William. “Sonnet 17.” *Shakespeare’s Sonnets*. Folger Shakespeare Library.

The opposition between the speaker’s aging papers and the child he imagines at the end of the poem gave me two possible places to begin the game. [Poem](https://www.folger.edu/explore/shakespeares-works/shakespeares-sonnets/read/17/)

Vendler, Helen. *The Art of Shakespeare’s Sonnets*. Belknap Press of Harvard University Press, 1997.

Vendler follows the speaker from imagining what future readers will say to seeing his own papers in their hands (pp. 116–118). I also return to the sonnet she pieces together from fourteen lines by Shakespeare (pp. 4–5). The lines meet the formal conditions of a sonnet. Reading them together raises a different question about whether one thought follows from the last. [Sonnet 17](https://www.jstor.org/stable/j.ctvjnrtwc.21) · [Introduction](https://www.jstor.org/stable/j.ctvjnrtwc.4)
