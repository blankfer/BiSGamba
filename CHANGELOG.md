# BiS Gamba - Changelog

## 3.0.0

- **A new table.** Everybody in the round stands around one round table in 3D, looking at the middle. Your roll is a die on the felt in front of you: the best one gold, the worst one red, and the pile of gold in the middle grows with what the round is worth. When it is over, big words say who pays whom, and the gold slides to the winner once it is paid. It fits up to twenty people.
- **Hi-Lo or Lo-Hi.** In Hi-Lo the highest roll wins and the lowest pays, as always. In Lo-Hi it is the other way round: the lowest wins, the highest pays. Pick it when you open a table; the line in chat says which one it is. `/bisgamba hilo 100` and `/bisgamba lohi 100` do the same.
- **The line at the top says what is going on.** Who is in, the last call counting down, who rolled what, who everybody is waiting for, who owes whom. Only the words that change roll over. The small bar says it too.
- **People step out of a portal** when they type 1 and you have the table open.
- **The deathroll, face to face.** You and the other one stand big on either side, whoever has to roll is lit, and the number to roll is the biggest thing between you. It is the second tab of the window.
- **A deathroll goes through chat**, so nobody needs the addon for it: "Deathroll 500g, Brakka: type 1 to accept", a 1, real rolls, and one line at the end that says who owes whom. If the other one has not rolled for a minute you can call it off.
- **Watch a deathroll.** When two people in your group play one, everybody with the Gamba window open sees every roll. Nothing opens by itself, and a round at the table is never interrupted.
- **Other people's games on your table.** Somebody in your group runs a gamba game in chat with another addon, or by hand? Your Gamba notices, and asks once: "Show it here" or "Not this one". The table shows their gold, whose game it is and how many are in. Whoever typed 1 stands at the table, the real rolls are the dice, and ties are rolled off. It reads chat and nothing else, and never types for you: only Join types your 1.
- **It learns how they write.** When the rolls and the host's last line say the same, the round is written down and that kind of game comes to the table by itself next time. When they don't, it was only shown: no debt, nothing on the board. Where the lowest wins, somebody has to say so before the first roll. Do you have another gamba addon yourself? Then it keeps quiet. Off: Options > Other people's games. `/bisgamba follow` brings back one you sent away.
- **Looks: things to wear at the table.** Play with other people and you get painted dice, a light under your feet, a portal of your own colour and a move for when you win. **Looks** at the top of the window shows what you have and how far the next one is. Gold never counts, only playing with at least three others does. Nothing runs out, and a loss never takes anything away.
- **Titles by your name:** Lucky at 10 wins, Golden Hand at 50, The House at 100. A win at a table for 100 counts as two, over 150 as three, and up to three wins a day count. They need different people to win from, so nobody gets one with a friend and an evening.
- **A silver crown for hosts, a gold one at 50 wins.** And your win % if you want it shown; it is off until you switch it on.
- **Titles, crowns and win % are never taken on somebody's word.** Every Gamba works them out from the rounds in its own books, so nobody can give themselves one.
- **Fixed:** a host who plays flat (the loser pays all of it) was not believed by people whose own setting was the gap. The table says now how it pays.
- **Fixed:** tall people at the back of the table stood a little too near, on top of the dice.
- **A leaderboard no one person can bend.** Your Gamba reads every 1 and every roll in chat itself, and a round counts when the result follows from them. A round you were not there for counts once two different people who saw it say the same. Until then the board says it is waiting.
- **Two boards: Pug and Guild.** Pug is everything, all of your history. Guild is only games where both are in your guild, told by guildmates, and it lists only who is in the guild now. Deathrolls count on both.
- **Nobody can empty your board or swap it for theirs.** "Reset for everyone" and "take their ledger" are gone. You can still empty your own.
- **Nothing falls off the end any more.** The board used to forget everything past 400 rounds; now the oldest are added up and stay in the totals.
- **A result that does not match the rolls in chat is refused**, and so is a debt from a round you never joined.
- **New:** on the phone of BiS>OS, Gamba now has the deathroll, every option, who wins and how much, and the same buttons as the window.
- **Fixed:** with many people rolling at once the game refused some of Gamba's messages and they were lost, so other windows could miss a roll. They are sent again now.
- **Fixed:** a round lost by never rolling did not reach the other players' books. Guild deathrolls were missing from the guild's board.
- **The team game is gone.** What was won and lost in old team games stays on the board and in the debts.
- **More than twenty people turn into cards** by themselves: the best big on the left, the worst on the right, everybody else in order between them.
- **One gold button is always your next step:** open a table, join, call the rolls, roll, pay, next round.
- **Three short lines a round in chat.** The game opening, "roll now", and who owes whom how much. Every 1, every tie and whoever never rolled stay in chat too, because the chat is the record. A wrong roll and a 1 that came too late are only on the host's own window now.
- **Last call.** One button tells the chat there are ten seconds left to type 1, counts down, and then the rolls start by themselves. How long is in the options.
- **The host can call whoever has not rolled:** one button names them in one line, then rests ten seconds. Beside it, a button to end the round. The automatic reminder is off unless you set it.
- **The options are a page of the window now,** in plain words, with what each one does under it.
- **Two switches at the bottom:** open when a game starts, and sound.
- **Small:** one line for raid nights, with the same gold button, and for the host the last call or the call for the missing beside it. `/bisgamba small`, or **Small** at the top of the table.
- **The window from before is still there:** options, display, "the window from before", or `/bisgamba classic`.
- **Fixed:** a tie that nobody rolled again could not be ended.

