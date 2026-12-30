<p align="center"><img src="curseforge/images/FreeBiS-logo-400.png" width="120" alt="FreeBiS logo"></p>
<h1 align="center">FreeBiS</h1>
<p align="center">Your best items for each spec and slot, the dungeons with the most upgrades left, and the gain in EP on every item. Imports sets and weights from WoWSims.</p>
<p align="center">version <b>0.5.1</b> · WoW Forever (1.60.1) · <code>/fbis</code></p>

![FreeBiS](curseforge/images/fbis_1.png)

## Screenshots

<table>
<tr>
<td width="50%" valign="top"><img src="curseforge/images/fbis_2.png" alt="Where to go next"><br><b>Where to go next</b><br><sub>Dungeons in order, by the upgrades they still hold for you.</sub></td>
<td width="50%" valign="top"><img src="curseforge/images/fbis_3.png" alt="On every item"><br><b>On every item</b><br><sub>The gain for each of your specs, under any item you hover.</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="curseforge/images/fbis_4.png" alt="Aim for your own list"><br><b>Aim for your own list</b><br><sub>Build a set on WoWSims, copy its link, paste it in the game.</sub></td>
<td width="50%" valign="top"><img src="curseforge/images/fbis_5.png" alt="At the door"><br><b>At the door</b><br><sub>Enter a dungeon and see what is worth looking for inside.</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="curseforge/images/fbis_6.png" alt="When it drops"><br><b>When it drops</b><br><sub>The gain for each of your specs, right where you roll.</sub></td>
<td width="50%" valign="top"><img src="curseforge/images/fbis_7.png" alt="Is it really their BiS?"><br><b>Is it really their BiS?</b><br><sub>Hold Alt on any item, even one linked in chat.</sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="curseforge/images/fbis_8.png" alt="All nine classes"><br><b>All nine classes</b><br><sub>Look at the ranking of any class. Your own picks do not move.</sub></td>
<td width="50%" valign="top"><img src="curseforge/images/fbis_9.png" alt="Your own weights"><br><b>Your own weights</b><br><sub>Base weights are included. Better ones are two copies away.</sub></td>
</tr>
</table>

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

## For developers

- `python3 -I tests/run_tests.py` plays the whole addon in a stand-in for the game (needs `pip install lupa`)
- `python3 tools/build_data.py <wowsims/forever clone>` writes `ItemData.lua`, `TalentData.lua` and `tests/names.lua`
- `curseforge/shots/README.md` says how to draw the pictures again
- To add a build: an `ns.AddBuild{...}` block in a data file listed in the `.toc`
