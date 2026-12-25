# QOL Stats (Tango)

Fahre mit der Maus über eine Ware und sieh sofort, ob deine Insel genug davon herstellt. Die Statistik muss dafür nicht offen sein. *[English](README.md)*

![Was die Zeilen zeigen](docs/1-what-the-rows-show.png)

## Was die Zeilen zeigen (pro Minute, nur für diese Insel)

- **Zahnrad:** Produktion, aktuell / möglich
- **Laden:** Verbrauch, aktuell / möglich
- **Bilanz:** Produktion minus Verbrauch, dazu was Schiffe bringen oder mitnehmen; grün bei Überschuss, rot bei Mangel (nicht rot, solange das Lager voll ist)
- **Schiff:** was über Handel und Schiffe dazukommt oder abgeht

„Möglich“ heißt: Alle Betriebe laufen mit voller Leistung. Pausierte Betriebe und Betriebe ohne Arbeiter zählen hier mit. Fehlende Bäume oder Felder senken den Wert.

## Wo du sie findest

- Produkt und Rohstoffe im Fenster eines Betriebs
- Bedürfnisse im Fenster eines Wohnhauses
- Waren im Kontor und im Lagerhaus
- Warentransfer zwischen Schiff und Insel (auf der Seite der Insel)
- Betriebe im Baumenü

![Kontor](docs/2-trading-post.png)

![Wohnhaus](docs/3-residence.png)

![Produktionsbetrieb](docs/4-production-building.png)

![Baumenü](docs/5-construction-menu.png)

![Warentransfer](docs/6-goods-transfer.png)

## Gut zu wissen

- Der Importwert ist ein Schnitt über die letzten 30 Spielminuten, den die Mod selbst mitschreibt. Sehr kleine Mengen (unter etwa 0,2 bis 0,5 pro Minute, bei großem Umsatz auch mehr) erscheinen als 0. Baukosten zählen als Abgang. Bleibt ein Lager fast voll, kann Handel übersehen werden und als 0 erscheinen.
- In den ersten 10 Spielminuten nach dem Laden ist der Importwert nur grob in ganzen Zahlen, bei fast vollem Lager steht „–“.
- Boni, die den Verbrauch der Wohnhäuser ändern, und Zusatzwaren aus Boni fehlen bei Produktion und Verbrauch. Sie erscheinen stattdessen in der Zeile mit dem Schiff.
- In der Pause bleiben die Zahlen stehen, bis das Spiel weiterläuft.
- Die Mod liest nur Werte aus und ändert nichts am Spielablauf.

## Mehrspieler

Anno 117 verlangt, dass alle Spieler dieselben Mods in derselben Version nutzen. Es reicht also nicht, wenn nur einer die Mod hat. Im Mehrspieler ist sie noch nicht getestet.

## Installation

Hol dir die Mod von [mod.io](https://mod.io/g/anno-117-pax-romana/m/qol-stats-tango) und starte das Spiel danach neu. Von Hand: Kopiere den Ordner `mod/qol-stats-tango` aus diesem Projekt nach `Dokumente\Anno 117 - Pax Romana\mods`.

## Siehe auch

[Live Stats Dashboard](https://github.com/Tangos-Mods/Live-Stats-Dashboard) zeigt die Waren deiner Insel auf dem zweiten Monitor.

## Lizenz

[GPL-3.0](LICENSE), Copyright (c) 2026 Pankraz01 (Tango). Du darfst die Mod nutzen, ändern und weitergeben. Wer sie weitergibt, ob geändert oder nicht, muss das unter derselben Lizenz tun und den Quellcode zugänglich machen.

Das ist ein Fanprojekt, nicht von Ubisoft hergestellt, unterstützt oder empfohlen. Anno und die Bilder daraus, auch in den Screenshots, gehören Ubisoft und fallen nicht unter diese Lizenz.