## 2.1.1

- **Names, rolls and moods never sit on each other** on the table any more.
- **Carries the newest BiS library**, the same one BiS>OS and BiS Healing bring. Whichever BiS addon has the newest copy, all of them use it.

## 2.1.0

- **Gamba on the phone:** with BiS Tools' phone, a Gamba app with four tabs: TABLE (the game in progress, class colours and circles, won/lost under each name), BOARD, DEBTS and SETTINGS, plus a live card while a game runs.
- **Shares the new raid loot recorder's notes** (the BiS library every BiS addon carries). No BiS addon sends where you are any more.

## 2.0.2

- **The table view moves smoothly.** People turn toward whoever they face instead of snapping round, and a walk starts slow, speeds up, and eases to a stop. See it with `/bisgamba table demo round`.

## 2.0.1

- Fixed: if a fight started while you were dragging the Gamba window, it was put away with the drag still on, and it came back after the fight stuck to your mouse. A fight now ends the drag first, and the window stays where you dropped it.

## 2.0.0 - Forever 1.0

- BiS> Gamba in Esc > Options > AddOns is a full-page dashboard now: every section down the left, its settings big and readable on the right.
- Minimap right-click opens the options window again (click again to close); the BiS> page no longer squeezes that window inside it.
- **The minimap button's right-click opens the options now** (it used to roll for you). Left-click is still the table, and the roll is the table's own **roll** button. The tooltip says it: left-click the table, right-click options, drag to move.
- **Gamba's settings are in the game's own options too.** Esc > Options > AddOns > **BiS>** > BiS> Gamba: every setting of the options window, a button to open the table, and on the BiS> front page a line saying whether the pop-up and the sounds are on.
- **A new install starts quiet.** The table, hosting a game and the results in group chat work from the first minute. The window popping up when someone else deals, the sound cues and the "you owe me" whispers on a trade start off - switch each on in the options (**open on a new game**, **sound cues**, **whisper the balance**). **If you already had Gamba, nothing changes for you:** everything stays as you had it.
- **A deathroll challenge no longer pops up when you said not to.** With **never open anything** on, or the pop-up off, a challenge waits with one chat line saying who it is from - `/bisgamba dr` opens it to accept or decline. With sounds off it makes no sound.
- **No "Challenge to a deathroll" line in right-click menus inside dungeons, raids and battlegrounds, or on the Friends list.** A line there could break the game's own menu (no Report Player, no Copy Name). Challenge from the table's **deathroll** button or `/bisgamba dr <name>` there.
- **Fixed for Forever:** a hidden "is this player online?" answer from the game could throw an error when the group changed; Gamba now keeps the table unless the game plainly says the host went offline.

## 1.10.1

