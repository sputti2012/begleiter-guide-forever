# Begleiter-Guide für WoW Forever

**0.4.0 · Deutsch · Allianz, Stufe 1–60 · Munitionshändler-Suche und Lernmeldung offline geprüft, Live-Test steht aus**

Die Oberfläche verwendet ein eigenes dunkles Braun-Gold-Design mit aktiven Tabs, abgerundeten Karten und skalierbarer Sans-Serif-Schrift. Die Spiel-Oberflächen anderer Addons bleiben unverändert.

Ein kleines, eigenständiges Jäger-Addon für die Fragen: Welches meiner Tiere passt zum Leveln? Wo lerne ich die nächste Fähigkeit? Wo kann ich Munition kaufen? DaylightUI ist nicht erforderlich.

![Designentwurf mit Beispieldaten](docs/vorschau.png)

## Installieren

1. [Installations-ZIP](download/Begleiter-Guide.zip) entpacken und den enthaltenen Ordner `BegleiterGuide` direkt nach `Interface/AddOns` der **WoW-Forever**-Installation kopieren.
2. In der Charakterauswahl aktivieren. Mit einem Jäger öffnet das Begleiter-Symbol an der Minimap oder im Sammler das Fenster.
3. Bei neuen Versionen mit zusätzlichen Dateien das Spiel vollständig beenden und neu starten. **Optionen → AddOns → Begleiter-Guide** (oder `/begleiter` bzw. `/bgopt` im Chat): Vorschau, Minimap, Größen getrennt von 85–140 %, Fensterposition sperren oder zentrieren. Die Einstellungen und manuelle Notizen bleiben auf dem Gerät pro Charakter gespeichert.

**Fenstergröße:** Ziehe den kleinen Griff unten rechts. Das Fenster skaliert im gleichen Seitenverhältnis und speichert die Größe. Die Schriftgröße änderst du separat im Menü. Der Griff funktioniert auch bei gesperrter Fensterposition.

**Minimap:** Das goldene Pfotensymbol sowie die Pfoten-, Buch- und Munitionsmarker auf der Weltkarte sind eigene Grafiken.  Standardmäßig sitzt der Knopf separat am Kartenrand, wo OneForAll ihn nicht einsammelt. Außerhalb des Kampfs lässt er sich mit gedrückter linker Maustaste am Kartenrand verschieben. Im Addon-Menü kannst du ihn ausblenden oder mit **Minimap-Knopf in OneForAll anzeigen** den Sammler-Modus wählen. Wenn die optionalen Bibliotheken dafür nicht verfügbar sind, bleibt der eigene Knopf sichtbar.

**DaylightUI und OneForAll gleichzeitig:** Beide Addons können Minimap-Symbole sammeln. Fehlt das Begleiter-Symbol in der goldenen „1“, öffne `/dui` → **Minikarte und Infos → Minikarte**, deaktiviere **Schublade für Addon-Buttons** (englisch: *Addon button drawer*) und lade mit `/reload` neu. Dadurch übernimmt OneForAll die Symbole wieder; DaylightUI bleibt aktiv. Dieser Weg wurde im Spiel bestätigt. Alternativ kannst du die DaylightUI-Schublade statt OneForAll verwenden. Der Guide ändert die Einstellungen anderer Addons nicht.

## Funktionsumfang

