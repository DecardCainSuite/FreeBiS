# FreeBiS — CurseForge

## Fields

- **Project name:** FreeBiS
- **Summary:** Your best items for each spec and slot, the dungeons with the most upgrades left, and the gain in EP on every item. Imports sets and weights from WoWSims.
- **Main category:** Bags & Inventory
- **Extra categories:** Tooltip, Boss Encounters (if the site offers them)
- **Logo:** `images/FreeBiS-logo-1024.png` (the 400 px version is there if needed)

## Gallery (title — description)

1. `images/fbis_1.png` — **FreeBiS** — The best items for your spec, and what each one is worth to you.
2. `images/fbis_2.png` — **Where to go next** — Dungeons in order, by the upgrades they still hold for you.
3. `images/fbis_3.png` — **On every item** — The gain for each of your specs, under any item you hover.
4. `images/fbis_4.png` — **Aim for your own list** — Build a set on WoWSims, copy its link, paste it in the game.
5. `images/fbis_5.png` — **At the door** — Enter a dungeon and see what is worth looking for inside.
6. `images/fbis_6.png` — **When it drops** — The gain for each of your specs, right where you roll.
7. `images/fbis_7.png` — **Is it really their BiS?** — Hold Alt on any item, even one linked in chat.
8. `images/fbis_8.png` — **All nine classes** — Look at the ranking of any class. Your own picks do not move.
9. `images/fbis_9.png` — **Your own weights** — Base weights are included. Better ones are two copies away.

The pictures are drawn outside the game by running the addon's own code, with the game's icons and a made-up character: see `curseforge/shots/README.md`.

---

## Description (paste into the Markdown editor)

# FreeBiS

FreeBiS answers two questions: **what are the best items for my spec**, and **which dungeon should I run next**. Everything is ranked with EP (stat weights), and every gain is a percentage of the EP of the gear you wear.

## Gear

- Your **top 3 for each slot**, for each spec of your class, with or without raids.
- **Pre-raid BiS** and **Raid BiS**: the whole sets that WoWSims Forever publishes for your spec, with their enchants and the rank of each item by EP.
- Click 1, 2 or 3 on any item to make your own choice. Tick what you already have.
- Choose what counts in the top 3: raids, dungeons, quests, crafting, vendors, PvP, open world.

## Dungeons

- Dungeons in order, by the number of upgrades left or by their total gain.
- Each boss with its items, then what comes from quests, crafting, vendors and PvP.
- For the dungeon set pieces you can hand in, the gain of the better piece is shown too.

## Your own list from WoWSims

- Build a set on [WoWSims Forever](https://www.wowsims.com/forever/), then **Export > Link** (or JSON) and copy it.
- In the addon: Gear, **My list**, click the box and press Ctrl+V.
- Its items get a small target, and dungeons, tooltips and rolls follow your list. Your top 3 and your weights stay as they are.

## Where you need it

- **Item tooltips**: the gain for each of your specs, and the item's place in your top 3.
- **Entering a dungeon**: a small window with what is worth looking for inside.
- **Rolling**: the gain for each spec under the item, in the game's roll windows or in those of Free Chat.
- **Hold Alt** on any item, even one linked in chat: its rank for every class and spec. Handy when someone says "that's my BiS".

## EP weights

- Base weights for **37 builds of all nine classes**. They work as soon as you log in.
- For weights that fit your gear: copy the link the addon makes, let WoWSims calculate, paste the result back.

Each part can be turned off.

## Commands

- `/fbis` opens the window, `/fbis options` the settings
- `/fbis test` shows examples of the dungeon and roll windows, to place them
- `/fbis diag` prints what the game answers, to join to a bug report

## Free Hub

FreeBiS works on its own. With **Free Hub** installed, its options and profiles open inside the hub next to the other Free addons.

## Good to know

- Built for WoW Forever. Reports are welcome in the comments.
- For damage specs, procs, use effects and weapon speed are counted, as measured with the WoWSims simulator. What it does not measure, and set bonuses, is named on the item, so you can rank it by hand.
- A set of the site and the top 3 can differ: the site builds a set as a whole, the top 3 scores one item at a time.
- WoWSims has no set yet for Restoration shamans and druids, Holy and Discipline priests, and a few others. The addon says so.
- Healers' weights are rough, and marked as such.
- Green items with random stats and items without a known source are left out of the rankings. Your own list keeps them.
- Your data stays on your computer. Nothing is sent: you copy and paste the links yourself.

## Credits

- Items, sources, talents, base weights and simulator: [WoWSims Forever](https://github.com/wowsims/forever) (MIT licence). Simulator: <https://www.wowsims.com/forever/>
- Base weights of the restoration shaman and druid: [SixtySim (sixtysim.com)](https://sixtysim.com)
- Kill counts of dungeon bosses: [Efficient Games](https://efficient.games) ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/))