- **Which BiS versions your guild runs:** `/biscomm ver` lists every BiS addon around you, who has the newest, and which release is marked critical. Nothing is said unless an update is critical (or your copy is too old to talk to a guildmate's) - then one line, once, never in a fight.

## 1.10.0

- **Clearer windows.** In the options window every button, box and row lights up under the mouse, the window is 20% bigger, and the bottom strip shows which version you are on until you hover a setting.
- **Short words for every command.** Each command longer than four letters has a short one too: `/bisgamba hist` for history, `hush` for quiet, `aj` for autojoin, `tbl` for the table view and so on - `/bisgamba help` shows each one in brackets. The long words still work, so no macro breaks.
- **Everything you can click lights up under the mouse.** The table's buttons wash purple and their words go bright; the "debts between others" line gets a bar on its left; a seat gets a purple edge; the big-table square and the people in the deathroll list light up clearly instead of barely.
- **The table shows which version you are on.** Faint, bottom left, over the deathroll button - and on a test build the commit and the time it was put in the game, so you can tell at a glance whether you reloaded.

## 1.9.1

- **Fixed for Forever's surnames: party members hear each other again.** On Forever a character is "Name Surname", but Gamba compared the first name with the whole one, so a party member's messages were ignored. A deathroll challenge never reached the other player, and a table did not open for the rest of the party. Gamba now goes by the whole name everywhere, and a roll line that shows only a first name still counts for the right player.

## 1.9.0

- **The Deeprun Tram's timetable, for the whole guild.** With the shared BiS lib's new version, riding the Deeprun Tram with any BiS addon times it for your guild, the way the zeppelins and boats already are - BiS Tools' ride card and BiS Shell's TRAM-TRAK read it.
- **Challenge to a deathroll from the right-click menu.** Right-click a party, raid or guild member who also runs BiS Gamba: "Challenge to a deathroll" opens the deathroll with them on the other side - pick the wager and challenge. No typing.

## 1.8.2

- **You show up in FojjiCore's windows.** A party member running FojjiCore now sees your level and experience in its Experience window and your campfire in its Campfires window, instead of "No Addon" (the shared BiS lib, version 16 - quiet if you run FojjiCore's Dungeon Journal yourself, which says the same).

## 1.8.1

- **The big table shows everyone whole.** Making the table view big cut the players off at the chest - the game reset each model's camera when the window grew. Every player is posed again after the switch, big or small.
- **Closing the big table takes the dark backdrop with it.** Closing the window while it was big (the X, or Escape) left the whole screen dimmed.
- **Carries the shared ride clock** (the BiS lib, version 15): ride a zeppelin or a boat with any BiS addon on and its timetable goes to your guild and group - for BiS Tools' ride card and Power Word: Shell's ZEPPELIN.EXE and HARBOR.EXE.

## 1.8.0

- **The pay walk.** When a round settles, every loser runs from their seat to the winner, begs, and runs back - in a team game each loser to their winner in turn. Everyone sees it; nothing extra is sent.
- **3D by default.** The table opens in 3D for everyone (2D is still in the options). Players too far away to draw stand in as a figure of their race and sex.
- **The table view.** A third view beside 2D and 3D: everyone at the round stands in 3D around one round table, and the room is turned so you stand at the front. Players without BiS Gamba stand there too - they roll, cheer, cry and pay like everyone else. Click the floor and you walk there; the loser walks across the room to the winner, begs, and walks back. It opens small for raids; the square in its corner makes it big, over everything on a dark backdrop, and a fight takes it back to small. `/bisgamba table demo 8` seats pretend people to look at, and `/bisgamba table demo round` plays a pretend round - nothing sent, nothing booked. (For now your walking shows on your screen only; telling the others where you walk comes next.)

## 1.7.1

- **BiS addons can talk to other players on Forever again.** The game wrongly says addon messages are restricted, and the shared BiS code believed it, so nothing this addon sends to other players went out. It does now - and your guild's BiS Guild map shows where you are (outside instances; `/biscomm share off` turns that off).
- **Names with surnames work.** The shared code now uses your whole "Name Surname": you no longer show up twice on your own guild map, and party members with surnames are recognised.

## 1.7.0

- **The team game.** Press **team** (or `/bisgamba team 100`) and the number is the wager for a team table. People join as usual; it needs an even number, 4 or more. When the rolls are called the sides are dealt at random and the wager is shared out: 100 between 5 a side is everyone `/roll 20`. If it doesn't split evenly the table calls an **audible** and moves the wager to the nearest even split (100 three ways is 99; exactly in between goes up). Each side's rolls are added up; a tie means both sides roll again; then **each loser pays one winner**, their share of the gap (or of the wager, with flat pay). Your side stands on the left, theirs on the right, every seat the same size, each side's total over it.
- **The table, redone.** You stand big, in 3D, on the left, with your buttons under you - join, roll, leave, pay - and only the next one to press is lit. Everyone else sits on the right. The window keeps the BiS 1.43:1 shape.
- **Short progress bars** when the table is working: a second when somebody joins ("Mare joins · 4 in · even, ready to deal"), while the sides are dealt, while they are added up.

