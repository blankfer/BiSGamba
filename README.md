# BiS Gamba

A shared Hi-Lo and Lo-Hi gold gambling table for raid nights, in the BiS UI theme.
World of Warcraft: Forever.

`/bisgamba` opens the window. `/bisgamba help` lists every command.

## A round

1. Press **Open a table**, pick the gold (50, 100, 500, 1000 or any number) and the
   kind: Hi-Lo, Lo-Hi, or a deathroll. The game goes up in raid (or party / say) as
   one line: *"Gamba 100g, Hi-Lo: type 1 to join"*.
2. People join by typing `1` (or `-1` to back out) in chat - no addon needed. The
   **Join** button types the same `1`, because the chat is the record. They appear at
   the table: their own body when close, a townsperson of their race when not.
3. **Call the rolls** posts *"4 in: /roll 100 now"* and shuts the table. Nobody joins
   after seeing a roll land, nobody walks out of a round they are losing, and anybody
   who was called and doesn't roll forfeits. Only the first roll counts.
4. Each roll is a die on the felt: the best gold, the worst red. The host can **Call
   the missing** (one line with their names, then it rests ten seconds) or **End it**.
5. When everyone has rolled the round settles after a three-second grace. In
   Hi-Lo the highest wins and the lowest pays the difference, in Lo-Hi the other way round, and the chat says who owes whom. Ties re-roll
   among the tied; if *everyone* rolls the same number the whole table rerolls.
6. The winner cheers, the loser cries. The gold slides to the winner once it is paid.

## A deathroll

**DEATHROLL** at the foot of the window, or `/bisgamba dr <name>`: pick somebody and the
gold. In a group it goes up in chat as *"Deathroll 500g, Brakka: type 1 to accept"*, so
they need no addon. The challenger rolls first; every roll is out of the last one and
whoever rolls a 1 pays. One line at the end says who owes whom. If they leave a roll
lying for a minute you can call it off. A guildmate outside your group needs the addon.

Anybody in the group with the window open can watch. It turns to the deathroll by itself
when no round is going on; during a round the word at the foot turns gold.

## The window

One gold button is always your next step. **TABLE**, **DEATHROLL**, **DEBTS** and
**BOARD** are the tabs. Up to twenty people stand around the table; more than twenty turn into cards.
**Small** is one line for raid nights. The window hides itself when you enter combat
and comes back when you leave (`/bisgamba combat`).

The window from before (2d / 3d seats, every button in one place) is one switch away:
options, display, *the window from before*, or `/bisgamba classic`.

## Who owes who

Every result goes to a ledger that survives logout and nets debts between the
same two people. Under each portrait: *owes 160g / to Gnomer*, *gets 95g*.
**debts** opens the full list with a **paid** button per line.

**pay** (which shows what you owe) opens a trade with the next person you owe and
waits a beat in case they open it first. Once they accept, a panel appears beside
the trade window with the amount in a copy box - already selected, so it is
Ctrl+C then Ctrl+V into the gold field - and whispers them the balance if they
are not running the addon. No addon can fill that gold box directly on this
client: Blizzard blocks the money call, tainting the edit boxes throws, and
PickupPlayerMoney is protected, which is why Gargul can't do it either. When the
trade completes the ledger settles itself - both directions, partial payments
included - and only the person who was owed announces it, so nobody can clear a
debt they owe by fibbing.

## Leaderboard

**leaderboard** shows the biggest all-time winners and losers with win-loss
records. At the table the all-time winner wears a gold aura, the biggest loser
burns, and the host wears a crown.

The board is built from a shared ledger of settled rounds, each stamped with a
host id, so two people who saw different rounds trade ids and fill each other's
gaps - by itself when the window opens, or on **sync**. A brand-new guildie can
take somebody's whole ledger with the **sync** button that appears beside
whoever holds the most (`/bisgamba adopt`); it is a restore, not a merge, and
nothing of yours is touched until their whole ledger has arrived.

Each round is stamped with the guild it was played in, and the board shows guild
rounds only by default, so a guildie's bad night in a pug can't drag the guild's
board down. The button at the top of the panel switches guild-only / everyone
(`/bisgamba scope`). **reset all** wipes the board for the whole group - each
person confirms on their own machine, and debts are kept.

## Sound

Short motifs mark last call, your turn to roll, a tie, winning, losing and
payouts. They are built from the Un'Goro Simon-game tones, with sound-kit IDs as
a fallback that always plays. The last-call countdown only beeps at three and
two - the portrait still counts every second, but the sound stays out of the way
of the other cues, and the roller hears only their own "your turn" at zero, not
the group's "go" on top of it. Never the raid-warning sound. On the effects
channel by default. `/bisgamba sound` toggles; `sound test` plays every cue,
`sound probe` shows what each settled on, `sound kit <id>` auditions any kit
ID, `sound master` moves them up if they get lost.

