# QOL Stats (Tango)

Fahre mit der Maus über eine Ware und sieh sofort, ob deine Insel genug davon herstellt. Die Statistik muss dafür nicht offen sein. *[English](README.md)*

![Was die Zeilen zeigen](docs/1-what-the-rows-show.png)

## Was die Zeilen zeigen (pro Minute, nur für diese Insel)

- **Zahnrad:** Produktion, aktuell / möglich
- **Laden:** Verbrauch, aktuell / möglich
- **Bilanz:** Produktion minus Verbrauch, dazu was Schiffe bringen oder mitnehmen; grün bei Überschuss, rot bei Mangel (nicht rot, solange das Lager voll ist)
- **Schiff:** was über Handel und Schiffe dazukommt oder abgeht
- **Verkauf und Bau** (Zeile mit Münze und Bausymbol): links was an andere verkauft wurde (was aus dem Lager geht, ohne dass ein eigenes Schiff es an Bord nimmt), rechts was in neue Gebäude ging, beides als Menge in t aus den letzten 30 Spielminuten

Wo das Spiel selbst keinen Bestand nennt (Bedürfnisse im Wohnhaus, Baumenü, Warentransfer), steht im Tooltip zusätzlich eine Zeile mit dem Bestand der Insel.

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

- Der Importwert ist ein Schnitt über die letzten 30 Spielminuten, den die Mod selbst mitschreibt. Gezählt wird nur, was auf einen Schlag kommt oder geht: mehr als 2 t plus das, was die Betriebe der Insel in etwa einer halben Minute herstellen und verbrauchen. Kleinere Ladungen erscheinen nicht. Eine einmalige Ladung wirkt 30 Minuten lang nach (42 t abgeholt = -1,4 pro Minute). Bleibt ein Lager fast voll, kann Handel übersehen werden und als 0 erscheinen.
- Baukosten und Verkäufe zählen weder beim Schiff noch in der Bilanz. Als Baukosten gilt ein Abgang bis zur Höhe der Kosten neu erschienener Gebäude. Als Verkauf gilt alles andere, was kein eigenes Schiff an Bord nimmt, also auch was in Schiffe, Einheiten oder Aufgaben geht.
- In den ersten 10 Spielminuten nach dem Laden ist noch kein Importwert bekannt, dort steht „–“.
- Waren, Betriebe und Wohnhäuser anderer Mods sind dabei. Die Mod liest sie beim Spielstart aus dem Spiel und braucht deshalb kein Update, wenn sich die andere Mod ändert. Starte das Spiel neu, wenn du andere Mods ein- oder ausgeschaltet hast.
- Boni, die den Verbrauch der Wohnhäuser ändern, und Zusatzwaren aus Boni fehlen bei Produktion und Verbrauch.
- In der Pause bleiben die Zahlen stehen, bis das Spiel weiterläuft.
- Die Mod liest nur Werte aus und ändert nichts am Spielablauf.

## Mehrspieler

Anno 117 verlangt, dass alle Spieler dieselben Mods in derselben Version nutzen. Es reicht also nicht, wenn nur einer die Mod hat. Im Mehrspieler ist sie noch nicht getestet.

## Installation

Hol dir die Mod von [mod.io](https://mod.io/g/anno-117-pax-romana/m/qol-stats-tango) und starte das Spiel danach neu. Von Hand: Kopiere den Ordner `mod/qol-stats-tango` aus diesem Projekt nach `Dokumente\Anno 117 - Pax Romana\mods`.

## Siehe auch

[Live Stats Dashboard](https://github.com/Tangos-Mods/Live-Stats-Dashboard) zeigt die Waren deiner Insel auf dem zweiten Monitor.

## Lizenz

[GPL-3.0](LICENSE), Copyright (c) 2026 Pankraz01 (Tango_CGN). Du darfst die Mod nutzen, ändern und weitergeben. Wer sie weitergibt, ob geändert oder nicht, muss das unter derselben Lizenz tun und den Quellcode zugänglich machen.

Das ist ein Fanprojekt, nicht von Ubisoft hergestellt, unterstützt oder empfohlen. Anno und die Bilder daraus, auch in den Screenshots, gehören Ubisoft und fallen nicht unter diese Lizenz.