- **Deathroll, as a duel.** You stand on the left in 3D, your opponent on the right, the rolls run down the middle. Pick them from your party or raid (a list you scroll), or type a guildmate's whole name. Type the gold: the rolls start there, so 500g is `/roll 500` - or tick "for fun" to roll without betting. They accept or decline. The challenger rolls first; the button says your exact roll (`/roll 450` after they rolled 450), and whoever rolls a 1 pays. The winner cheers, the loser cries. The gold goes in the same debts book as a high/low round, with the same "pay" and trade, and on the leaderboard. Button bottom left on the table, or `/bisgamba dr <name>`.

- **Your debts first.** The debts list shows what you owe and are owed at the top. Everybody else's fold into one line ("4 debts between others") that opens if you want to see them.
- **Debts nobody's addon can see paid clear themselves.** When neither player runs BiS Gamba, no addon ever sees their trade, so their debt used to sit there until someone clicked "paid". It now says "on their honour" and leaves the book the day after.
- **Paying someone without the addon counts.** When you pay through a trade and the person you paid doesn't run BiS Gamba, your own completed trade clears the debt for everyone with the addon, not just for you.

## 1.6.0

- **BiSGambaAPI** - other BiS addons can read the leaderboard, standings, debts and recent rounds, and open the window. It's read-only: nothing else can move gold, settle a debt or place a bet.
- The addon list shows **BiS>Gamba**, like its category.

## 1.5.0

- **Your guild can see you on BiS Tools' map.** Every BiS addon now shares your spot with guildmates while you move - every 15 seconds in a small guild, slower as it grows, never from inside an instance. On by default; `/biscomm share off` (or `on`) switches it for every BiS addon at once.
- The shared BiS channel no longer hooks the summon popup on Forever, where hooking Blizzard's code can break it until a restart.

## 1.4.0

- **Options window**: the BiS shape (1.43:1) with settings in even columns, a help strip at the bottom, and it no longer opens on top of another BiS window.

- **The command is `/bisgamba` now**, like the rest of the BiS family (`/bish`, `/bist`, `/bisg`). `/gamba` and `/gamble` still work.

- Res claims (RezComm minor 4) are never sent into the chat lockdown, and a claim the game asks to retry is sent once more.

- Shared messaging library updated (LibBiSComm minor 10): after a boss, when the game lifts its chat lockdown, BiS addons say hello again so group lists stay current; it respects a realm that blocks addon messages, picks the raid channel only when the game confirms you are in a raid, and ignores anyone flooding it.

- **Lighter in a raid.** Other addons' messages (DBM, BigWigs, ...) are dropped on one question
  instead of three. Shared libs: LibBiSComm minor 9 (one roster walk per roster change), BiS>
  prompt minor 5 (the window header no longer re-measures its text every frame).

- **Seat labels fit their seat.** A seat is 46 px: long names ("Kumsecrat.") and "owes 160g"
  ran past it. Names are cut at 7 letters, the money under a seat reads -160g / +160g (98.7k
  from five figures), and who owes whom is in the seat's tooltip.

## 1.3.5

- **No more errors from chat the game hides.** On WoW Forever the game can hide what is said in
  chat from addons for a while - most likely during boss fights. Gamba reads rolls, the "1"s typed
  to join and its own messages out of chat, and reading hidden text is an error. Now it skips
  anything hidden instead.
- **The table is told.** If that happens during a round, Gamba says once that rolls typed right
  now cannot be counted, so everyone knows to roll again once it lets up.
- **`/gamba hidden`** shows how often the game hid chat this session.

## 1.3.4

- LibBiSComm minor 6: summon API moved to C_SummonInfo on 2.5.6 — the phantom-summon filter works again.

## 1.3.3

- Shared console minor 4: the blinking cursor in the `BiS>` header is its own text now, so
  the words beside it no longer shift a hair every half second.

## 1.3.2

- Options window: Escape closes it (shared kit minor 2).
- Shared console minor 3: a header slot that toggles no longer hogs the rotation.
- Harness asserts the options kit minor, the TOC line for it, and the bytes of every embed.

## 1.3.1

