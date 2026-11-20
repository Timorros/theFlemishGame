# Bestandsgids

Deze pagina legt uit wat de **huidige** bestanden doen en waar nieuwe code logisch thuishoort.

## Root

### `README.md`
Bevat het concept van The Maze Runners. Houd hier de korte spelbeschrijving en algemene projectintroductie bij.

### `cl65config.json`
Configuratie die de gebruikte VS Code-buildintegratie vertelt welk uitvoerbaar bestand en welke input gebruikt worden. In de huidige versie verwijst `input` naar `src/main.s` en wordt `demo.nes` als output genoemd.

### `rom.cfg`
Custom linkerconfiguratie met geheugenregio's en segmenten zoals `ZEROPAGE`, `OAM`, `BSS`, `HEADER`, `CODE`, `RODATA`, `VECTORS` en `TILES`.

**Opgelet:** de huidige `cl65config.json`-parameters bevatten geen expliciete `-C rom.cfg`. Ga er dus niet automatisch van uit dat deze custom linkerconfiguratie bij de huidige build gebruikt wordt. Controleer de effectieve buildcommand voordat je ervan afhankelijk wordt.

## `src/main.s`

Dit is het centrale startpunt van de applicatiebroncode. Het bestand:

- include't de configuratie en startupcode;
- include't helper-routines;
- include't de palette-/welkomstdata;
- bevat de huidige `main`-routine en de hoofdlus.

Plaats hier vooral de volgorde van de game-initialisatie en de centrale game-loop. Verplaats grote, zelfstandige systemen liever naar een eigen bestand.

## `src/setup/`

### `configuration.s`
Bevat de hardware-/ROM-configuratie op assemblyniveau:

- iNES-headerbytes;
- CHR-bestand via `.incbin`;
- NMI-, reset- en IRQ-vectoren;
- ZEROPAGE-, OAM- en BSS-reserveringen;
- include van `nesLib.s`;
- segment `STARTUP`.

Wijzig dit bestand alleen wanneer je bewust de ROM-header, geheugenindeling, vectoren of globale geheugenreserveringen aanpast.

### `setup.s`
Bevat `irq` en de `reset`-routine. `reset` initialiseert registers, wacht op VBlank, wist RAM, initialiseert de OAM-buffer, configureert NMI en springt naar `main`.

Algemene hardware-opstart hoort hier; gameplay-initialisatie hoort eerder in een game-/systeemroutine dan in de resetcode.

## `src/helpers/`

### `nesLib.s`
Bevat symbolische constanten voor PPU-, APU- en controllerregisters, PPU-instellingen en controllerknopbitwaarden. Dit bestand bevat definities, geen zelfstandige runtime-routines.

Voeg hier gedeelde hardware-adressen of bitmaskers toe die op meerdere plaatsen gebruikt worden. Gebruik duidelijke, consistente namen.

### `nmi-vblank.s`
Bevat de `nmi`-interrupt-routine. Ze bewaart de registers, gebruikt `nmi_ready` als synchronisatievlag, verstuurt OAM via DMA, schrijft de palettebuffer naar PPU-adres `$3F00` en schakelt rendering in.

NMI-code moet kort en voorspelbaar blijven. Voeg niet zomaar zware gameplaylogica toe aan deze routine.

### `ppu.s`
Bevat PPU-gerelateerde helper-routines:

- `ppu_update`: vraagt via `nmi_ready` een update aan en wacht op afhandeling;
- `ppu_off`: vraagt via `nmi_ready` om rendering uit te schakelen en wacht;
- `clear_nametable`: wist de eerste nametable en de attribute table.

Nieuwe algemene PPU-helper-routines horen logisch in dit bestand, tenzij het systeem groot genoeg wordt voor een aparte module.

### `controllers.s`
Bevat `gamepad_poll`, die de eerste controller uitleest en de toestand opslaat in `gamepad`.

Nieuwe controller-gerelateerde routines horen hier. De helper bestaat, maar wordt in de huidige `main` nog niet gebruikt.

## `assets/`

### `example.chr`
Binaire CHR-data die via `.incbin` in het `TILES`-segment wordt opgenomen. Dit bestand bevat grafische tile-data voor de PPU. De tile-index die je in een nametable schrijft moet overeenkomen met de tile-indeling in dit CHR-bestand.

### `palletes.s`
Bevat `default_palette` in `RODATA` en `welcome_txt`. De bestandsnaam is momenteel `palletes.s` (deze spelling wijkt af van het gebruikelijke Engelse `palettes.s`). Laat de bestandsnaam en `.include` overeenkomen als je die ooit hernoemt.

Als de assetdata sterk groeit, overweeg dan om palettes, tekstdata en leveldata op te splitsen in aparte bestanden. Doe dat als teamafspraak en pas de includes/documentatie mee aan.
