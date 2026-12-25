# QOL Stats (Tango)

Hover a good and see at once whether your island makes enough of it. No need to open the statistics screen. *[Deutsche Anleitung](README.de.md)*

![What the rows show](docs/1-what-the-rows-show.png)

## What the rows show (per minute, this island only)

- **Gear:** production, current / possible
- **Shop:** consumption, current / possible
- **Balance:** production minus consumption, plus what the ships bring or take away; green for a surplus, red for a shortage (not red while the storage is full)
- **Ship:** what comes in or goes out through trade and shipping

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

- The import value is an average over the last 30 minutes of game time, which the mod keeps track of itself. Very small amounts (below about 0.2 to 0.5 per minute, more for goods with a high turnover) show as 0. Construction costs count as goods going out. While a storage stays almost full, trade can be missed and shows as 0.
- For the first 10 minutes of game time after loading a save, the import value is a rough figure in whole numbers, and "–" if the storage is almost full.
- Boosts that change what residences consume, and extra goods from boosts, are not part of production and consumption. They show up in the ship row instead.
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
```

The calculation is in [src/calc.lua](src/calc.lua), the record behind the import value in [src/trade.lua](src/trade.lua). The files in `mod` are generated from both.

## See also

[Live Stats Dashboard](https://github.com/Tangos-Mods/Live-Stats-Dashboard) shows the goods of your island on your second monitor.

## Licence

[GPL-3.0](LICENSE), copyright (c) 2026 Pankraz01 (Tango). You may use, change and share it. Whoever shares it, changed or not, has to do so under the same licence and make the source code available.

This is a fan project, not made, supported or endorsed by Ubisoft. Anno and its pictures, including those in the screenshots, belong to Ubisoft and are not covered by this licence.
