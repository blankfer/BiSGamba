# BiS Gamba — CurseForge page text

Paste everything below the line into the project description, in the Markdown editor. Kept here since
1.7.0 (18 Oct 2026); the page before it still said TBC Classic Anniversary. Big features update this
file and the live page together (Arn's rule); fixes stay in the changelog. House voice:
`_bisdev/docs/voice.md`.

Changed for 3.0.0 (31 Dec): "The table" rewritten for the round table, cards above twenty, three chat lines a
round, the host's call button and the one-line form. NOT on the live page yet: it goes up with the release.

Changed 10 Dec (no release; the phone app shipped in 2.1.0, 9 Dec): a new "On the phone" section after "Leaderboard" - the
Gamba app on BiS>OS's phone (TABLE, 3D ROOM, BOARD, DEBTS, PAY, SETTINGS) and its home-screen card.

Changed since the previous text (8 Nov, 2.0.0 - Forever 1.0): the minimap button spelled out (left = the
table, right = the options window, right-click again closes it); the BiS> Gamba page in the game's options
described as the full-page dashboard it is now; the quiet-new-install line now says existing players keep
their settings.

---

# BiS Gamba

**Gold gambling for raid nights, in the BiS theme. For WoW Forever.**

`/bisgamba` opens the table (`/gamba` works too). `/bisgamba help` lists every command.

## The table

Press **Open a table**, pick the gold, and the game goes up in raid chat as one line. People join by typing **1**, no addon needed, or with the **Join** button, which types the 1 for them. Once the rolls are called nobody can join, and anyone called who doesn't roll forfeits. In **Hi-Lo** the highest wins and the lowest pays, in **Lo-Hi** the other way round. Whoever pays, pays the difference.

Everybody stands around one round table in 3D. Your roll is a die on the felt in front of you: the best one gold, the worst one red, and the pile of gold in the middle grows with what the round is worth. It fits twenty people; a bigger raid turns into cards, best to worst.

One gold button is always your next step: join, roll, pay. Three short lines a round go to chat, so the raid can read along without the addon and without being spammed. If you host, one button calls whoever has not rolled. **Small** folds it all into one line for raid nights, and the window hides itself in combat.

## Deathroll

One on one, face to face. You on the left, your opponent on the right, the number to roll big between you. Whoever has to roll is lit. Pick them from your party or raid, or type a guildmate's whole name, and pick the gold: 500g starts at `/roll 500`. Every roll is out of the last one, and whoever rolls a 1 pays. Press **For fun** to roll without betting.

In a group they accept by typing **1**, so they don't need the addon, and one line at the end says who owes whom. Anybody in the group with the Gamba window open can watch. Press **DEATHROLL** at the bottom of the window, or `/bisgamba dr <name>`.

## Who owes who

Every result goes into a debts book that survives logout. Yours come first; everybody else's fold into one line. **pay** opens a trade with the next person you owe and hands you the amount to paste into the gold field, because no addon may fill it on this client. When the trade completes, the book settles itself.

You can't fib a debt away: only the person who was owed can clear it. Pay someone who doesn't run BiS Gamba and your own finished trade counts. When neither of you runs it, no addon ever sees the trade, so the debt says "on their honour" and leaves the book the next day.

## Leaderboard

Biggest winners and losers, all-time, with win and loss records, deathrolls too. Two boards side by side: **Pug** is every round you ever had, **Guild** is only games where both players are in your guild.

No one person can bend it. Your Gamba reads the rolls in chat itself and a round counts when the result follows from them. A round you missed counts once two different people who saw it say the same. Nobody can add a made-up round alone, empty your board or replace it.

## On the phone

With BiS>OS installed, its phone gets a Gamba app. **TABLE** is the round in progress: who's sitting, what they rolled, and one big button that's always the next thing to press (open a table, join, roll, pay). **3D ROOM** opens the full table. **BOARD** is the leaderboard; tap a name for their net, wins, losses and what's owed between you. **DEBTS** lists who owes you and who you owe, and **PAY** opens the trade. **SETTINGS** holds the same switches as the options window.

While a game runs, a card on the phone's home screen tells you when it's your turn to join or roll, or that you owe someone, without opening anything.

## Sound and settings

Short sounds for last call, your turn to roll, wins and losses. With [FojjiCore](https://www.curseforge.com/wow/addons/fojjicore) installed, one of its voice packs speaks them instead. Never the raid-warning sound.

The minimap button: left-click opens the table, right-click opens the options window (right-click again closes it), drag to move it. The options window is also behind the table's **Options** button and `/bisgamba config`.

Every setting is in the game's own options too: Esc > Options > AddOns > **BiS>** > BiS> Gamba is a full-page dashboard, with the sections down the left (table, timing, ledger, deathroll, sound, display, gamba) and each one's settings big and readable on the right.

A new install starts quiet: the table, hosting a game and the results in group chat work from the first minute, and the sounds, the window popping up when someone else deals, and the "you owe me" whispers on a trade wait until you switch them on. If you already had BiS Gamba, nothing changes for you: your settings stay as you had them.

## Works with

- **Other addons** can read the leaderboard, standings, debts and recent rounds through `BiSGambaAPI`. Read-only: nothing else can move gold or settle a debt.
- Part of the BiS family. Talks to the other BiS addons over one shared channel; `/biscomm off` silences it.