- **Munition kaufen:** Im Reiter **Für dich** öffnet die Schaltfläche oben rechts eine kompakte Ansicht unter **Fundorte**. Ausgerüsteter Bogen bzw. Armbrust → Pfeile; Schusswaffe → Kugeln. Bei unbekannter Waffe lässt sich die Munitionsart wählen. Unter den 78 bekannten Allianz- und neutralen Händlern in 34 Gebieten wird der nächstgelegene mit brauchbarer, gewöhnlicher Munition für deine Stufe gesucht. Der Guide nennt dessen beste nutzbare hinterlegte Munition, Koordinaten und, wenn vergleichbar, die Luftlinienentfernung in Yards. Eine niedrigere Munitionsstufe bedeutet nicht die beste Munition insgesamt. **Neu suchen** aktualisiert die Position; **Karte** setzt den eigenen, per Rechtsklick entfernbaren Munitionsmarker. Gebietswechsel werden berücksichtigt, soweit die Spiel-API vergleichbare Weltkoordinaten liefert; andernfalls nur eine lokale Schätzung oder eine entsprechende Meldung. Keine Wegberechnung, keine Gewähr für Händlerbestand, Ruf oder Erreichbarkeit, keine Munitionswarnung, kein Kauf und keine Änderungen am Ausrüstungszustand. Neue Daten und Anzeige sind offline geprüft; der Ingame-Test steht noch aus. Datenquelle und Lizenz siehe unten.

- **Lernmeldung:** Erkennt eine eindeutige neue Tierfähigkeit aus der Systemmeldung des Jägers; bei weiteren Fähigkeiten außerhalb der kuratierten Liste wird sie mit dem aktiven Tierzauberbuch abgeglichen. Die gold-grüne Bildschirmmeldung mit Fähigkeit, Rang und kurzem Spielton erscheint für sieben Sekunden, auch bei geschlossenem Guide und im Kampf. Keine Meldung allein durch Zähmen, Tierwechsel, manuelle Notizen oder bereits bekannte Ränge aus dem Trainingsfenster. In den Addon-Optionen deaktivierbar und mit **Lernmeldung testen** vorführbar. Ton folgt den Spieleinstellungen. Live-Test der echten Lernmeldung steht noch aus.
- **Intelligenter Lernstatus:** Öffne einmal die originale Wildtierausbildung mit deinem aktiven Begleiter. Sichtbare, eindeutig erkannte Ränge werden als vom Jäger gelernt pro Charakter gespeichert; das aktive Tier wird weiterhin separat geprüft. Beim frisch gezähmten Tier wird ein bereits vorhandener Rang deshalb ausdrücklich vom noch offenen Jäger-Lernstand unterschieden. Eindeutige Lernmeldungen des Spiels mit Rang oder geprüfter Zauber-ID werden ebenfalls erkannt. Fehlende oder ausgefilterte Ränge werden nicht als ungelernte Ränge ausgegeben. Kein automatischer Trainingskauf, kein Ändern der Filter.
- **Ausbildungspunkte:** Freie Punkte werden aus dem Spielclient gelesen. Nach Öffnen des Tiertrainings werden verfügbare, eindeutig zugeordnete Rangkosten für das aktuelle Tier berücksichtigt, sofern dessen Zähler und Tierbuch lesbar sind. Bei einem Tierwechsel, geändertem Fähigkeitsstand, widersprüchlichen oder nicht mehr lesbaren Trainerdaten werden alte Kosten verworfen. Ein im Spiel nicht verfügbares Training wird nicht allein anhand der Punkte als verfügbar dargestellt.
- **Nächstes Upgrade:** Die Übersicht zeigt die nächste Tierstufe mit einem passenden Fähigkeitsrang, bei Lerntieren ggf. zusätzlich die notwendige Jägerstufe. Neue Fähigkeiten, Punktestand und Lernstatus sind offline geprüft; Teile wurden bereits im Spiel bestätigt.

