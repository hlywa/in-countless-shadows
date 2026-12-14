# In Countless Shadows

## A word is a unit of play

I am interested in sonnets as engines of possibility. A word is a unit of play in *In Countless Shadows*. The player picks up a whole word. What that word does depends on where it lands. Palfrey describes how a single word can open several possible worlds while taking its place in a line, a quatrain, and a poem. I wanted to give a player a way to try that with their hands. [Simon Palfrey, *Shakespeare’s Possible Worlds*, p. 18](https://www.cambridge.org/core/books/shakespeares-possible-worlds/purposes/11B4D27B78622F9813E87287CDE335DF)

The opening puzzle uses line 9 of Sonnet 17. The speaker imagines his papers “yellow’d with their age.” Two lines earlier, “The age to come” names the future readers who will call him a liar. Now *age* belongs to the paper in their hands. At the end of the line it also rhymes with *rage*. Move *age* into the middle and the line still has ten syllables, but a different word answers *rage*. This is the kind of choice I want a player to hear. [Sonnet 17](https://www.folger.edu/explore/shakespeares-works/shakespeares-sonnets/read/17/) · [Helen Vendler on Sonnet 17, pp. 116–118](https://doi.org/10.2307/j.ctvjnrtwc.21)

## From one line to fourteen

Anjali Kamat gives students fourteen strips from Sonnet 29. They read lines aloud and use the form and sense of the poem to put them in order. My opening puzzle changes the size of the piece. The player reads one line, sees it scatter into eight words, and sets it again. In The Whole Sonnet the player can move any word to any line and read the result. [Kamat, “Teaching History through Poetry,” lesson 2](https://teachers.yale.edu/download/units/11_02_04.pdf#page=10)

An earlier menu offered separate puzzles for the turn, rhyme, and meter. Playing *Knotwords* helped me see a problem with that opening. It asked players to choose a term before they had done anything with a word. One Line now gives them a move they can use throughout the poem. The earlier scenes are still in the project. [Earlier design notes](https://github.com/hlywa/in-countless-shadows/blob/e96812b/design/notes.md)

In my December 2 plan, I wanted to begin with the last two lines. The player would try *lies* and *rhyme* against *time*. I chose the couplet because the word *rhyme* names one of the two ways the speaker imagines the young man living on. The opening I went on to use starts with the yellowed papers in line 9. A player learns to lift and reorder words there, then uses the same move across all fourteen lines.

## Type and ink

On a hand press, a compositor set letters and spaces into lines. The assembled type was locked into a frame before the printer took an impression on paper. I want the game to borrow the distinction between setting and printing. Its blocks are whole words because word order is what the player can change. [Gabriel Egan, “The Printing of the Shakespeare First Folio”](https://gabrielegan.com/publications/Egan2015c.htm)

For the next visual pass, I want a word to settle into place as one piece and stay easy to lift again. I want to try the stronger ink impression when the player reads the assembled line. Even then a line break can leave a thought unfinished. The opening line ends on *age*, but we have to read on to “Be scorn’d” to learn what the speaker fears will happen to those papers.

## What the game keeps track of

Each tile has a word ID, so two copies of *age* can move independently. Each line holds its word IDs in reading order. When a player releases a tile, the editor checks the line and available space, inserts the ID, and draws the words in their new order. An invalid drop restores the previous arrangement. Undo restores both the word order and the page of the word bank. [Word placement](../scripts/sonnet_player.gd) · [Line order and snapshots](../scripts/composition_state.gd)

One Line checks the order against Shakespeare’s line. The full editor counts syllables and checks the endings of paired lines against a small rhyme list. The list includes provisional readings. [One Line](../scripts/movable_type_lab.gd) · [Poem text and rules](../scripts/poem_data.gd)

In her introduction, Vendler pieces together a sonnet from fourteen lines of Shakespeare. The lines fit the form, but the speaker's thought is hard to follow. That distinction matters for playtesting. Once a player has made a rhyme, I want to hear them read the two lines together and say what changed for the speaker. [Vendler, introduction, pp. 4–5](https://www.jstor.org/stable/j.ctvjnrtwc)

## Development record

Rachel Heleva is developing the game solo and leads game and puzzle design. Her December 2 plan lists Gameplay Systems Programmer as her main role and User Experience as her sub-role. She also took responsibility for the web build and release as Technical Producer. She chose Sonnet 17, the one-line opening, and whole words as the pieces a player can move.

Rachel edited the default placement message from “Try another arrangement” to “Try another word.” She rebuilt the opening line in Godot and followed it into The Whole Sonnet. In the browser she put three words on separate lines and checked that the sidebar counted three occupied lines. [Placement message](../scripts/sonnet_player.gd)

Codex implemented the menu and editor refactor, fixed a save-loading error, extended the navigation and composition tests, and helped draft the documentation. A save with its version stored as text now leaves the current poem and its undo history intact. [Playable revision](https://github.com/hlywa/in-countless-shadows/commit/b01b5d09ae0fa9f5fa26ba0aea1d04f66af82307) · [Test results](../tests/VALIDATION.md)