**Voices.** If [FojjiCore](https://www.curseforge.com/wow/addons/fojjicore) is
installed, the cues are spoken instead, out of its voice packs - Arabella by
default, or whatever FojjiCore lists first if that pack isn't in the build you
have (their lineup shifts between updates, so `auto` never leans on one name).
Nothing is copied: the lines play straight from that addon's folder, and any cue
a pack has no line for (or any pack that isn't there) falls back to its motif.
The vocabulary is raid callouts, so a table opening is *"table"*, last call is
*"stack up"*, the countdown is counted, a win is *"safe"* and a loss is *"doom on
you"*. `/bisgamba voice list` shows the packs, `/bisgamba voice stacy` (any piece of
the name) picks one, `voice off` goes back to the tones, `voice auto` back to the
default.

## Fair play and safety

Addon messages are only heard from people in your group, never whispers from
strangers. A result is only believed for a round this client actually watched,
with both rolls seen and an amount that follows from them - a crafted result is
refused. Only the creditor can mark a debt paid. Unsolicited, future-dated or
oversized rounds are refused, so the ledger can't be poisoned or flooded. A
disconnected host's table is released so the next person can deal.

## Settings

Everything below is a `/bisgamba` command, but there is also a window for it:
**options** in the header (click again to close it), or `/bisgamba config`. A flat panel with a left rail -
**Table** (roll range, stakes, timers, joining), **Ledger** (board scope,
whisper, wipes), **Sound** (cues, channel, voice pack), **Display** (view,
scale, zoom, minimap, combat, pop-up behaviour) - in BiS violet. The same window
sits on the **BiS> Gamba** page in the game's own options (Esc > Options > AddOns > BiS>).

A new install (2.0 on) starts quiet: the table, hosting and results in group chat are
on; the window popping up when someone else deals (or challenges you to a deathroll),
the sound cues and the trade whispers start off - each has its switch in the options.
A copy that was already installed keeps what it had.

## Commands

```
/bisgamba              toggle the table
/bisgamba start [N]    open a table for /roll N (default 100)
/bisgamba call [secs]  last call: a countdown, then the rolls start themselves
/bisgamba go           stop taking joins, start rolling now
/bisgamba join         join / leave somebody else's table (types 1 / -1)
/bisgamba roll         roll the right range
/bisgamba small        one line for raid nights, and back
/bisgamba classic      the window from before, and back
/bisgamba view [2d|3d]  2D or 3D portraits (the window from before)
/bisgamba end          settle with the rolls in / close the table
/bisgamba nudge        call whoever has not rolled, in chat
/bisgamba remind N     seconds before an automatic call for them (0 = off, the default)
/bisgamba pay [name]   trade the gold to the next person you owe
/bisgamba config       the settings window (options | settings)
/bisgamba debts        print who owes who
/bisgamba board        the leaderboard, biggest winners first
/bisgamba sync         swap missing rounds with the group so the board agrees
/bisgamba adopt [who]  throw your ledger away and take theirs whole
/bisgamba rounds       the round ledger the leaderboard is built from
/bisgamba rebuild      recompute the leaderboard from the ledger
/bisgamba history      the last ten rounds
/bisgamba scope [guild|all]   whether pug rounds count on the board
/bisgamba wipestats yes       throw away your ledger
/bisgamba wipestats all       ask everyone with the addon to wipe theirs too
/bisgamba paid A B     mark A's debt to B paid
/bisgamba clear        wipe every debt
/bisgamba flat         toggle: loser pays the difference (default) or the full wager
/bisgamba autojoin     toggle seating anyone who /rolls the range (default off)
/bisgamba quiet        toggle chat announcements
/bisgamba popup        toggle: open the window when a host starts a game
/bisgamba combat       toggle hiding the window while you're in combat
/bisgamba neveropen    toggle: nothing ever appears on its own
/bisgamba sound        toggle the cues (sound test | probe | kit <id> | sfx|master)
/bisgamba voice        speak the cues with a FojjiCore voice pack (voice list | <name> | off | auto)
/bisgamba whisper      toggle whispering the balance to people without the addon
/bisgamba users        who else you have seen running BiS Gamba
/bisgamba autocopy     toggle selecting the amount for you when a trade opens
/bisgamba scale X | zoom X | npc Race 2|3 id | minimap | fixtrade | tradedebug | reset
```

Minimap button: left-click the table, right-click options (since 2.0; it used to roll -
the roll is the table's own button).

## Development

`lua5.1 dev/harness.lua` from the addon folder runs 311 headless checks over
rounds, ties, forfeits, the countdown, sync, the ledger, guild scoping, the
trade payout and every slash command. `luacheck BiSGamba.lua` is clean. The
`dev/` folder is not shipped in the release zip.
