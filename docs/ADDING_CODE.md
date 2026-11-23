# Nieuwe code toevoegen

Deze afspraken zijn bedoeld om te vermijden dat alle functionaliteit in `main.s` terechtkomt en dat teamleden dezelfde routine op verschillende plaatsen implementeren.

## 1. Kies eerst de juiste plaats

| Soort code/data | Plaats |
|---|---|
| Centrale volgorde van initialisatie en game-loop | `src/main.s` |
| Hardware-reset, vectoren, geheugenreserveringen | `src/setup/` |
| Herbruikbare PPU-operaties | `src/helpers/ppu.s` |
| NMI/VBlank-afhandeling | `src/helpers/nmi-vblank.s` |
| Controlleruitlezing | `src/helpers/controllers.s` |
| Gedeelde hardwareconstanten | `src/helpers/nesLib.s` |
| Palette-, tekst- of andere vaste data | `assets/` of een passende submap |
| Nieuwe gameplaymodule | Maak een logisch bestand onder `src/game/` en include het vanuit `main.s` |

De map `src/game/` bestaat momenteel, maar bevat in de aangeleverde repository nog geen bronbestanden. Gebruik die map voor gameplaymodules zodra die worden toegevoegd.

## 2. Een nieuwe routine maken

Voorbeeld van een nieuwe gameplayroutine in `src/game/player.s`:

```asm
.segment "CODE"

.proc player_update
    ; Lees/update de spelerstatus.
    ; Bewaar tijdelijke waarden in afgesproken RAM-variabelen.
    rts
.endproc
```

Include het bestand in `src/main.s` bij de andere includes:

```asm
.include "game/player.s"
```

Roep de routine vervolgens expliciet aan vanuit de juiste plek:

```asm
jsr player_update
```

Een `.include` voert de routine niet uit. Het zorgt er alleen voor dat de assembler de broncode meeneemt. De `jsr` is de runtime-aanroep.

Let erop dat het pad overeenkomt met de locatie van `main.s` en met de manier waarop jullie assembler de include-paden oplost.

## 3. Variabelen en geheugen

- Reserveer gedeelde 8-bit/16-bit werkvariabelen in de juiste geheugensectie in `configuration.s` (bijvoorbeeld `ZEROPAGE` of `BSS`).
- Zet niet zomaar `.res`-declaraties midden in een routine.
- Geef variabelen betekenisvolle namen en documenteer doel en formaat.
- Spreek af welke routine eigenaar is van een variabele en welke routines ze mogen wijzigen.
- Hou rekening met de beperkte RAM-ruimte van de NES.
- Gebruik `RODATA` voor vaste data die niet tijdens runtime gewijzigd wordt; gebruik RAM voor waarden die veranderen.

Voorbeeld van vaste data:

```asm
.segment "RODATA"
player_start_x:
    .byte $20
```

Voorbeeld van een RAM-reservering (plaats dit bij de bestaande RAM-definities in `configuration.s`):

```asm
.segment "BSS"
player_x:
    .res 1
```

## 4. Hardwareconstanten

Gebruik waar mogelijk de bestaande namen uit `nesLib.s` in plaats van overal ruwe adressen te herhalen. Als je een nieuwe registerconstante of een gedeeld bitmasker toevoegt, geef die een duidelijke naam en commentaar.

Vermijd twee verschillende namen voor dezelfde hardwarewaarde zonder reden.

## 5. PPU en NMI

De PPU heeft gedeelde registers en timinggevoelig gedrag. Schrijf dus niet vanuit willekeurige gameplayroutines naar PPU-registers zonder te weten of rendering aanstaat en of de PPU-adreslatch in de juiste toestand zit.

De huidige infrastructuur gebruikt `nmi_ready` als eenvoudige synchronisatievlag. De NMI-routine verstuurt momenteel OAM en palettegegevens. Ze voert nog geen algemene queue of volledige nametable-buffer uit.

Voor je nieuwe PPU-code schrijft:

1. Controleer hoe de bestaande routine werkt.
2. Bepaal of de bewerking tijdens VBlank moet gebeuren.
3. Spreek af welke routine de PPU-registers mag bedienen.
4. Werk de flowchart en deze documentatie bij als de updatearchitectuur verandert.

Zet geen zware berekeningen of volledige gameplay-updates in de NMI-routine. Houd interruptcode kort.



