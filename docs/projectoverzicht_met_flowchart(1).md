# Projectoverzicht

## 1. Doel van de huidige infrastructuur

Dit project is een NES-game geschreven in 6502-assembly met **ca65/cc65**. De huidige code vormt de basis waarop de game verder gebouwd kan worden.

Het spelidee in de root-README is een multiplayer doolhofspel: spelers proberen een sleutel te bemachtigen en de uitgang te bereiken. Er zijn onder andere hindernissen/items en een monster voorzien. Die gameplay is nog niet volledig aanwezig in de huidige broncode; deze gids maakt daarom onderscheid tussen bestaande infrastructuur en geplande gameplay.


`demo.nes` is een gegenereerd ROM-bestand en wordt door `.gitignore` genegeerd. Het is dus een buildresultaat, geen bronbestand.

## 3. Opstart- en uitvoeringsflow

De huidige flow is:

1. De buildconfiguratie geeft `src/main.s` door aan `cl65`.
2. `main.s` include't de setup-, helper- en palettebestanden. `.include` voegt de broncode op assembleertijd op die plaats in het assemblybestand in; het is geen runtime-functieaanroep.
3. `configuration.s` definieert de iNES-header, voegt `example.chr` toe aan het `TILES`-segment, definieert de interruptvectoren en reserveert RAM.
4. Na reset start de CPU via de resetvector in `configuration.s` bij `reset` in `setup.s`.
5. `reset` initialiseert CPU/PPU-gerelateerde registers, wacht op VBlank, wist RAM en initialiseert de OAM-buffer. Daarna wordt NMI ingeschakeld en springt de code naar `main`.
6. `main` kopieert de 32 bytes `default_palette` naar de RAM-buffer `palette`, wist de eerste nametable en schrijft de bytes uit `welcome_txt` naar de nametable vanaf `$208A`.
7. `main` roept `ppu_update` aan. Die zet `nmi_ready` op `1` en wacht tot de NMI-routine de update heeft afgehandeld.
8. De NMI-routine bewaart de registers, controleert `nmi_ready`, verstuurt OAM via DMA, schrijft de 32 palettebytes naar de PPU en schakelt rendering in. Daarna zet ze `nmi_ready` terug op `0`.
9. De huidige `mainloop` blijft vervolgens `nmi_ready` opnieuw op `1` zetten en wacht in een lus.

```mermaid
flowchart TD
    build["1. Build & Assembleren<br/>Broncode en assets bundelen tot NES-ROM"]
    reset["2. Systeem-opstart (Reset)<br/>Hardware-registers, geheugen en NMI initialiseren"]
    init["3. Schermvoorbereiding (Main)<br/>Kleurenpalet laden, scherm wissen en starttekst klaarzetten"]
    sync["4. PPU-synchronisatie<br/>Update klaarzetten en wachten op VBlank-interrupt"]
    nmi["5. Beeldopbouw (NMI)<br/>Sprites en paletten naar PPU sturen en beeld inschakelen"]
    loop["6. Main Loop<br/>Frame-cyclus herhalen (basis voor toekomstige gameplay)"]
    helpers["Ondersteunende hulproutines<br/>PPU-beheer & controller-input"]

    build --> reset
    reset --> init
    init --> sync
    sync --> nmi
    nmi --> loop
    loop -.->|Volgend frame| sync
    helpers -.-> init

    style build fill:#dae8fc,stroke:#6c8ebf,color:#000
    style reset fill:#d5e8d4,stroke:#82b366,color:#000
    style init fill:#fff2cc,stroke:#d6b656,color:#000
    style sync fill:#f8cecc,stroke:#b85450,color:#000
    style nmi fill:#f8cecc,stroke:#b85450,color:#000
    style loop fill:#e1d5e7,stroke:#9673a6,color:#000
    style helpers fill:#f5f5f5,stroke:#666666,color:#000
```

*(Het oorspronkelijke bronbestand staat in [`project-flow.drawio`](project-flow.drawio).)*

## 4. Belangrijke concepten en afspraken

### Assembleertijd tegenover runtime

- `.include`: voegt broncode in tijdens het assembleren.
- `.byte` en `.incbin`: plaatsen data in een segment/ROM; ze voeren die data niet uit.
- `.res`: reserveert geheugenruimte.
- Labels: geven adressen aan code of data.
- `jsr routine` en `jmp label`: bepalen de runtime-uitvoering.
- De interruptvectoren bepalen waar de CPU na reset, NMI of IRQ naartoe springt.

### ROM-data tegenover RAM-buffers

`default_palette` staat in `RODATA` en is vaste data in ROM. `palette` is een buffer van 32 bytes in `BSS` (RAM). De code kopieert de ROM-data naar de RAM-buffer. De NMI-routine leest vervolgens de RAM-buffer en schrijft de waarden naar de PPU.

### PPU-updates

De huidige `ppu_update` is een eenvoudige synchronisatie via `nmi_ready`. De huidige NMI-routine verstuurt OAM en palettegegevens en schakelt rendering in. Ze kopieert op dit moment **geen volledige nametable-updatebuffer** naar de PPU. `clear_nametable` en het schrijven van `welcome_txt` gebeuren momenteel rechtstreeks vanuit `main`.

Wanneer de game complexer wordt, moeten teamleden PPU-toegang en synchronisatie bewust ontwerpen. Schrijf niet zomaar vanuit meerdere routines tegelijk naar PPU-registers.

## 5. Huidige status: aanwezig versus later uit te bouwen

| Onderdeel | Status in de huidige code |
|---|---|
| iNES-header en mapper/mirroring-instellingen | Aanwezig in `configuration.s` |
| CHR-ROM inbouwen | Aanwezig via `example.chr` |
| Reset/startup-routine | Aanwezig in `setup.s` |
| RAM- en OAM-initialisatie | Aanwezig in `reset` |
| Palette-data en RAM-palettebuffer | Aanwezig |
| Nametable wissen | Aanwezige helper |
| Welkomsttekst naar nametable schrijven | Aanwezig in `main.s` |
| NMI en palette/OAM-overdracht | Aanwezig |
| Controller uitlezen | Helper `gamepad_poll` bestaat; wordt nog niet aangeroepen vanuit `main` |
| Gameplay, spelers, maze, items en monster | Nog te implementeren |
| Centrale nametable-/PPU-updatequeue | Niet aanwezig in de huidige code |