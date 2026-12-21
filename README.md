# Begleiter-Guide für WoW Forever

**0.1.6-alpha · Deutsch · Allianz, Stufe 1–60 · Minimap-Anbindung offline geprüft**

Ein kleines, eigenständiges Jäger-Addon für die Fragen: Welches meiner Tiere passt zum Leveln? Wo lerne ich die nächste Fähigkeit? DaylightUI ist nicht erforderlich.

![Designentwurf mit Beispieldaten](docs/vorschau.png)

## Installieren

1. [Installations-ZIP](download/Begleiter-Guide.zip) entpacken und den enthaltenen Ordner `BegleiterGuide` direkt nach `Interface/AddOns` der **WoW-Forever**-Installation kopieren.
2. In der Charakterauswahl aktivieren. Mit einem Jäger öffnet das Begleiter-Symbol an der Minimap oder im Sammler das Fenster.
3. **Optionen → AddOns → Begleiter-Guide**: Vorschau, Minimap, Größen getrennt von 85–140 %, Fensterposition sperren oder zentrieren. Die Einstellungen und manuelle Notizen bleiben auf dem Gerät pro Charakter gespeichert.

**Fenstergröße:** Ziehe den kleinen Griff unten rechts. Das Fenster skaliert im gleichen Seitenverhältnis und speichert die Größe. Die Schriftgröße änderst du separat im Menü. Der Griff funktioniert auch bei gesperrter Fensterposition.

**Minimap:** Wenn LibDataBroker und LibDBIcon bereits durch ein anderes Addon verfügbar sind, registriert der Begleiter-Guide seinen Knopf dort. Sonst nutzt er seinen eigenen verschiebbaren **BG**-Knopf. Eine zusätzliche Installation ist nicht erforderlich. [OneForAll](https://github.com/BenYtt/wow-forever-addons/blob/main/OneForAll/README.txt) kann ihn bei aktivem Minimap-Sammler in die Leiste hinter der goldenen **1** aufnehmen. Wenn der Knopf direkt an der Minimap steht, kannst du ihn mit gedrückter linker Maustaste am Kartenrand verschieben. Die Position bleibt pro Charakter gespeichert. Im Sammler übernimmt OneForAll die Position.

## Was diese Alpha kann

- Stufe 1–9: Vorbereitung auf die Zähmquest. Ab Stufe 10: Tierwahl und Lernwege bis Stufe 60. Für Zwerge ist Grif Wildheart in Kharanos als Einstieg hinterlegt.
- Liest Jägerlevel, Zone und das aktive Tier, wenn der Client die Daten freigibt. Die kuratierte Liste empfiehlt vor allem Bären und Katzen; für Lernränge sind weitere Tierfamilien enthalten.
- Zeigt für passende Familien Lernwege für Kralle und Beißen sowie Tiertraining für Knurren, Große Ausdauer und Natürliche Rüstung. Sie deckt die ausgewählten Ränge bis Stufe 60 ab, aber nicht alle Tierarten, Fundorte oder Spezialfähigkeiten. Die Ränge richten sich bei einem aktiven Tier nach dessen Stufe. Vorschläge nutzen die aktuelle Zone zuerst; in verwandten Gebieten sind sie keine Garantie für die kürzeste Strecke.
- Trennt vom Tierzauberbuch bestätigte Ränge und persönliche Häkchen. Nicht verlässlich erkannte Ränge erscheinen als unbekannt. Für Kralle und Knurren nutzt die Alpha zusätzlich geprüfte Zauber-IDs. Gelernt markieren ist direkt auf der Übersicht und im Fähigkeiten-Reiter verfügbar. Die Häkchen bestätigen **deinen** Lernstand und führen keine Aktion im Spiel aus. Ein Häkchen für einen höheren Rang kann auf der aktuell angezeigten Stufe zurückgesetzt werden.
- Zeigt benannte Fundgebiete und überprüfte Trainerangaben. Der Fundort-Knopf öffnet die WoW-Weltkarte direkt. Bei eindeutigem Treffer springt sie ins passende Gebiet; sonst öffnet sie die normale Weltkarte und der Guide nennt das Fundgebiet. Nie im Kampf. Es gibt keine Live-Spawn-Anzeige, exakten Spawn-Pins, automatisches Zähmen oder automatisches Training.
- Das Vorschaubeispiel mit einem Bären auf Stufe 10 ändert keine persönlichen Häkchen. Das Fenster sendet keine Nachrichten und führt keine Spielaktionen aus.

## Tests

`lua TESTS.lua` und `lua TESTS_UI.lua` im Projektordner. Die zweite Datei simuliert die benutzten WoW-Schnittstellen. Live zuerst **BG**, Kartenansicht, einen echten Rang im Tierzauberbuch und das Speichern von Größen und Fensterposition prüfen. Die Anzeige vorhandener Lernränge hängt von den im Client lesbaren Namens- und Rangfeldern ab.

## Hinweise und Datenquellen

Kostenloses, inoffizielles Fanprojekt. Nicht von Blizzard oder DaylightUI entwickelt, unterstützt oder freigegeben. Keine Garantie für Vollständigkeit, richtige Empfehlungen oder künftige Versionskompatibilität. Die gesetzliche Haftung bleibt unberührt.

- [Zähmquest in Kharanos](https://www.wowhead.com/forever/quest=6085/taming-the-beast)
- [Blizzards Forever-Klassenübersicht](https://worldofwarcraft.blizzard.com/en-us/news/24301515) und [Addon-Richtlinien](https://eu.forums.blizzard.com/de/wow/t/richtlinien-f%C3%BCr-die-entwicklung-von-addons-f%C3%BCr-die-benutzeroberfl%C3%A4che-von-wow/32618)
- [Forever-Fähigkeitsquellen bei Petopia](https://www.wow-petopia.com/forever/abilities.php), ausgewählte Gegenprüfungen in der [Forever-Datenbank](https://www.wowhead.com/forever/de/npc=822/junger-waldbär), [Trainerliste bei Warcraft Tavern](https://www.warcrafttavern.com/forever/guides/class-trainers/)
- [Kralle-Ränge](https://www.foreverdb.app/en/forever/spells/3009/claw) und [Knurren-Ränge](https://www.foreverdb.app/en/forever/spells/2649/growl), [Küstenkriecher in Westfall](https://www.wowhead.com/forever/de/npc=1216/küstenkriecher)
- [Blizzards Forever-Weltkarte](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_WorldMap/Blizzard_WorldMap.lua) und [Dokumentation des Forever-Zauberbuchs](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/SpellBookDocumentation.lua)
