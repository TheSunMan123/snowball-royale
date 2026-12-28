# Snowball Royale: project memory

Everything needed to pick this game up on any computer, in any chat, with any assistant. Read this first.
**Last updated:** Dec 27, 2026, after change log entry 50 ("Trophy").

> **Rule for whoever works on this:** every change to the game also updates this file, in the same commit. Update the sections it touches, add a line to [History](#history), and move finished items out of [What's next](#whats-next). `tools/ship.sh` refuses to upload if this file wasn't touched.
>
> **This repo is public.** Never write the Krampus code word, passwords or keys here or in a commit message.

## Contents
1. [Start here](#start-here) 2. [How the owner likes things done](#how-the-owner-likes-things-done) 3. [How the code is laid out](#how-the-code-is-laid-out) 4. [Game rules](#game-rules) 5. [Characters](#characters) 6. [Adventure](#adventure) and [Raids](#raids) 7. [Bots](#bots) 8. [Online play](#online-play) 9. [Announcer, music and sound](#announcer-music-and-sound) 10. [Look and animation](#look-and-animation) 11. [Balance](#balance) 12. [Testing tools](#testing-tools) 13. [Traps to avoid](#traps-to-avoid) 14. [What's next](#whats-next) 15. [History](#history)

## Start here

**What it is:** a Christmas snowball fight for 1 to 8 players, in a browser, in 3D. Everyone secretly picks a move, then all the moves play out. Free for all, teams, raids against a boss, online by room code, one phone passed around, or against bots.

**Play it:** https://thesunman123.github.io/snowball-royale/ (this link never changes)

**The web version is where ideas are tried first.** A Roblox version is being built next to it so more people can play.

**Set up on a new computer** (needs Git, Node 18 or newer, and Python 3):
```
git clone https://github.com/TheSunMan123/snowball-royale
cd snowball-royale/source
npm install
python3 build.py            # joins everything into source/dist.html. Open it in a browser to play
```
**Upload a change:** edit `source/src/`, test, update this file, then from `source/` run `tools/ship.sh "what changed"`. It builds, commits and pushes. GitHub Pages updates the live site in a minute or two. On Windows, run it from Git Bash, or do the same steps by hand: build, copy `dist.html` over `index.html`, commit, push.

There is also a copy of the game inside Claude, as an artifact called "Snowball Royale". Only the chat that has access to it can update it. The GitHub version is the main one.

## How the owner likes things done

Standing wishes, gathered from the whole project:
- **Professional, top-tier quality.** Crisp animation, nothing clunky or half-finished.
- **One big pop-up at a time.** He found it confusing when Payback, "No miracle" and a knockout all showed at once. `W.busy(seconds)` marks a banner or pop-up as showing and `calm()` in `play` waits for it to finish. The order at the end of a round: bleed, Payback, "No miracle from Krampus", knockouts, Miracle, Last Stand, presents, rescues. Use both for anything new.
- **The announcer must sound natural and be easy to hear.** One line at a time. Never overlapping, never cut off, never robotic. Same for sound effects like the dragon's roar.
- **Test before uploading, then upload.** Play full matches, online too, and fix what turns up. Say plainly what couldn't be tested (real phones, how it sounds).
- **Always the same link.** Friends must be able to join from their own devices without an account.
- **Balance with numbers.** Run simulations, show the statistics before and after, and keep every group size fair.
- **Ideas first when asked.** For "give me ideas" or "in theory", list options and a recommendation, and don't build until they pick.
- **Log every change players would notice** in the in-game change log, with plain names. Nerfs are labeled as nerfs ("Krampus nerf").
- **Legendary characters** should be the scariest in the lobby but beatable. Basic characters get one simple power.
- **Epic characters** (purple) sit between free and Legendary (gold). The owner chose this rarity for the Shogun.
- **Cutscenes and weapons must look clean and professional.** He called out the first Krampus scythe animation, so film every strike frame by frame before uploading: weapon in the picture, target visible, nothing hidden behind a name tag.
- Raid bosses should look scary and "bossy". Each new boss needs its own attacks, not reskins.
- Explain things simply, in short messages. They often work from a phone.
- Characters must be original. No copyrighted ones (they asked about Marvel and anime; the answer was original heroes with a similar energy).

## How the code is laid out

`index.html` in the root is the finished game, one self-contained file of about 4 MB. It is generated, so never edit it by hand. The source is in `source/`:

| File | What it does |
|---|---|
| `src/engine.js` | All the rules, bosses and bots. No graphics. Runs in Node too, which is how the simulations work |
| `src/world.js` | The 3D world: arena, characters, animations, camera, effects (three.js 0.149). Exposes `W` |
| `src/ui.js` | Menus, match flow, cards, tags, online lobby, change log, saved settings |
| `src/net.js` | Online rooms. Exposes `Net` |
| `src/acct.js` | Player accounts and saving matches. Exposes `Acct` |
| `db/*.sql` | The whole Supabase database, in order: `001_accounts.sql`, `002_krampus_shards.sql`, `003_shard_odds.sql`, `004_take_part.sql`, `005_shogun_shards.sql`, `006_seven_shards.sql`, `007_adventure.sql`, `008_display_names.sql`, `009_lend_mjolnir.sql`, `010_horseman_shards.sql`, `011_lend_king.sql`. Already run changes are never edited; add a new numbered file |
| `src/woods.js` | The haunted forest, its creatures and their animations. `build.py` drops it into `world.js` at `//@@woods` |
| `src/rider.js` | The Headless Horseman: model, horse, Midnight Ride cutscene, pumpkin flying off. Goes in at `//@@woods`, after `woods.js` |
| `src/deep.js` | The deep woods (stages 6 to 10), the Stump and Old Hollow. Goes in after `rider.js` |
| `src/storm.js` | Mjolnir: model, axe, lightning (`bolt`, `spark`, `crackle`), Thunder Throw, the axe coming home. Goes in after `deep.js` |
| `src/taiga.js` | The Taiga crew: Hunter, Greg, Lumi and Murray, their models and power animations. Goes in after `storm.js` |
| `src/heart.js` | The heart of the woods: the Hound, the Frost Wisp and the Horseman's moves as a boss. Goes in after `taiga.js` |
| `src/kingdom.js`, `src/king.js`, `src/castle.js`, `src/crown.js` | World 2, in that order after `heart.js`: its creatures, the King with his trident and throne, the three places, then everybody's poses and attacks (and the King's Impale) |
| `src/story2.js` | World 2's story lines, icons, boss bars and map. Goes into `ui.js` after `story.js` |
| `src/crew.jpg` | The group picture in the change log. `build.py` swaps it in for `@@crew.jpg` |
| `src/story.js` | Adventure: map, story lines, waves, stars. `build.py` drops it into `ui.js` at `//@@story` |
| `src/audio.js` | Music, announcer, sound effects. Exposes `Snd` |
| `src/index.html` | Page structure and all the CSS |
| `build.py` | Joins the source, fonts, libraries and sounds into `dist.html` |
| `v/*.mp3`, `vlen.json` | Announcer lines, and how long each lasts |
| `s/*.mp3` | Recorded sounds: the dragon, Krampus's roar, the horse's whinny (made by `neigh.py`) |
| `battle.mp3`, `menu.mp3`, `music.py` | Music, and the script that made it |
| `say.py`, `hear.py`, `roar_mix.py` | Record announcer lines, check them, and mix the roar |
| `tools/` | Simulations, tests, photo and film scripts, `patch.py`, `ship.sh` |

**How a round works**
1. The host (or your own device, when offline) holds the real match `M`. `startRound(m)` begins a round and returns events, such as a present dropping or a boss tip.
2. Everyone picks. `legal(m, player, action)` checks a move. Bots use `botMove`.
3. `resolve(m, actions)` works out everything and returns `{acts, events, dmg}`.
4. Every device plays the same events with `W.play(result, after, callbacks)`, and the interface reacts through the callbacks (`hit`, `block`, `ko`, `payback` and so on).

So **rules live only in the engine**, and the 3D side never decides anything. A new mechanic is usually: a rule in `resolve`, an event, an animation in `play`, and a reaction in `reveal` (in `ui.js`).

**Order inside a round:** blocks, mirrors and decoys go up → Krampus's cutscene, alone, with its knockouts → other powers, one at a time → reloads, passes, walking to presents or buried friends → blizzard → all throws together → the boss → knockouts → Payback → presents → rescues. If someone is buried by the cutscene they lose their move, and moves aimed at them are saved.

**Player object:** `id, name, char, team, bot, hp, ammo, fort, item, pow, frozen, alive, dug, hits, kos, blocks, taken, paid`. Bosses are a player with `boss: true` and `max`.

**Saved settings** live in the browser under `sbroyale` (name, character, volumes, last mode, last change log seen).

## Game rules

- 3 lives, start with 1 snowball, carry up to 6, 15 seconds to pick a move.
- **Throw:** costs 1, takes 1 life. **Giant:** costs 3, takes 2 lives, or 1 through a fort.
- **Block:** stops snowballs. A fort lasts 2 rounds in a row and recovers 1 per round off.
- **Reload:** +1 snowball. **Grab:** take the present. Fails if two people go, or if you get hit.
- **Presents:** Hot cocoa (heal 1), Snowball pile (+3), Ice mirror (reflects), Blizzard (hits everyone not blocking).
- **Teams:** pass a snowball, or dig a buried teammate out once each with 1 life. Digging fails if you get hit.
- **Powers:** once per match, from round 3 (Krampus from round 2).
- **Sudden death** in regular matches: from round 11 forts melt and everyone gets a free snowball each round.
- Modes: free for all, teams (2v2, 3v3, 4v4, 2v2v2, 2v2v2v2), raids.

## Characters

Slot numbers are used everywhere in the code (`POWERS[i]`, `CH[i]`, `IC['p'+i]`, voice line `p<i>`). `FREE` is the list anyone can play and `ORDER` is the menu order, with the Rares, the Shogun, the Horseman, Nick, Mjolnir and then Krampus last. `BOTC` is what bots may pick: the free ones without Nick.

| # | Name | Power | What it does |
|---|---|---|---|
| 0 | Pip, penguin | Belly slide | Dodges everything and gains a snowball |
| 1 | Frosty, snowman | Patch up | Heals 1 life |
| 2 | Rudy, reindeer | Antler rush | Takes 1 life, even through a fort |
| 3 | Jingle, elf | Sticky fingers | Steals up to 3 snowballs |
| 4 | **Saint Nick**, legendary, free for now | Sleigh Ride + **Christmas Miracle** | See below |
| 5 | Bjorn, polar bear | Boulder | A free giant snowball. In 1v1 it costs 1 snowball (`price`) |
| 6 | Ginger, gingerbread | Sugar rush | Two free snowballs. In 1v1 they cost 1 snowball together |
| 7 | Yuki, yeti | Ice hammer | 1 life, and it stops the rival's move that same round (`iced`, `cx` on the event): throw, giant, reload, power, present. They keep the ball or the power and move again next round. Blocking stops it, but the fort is destroyed. A mirror just stops it, a dodge avoids it, two hammers both land, Naughty list can't be stopped. In raids and Adventure: 1 damage and the target is frozen for the next round |
| 8 | **Krampus**, legendary | Naughty list + **Payback** | See below |
| 9 | Mochi, snow bunny | Decoy | Nothing hits her, and throws at her bounce to another of her rivals |
| 10 | Frostfang | none | The dragon boss's model. Not playable yet |
| 11 | Hoot, snow owl | Night eyes | Once everyone locks in, he sees every pick and has 9 seconds to make a normal move. In raids the whole team sees it (below) |
| 13 | Sammy, leopard seal | Feeding frenzy | Dives under the ice and bites the rival he picks, then one other at random, a life each. One bite in 1v1, two on a raid boss (below) |
| 12 | **Wandering Shogun**, epic | Winter's Edge + **Last Stand** | See below |
| 14-18 | Twig, Crow, Ghost, Pumpkin, Strawjack | none | Adventure creatures, not playable |
| 20-21 | Stump, Old Hollow | none | Adventure creatures, not playable |
| 19 | **Headless Horseman**, epic, locked for now | Midnight Ride + **Lose Your Head** | See below |
| 37 | **The Corrupt King** (that's his full name in the game), legendary, locked for now, lent to the owner's account | **Impale** (lunges with his trident: 2 lives, 1 in 1v1, and the rival kneels, `p.knee`, so they can't attack him next round; a fort stops it but breaks; 2 damage to raid bosses) with **Human Shield** (see below) + **Broken Crown** (every life he loses recharges Impale, never above one; in 1v1 only once, at 1 life; in raids each lost life also finds him a snowball) | Person: 69, 65, 46, 27, 20% at 2, 3, 4, 6, 8 players. Raids 63/22 and 63/30. His own design, from the owner's reference picture (approved Dec 27) |
| 22 | **Mjolnir, the Storm Ram**, legendary, locked for now | Thunder Throw + **Storm Charge** | See below |
| 23 | **The Hunter**, Rare, free for now | Double Barrel | See below |
| 24 | **Greg the Grizzly**, Rare, free for now | Rage | See below |
| 25 | Lumi, snow lynx | Pounce | 1 life, or 2 if the target is reloading, going for the present or doing nothing (`e.soft`). A fort stops it |
| 26 | Murray, moose | Antler catch | Every snowball thrown at him that round is kept, plus 1 extra. Powers still hit him, except the Hunter's shot, which he catches. In raids and Adventure he also dodges everything and finds 2 |

**Choosing a character**
- The menu arrows only show characters off. The real choice is the character select screen (`picker` in `ui.js`), after a mode is picked: before a bot match or raid, from each name in one phone, from "Your character" in an online room, and from the end screen. It starts on whoever was showing on the menu.
- **In raids there is only one of each character** (the owner agreed after seeing that five Bjorns or Gingers won 45% on Nightmare instead of 21%). `settle` enforces it: whoever joined first keeps theirs, a later copy gets a free character and a message, and gets the first choice back if it frees up. Regular matches and teams allow copies. Bots never copy anyone.
- Online, a tap counts at once (message `char`), and the host checks it, including the Krampus code.
- The pictures are drawn by the game itself (`portrait` in `world.js`), so a new character gets one automatically.

**Hoot's Night eyes** (the owner picked him and asked for a great horned owl look in snow colors)
- It adds a second picking step: `peekPhase` in `ui.js` (host) and `peek` (every device). `phase` is `peek`, and `phaseV` is `pick` for the owl and `watch` for everyone else. Nobody else can change their move by then, so the picks can safely go to every device.
- His real move reaches `resolve` with `eyes: 1`. If the clock runs out, he drops out, or he's a bot, `peekMove` in the engine picks the best move for him by trying each one on a copy of the match.
- **In raids it works for the whole team** (the owner's idea, a small buff): everyone sees the boss's move and who he'll hit. Real teammates keep the move they had and have the same 9 seconds to tap "Keep my pick" or choose another (`team`, `pend` and `kept` in `ui.js`), and bot teammates choose again knowing the move (`scout` in the engine). A bot Hoot triggers it too. It took his raid teams from about 3 points below average to about 2 above.
- **In team battles it works the same way** (also the owner's idea): his teammates see every pick and may change theirs (`crew` in the engine decides who). It took his team win rate from about 45% to 50, so he's now fair there.
- His menu card and the raid character screen say so in one short line (`tip` in `RAIDK`). Keep it short enough for one line on a phone.
- He turns his head all the way round (`gaze` in `world.js`). A person's look plays while they pick, a bot's plays at the start of the round (`pre` on the event tells them apart).
- One phone: the phone goes back to him after everyone has picked. Two owls can look at once.

**Special characters in matches** (the owner's rules)
- **Only one of each Legendary per match, in every mode** (`LEG` in `ui.js`, enforced by `settle`, `takenBy` and the host). A second person who wants one is moved to a free character. Epics can repeat outside raids.
- **Surprise bots** (`LURK`): in regular matches with 3 or more players, a 1 in 7 chance (the owner raised it from 1 in 8) that a bot is a random Legendary, and separately 1 in 5 for a random Epic. Never one somebody already has.

**Saint Nick** (the owner asked for Santa to be a legendary and Krampus's rival, and to keep him free for now)
- **Sleigh Ride:** nothing can hit him that round, and he drops coal on one rival for 2 lives. A fort takes one, a mirror, a dodge or Krampus's horn guard stops it. It reaches Frostfang in the air. Once per match. In 1v1 and raids it does 1 (`COAL`). In raids the teammate with the fewest snowballs gets one.
- **Christmas Miracle (passive):** the first time he'd be buried he survives with 1 life (`p.saved`). Not in 1v1.
- **Rivals with Krampus** (none of this applies to the raid boss):
  - The Naughty list skips Nick (result `nice`), except in 1v1.
  - Christmas Miracle can't save Nick when Krampus lands the final blow (event `grudge`). This one change took 4-player matches from 55-28 for Nick to 41-40.
  - Coal takes 1 life from Krampus, and his fort stops it.
  - When both are in a regular match, a face-off scene plays (`faceoff` in `world.js`, `rival` in `ui.js`): Santa, Krampus roaring, then nose to nose. The owner didn't want it in the Krampus raid.
- The first plan was 2 damage and a snowball for every teammate in raids. That won 48 to 52% on Nightmare against Krampus's 28%, so it was cut.
- Bots never pick him normally, but he can be the surprise Legendary (below).
- `readySleigh` builds and draws everything for the sleigh once before the match starts, because building it mid-scene made the opening stutter on phones.
- The cutscene is `sleighRide` in `world.js` (whistle, moon, sack throw, low shot of the target, pull back), then `dropIn` at the end of the round and `miracle`. `santa` is the model, `sleighOf` and `deer` the sleigh. Fur uses the light sphere `G.f`, because full spheres made him too heavy for phones.
- If he's ever locked: give his `SP[4]` entry a raid, remove `free`, and add shard columns like the Shogun's. The idea on the table was Krampus raids dropping his shards once you own Krampus.

**Sammy's Feeding frenzy** (free and common, the owner's idea: a leopard seal who hits two people at once and looks a little menacing)
- Power key `frenzy`, once per match. The event's `out` lists each bite as `[id, result, lives]`, and `frenzy` in `world.js` plays them in order. Forts, mirrors, dodges and horn guard each stop their own bite. He reaches Frostfang in the air and never bites a teammate.
- He comes up beside the target on the side nearer the middle of the screen, a bit behind them, so his jaws face the camera (`a.jaw` is the hinge). On a boss he leaps high and the name tags fade, or they'd cover him.

**Wandering Shogun** (epic, the owner's idea: a samurai Frostfang froze in ice)
- **Winter's Edge:** he dashes in and slashes a rival for 2 lives. A fort takes one of them, but breaks. Dodges, mirrors and Krampus's horn guard stop it. It reaches Frostfang in the air. Once per match. In 1v1 it takes 1 life (`EDGE`).
- **Last Stand (passive, replaced Discipline):** at 1 life his normal throws take 2 lives (`fierce`), and Winter's Edge makes whoever it hits **bleed** (a big "Bleeding" sign shows, the owner's request): 1 more life at the end of the next round, blocking or not (`p.bleed`, event `bleed`), unless they spend the turn on a **Bandage** (below). Raid bosses don't bleed: there the slash does 3 at once (5 on a stunned boss, the extra point isn't doubled). Giants don't change, because the owner thought an instant kill would be too strong. It depends only on being at 1 life, so it switches off after a heal and back on after the next hit.
- **It works the same everywhere, bosses included,** because the owner wants it simple. Two exceptions: in 1v1 the stronger throw costs 2 snowballs (without that he won 67%), and on a stunned boss the extra life isn't doubled, so it takes 3 and not 4.
- The owner also suggested gaining a snowball instead of extra damage. Tested: 57% in 1v1 and 39/30/20/14 in bigger matches, about the same on Nightmare. He then asked for whichever was best in both raids and matches, so the 2-life throws stayed and only raids were trimmed.
- **Unlocked with six shards from Frostfang's raid**, same odds and rules as Krampus's.
- The strike is `edge` in `world.js`. The owner asked for it to be more dramatic (Dec 26), so the slice is its own dark close shot now: his rival alone, a streak clean through them, he's suddenly in front with his back turned, one thin line of light hangs still (`lineG`), he sheathes, and at the click the cut opens and the lives come off. Then the arena comes back and he hops home. The camera sits on the line between the two seats, so it's always inside the arena and no tree gets in the way. Bosses and wide screens have their own distances (`near`). His sword is `a.kat`. While it plays only his rival's name tag shows (`edging`, `edcut`).
- `SP` in `ui.js` holds everything the menus need for shard characters, so a new one is mostly one more entry there.

**Headless Horseman** (epic, the owner's idea; slot 19, `RI`)
- **Midnight Ride** (`ride`): he calls his horse and rides down one rival for 1 life and **all their snowballs**. A fort, mirror, dodge or horn guard stops it. Once per match. In raids it does 1 damage and he finds 2 snowballs, since a boss has none.
- When he lands back home a pop-up says how many snowballs he stole (`ride` event, `s: 'took'`), which the owner asked for.
- **Lose Your Head (passive, `head`):** the first hit that would take 2 lives knocks his pumpkin off instead of costing any (`p.headless`). Not in 1v1. The first plan, any first hit free, won 87% of 1v1s.
- **Locked for everyone: his shards don't drop yet.** `SP[19]` has `soon: 1`, and his unlock sheet says they come with the last Adventure stages. He does appear as a surprise Epic bot (1 in 5, shared with the Shogun), with hoofbeats and his own announcer line.
- **Look:** the owner asked for him to be more menacing and sent a painting of a dark rider under a stormy sky. So: near-black ragged cloak and mantle, tarnished gold, a scorched pumpkin with a jagged mouth and a real blaze, and a coal-black horse with red eyes, bared teeth and a wild mane. Keep our own design; don't copy that artwork.
- The cutscene is `ride` in `rider.js`. Dark fog swallows the village (`murk`), cold mist glows behind him and lightning flashes twice (not with reduced motion). The fog, sky and lights are put back before the charge. It turns toward open snow, so no tree or cabin blocks the camera. The horse is built and drawn once before the match (`saddleUp`), like Nick's sleigh, so it doesn't stutter.

**Uncommons** (green, `UNC` in `SP`, class `unc`/`uncS`) sit between Common and Rare: Bjorn, Ginger and Sammy, free, Dec 27. The owner asked about Yuki too; he's no stronger than a Common in groups (18% with 4 players), so he'd need a small group buff first. Person, 2/3/4/6/8 players: Bjorn 76/28/22/12/10, Ginger 67/41/24/14/10, Sammy 58/44/26/15/11. 

**Commons** are gray (`COM` in `SP`, class `com`/`comS`), so every character now has an entry in `SP`. Check `!SP[c].free` before asking the account server about a character: only locked ones need it.

**Rares** (blue) sit between the free characters and the Epics. The owner's rules: Rares come in pairs of rivals, and each one gets a single quick cutscene (about a second) for his power, then straight back to the fight. No rivalry scene, just the text "Rivals, The Hunter vs Greg" at the start. They are free for now; how to unlock Rares is undecided.

**The Hunter** (`HU`, 23): brown clothes, puffy mustache, dark purple-blue coonskin hat.
- **Double Barrel**: twice a match (`USES`) with a round of rest in between (`p.cool`, the owner's request), once in 1v1. A shot is a snowball for 1 life. If the target threw at him (even a giant), the shot goes through it and still hits (`e.pierce`). Forts stop it. When it hits there's a 50% chance (`GUN_CUT`) the rival **bleeds**, with the same rules and sign as the Shogun's (the owner's idea). Never on a raid boss, and never in 1v1, where it pushed him to 77%.
- He holds the gun with both hands, stock at his shoulder, eye down the sight (the owner's request). `shoulder(a,k)` in `taiga.js` does it: `a.aimK` 0 to 1 raises the gun, `a.rec` is the recoil, `a.aimP` aims up or down. The gun belongs to the body, and both arms are bent to reach it.

**Greg the Grizzly** (`GR`, 24): trap on his wrist, scars, and he is meant to look menacing.
- **Rage**: finds 2 snowballs (1 in 1v1), then for 3 rounds (`RAGE_N(m)`, 2 in 1v1) each throw hits like a giant for 1 snowball: 2 lives, but a fort stops it completely (since Dec 27; a real giant still takes 1 through). He can't block while raging, except in raids and Adventure.
- A raging Greg's throws can't be shot through. The gun takes 1 from him like from anyone.

**Trophy, for both of them** (the owner said yes, Dec 27): a rival knocked out by the Hunter's gun, or by a raging Greg, gives him a snowball (event `trophy`, one a round). Not in 1v1, raids or Adventure. Person, 2/3/4/6/8 players: Hunter 67/46/24/13/9 became 67/51/28/14/10, Greg 66/43/24/12/9 became 66/48/31/14/9. Greg's roar stays at 2 snowballs (the owner said so). Tested and turned down for the Hunter, win % with 4 players: 2 snowballs a knockout 32, a ball on every hit 31, 3 shots 37, a new shot on a knockout 39, can't be hit while shooting 32, always bleeds 25. For Greg: roar finds 3 29, Rage 4 rounds 27, a life on a knockout 36, one less from the first hit 37, can't be hit while roaring 31.

**Grudge, the Hunter and Greg's rivalry** (chosen by the owner after testing seven ideas): whoever is hurt by the other holds a grudge, and his next hit on him takes 2 lives instead of 1. The Hunter has to use his gun, so he only gets one if he has a shot left. Once a match each, never more than 2, never through a fort, and a raging or giant hit doesn't spend it. `p.fd` is 1 while he holds it and 2 once it's used; events carry `gd:1`; `feud` is the moment he gets it (`grudge` in `taiga.js`). Works in 1v1.
- Not to bring back: the first version (the first shot made Greg rage for free, and a raging Greg lost 2 lives to the gun) let a patient Hunter win 74% of 1v1s. A shot that ended his Rage felt wrong to the owner: making him angry and also calming him down.
- 1v1 between two good players, Hunter/Greg: no rivalry 22/78, **Grudge 52/48** (57/43 since forts stop a raging throw), payback with any hit 59/41, Showdown (raging throws smash the shot) 22/78, or 44/56 with both shots, first wound bleeds 69/31, a trophy worth a snowball 24/76, a bounty 21/79. In groups the Hunter is ahead whichever is used (36/21 with 4).

**Bandage** (move `bandage`, for anybody who is bleeding; the owner found bleed close to an instant kill): the button only shows while you bleed. It takes the whole turn, stops the bleeding and gives no life back, and you can still be hit. Bots use it when the bleed would bury them. Before it, somebody bleeding at 1 life died next round 96% of the time; now 37% (Shogun) and 46% (Hunter), and the Shogun's win rate didn't move. Healing stays Frosty's thing. Adventure creatures still bleed and can't bandage.

**Mjolnir, the Storm Ram** (legendary, the owner's idea: a horned Norse warrior with a lightning axe that comes back; slot 22, `MI`)
- **The name is Mjolnir.** It was "Ragnarok" and then "Fimbul" while he was being planned; the owner settled on Mjolnir.
- **He must stay our own design.** The owner's reference pictures were Fortnite's Ragnarok and Marvel's Stormbreaker, so nothing may be copied from them. Ours is a living ram: thundercloud fleece, curled horns with bronze bands, dark iron scales, a torn teal cloak, amber eyes, dark blue lightning, and a split-blade great axe. Don't turn him into a man with a bare skull for a head, a glowing blue beard, or an axe with a hammer on the back.
- **Thunder Throw** (`thunder`): he hurls the axe for 1 life. At the end of the next round it falls out of the sky and hits the same rival for 1 more (`b.axe`, event `axe`). He catches it, it rests for 2 rounds (`AXE_REST`, `p.rest`), then he can throw it again. A fort, mirror, dodge or horn guard stops each hit, and the axe comes home either way. In 1v1 he throws it once and it strikes once. In raids he throws it once. **At first there was no rest and catching it healed him.** The owner found he could spam it and "basically never die": somebody throwing it every chance won 76 to 88% of 4-player matches. The bots hid this, because they threw it less than once a match.
- **Storm Charge (passive, `storm`):** blocking a hit charges his next normal throw to take 2 lives (`p.charged`, `fury: 2`). It's used up whether it lands or not (`zp` on the ball event). The owner asked about adding a stun; the advice was no, because 2 lives and a lost turn is too much and freezing is Yuki's thing.
- **Look, the owner's requests:** a solid handle, dark blue lightning, and only his skull flashing when lightning hits (`xray`, not the rest of the skeleton). **The blade faces forward** when he stands and when he throws, and never twists: `step` in `world.js` keeps the axe upright whatever his arm does. Only the cutscene turns it flat to the camera (`a.kz`), and that happens while the picture cuts. A charged snowball glows and crackles on the way.
- **Locked, because his shards don't drop yet** (`SP[22]`, `soon: 1`, 7 shards). The owner chose to keep him locked for players, and asked to borrow him on his own account (Sunny) for now. That's a loan (`mjolnir_loan`, `lent` in `ui.js`), not an unlock: it shows "on loan" and gives no shards. **When his raid is built, end the loan** with `select game.lend_mjolnir('Sunny',false);`, after checking with the owner. He shows up as a surprise Legendary bot. A raid for his shards, maybe a frost giant, is an idea for later.
- The cutscene plays on his first throw of a match, and later throws are quick.

**Krampus (playable)**
- **Naughty list:** a cutscene, then every rival loses 1 life. Blocking, mirrors and dodges stop it. Once per match. Heals him 1 life if it lands on anyone. Does 2 damage to a raid boss.
- **Payback (passive):** a snowball for every life he loses, in matches and raids. Not when he's buried.
- **In 1v1** (exactly two players): the list doesn't heal, and Payback works once, for 1 snowball. His card says so.
- Payback has a red glowing card on the menu and a red badge in matches. Hover, hold or tap it to read it. It flares when it triggers and dims when it's used up.
- **Unlocked with seven shards**, saved on the account (see [Accounts and saves](#accounts-and-saves)). The old secret code is gone, because the owner asked for that. Online, the host checks with the database that a player really has him (`prove` in `ui.js`, `sb_ticket` and `sb_owns`).
- **Krampus as a bot:** see Special characters in matches. The announcer warns everyone.
- **Playable Krampus and the raid boss Krampus are different things.** They share a model, not abilities.

## Adventure

The owner's idea: a story mode through different worlds, each ending with a boss. Solo for now, co-op later.

- **World 1, the Hollow Woods:** a haunted forest with snow. **15 stages** (he first said 30; he agreed to 15 so each one can bring something new): 1 to 5 the edge of the woods, 6 to 10 deep woods, 11 to 15 the heart. **All 15 are built.** The owner likes how Adventure turned out.
- **Story:** the village's Christmas lights are gone. Wick, a little lantern and the last light left, leads you after them. Lines are in `TALK` and `AFTER` in `story.js`, at most four short ones per stage, tap to skip. They only play until the stage is beaten.
- **A stage** is waves of creatures (`WORLDS`, `FOES` in the engine), one player against up to three. It runs on the normal round code: `newStory`, `planS`, `foeMoves`, `foeAfter`, `nextWave`. There's no clock, no sudden death, and powers work from round 1.
- **Every creature shows its next move** over its head, so a round is a small puzzle. Each has one trick:

| Creature | Lives | Loop | Trick |
|---|---|---|---|
| Twig | 1 | pack, throw | The basic one |
| Crow | 1 | circle, dive | **Nothing can hit it while it circles** (treated like a dodge in `st`). Then it steals a snowball, or pecks for a life if you have none. Block it, or hit it as it dives. Knock it out and you get your snowballs back |
| Ghost | 2 | pack, fade, throw | Nothing hits it while faded |
| Pumpkin | 3 | rest, wind up, giant | One hit while he winds up and he drops it |
| Stump | 1 | pack, throw, build | Behind a wall (`p.wall`). The first hit only breaks it (a giant goes through), and he builds it again |
| Old Hollow (stage 10) | 8 | snow, roots, deep breath, spit, rest | Block the snow. Roots ignore forts, but any hit that round stops them. His breath swallows up to 3 snowballs, which he spits back as a giant; block it and he chokes, which means double damage for two rounds. Half health changes the order |
| Hound (11 on) | 1 | prowl, prowl, bite | The bite takes 2 if you're reloading, digging or grabbing. He prowls twice, or two Hounds would never leave you time to reload |
| Frost Wisp (12 on) | 2 | pack, freeze, throw | You lose a turn unless you block or hit her that round |
| Headless Horseman (stage 15) | 6 | charge, wait, burning pumpkin, call a Hound | His pumpkin takes 2 hits before he can be hurt (`p.pk`), and drops 2 snowballs when it comes off. Then he's bare for two rounds, spends a third lighting a new one, and his next order is meaner (`seqs`). The charge takes a life and every snowball. A fort stops the pumpkin but melts |
| Strawjack (stage 5) | 7 | swing, rest, call, wind up, giant, rest | Double damage when worn out, 2 damage stops his giant, furious at half health |

- **World 2, the Fallen Kingdom** (opens when the Horseman is beaten): the star from the village tree went to the Corrupt King, who traded his kingdom for a crown that can't break. Stages 1 to 5 are the broken yard, 6 to 10 the great hall, 11 to 15 the throne room. Tabs at the top of the map switch worlds (`wd` in `story.js`, 0 or 1; guest progress for world 2 is under `'#2'`). The owner wanted it a little harder than the woods.

| Creature | Lives | Loop | Trick |
|---|---|---|---|
| Servant | 1 | pray, pack, throw | If nobody hits him while he prays, somebody else gets a life back |
| Shieldbearer | 2 | shield, pack, throw | Counts as a block while the shield is up, so only a giant gets through |
| Crossbow | 1 | reload, aim, fire | The bolt ignores forts. A hit while he aims makes him miss |
| Gargoyle | 2 | stone, dive | Nothing hurts stone. The dive takes a life or breaks your fort |
| Empty Armor | 2 | pack, throw | Falls to pieces (`p.pile`) instead of being beaten, and gets up again once unless the pile is hit |
| Jester | 2 | pack, mock, throw two | Throws at his mirror come back |
| The Gatekeeper (stage 5) | 8 | shield, halberd, chain, rest | The chain ignores forts, but a hit makes him drop it |
| The Thorn Queen (stage 10) | 6 | vine, roots, bloom, call, rest | Blooming heals 2 unless she's hit |
| The Corrupt King (stage 15) | 8 | red lightning, order, Impale, rest, call | Hit him during the order or you kneel. Impale takes 2 or breaks your fort |

- **Between waves** you pick a life, 3 snowballs or your power back (`BOONS`). **Stars** are the lives you finish with, up to 3.
- **Hoot** can't peek in Adventure, since everyone sees every move. There his power dodges everything and finds 2 snowballs (`STK`).
- **Progress** is `P.st` on the device and `story` in the database (`sb_story`, best stars per stage). A guest's stars move to the account when they log in.
- **Balance:** win rates for a careful player are 94, 94, 91, 71, 64, 78, 76, 63, 57 and 53% for stages 1 to 10 (someone still learning: 29% on stage 10); 37% on stage 5 for someone still learning. The owner found circling pointless when crows could be shot out of it, so it was made untouchable (stages 4 and 5 were 81 and 67% before). Giving crows 2 lives was tried too: stage 5 dropped to 43%. Stage 2 was too easy (99%), so both its waves are now a Crow and a Twig: 81% for someone still learning, 94% for a careful player.

- **Stages 11 to 15, win rates** for learner / careful / expert: 70/85/98, 40/61/84, 55/82/97, 20/45/75, and 9/29/68 for the Horseman (about 1 in 3 was the aim). The Hollow Road is 35/56/76.
- **World 2 win rates** come from `tools/sim_story_think.js`, a player who thinks two rounds ahead (it's stronger than the older one: careful is 85% on the Horseman). Learner / careful / expert: 94/100/100, 66/100/100, 97/100/100, 86/100/100, 72/94/100 (Gatekeeper), 81/98/100, 70/98/100, 59/91/100, 47/97/100, 19/80/97 (Thorn Queen), 55/95/98, 69/91/100, 41/81/97, 45/79/100, 22/52/84 (the King). The Horseman with the same player: 30/85/100.
- **The Hollow Road** (the owner's idea): a side stage on the map that opens when the Horseman is beaten. Three random waves from the whole woods (`WORLDS[0].road`, `roadWaves`), never a boss, as often as you like. Stage number `'road'`.
- **Horseman shards**, 6 to unlock: the first win over him always gives one, repeat wins 30%, the road 20%, with the usual luck rule at 1.5 (at most 8 road wins for one, about 21 on average for all of them). These wins are saved as matches of kind `rider` and `road`, kept out of the player's normal stats. The database decides (`sb_save`); `RODDS` in `story.js` only shows it.

## Raids

Everyone works together against one boss. The Raids box on the menu lists them from `RAIDS` in `ui.js`. **A raid is always a team of 5** (`PARTY` in `engine.js`): real players take the spots first and bots fill the rest. The owner asked for this because 0 to 7 bots felt inconsistent. So boss health is one number per difficulty: `BHP` for Krampus, `DHP` for Frostfang.

- Online raid rooms close at 5 people. If a match room with 6 to 8 people switches to a raid, the start button is blocked until someone leaves or is removed.
- One phone raids hold up to 5 names. The number-of-bots choices only show for regular matches.

- **Easy** shows the move and who it hits. **Normal** shows the move but not the targets. **Nightmare** only gives a clue, so you read his pose.
- When he's worn out, knocked down or frozen, everything does **double damage**.
- He gets angry at half health. From round 15 he rages and hits for 1 more.

**Krampus:** Scythe sweep (several targets), Boulder (2 lives, 1 through a fort), Ground slam (everyone, block it), Frost breath (freezes), Horn guard (throws bounce back), Feast (heals unless hit hard enough).

**Frostfang, the ice dragon**
- **Icicle rain:** 1 life to some of you, and breaks forts.
- **Ice breath:** enough of you must block together (40% of the team on Easy, 50% on Normal, 60% on Nightmare, rounded up), or everyone who isn't blocking is hit and the forts break.
- **Tail whip:** hits anyone reloading, grabbing or digging, and knocks a snowball loose.
- **Takes flight:** normal throws miss. A giant, a power or a blizzard knocks him down, and next round is double damage. Otherwise he **dive-bombs** next round for 2 lives, or 1 through a fort.
- **Ice shell:** crack it in one round for double damage next round, or it explodes on everyone.

**Adding a raid:** three health numbers and an entry in `RAID`, a plan function like `planD`, its attacks in `resolve`, bot logic in `raidMove` and `RQ`, a model and poses, an attack animation like `dragonAct`, an entry in `RAIDS`, its texts in `ui.js` (`DINT`, `DCL`, prompts, How to play), CSS colors, announcer lines, and then tune the health with the simulations.

## Bots

- Regular matches: `botMove`. The player can pick **Chill** (40% random moves) or **Sharp**.
- Raids: `raidMove`, always the same skill, with no Chill or Sharp option. They block together, hold fire when he can't be hurt, and save giants. `RQ` sets how often they play the smart move, one number per difficulty, tuned so a team with bots wins about as often as a team of friends. They never know hidden targets.
- A bot takes over if someone leaves, and a friend joining mid-match takes over a bot.

## Online play

- **Teams in a room:** `lobList` groups everyone by team, and the host taps a color to move any player or bot (guests only themselves). Uneven teams are allowed. Shuffle deals everyone out evenly. New bots and players go to the smallest team, and nobody else moves when someone joins.

- 4-letter room codes. The host's device runs the match and sends results to everyone.
- Messages travel over free public relays (MQTT: emqx, hivemq, mosquitto, eclipseprojects), several at once, with a direct connection (PeerJS) as a backup. Rooms need no server of our own.
- Inside Claude it uses Claude's own room feature instead, where friends must be signed in and invited.
- The host switching apps, dropped connections and rejoining are all handled. Everyone should refresh after an update, because an old page doesn't know new characters or bosses.

## Accounts and saves

- **Where:** a free Supabase project called `snowball-royale` in the owner's account (project id `cozcqoiwwcqwpiudohkf`). Change it with a migration, and add the same SQL to `source/db/` as the next numbered file. Don't touch his other two projects, `cortexhub` and `anki-clash`.
- **Before the menu** there's a login screen (`gate` in `ui.js`): log in, create an account (in-game name and password typed twice, no email), or play as a guest. Guests save nothing.
- **What's saved:** one row per finished match (mode, raid and difficulty, character, win or loss, hits, knockouts, rounds, time played), plus visits and last seen. The profile page shows the totals. Leaving after round 1 counts as a loss. One phone games aren't saved. A tie counts as a win.
- **Display names** (the owner's idea): the username is only for logging in, and `display` is what others see (`shown()` in `ui.js`, `sb_display`). Changed from the profile. Same spelling rules, unique, and nobody can use another player's username.
- **Safety:** the tables sit in a private `game` schema the website can't read. The site can only call the `sb_` functions, and each checks the login. Passwords are scrambled on the device and again in the database, login tokens are stored only as fingerprints, and guessing is limited. Supabase's checker lists the `sb_` functions as public; that's on purpose.
- **The key in `acct.js` is Supabase's public key**, made to be in web pages. The secret or service key must never go in this repo.
- **Limits:** the page reports its own results, so a technical person could fake wins, up to 60 matches an hour. Anything worth unlocking should be decided in the database, not by the page.
- **Shards** (the owner's idea, like Clash Royale's evolution shards): winning a **Krampus** raid can drop a Krampus shard, and a **Frostfang** raid a Shogun shard. **A Legendary takes 7, an Epic 6** (`NEED` in `ui.js`; the crystal has that many pieces). 18% on Easy, 30% on Normal, 80% on Nightmare. Chances add up while nothing drops, and at 1.5 the next one is certain: at most 9 Easy, 5 Normal or 2 Nightmare wins. Raids needed on average (Easy, Normal, Nightmare): Krampus 42, 35, 38; Shogun 36, 30, 33. History: 20/35/100%, then 15/25/75% with 6 each, then these. The database rolls the dice in `sb_save` with `game.odds`; `ODDS` and `NEED` in `ui.js` only show them, so change both together. A player needs at least 3 damage in the raid to get a roll, which stops people idling behind bots.
- The crystal is drawn in code (`medal` in `ui.js`), and `shardShow` plays the drop and the final unlock.
- **The end of a raid shows a reward card** (`rewardCard` in `ui.js`), because the owner found the old line of small white text hard to read. One card per outcome: checking, found, no luck (with a luck bar), too little damage, lost, already owned, guest, one phone. In raids the award boxes hide on phones to make room. Pictures of all of them: `tools/reward_cards.py`.
- Matches wait on the device (`sbroyale_wait`) until saved, so a bad connection loses nothing. Inside Claude, accounts can't work, so only guest play is offered there.
- **For the owner, in the Supabase SQL editor:** `select * from game.overview;` lists every player. `select game.reset_password('Name','new password');` resets a forgotten password. `select game.give_shards('Name',7);` gives Krampus shards, and a minus number takes them back. `game.give_shogun('Name',6)` does the same for the Shogun. `select game.lend_mjolnir('Name',true);` lends Mjolnir, and `false` takes him back, and `game.lend_king` does the same for the Corrupt King. `select game.give_horseman('Name',6);` sets how many Horseman shards somebody has.
- A free Supabase project pauses after a week with almost no use, and can be resumed from its dashboard. Until then people can play as guests.

## Announcer, music and sound

- **Announcer:** Kokoro text to speech through sherpa-onnx, voice 16 ("Michael"), speed 0.96. Add a line to `L` in `say.py`, run it, then check it with `hear.py`. **Words missing from the voice's dictionary are silently skipped**, so `say.py` prints `missing [...]` first. Reword until it's empty. Then add the length to `vlen.json`.
- The voice models are large and not in this repo. They're only needed to record new lines: `kokoro-multi-lang-v1_0` and `sherpa-onnx-whisper-base.en`, from the sherpa-onnx releases on GitHub. The paths are at the top of `say.py` and `hear.py`.
- `headline()` in `ui.js` picks at most one line per round and ties it to a moment, so lines never overlap.
- **Dragon sounds** (`s/`): mixed by `roar_mix.py` from public domain (CC0) recordings in the ESC-50 library: bulls by felix.blume, wind by klangfabrik, a pig by TheAcidRomance, a cat by Zabuhailo. Tuned to be loud where phone speakers can play it. A new dragon sound fades the last one out instead of cutting it.
- Other effects are made in code, in `FX` in `audio.js`.

## Look and animation

- Round, chunky toy characters with dark outlines. Each is built in code from simple shapes in `CH[i].f`, then `weld` joins the parts so phones can draw them quickly. Free characters wear a scarf in their player color.
- Animations are small tweens (`to`, `tw`, `wait`) on `a.p` (lean, squash, arms, hop, turn, sink).
- **Krampus:** candy cane scythe with stances in `ST`, ember eyes, a mane, a torn red cloak and a chain (`krampusCloth`). His cutscene is `wrath`.
- **Shogun:** lacquered armor with purple lacing, straw hat with snow, ice half mask, violet eyes, torn cape and a katana (`katana`). Purple is his color everywhere (`.epic` in the CSS).
- **Frostfang:** `dragon` builds him, `DS` lists his stances and `drag` moves him every frame. The wings are real jointed wings with stretching skin (`wing`). **The owner loves the tail and the tail attack: don't change them.**
- Entrance for the dragon: `arrive`. His arena has a cold sky with northern lights (`C2`).
- On slow phones the game lowers shadow detail, then resolution, by itself.
- Menu layout: when Krampus is selected the logo hides on most phones, and his two abilities show only as names, so he has room to stand. Tapping them opens the full text (`kit` in `ui.js`). The owner found the old layout squished.
- Small layout fixes don't go in the change log (the owner said so).

## Balance

Everything is measured with thousands of simulated matches. **Targets:** a basic character wins its fair share. Raids: Easy about 75 to 85% for people still learning, Normal about 45 to 60% and Nightmare 21 to 22% on average for good players (the owner picked this number), about the same no matter how many of the 5 are real.

**Raid win rates now**, by how many of the 5 are real players (5,000 raids each):

| Raid | Health | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| Krampus, Easy | 43 | 81 | 79 | 80 | 79 | 79 |
| Krampus, Normal | 44 | 61 | 60 | 58 | 60 | 61 |
| Krampus, Nightmare | 37 | 21 | 21 | 19 | 19 | 23 |
| Frostfang, Easy | 44 | 78 | 85 | 85 | 81 | 79 |
| Frostfang, Normal | 42 | 60 | 58 | 57 | 59 | 57 |
| Frostfang, Nightmare | 40 | 26 | 20 | 20 | 20 | 22 |

Every new character shifts these a little, so measure again after adding one.

One boss health point moves Nightmare by about 4%, so use `RQ` (bot skill) for finer steps.

**Yuki in raids (checked Dec 26, no nerf needed):** his freeze adds about 8 damage and skips one boss turn. Timed well he's tied with Bjorn and Ginger: Krampus Normal 59% against 60 and 59, Nightmare 27% against 26 and 25. Without the double damage he drops to last (Nightmare 16%). The owner considered removing the double damage, saw that it put Yuki last and made every raid harder (Nightmare 22% to 17%), and chose to keep it. Rerun with `sim_yuki_raids.js`. Playable Krampus is the strongest raid character, about 10 to 14 points above average.

**Characters in regular matches** (win rate against ordinary bots):

| | Fair | Pip | Frosty | Rudy | Jingle | Nick | Bjorn | Ginger | Yuki | Mochi | Hoot |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1v1 | 50 | 46 | 42 | 57 | 44 | n/a | 55 | 52 | 62 | 42 | 49 |
| 4 players | 25 | 24 | 26 | 26 | 22 | 23 | 28 | 30 | 24 | 24 | 24 |
| 8 players | 13 | 12 | 14 | 12 | 11 | 12 | 14 | 14 | 12 | 12 | 12 |

- Yuki was the weakest until the Ice hammer; now he's third in small matches. Bjorn and Ginger were as strong as a Legendary in 1v1 (71% and 66%) until their powers cost a snowball there, which the owner chose over making Nick's coal take 2 (that won 81%). A cost of 2 was too much (about 45%). Yuki is now the best free character in 1v1 and Krampus rose to 74%; watch both. Bjorn and Ginger still lead the free characters in raids. Frosty is fine; he's the best in full lobbies.
- **Playable Krampus:** 73% in 1v1, then about 64% (3 players), 52% (4), 41% (6) and 35% (8) if everyone ignores him. If rivals block when they expect the list and gang up on him, he's near his fair share with 4 players and gets crushed with 6 or more. Before the nerfs he won 82 to 92%.
- **Saint Nick:** 66% in 1v1, 68% (3 players), 53% (4), 39% (6), 31% (8), next to Krampus's 70, 64, 53, 42 and 34. Against each character in 1v1: Krampus 48, Bjorn 64, Ginger 66, Shogun 59, Yuki 60, Rudy 64, Hoot 68, Pip 70, Jingle 72, Frosty 72, Mochi 74. With Krampus in the same match: 49 to 41 (3 players), 41 to 40 (4), 36 to 34 (6), 32 to 29 (8). Raids: Krampus 86/74/34, Frostfang 84/67/31, a little above playable Krampus. 2v2: 83% against Krampus's 79%.
- **Sammy:** 54% in 1v1, 39% (3 players), 29% (4), 19% (6), 14% (8), level with Bjorn and Ginger. Raids, Normal and Nightmare: Krampus 64/25, Frostfang 60/24.
- **Wandering Shogun:** 60% in 1v1 (Nick 40, Krampus 33, Yuki 48, Bjorn 53), 46% (3 players), 33% (4), 22% (6), 16% (8). Raids with good players, Normal and Nightmare: Krampus 73/35, Frostfang 67/31 (75/40 and 68/36 before the stunned-boss change and the extra boss health). Making the bleed or a freeze always on won 73 to 75% of 1v1s.
- **Headless Horseman:** 61% in 1v1 (Nick 41, Krampus 39, Yuki 50, Shogun 53, the rest 55 to 69), 46% (3 players), 34% (4), 23% (6), 18% (8). Raids, Normal and Nightmare: Krampus 73/32, Frostfang 71/33. Level with the Shogun, measured the same day at 61, 46/33/22/16, 72/34 and 66/32.
- **Mjolnir** (after the nerf), played by a person who throws the axe whenever he can: 70% in 1v1, 64% (3 players), 48% (4), 33% (6), 24% (8). The same kind of player as Nick: 71, 58, 46, 31, 25, and as Krampus: 74, 58, 46, 36, 30. As a bot: 65, 49, 37, 24, 17. Raids, Normal and Nightmare: Krampus 70/31, Frostfang 66/32. Teams 2v2, 3v3, 4v4: 80, 78, 75, a bit under Nick and Krampus.
- **The Corrupt King through everything** (Dec 27, `sim_everything.js`: 8 kinds of player, group sizes, kinds of rival, counterplay, 1v1 with everybody, teams, raids; Adventure with `sim_story_think.js`). Order King/Nick/Krampus/Mjolnir/Shogun. **Claude's advice: leave him as he is.** With 4 players: random picks 28/44/38/25/26, patient 37/54/46/34/36, sensible 45/45/46/45/32, planner (small sample) 70/73/64/53/41. With 8, sensible: 20/24/28/19/14. 1v1 against sensible people 64/65/58/61/57, but 22 against Nick, 35 Bjorn, 36 Ginger. Rivals who block when his Impale is ready take him from 46 to 32 with 4. Avoiding the shield changes nothing. Raids on Normal: 61 to 64, the lowest of the five by a few points. Adventure: 80 to 85 for a learner, 96 up for careful players, same as the others.
- **Krampus against 7 sensible people wins 44%** (28 against bots, 12.5 is fair), the biggest outlier found. Not raised with a fix yet.
- **The Taiga crew**, win % with 2/3/4/6/8 players, bot then person: Hunter 63/44/33/21/15 and 67/45/24/14/10. Greg 52/37/27/17/12 and 65/43/24/13/8 (after the Greg nerf). Lumi 59/34/26/16/11 and 70/24/18/13/9. Murray 50/32/25/17/12 and 50/30/22/13/9. For comparison the Shogun is 60/46/33/22/16 and Pip 47/29/23/16/11. Hunter against Greg: see Grudge above. Raids on Normal and Nightmare, Krampus then Frostfang: Hunter 60/22 and 62/30, Greg 58/21 and 62/28, Lumi and Murray 57 to 63 and 20 to 24.
- **Horseman**, bot then person: 60/45/36/25/19 and 73/41/29/19/15. Raids 71/30 and 71/34. **Shogun** after the Bandage: 57/44/33/21/16 and 64/44/31/19/15, raids 72/32 and 67/33.
- **By rarity** (the owner cares about this most, because most characters will be locked behind shards): average win % for a person with 2/3/4/6/8 players. Common 56/30/20/12/10, Rare 66/45/24/13/9, Epic 69/42/31/20/15, Legendary 70/58/44/31/23. Each step should be a clear one in group matches; 1v1 stays about even from Rare up. Tried for the Hunter and turned down: a snowball back on a hit (29% with 4 players), and that plus the bleed (30%, an Epic). 2 damage a shot in raids: 75/34 and 73/42, above every Epic. For Greg, a 2 round Rage or a roar with 1 snowball trimmed groups but not his 1v1. Bjorn (75%), Yuki (71%) and Lumi (70%) are as strong as Legendaries in 1v1; a small nerf was offered and the owner hasn't answered.
- **Yuki's freeze** (Dec 27), person with 2/3/4/6/8 players: missing the next round (before) 71/24/17/11/8, stopping the move in the same round (now) 70/24/17/11/9, both together 78/23/17/11/8, which is too strong in 1v1. Rules: `tools/check_yuki_freeze.js`.
- **Targeting is even:** in 4 and 8 player matches each player gets the same share of attacks (0.95 to 1.03 of a fair share, for free and Legendary characters). Sharp bots hold their own: a sensible person playing Pip wins 21% of 4-player matches against them, where 25% is fair.
- **Test with realistic people, not just bots.** `sim_raids.js` has several kinds of player: `casual` (random), `learner`, `good`, `expert`. Mistakes that came from ignoring this are under [Traps](#traps-to-avoid).

## Testing tools

Run everything from `source/`. The `.py` ones need `pip install playwright` and `playwright install chromium`. Many use a debug build: `python3 build.py && python3 tools/make_debug_build.py` writes `dbg.html`, which must never be uploaded.

| Tool | Use |
|---|---|
| `node tools/check_rules.js` | 12,000 random matches looking for broken rules. A few "hold cost" lines are harmless (a saved snowball was stolen) |
| `node tools/check_krampus_rules.js`, `check_owl_rules.js` | Naughty list, Payback and Night eyes, case by case |
| `node tools/rank_characters.js` | Every character's win rate in matches and raids |
| `node tools/sim_powers.js`, `sim_teams.js`, `sim_matches.js` | Characters, teams and match length |
| `node tools/sim_raids.js 500 dragon` | Raids for every kind of player (or `krampus`) |
| `node tools/sim_raid_with_bots.js 5000` | Both raids with 1 to 5 real players and bots in the other spots (the table above) |
| `node tools/sim_playable_krampus.js` | How strong playable Krampus is |
| `python3 tools/random_play.py 90` | Clicks through random matches for 90 seconds looking for errors |
| `node tools/check_1v1_costs.js` | Bjorn and Ginger pay a snowball in 1v1 and nowhere else |
| `node tools/check_nick_rules.js`, `sim_nick.js`, `sim_nick_matchups.js` | Sleigh Ride, Christmas Miracle and the rivalry case by case, his strength, and him against each character |
| `python3 tools/film.py intro out.mp4` | A smooth, silent video of the face-off (`intro`), Sleigh Ride (`sleigh`) or the Naughty list (`wrath`). It steps the game's clock by hand |
| `python3 tools/one_of_each_legendary.py` | The Legendary rule online and on one phone, and the surprise bot odds |
| `node tools/sim_shard_raids.js` | Wins and raids needed to unlock each character |
| `python3 tools/film_nick.py open,fort,dragon,krampus`, `photo_nick.py`, `online_nick.py` | His cutscene, menus and Miracle, and a match online |
| `node tools/check_story_rules.js`, `sim_story.js 1` | Every creature case by case, and win rates per stage and character |
| `python3 tools/play_story_stage.py 4 0 390 780 x 200` | Plays a stage from the menu to the end with pictures (stage, character, size, name, seconds) |
| `python3 tools/film_story.py '[["crow"]]' 'load,block' out.mp4 390 780 0` | Films any lineup, move by move. Also `photo_story_round.py` and `photo_story_screens.py` |
| `python3 tools/accounts_story.py` | Stars on accounts, other devices and offline |
| `python3 tools/names_and_teams.py` | Display names and moving players between teams, with two devices |
| `python3 tools/online_owl_team.py` | Hoot sharing his sight with a teammate online |
| `node tools/check_sammy_rules.js`, `sim_sammy.js`, `python3 tools/online_sammy.py` | Feeding frenzy case by case, his strength, and two phones agreeing online |
| `node tools/check_deep_woods_rules.js`, `python3 tools/film_deep_woods.py '[["hollow"]]' 'block,throw:0' out.mp4 390 780 0` | The Stump and Old Hollow case by case, and films of them. Also `photo_deep_woods_map.py`, `photo_stage10_end.py`, `photo_story_weight.py` |
| `node tools/check_horseman_rules.js`, `sim_horseman.js 8000 19,12 1`, `python3 tools/photo_horseman.py`, `online_horseman.py` | The Horseman case by case, his strength next to the Shogun's, his menus at three sizes, and two devices agreeing online |
| `node tools/sim_person.js 3000` | A sensible person instead of a bot: win rates for each strong character, and whether bots pick on anyone. Run it for every new character |
| `node tools/check_mjolnir_rules.js`, `sim_mjolnir.js 3000 22 1`, `python3 tools/photo_mjolnir.py`, `photo_mjolnir_menus.py`, `online_mjolnir.py` | Mjolnir case by case, his strength, his model and menus, and two devices agreeing online |
| `python3 tools/film_mjolnir.py "fort,load,block,throw" out.mp4 390 780 3` | Films several rounds as him: `power`, `load`, `fort` (he throws at a fort), `block` (he blocks a hit), `throw` |
| `node tools/check_taiga_rules.js`, `node tools/sim_raid_characters.js 1500`, `python3 tools/photo_taiga_menus.py`, `online_taiga.py` | The Taiga crew case by case, raid odds per character, their menus, and two devices agreeing online |
| `CH=23 RV=24 python3 tools/film_taiga.py "power,throw" out.mp4 390 780 3` | Films the crew. `CH` is you, `RV` the rival across, `RAID=dragon` for a raid, `BLEED=1` makes the Hunter's hits bleed. `hurt` has the rival hit you first, for the grudge. Moves: `power`, `throw`, `load`, `fort`, `duel`, `gduel`, `hitme`, `busy` |
| `node tools/sim_bleed.js`, `python3 tools/photo_bandage.py` | How often a bleed kills with and without the Bandage (`BM=off` or `lethal`), and its button at three sizes |
| `node tools/sim_rivalry.js` | The Hunter against Greg with three playstyles each, at every match size, and where two good players end up |
| `python3 tools/photo_hunter_aim.py`, `node tools/sim_rarity.js` | The Hunter's aiming pose from every side, and win rates grouped by rarity |
| `python3 tools/photo_crew.py 0,1.1,7.4 0,1.55,0` | Retakes the change log's group picture (then crop it to `src/crew.jpg`) |
| `python3 tools/film.py ride out.mp4` | His ride (`ride`), at you (`rfar`), on the dragon (`rided`), the pumpkin knocked off (`rlose19`), the Bleeding sign (`bleed`), and Payback, no miracle and a knockout in one round (`many`) |
| `python3 tools/surprise_bot_odds.py`, `photo_krampus_boulder.py` | How often surprise Legendary and Epic bots show up, and Krampus holding his boulder |
| `python3 tools/photo_character_grid.py` | The character grid at three phone sizes |
| `node tools/check_shogun_rules.js`, `sim_shogun.js` | Winter's Edge, Last Stand and the bleed case by case, and his strength |
| `node tools/sim_hoot_raids.js ../src 4000` | Raid wins with Hoot on the team, next to the average team |
| `python3 tools/shogun_shards_online.py`, `shared_look.py`, `shared_look_one_phone.py` | Shogun ownership, shards and menus, and Night eyes in raids with bots, online and on one phone |
| `python3 tools/film_shogun_strike.py open,fort,dragon,krampus`, `film_shogun_moves.py` | His strike and other moves, frame by frame |
| `python3 tools/film_shogun_match.py "power" out.mp4 390 780 3` | A smooth film of his strike in a match. `fort` for a rival behind a fort, and `TT=1` in front picks another rival |
| `node tools/sim_shards.js`, `sim_yuki_raids.js`, `sim_raid_damage.js` | Raids needed to unlock Krampus, Yuki against other characters, and damage by kind of player |
| `node tools/check_kingdom_rules.js`, `node tools/sim_story_think.js 0 14 1` | World 2 and King rules case by case, and win rates for any world with a player who thinks ahead |
| `python3 tools/photo_models.py 29,30 out.png`, `photo_kingdom_menus.py` | Any characters side by side with their triangle counts, and the King's menus and World 2's map |
| `node tools/check_heart_rules.js`, `python3 tools/horseman_shards.py` | The Hound, Frost Wisp, Horseman boss and road rules, and his shards from first win to unlock against the local database |
| `python3 tools/film_foes.py`, `photo_stage.py` | Films any creatures frame by frame (`ST=14` picks the stage), and photographs a stage at four screen sizes |
| `node db/check_accounts.mjs` | The account database on a local copy: names, passwords, fake data, limits (needs `npm i @electric-sql/pglite`) |
| `python3 tools/accounts_in_game.py` | Sign up, log in, save, no connection, guest and invite links, in the game |
| `python3 tools/shards_in_game.py`, `online_krampus_ownership.py` | Shard drops, the unlock, bad luck protection, and that nobody can fake having Krampus online |
| `python3 tools/online_character_select.py` | Three people choosing characters in one room: taken ones, taps at the same time, swaps, rematches |
| `python3 tools/raid_team_menus.py` | Every way to fill a raid: solo, one phone, online, a 6th person, switching modes |
| `python3 tools/full_raid.py dragon 1 4 0` | A whole raid: boss, difficulty 0 to 2, unused number, character. Reports errors, announcer overlaps and sounds |
| `python3 tools/online_*.py` | Three devices in one room, including dropouts. Checks that everyone sees the same result |
| `python3 tools/film_*.py`, `photo_*.py` | Pictures of attacks, wings, Krampus and the menu |

`tools/patch.py` makes safe edits. The source lines are very long, and it refuses to write anything unless each old piece of text is found exactly the expected number of times.

**Never tested:** real phones, and how anything sounds to a person. Ask the owner.

## Traps to avoid

- **A shard's reveal must not compare shard counts.** Two saves can answer in either order, so the count may already include the new shard. Trust `rolled` and `drop` from `sb_save`.
- **Event names are shared.** Every `e:` name in the engine is one namespace, in `play` and `reveal` too. `charge` (Mjolnir) and `crack` (Frostfang) were taken, so the Horseman uses `ride` and `pcrack`.
- The woods have fog. It follows the camera (`woodsStep`), because a fixed fog hid everything on small screens where the camera sits further back.

- **`n` in the boss plans is the number of players still alive.** Use `m.players.length` for the team size. Getting this wrong made both bosses go easy on the last survivor.
- Test players must not see hidden targets on Normal and Nightmare, or groups look stronger than they are.
- Bots of a different skill change raid difficulty completely. Chill bots once dropped a Normal raid from 49% to 9%.
- `build.py` has to include the `s/` folder, or the dragon is silent.
- The boss has `char` 8 or 10 too. Check `p.boss` before giving something to "Krampus".
- A slot number added to `POWERS` needs an icon, a voice line, a model, and a place in `FREE` or `ORDER`.
- Anything in a match message must survive being turned into JSON and back.
- `.x`, `.gold`, `.big` and other short CSS names are already used. Check before reusing one.
- A slow computer makes the 3D tests look frozen. Check with drawing turned off before assuming there's a bug.
- Screens to check after any menu change: 390x780, 375x600 and 844x390.

- **Scenery has to be cheap.** The first deep woods drew a million triangles. `bake` in `deep.js` draws every copy of a shape in one go, and `lowC`/`midC` are low detail capsules. Aim for the numbers Strawjack's stage has (about 700,000, `tools/photo_story_weight.py`).
- **Bosses and players are the same kind of object in `world.js`, so a new field name can clash.** The Horseman's pumpkin was first called `a.pk`, which bosses already use for winding up. It froze the animation in every raid. It's `a.pum` now. The rename then hit a boss line by mistake and hid Krampus's boulder in entry 35, so check every place a find and replace touches. Search for a name before using it, and run `full_raid.py` for both bosses after any change to `step`.
- **Bots don't show how strong a power is if they rarely use it.** Also run `node tools/sim_person.js`, where a person uses the power every chance they get. That's how Mjolnir's first version slipped through.
- `build.py` can put several files at one marker (`IN`). They share one scope, so don't reuse a name between `woods.js` and `rider.js`.
- **The King's Impale** (`crown.js`): `impale` plays the full scene (`impaleFilm`, about 9 seconds) on his first Impale of a match (`a.leapt`), then only the quick lunge. The owner chose a low lunge forward (not up and down), trident held flat, and "KNEEL!" yelled as they're slammed down. The yell only comes on a hit that lands on a player: not when it's blocked, and not on raid bosses. `lance()` keeps the shaft in his fist and level. The scene hides the whole village (`vilO`), films from the trident's side, and tells the screen through `kingcut` (open, kneel, dash, close). The boss King in Adventure uses the plain lunge.
- **Kneeling is a simple crouch** with the head down (`a.bow`, applied at the end of `step` in `world.js`, turned on and off by `kneel` in `crown.js`). The owner tried a full bow for the characters and turned it down: only the badge by the lives (`IC.knee`) shows the deep bow, from a picture he sent.
- **Human Shield** (the owner asked for something unique; Dec 27): from the moment Impale lands, that rival takes the next hit meant for the King (`p.subj`, `spare` in the engine, event `shield`, `shieldFx`). One hit, until it's used or they're buried. Their own hits still land on him, and if they're in a fort it just stops there. A passed-on hit brings nothing else (no freeze, bleed or stolen snowballs). Not in 1v1, raids or Adventure. It must start in the same round as the Impale: starting a round later gave no gain at all (40% with 4 players). Tested and turned down: healing on a hit 75% with 4 players, Impale back on a knockout 53%, can't be hit while lunging 55%; a stronger kneel, stealing snowballs, storing 2 and making them throw for him did nothing.
- **Auras:** every Legendary and Epic has the same simple moving aura on the menu in their own colour (`auras` in `world.js`). A new one needs a line there.
- **His shout** is `s/kneel.mp3`, made by `yell.py` (needs praat-parselmouth): deep, with a real pitch curve, breath and a stone hall. The owner found an octave-down copy and a tapped echo robotic, so don't add those back.
- Cutscenes near the edge of the arena can end up with a tree between the camera and the character. Pick the direction with open snow, as `ride` does.

## What's next

**Waiting on the owner**
- **How do people unlock the Corrupt King?** He's locked with "His shards are still to come". Ideas: a throne room raid (Claude's pick), or a side stage like the Hollow Road.
- Shards and chests (the owner's plan, Dec 27): most characters will be locked, and you open chests to get shards and unlock characters. Not designed yet. Rares are free until then. Lumi and Murray are names Claude picked; he may change them.
- Should Nick stay free? A free legendary means many people will pick the strongest character. Special delivery (open a present) is unused now and could go to a new free character.
- Feedback from playing with friends on real phones: does the roar sound right, does the dragon run smoothly, is 1 in 7 right for surprise Legendaries?

**Ideas to come back to (nothing built)**
- **Hard mode for Adventure** (agreed, for later): opens after beating the woods, so the normal stages stay friendly for new players.
- **Stage 3 with two Ghosts at the end** (63% for a learner, 86% for a careful player). Suggested along with the stage 2 change; the owner hasn't said yes.
- **A raid for Mjolnir's shards**, for example a frost giant. Not designed.
- **A life back for a knockout** was tested and turned down: the first knockout would win 49% of 4-player matches instead of 37%, and the Legendaries gain most.
- **Better announcer voice** (the owner finds Kokoro robotic and flat; keep it for now, he said so Dec 27). Two options: Fish Audio (he already uses it for free in his Jarvis project; takes tags like [excited]; check its terms if the game ever earns money; he runs a script on his own PC so the key never enters a chat or this repo), or Chatterbox (open source, as far as we know free for any use, runs on his home PC). Both games' lines would be redone.
- **Yuki as an Uncommon or Rare** (the owner's idea, for later). He's already the best free character in 1v1 (62%). How to unlock him is undecided.
- **Playable ice dragon as a basic character:** a small, round baby dragon, maybe called Frostbite. Power "Swoop": normal throws miss him that round, then he hits a rival for 1 life (a fort blocks it). A giant or a power knocks him down first. Free for everyone. A legendary Frostfang with a cutscene was also sketched, but the owner said that was too strong for a basic character.
- **Frosty in raids:** he could heal a teammate instead of himself.
- More basic characters: Bristle the hedgehog (hurts attackers), Clover the squirrel (0 to 3 damage), Salem the black cat (a rival misses their next throw), Wally the walrus (forts for himself and a friend), Fox, Woodpecker, Turtle, Magpie, Baker mouse, Sleepy bear cub.
- More legendaries and raids with original heroes: Frost ronin with a shadow shogun raid, Kitsune the spirit fox girl (splits into three), storm fighter, Captain Avalanche, Gadget kid.
- Other additions mentioned earlier: ghost mode, tournament mode.
- **Roblox (all 20 characters play, Dec 27):** everything is in `roblox/`. See the "Roblox version" section below.

## Roblox version

`python3 roblox/build.py` makes `roblox/out/Snowball Royale.rbxlx`, which opens in Roblox Studio (he's signed in as Sunbuzo). His copy is in Documents, "Snowball Royale Roblox". **A private copy is on Roblox (Dec 27, only his account can open it), so he can try it on his phone.** To update it: File > Publish As > Snowball Royale > overwrite. Never make it public without asking him. He said yes to uploading models, pictures and sounds to his account when the fee is 0 Robux.

**Web first, then Roblox** (his rule): new gameplay is settled in the web version, then moved over in batches.

### What's in it
- 20 characters with every power, cutscene, item and passive, on the web game's timing. Presents, sudden death, bots, surprise legends as bots, 15 second picks, Hoot's peek, up to 8 players. The five from raids and Adventure (Krampus, Shogun, Horseman, Mjolnir, King) are locked for everyone except the owner; how to unlock them in Roblox is undecided.
- **Only in Roblox so far:** levels, three goals a day, eight snowball colours unlocked by level (looks only, never strength), a results screen with Play again, "Skip to the end" when only bots are left, arrows that show a new player who to hit, keyboard (1 to 9, arrows, Enter) and controller, and an invite button. Missing a day costs nothing: that's on purpose, it's a game for kids.
- **Power cards play a clip** instead of showing text (his idea, Dec 27: kids won't read). Keep words to about six; the full rules are behind the "i" button.
- **Not there yet:** teams, raids, Adventure, web accounts, a shop.
- **The plan (he agreed Dec 27):** no raids or Adventure in Roblox yet. First 10 to 20 people try it, and we watch whether they press Play again without being asked. If yes: a small looks-only shop, less Christmas, then release. If no: keep the characters and try a game where you run around and throw in real time.

### Code (`roblox/src/`)
| File | What it does |
|---|---|
| `Engine.luau` | The rules. **Generated, never edit it.** `cd roblox/convert && npm i && node convert.js ../../source/src/engine.js ../src/Engine.luau`, then `node parity_all.js` and `node parity_story.js` must say 0 different (they need `luau_runner`, `cargo build --release`). Character keys are shifted by one: `E.POWERS[char + 1]`. In JavaScript 0 and "" mean no, so test values with `T(v)` |
| `Server.server.luau` | Runs the match. Moves stay secret until everyone has picked. The next round starts when every player's screen says "done" (at most 45 s) |
| `Save.luau`, `Goals.luau` | Saved progress (Roblox DataStore; if it can't be read it's never written over), levels, goals, colours |
| `Client.client.luau` | Menu, buttons, names and lives, pop-ups, banners, announcer picks |
| `Clips.luau` | The little shows behind the power cards: for each character a few cases (picture, a few words, moves for three characters). `demo` in the client plays them live with the real rules, cutscenes at double speed (`S.rate`). A new power needs an entry here |
| `Menu.luau`, `UI.luau`, `Icons.luau` | Level strip, goals, colours, results. The shared button and icon style, like the web game: icons first, little text |
| `Show.luau` | Everything that plays after the picks, all powers and cutscenes, ported from world.js, rider.js, storm.js, taiga.js and crown.js |
| `Stage.luau` | The game clock (slow motion, hit stop), tweens, particles, rings, lightning, night sky, camera |
| `Avatar.luau`, `Cast.luau`, `Models.luau` | One character. Pieces from Blender, posed every frame with the web pose numbers. Cast and Models are generated by build.py |
| `Audio.luau`, `Sounds.luau`, `World.luau` | Sounds cut out of a few files, the clearing |

One web unit is 3 studs. Studio turns imported models half way round (`FLIP`).

### Models, pictures, sounds
- `models/export_web.py game.html` takes the characters out of the web game (`web.json`, 100 MB, not in the repo), `cast.py` finishes them in Blender (`pip install bpy`, Python 3.13) into `cast1..4.glb` and one paint picture per player colour. `models.py` makes the clearing. `icons.py` and `fx.py` draw the icon and effect sheets, `models/sheets.py` wraps them so Studio uploads them.
- After importing in Studio, save the place as .rbxlx and run `read_ids.py` on it. Ids are kept in `roblox_ids.json`, `paint_ids.json` (read_ids.py overwrites this one: put it back), `sheet_ids.json`, and `sound/roblox_ids.json`. A changed file needs a new upload and a new id. Keep a mesh under 20,000 triangles.
- `sound/sounds.py`, `sounds2.py`, `sounds3.py` make the effect and announcer files. They read the voice clips from the web project: set `WEB=` to the full path of `source`.

### Testing
- `./game.sh` checks the code and builds the game. `./tour.sh tests/plan1.lua` builds a file that plays scripted rounds, to look at any power (plans 1 to 8; each line is a character and what everybody does). `OUT=folder` says where the copy goes.
- In Studio: F5 plays, Test > Device Simulator is a phone, F7 is a server where you can add two players. Close old windows first: several at once run his laptop out of memory.
- Checked Dec 27 in Studio: every power, items, storm, 8 players, full matches start to finish, a phone screen on its side, somebody joining halfway, and two players in one match. **Not checked:** a real phone, two real people over the internet, saving between visits (it needs a published game), the invite button.
- In Studio, Ctrl+F4 then Ctrl+O reuses the same window; opening on top of an open place makes a new one, and too many are refused.
- After testing, close every Studio window you opened and hand the screen back.
- Worth remembering: easing can reach exactly 1 a frame early, so `tw` only passes 1 on the real last frame. The screen size can be 1x1 when the game loads, so everything is laid out again when it changes.

## History

Newest first. The in-game change log (`LOG` in `ui.js`) has the same entries in more detail.

| # | Date | Change |
|---|---|---|
| 53 | Dec 27 | Roblox: tapping a power plays a short clip of it, for all 20 characters. A private copy is on Roblox for phone testing |
| 52 | Dec 27 | Roblox version: the whole cast with every power, a menu like the web one, levels, daily goals, snowball colours and a results screen. The web game didn't change |
| 51 | Dec 27 | Yuki's Ice hammer stops the rival's move in the same round instead of their next one |
| 50 | Dec 27 | Trophy: a knockout gives the Hunter (gun) or Greg (raging) a snowball |
| 49 | Dec 27 | Human Shield for the Corrupt King, a snowball for each lost life in raids, green Uncommons (Bjorn, Ginger, Sammy), Mjolnir's blue aura |
| 48 | Dec 27 | The Corrupt King's Impale cutscene: a low lunge with the trident, then "KNEEL!" |
| 47 | Dec 27 | World 2, the Fallen Kingdom: 15 stages, 9 creatures and bosses, and the Corrupt King as a locked Legendary |
| 46 | Dec 27 | The Hollow Woods finished: stages 11 to 15, the Hound, the Frost Wisp, the Horseman as a boss, his shards and the Hollow Road |
| 45 | Dec 27 | Greg nerf: a fort fully blocks his raging throws |
| 44 | Dec 27 | Bandage, a move that stops bleeding. Raid bosses don't bleed, and Last Stand's slash does 3 to them instead |
| 43 | Dec 27 | Grudge replaces the Hunter and Greg's old rivalry. The Hunter rests a round between shots |
| 42 | Dec 27 | Hunter buff (half his hits make the rival bleed) and Greg buff (Rage lasts 3 rounds), neither in 1v1. The Hunter shoulders his gun and aims down the sight |
| 41 | Dec 27 | The Taiga crew: the Hunter and Greg (the first Rares, blue, rivals), Lumi the snow lynx and Murray the moose. A group picture in the change log |
| 40 | Dec 26 | The Shogun's Winter's Edge slice is a full scene. "Fort broken" and the lives lost no longer overlap |
| 39 | Dec 26 | Mjolnir nerf: his axe rests 2 rounds after each catch and catching it no longer heals. One strike in 1v1. Fixed the note about Santa on his ability page |
| - | Dec 26 | Mjolnir can be lent to one account. Lent to the owner while his raid isn't built |
| 38 | Dec 26 | Mjolnir, the Storm Ram, a new Legendary with Thunder Throw and Storm Charge. Locked for now, but he can show up as a surprise bot. Adventure stage 2 is harder |
| 37 | Dec 26 | Adventure stages 6 to 10 with the Stump and Old Hollow. Pop-ups one at a time. A big Bleeding sign for the Shogun |
| 36 | Dec 26 | Crow buff: nothing hits it while it circles. Surprise Legendary bots 1 in 7. Midnight Ride shows how many snowballs were stolen. Krampus's boulder is visible again |
| 35 | Dec 26 | Headless Horseman, a new Epic with Midnight Ride and Lose Your Head. Locked for now, but he can show up as a surprise bot |
| 34 | Dec 26 | Display names. The host can move players and bots between teams, plus Shuffle |
| 33 | Dec 26 | Adventure: the Hollow Woods, stages 1 to 5. Hoot buff: his team sees the picks in team battles |
| 32 | Dec 26 | Sammy the leopard seal with Feeding frenzy. Shogun nerf: Last Stand's extra damage isn't doubled on a stunned boss. 1 more health for both Nightmare bosses |
| 31 | Dec 26 | Shogun rework: Last Stand replaces Discipline, and his slash can make rivals bleed |
| 30 | Dec 26 | Bjorn nerf and Ginger nerf: their powers cost 1 snowball in 1v1 |
| 29 | Dec 26 | Santa and Krampus face-off scene, a loud new roar (`kroar.mp3`), one of each Legendary per match, Krampus takes 7 shards, better shard odds, surprise bots 1 in 8 and 1 in 5. Fixed a crash when opening the profile |
| 28 | Dec 26 | Nick becomes Saint Nick, a free Legendary with Sleigh Ride and Christmas Miracle, and Krampus's rival |
| 27 | Dec 26 | Reward card at the end of raids |
| 26 | Dec 26 | Hoot buff: in raids, Night eyes shows the whole team the boss's move and lets everyone change their pick. Nightmare raid bots made slightly weaker to keep the odds at 21 to 22% |
| 25 | Dec 26 | Wandering Shogun, the first Epic, unlocked with shards from Frostfang's raid |
| 24 | Dec 26 | Shards need at least 3 damage to Krampus in the raid |
| 23 | Dec 26 | Shard odds lowered to 15%, 25% and 75%. Change log layout fixed: roomier, grouped by kind, older entries fold up |
| 22 | Dec 26 | Krampus is unlocked with six shards from his raid. The secret code is gone |
| 21 | Dec 26 | Player accounts, saved matches and a profile page |
| 20 | Dec 26 | Character select screen after picking a mode, and one of each character in raids |
| 19 | Dec 26 | Hoot, a great horned snow owl with Night eyes. Raid bots retuned to keep Nightmare near 21 to 22% |
| 18 | Dec 26 | Nightmare raids harder: 1 more health for each boss, smarter bots |
| 17 | Dec 26 | Raids are always a team of 5, one health number per difficulty |
| 16 | Dec 26 | Yuki buff: Deep freeze replaced by Ice hammer (the owner's idea) |
| 15 | Dec 26 | Krampus bot raised from 1 in 10 matches to 1 in 8 |
| - | Dec 26 | This memory doc, the testing tools and an up-to-date build script added to the repo |
| 14 | Dec 26 | Raid bots rewritten and Chill/Sharp removed from raids. Krampus can appear as a bot, 1 in 10 matches |
| 13 | Dec 26 | Krampus nerf, 1v1: no heal, and Payback works once |
| 12 | Dec 26 | Small raid buff. Fixed bosses going easy on the last survivor. New look for Krampus |
| 11 | Dec 26 | Krampus nerf: Naughty list takes 1 life, once, and can be blocked. New passive, Payback |
| 10 | Dec 26 | Krampus raid rebalanced for solo players and big groups |
| 9 | Dec 26 | Frostfang: new wings, recorded roar, new entrance, rebalanced |
| 8 | Dec 26 | Ice dragon raid. Change log added |
| 7 | Dec 25 | Mochi the snow bunny |
| 6 | Dec 25 | Raids box on the menu |
| 5 | Dec 25 | Clear order for everything in a round |
| 4 | Dec 25 | Krampus playable, with a cutscene and scythe |
| 3 | Dec 25 | Krampus raid reworked: hidden targets, poses, more moves |
| 2 | Dec 25 | Powers and the first boss battle |
| 1 | Dec 25 | First version: free for all, teams, online rooms, one phone, bots |
