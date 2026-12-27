# QOL Stats (Tango)

Hover a good and see at once whether your island makes enough of it. No need to open the statistics screen. *[Deutsche Anleitung](README.de.md)*

![What the rows show](docs/1-what-the-rows-show.png)

## What the rows show (per minute, this island only)

- **Gear:** production, current / possible
- **Shop:** consumption, current / possible
- **Balance:** production minus consumption, plus what the ships bring or take away; green for a surplus, red for a shortage (not red while the storage is full)
- **Ship:** what comes in or goes out through trade and shipping
- **Sales and construction** (row with the coin and the construction icon): on the left what was sold to others (what leaves the storage without an own ship taking it on board), on the right what went into new buildings, both as tons within the last 30 minutes of game time

Where the game itself does not say how much is in stock (needs in a residence, construction menu, goods transfer), the tooltip also has a line with the island's stock of the good.

"Possible" means every building runs at full output. Paused buildings and buildings without workers count here too. Missing trees or fields lower it.

## Where to find it

- Product and raw materials in a production building's window
- Needs in a residence's window
- Goods in the trading post and warehouses
- Goods transfer between a ship and an island (on the island's side)
- Production buildings in the construction menu

![Trading post](docs/2-trading-post.png)

![Residence](docs/3-residence.png)

![Production building](docs/4-production-building.png)

![Construction menu](docs/5-construction-menu.png)

![Goods transfer](docs/6-goods-transfer.png)

## Good to know

- The import value is an average over the last 30 minutes of game time, which the mod keeps track of itself. Only what arrives or leaves at once is counted: more than 2 t plus what the island's buildings make and use in about half a minute. Smaller loads do not show up. A single load counts for 30 minutes (42 t picked up = -1.4 per minute). While a storage stays almost full, trade can be missed and shows as 0.
- Construction costs and sales count neither as ship traffic nor in the balance. Construction is what leaves up to the costs of newly placed buildings. A sale is anything else that no own ship takes on board, so it also includes what goes into ships, units or quests.
- For the first 10 minutes of game time after loading a save, no import value is known yet and it shows "–".
- Goods, workshops and residences of other mods are included. The mod reads them from the game when it starts, so it needs no update when the other mod changes. Restart the game after switching other mods on or off.
- Boosts that change what residences consume, and extra goods from boosts, are not part of production and consumption.
- While the game is paused, the numbers do not update.
- The mod only reads values and does not change gameplay.

## Multiplayer

Anno 117 requires all players to use the same mods in the same version, so it is not enough if only one player has it. Not yet tested in multiplayer.

## Installation

Get the mod from [mod.io](https://mod.io/g/anno-117-pax-romana/m/qol-stats-tango), then restart the game. By hand: copy the folder `mod/qol-stats-tango` of this repository into `Documents\Anno 117 - Pax Romana\mods`.

## Build it yourself

```
python src/build.py <assets.xml>      # the game's assets.xml, taken from its .rda archives
python src/test_calc.py               # checks the results against a mock of the game, needs a lua51.dll
python src/test_patch.py <assets.xml> # checks what the patch collects, also from a made-up other mod
```

The calculation is in [src/calc.lua](src/calc.lua), the record behind the import value in [src/trade.lua](src/trade.lua). The files in `mod` are generated from both.

## See also

[Live Stats Dashboard](https://github.com/Tangos-Mods/Live-Stats-Dashboard) shows the goods of your island on your second monitor.

## Licence

[GPL-3.0](LICENSE), copyright (c) 2026 Pankraz01 (Tango_CGN). You may use, change and share it. Whoever shares it, changed or not, has to do so under the same licence and make the source code available.

This is a fan project, not made, supported or endorsed by Ubisoft. Anno and its pictures, including those in the screenshots, belong to Ubisoft and are not covered by this licence.