- Stufe 1–9: Vorbereitung auf die Zähmquest. Ab Stufe 10: Tierwahl und Lernwege bis Stufe 60. Für Zwerge ist Grif Wildheart in Kharanos als Einstieg hinterlegt.
- Liest Jägerlevel, Zone und das aktive Tier, wenn der Client die Daten freigibt. Die kuratierte Liste empfiehlt vor allem Bären und Katzen; für Lernränge sind weitere Tierfamilien enthalten.
- Zeigt für passende Familien Lernwege für Kralle und Beißen sowie Tiertraining für Knurren, Große Ausdauer und Natürliche Rüstung. Sie deckt die ausgewählten Ränge bis Stufe 60 ab, aber nicht alle Tierarten, Fundorte oder Spezialfähigkeiten. Die Ränge richten sich bei einem aktiven Tier nach dessen Stufe. Vorschläge nutzen die aktuelle Zone zuerst; in verwandten Gebieten sind sie keine Garantie für die kürzeste Strecke.
- Unter **Tierfähigkeiten → Tiertraining öffnen** öffnet ein eigener Klick die originale Wildtierausbildung (Zauber 5149), wenn der Jäger sie kennt und ein Tier aktiv ist. Nur außerhalb des Kampfs und nie in der Vorschau. Die Punkte verteilst du selbst. Der Zugriff wurde bereits in Version 0.1.12 im Spiel erfolgreich getestet.
- Trennt vom Tierzauberbuch bestätigte Ränge und persönliche Häkchen. Das Tierbuch zeigt nur das aktive Tier. Ein erkannter niedrigerer Rang wird genannt; unbestätigt heißt nicht, dass der Jäger den Rang nicht kennt. Für Kralle, Knurren und Beißen Rang 3 nutzt der Guide zusätzlich geprüfte Zauber-IDs. Gelernt markieren ist direkt auf der Übersicht und im Fähigkeiten-Reiter verfügbar. Die Häkchen bestätigen **deinen** Lernstand und führen keine Aktion im Spiel aus. Ein Häkchen für einen höheren Rang kann auf der aktuell angezeigten Stufe zurückgesetzt werden.
- Zeigt benannte Fundgebiete und überprüfte Trainerangaben. Unter **Fundorte** öffnen **Robuster Begleiter** und **Alternative** über ihren eigenen **Karte**-Knopf jeweils das Zielgebiet. Der Tiertrainer hat weiterhin einen separaten Kartenknopf. Bei eindeutigem Treffer springt sie ins passende Gebiet; sonst öffnet sie die normale Weltkarte und der Guide nennt das Fundgebiet. Nie im Kampf. Für hinterlegte Positionen gibt es einen eigenen Weltkartenmarker (z. B. für Karrina, Belia und Peria sowie den Start der Zwergen-Zähmquest) oder ein ungefähres Suchgebiet (z. B. Küstenkriecher in Westfall, Wood Lurker in Loch Modan, Green Recluse im Dämmerwald). Alle hinterlegten 46 Tiere haben einen dokumentierten, ungefähren Suchpunkt ([Fundortliste mit Quellen](docs/fundorte.md)); falls die Karte des Clients nicht aufgelöst werden kann, bleibt die Gebietsangabe als Ersatz. Der zuletzt gewählte Marker bleibt auch nach dem Schließen des Guides in der laufenden Spielsitzung erhalten. Mit einem **Rechtsklick direkt auf den Kartenmarker** oder unter **Fundorte → Markierung entfernen** kann er gezielt entfernt werden; ein neu gewähltes Ziel ersetzt ihn. Dieselbe Auflösung gilt für neue Fundorte. Wenn OpenMap aktiv ist, nutzt der Guide dessen öffentliche Koordinaten-API für die zusammenhängende Karte. OpenMap ist optional; die normale Weltkarte wird weiterhin unterstützt. Keine Live-Spawn-Anzeige und kein automatisches Zähmen oder Training.
- Das Vorschaubeispiel mit einem Bären auf Stufe 10 ändert keine persönlichen Häkchen. Das Fenster sendet keine Nachrichten. Es öffnet das Tiertraining nur auf deinen direkten Klick und trainiert niemals selbstständig.

## Tests

`lua TESTS.lua` und `lua TESTS_UI.lua` im Projektordner. Die zweite Datei simuliert die benutzten WoW-Schnittstellen. Live zuerst **BG**, Kartenansicht, einen echten Rang im Tierzauberbuch und das Speichern von Größen und Fensterposition prüfen. Die Anzeige vorhandener Lernränge hängt von den im Client lesbaren Namens- und Rangfeldern ab.

## Hinweise und Datenquellen