- **Shared BiS channel updated to lib minor 5** - a phantom "summon by someone"
  no longer fires on bystanders when anyone else in the raid gets a summon (the
  2.5.x client wakes every summoner's addon, not just the one being pulled). No
  visible change to Gamba itself; it carries the fixed library for the raid.

## 1.3.0

- **Streaks over the head.** A seat on a run wears a badge from the shared round
  ledger - **W2**+ in gold for a win streak, **L2**+ in warn-pink for a lose
  streak, shown once you're two deep. Only a real result counts: a win is topping
  the roll, a loss is paying the gamble - everyone in the middle is neither, and
  never tracked. It follows your board scope, so a pug night doesn't touch the
  guild streaks.
- **The table reacts to the extremes.** Roll a **1** and you cry while the rest of
  the table laughs at you; roll the **max** and you flex while they cheer. An
  ordinary roll is still just your own little reaction - the whole table only
  moves for a 1 or a max.
- **Fix: debt text no longer bleeds onto the footer.** A long "owes 1g to
  <name>" under a seat wraps to a few lines; the seat now reserves room for all
  of them, so it stops overlapping the **sound** row along the bottom.

- **New options window.** The settings panel is now the shared BiS options window
  - one narrow flat panel with sections and simple controls (toggles, pickers,
    steppers), matching the rest of the BiS addons. Open it with the **options**
    button or `/gamba config`; it parks beside the table.
- **The table starts small and grows.** An empty table is a short strip; it
  expands as people join, up to thirteen to a row, so a full 25-man is two rows
  instead of a giant grid. The portraits are more compact - the 3D models fit
  more players on screen. The control buttons never move.
- **Voice leans to Illidan on TBC.** With FojjiCore installed, `auto` now speaks
  as Illidan when his pack is there, and otherwise follows whatever voice you set
  in FojjiCore - it never sticks to a pack name that a FojjiCore update might drop
  (which used to leave the cues silently on the tones).

## 1.1.0

First public release. A shared high/low gold gambling table for raid nights, in
the BiS theme.

- **The table.** Type a roll range, hit start, and the game is posted in raid.
  People join by typing `1` in chat - no addon needed - or with the button.
  Class-portrait (2D) or 3D views, one fixed grid so switching never moves
  anything. Last call counts down and the rolls start themselves; highest wins,
  lowest pays the difference. Winner cheers, loser cries.
- **One window for everyone.** Host and player see the same buttons in the same
  places; what you can't do is greyed, never hidden. Anyone can host the next
  round and the crown moves to them. Hides itself in combat.
- **Who owes who.** Every result nets to a debt ledger that survives logout.
  **pay** opens the trade and hands you the gold in a copy box to paste (no addon
  can fill it for you on this client), then settles the ledger itself - only the
  person owed announces it, so nobody clears a debt by fibbing.
- **Leaderboard** built from a shared round ledger, each round stamped with the
  guild it was played in, so a guildie's bad night in a pug can't drag the guild
  board down. A new guildie can adopt the most complete ledger with one button.
- **Sound and voices.** Short motifs mark last call, your turn, wins and losses;
  with FojjiCore installed they're spoken by one of its voice packs. Never the
  raid-warning sound.
- **A settings window** - `/gamba config`, or the options button - in a clean
  flat panel: table, ledger, sound and display, all in BiS violet.
- **A BiS> header** that cycles the game's state - whose table, the stakes, who
  still owes a roll - instead of cluttering your chat.
- **Plays well with the rest of BiS.** Carries the shared BiS channel, so just
  having Gamba installed helps summoners see where you are; and a healer's rez
  cast is announced to a BiS Innervate raid even if you don't run Innervate.

`/gamba` opens the table, `/gamba help` lists every command.

## 1.1.0-rc9

- FojjiCore's latest build dropped the "Brittney" voice pack we defaulted to.
  Nothing broke - `auto` just fell silent to the motifs - but it stopped
  speaking out of the box. `auto` now speaks in **whatever voice you picked in
  FojjiCore itself**; failing that it prefers **Arabella**, and failing that
  takes whatever pack FojjiCore lists first - so a future rename can't mute it
  again. Picking a pack by name (`/gamba voice stacy`) was unaffected - it
  already matched their new prefixed names.

## 1.1.0-rc8

- Chat lines pared back, Apple-spare: one idea per `·`, the rules stated once at
  the open and not repeated on every line. Open is
  *"BiS Gamba · HIGH / LOW · /roll 100 · low pays high the gap, up to 99g · 1 to
  join"*, last call *"· last call · 10s · /roll 100 · 1 to join"*, the go
  *"· rolls open · HIGH / LOW /roll 100 now · 2 in"*, the result
  *"· Kum 90 over Gnomer 10 · Gnomer owes Kum 80g"*. Same for the tie, forfeit,
  reroll and straggler lines.

## 1.1.0-rc7

- Countdown beep trimmed to just **3 and 2** (was 5..2). Screen still counts
  every second.
- At zero, a roller no longer hears both "go" and "your turn" - the "go" cue is
  skipped for anyone who's about to roll, so they get only "your turn"; watchers
  still hear "go".

## 1.1.0-rc6

- Last call still counts a full ten, but only beeps the final **5, 4, 3, 2** -
  the 10..6 ticks were drowning other cues, and the 1 stacked on top of the
  "go" that fires at zero. The portrait still counts every second on screen.

## 1.1.0-rc5

- The **options** header button now toggles the settings window - click to open,
  click again to close.

## 1.1.0-rc4

- A proper settings window (`/gamba config`, or the **options** button in the
  header): a flat panel with a left rail of tabs - Table, Ledger, Sound,
  Display - in the FojjiCore mould but BiS violet, wiring every toggle, slider
  and picker to the same options the slash commands set. Hand-built widgets,
  layered shades, no Blizzard skin.

## 1.1.0-rc3

- Spoken cues. With FojjiCore installed the sound cues are said by one of its
  voice packs (Brittney by default) - "table", "stack up", a counted last call,
  "safe", "doom on you". Played straight from FojjiCore's folder, nothing
  bundled; a cue without a line, or no FojjiCore at all, keeps the motif.
  `/gamba voice list | <name> | off | auto`.

## 1.1.0-rc2

- Fix: the payer's own debt did not clear after a trade (the person who was owed
  saw it clear, the one who paid did not). The money frames read zero the instant
  a trade closes, so settlement now uses the most gold seen on the table during
  the trade, and a zero read at the accept no longer wins over it.

## 1.1.0-rc1

First public release candidate. A shared high/low gold gambling table for raid
nights, in the BiS UI theme.

**Playing a round.** Whoever hits **start** hosts a table and it posts the game,
the roll range and the stakes in chat -
*"BiS Gamba: HIGH vs LOW - /roll 100, lowest pays the highest the difference -
up to 99g. Type 1 to join, -1 to leave."* People join by typing `1` in chat (no
addon needed). **last call** gives a ten-second countdown - counted down on the
host's own portrait - before the rolls start themselves; **start now** skips it.
Highest wins, lowest pays the difference (`/gamba flat` for the full wager).
Ties re-roll among the tied; if everyone lands on the same number the whole
table rerolls. The table shuts the instant rolls are called: nobody can join
after seeing a roll land, nobody can duck out of a round they are losing, and a
seated player who never rolls forfeits.

**One window for everyone.** Host and player see the same buttons in the same
places - what you may not do is greyed, never moved. Anyone can open the next
table once a round is finished; hosting and the crown pass to them. Two views,
2D class portraits and 3D models, share one fixed grid so switching never
resizes anything. The window hides itself in combat and comes back after;
**never open anything** stops it appearing on its own at all.

**Who owes who.** Every result goes to a debt ledger that survives logout and
nets debts between the same two people. **pay** opens a trade with the next
person you owe and, once they accept, shows the amount in a copy box to Ctrl+C
into the gold field (no addon can fill it directly on this client - Blizzard
blocks every route, which is why Gargul can't either). It whispers the balance
only to people without the addon. Completed trades settle the ledger by
themselves, both directions, partial payments included.

**Leaderboard.** Biggest all-time winners and losers, with win-loss records,
built from a shared ledger of settled rounds. Each round carries a host-stamped
id, so players who saw different rounds trade ids and fill each other's gaps -
automatically, or with **sync**. A brand-new guildie can take somebody's whole
ledger (**adopt**), a restore rather than a merge. Rounds are stamped with the
guild they were played in, and the board shows guild rounds only by default, so
a bad night in a pug never lands on the guild's board. **reset all** wipes the
board for everyone, each person confirming on their own machine; debts are kept.

**Sound.** Short motifs built from the Un'Goro Simon-game tones (with sound-kit
fallbacks that always play) mark last call, your turn to roll, winning, losing
and payouts. Never the raid-warning sound. On the effects channel by default;
`/gamba sound` to toggle, `probe`/`test`/`kit <id>` to tune.

**Safety.** Addon messages are only heard from people in your group. A result is
only believed for a round this client actually watched, with an amount that
follows from the rolls; only the person owed can mark a debt paid; unsolicited
rounds and future-dated or oversized rounds are refused. A disconnected host's
table is released.