- **Munitionshändler:** Ausgewählte Händlerdaten aus [FindingAmmo 1.1.1 von Icekei](https://www.curseforge.com/wow/addons/findingammos/files/10344638), veröffentlicht unter MIT; dort als Datenquelle Wowhead WoW Forever (11.12.2026) genannt. Die Liste wurde auf Allianz/neutrale Verkäufer und gewöhnliche Munition begrenzt. Keine Übernahme der Benutzeroberfläche oder Programmlogik. [MIT-Lizenz und Urheberhinweis](Media/AMMO-DATA-LICENSE.txt). Händlerpositionen und Angebote sind nicht vollständig in unserem Client nachgeprüft.
- Entfernungs- und Gegenstandsschnittstellen: [Forever Map API](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/MapDocumentation.lua), [Forever Item API](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/ItemDocumentation.lua).

Kostenloses, inoffizielles Fanprojekt. Nicht von Blizzard oder DaylightUI entwickelt, unterstützt oder freigegeben. Keine Garantie für Vollständigkeit, richtige Empfehlungen oder künftige Versionskompatibilität. Die gesetzliche Haftung bleibt unberührt.

- [Zähmquest in Kharanos](https://www.wowhead.com/forever/quest=6085/taming-the-beast)
- [Blizzards Forever-Klassenübersicht](https://worldofwarcraft.blizzard.com/en-us/news/24301515) und [Addon-Richtlinien](https://eu.forums.blizzard.com/de/wow/t/richtlinien-f%C3%BCr-die-entwicklung-von-addons-f%C3%BCr-die-benutzeroberfl%C3%A4che-von-wow/32618)
- [Forever-Fähigkeitsquellen bei Petopia](https://www.wow-petopia.com/forever/abilities.php), ausgewählte Gegenprüfungen in der [Forever-Datenbank](https://www.wowhead.com/forever/de/npc=822/junger-waldbär), [Trainerliste bei Warcraft Tavern](https://www.warcrafttavern.com/forever/guides/class-trainers/)
- [Kralle-Ränge](https://www.foreverdb.app/en/forever/spells/3009/claw) und [Knurren-Ränge](https://www.foreverdb.app/en/forever/spells/2649/growl), [Küstenkriecher in Westfall](https://www.wowhead.com/forever/de/npc=1216/küstenkriecher)
- Kartenreferenzen: [Karrina](https://wowcalc.net/en/forever/map/eastern-kingdoms/stormwind-city?m=npc-5567), [Küstenkriecher](https://guide.wow4ever.se/en/npc/1216), [Wood Lurker](https://www.foreverwiki.net/w/Wood_Lurker/), [Green Recluse](https://guide.wow4ever.se/en/npc/569), [Beißen Rang 3](https://www.wowhead.com/forever/spell=17256/bite)
- [OpenMap-Karten-API](https://github.com/openmap-world/openmap/blob/main/docs/api.md), [Peria in Dun Morogh](https://wowforever.gg/en/atlas/knowledge/npcs/peria-lamenur-n2878/), [Grif und Belia](https://questing.wiki/wow-forever/quests/6086/)
- [Blizzards Forever-Weltkarte](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_WorldMap/Blizzard_WorldMap.lua) und [Dokumentation des Forever-Zauberbuchs](https://github.com/Gethe/wow-ui-source/blob/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/SpellBookDocumentation.lua)

## Schrift und UI-Grafiken

Die enthaltenen GuideSans-Schriften sind abgeleitete, reduzierte DejaVu Sans-Schriften. Die Lizenz und Urheberhinweise liegen in [Media/FONT-LICENSE.txt](Media/FONT-LICENSE.txt). Eigene Pfoten- und Rundgrafiken dienen ausschließlich der Addon-Oberfläche.

## Paket erstellen

`python3 build_zip.py` erstellt das Installations-ZIP aus den Quelldateien im Repository-Hauptordner. CurseForge verpackt denselben Dateiinhalt über `.pkgmeta`; der Addon-Ordner im Spiel bleibt unverändert.
