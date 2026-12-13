doorOptions = 8 ; Aantal deuren.

.segment "BSS"
door_RandomNumberGen: .res 1 ; Random getal om een random deur te kiezen.
door_Tiles: .res 2 ; Tiles om te drawen.
chosenDoor: .res 1 ; Welke optie werd gekozen. Range [0, doorOptions[
door_Location: .res 4 ; De locaties van de deur in maze_layout.
previousDoor_Location: .res 4 ; Vorige deur locatie in PPU.
currentDoor_Option: .res 1 ; Welke deur er nu open is. Range [0, doorOptions[. Wordt vergeleken met chosenDoor.
door_LocationPPU: .res 4 ; PPU locatie van de deur.
door_flags: .res 1 ; OOOO O ClearPreviousDoor IsDrawn IsRevealed

.segment "CODE"
;door tiles in de tilemap
TILE_DOOR_TOP1 = $B4  
TILE_DOOR_TOP2 = $B5 
TILE_DOOR_BOTTOM1 = $B8 
TILE_DOOR_BOTTOM2 = $B9 
TILE_DOOR_LEFT1 = $BA
TILE_DOOR_LEFT2 = $BB  
TILE_DOOR_RIGHT1 = $B6  
TILE_DOOR_RIGHT2 = $B7

; Zet de locatie van de 2 tiles van de deur in door_Location (LO 1, HI 1, LO 2, HI 3)
; Update background
.macro RevealDoorAt row1, col1, row2, col2, tile1, tile2

    lda #<(maze_layout + (row1 * 32) + col1)  ; Adres van tile 1
    sta door_Location ; LO 1
    lda #>(maze_layout + (row1 * 32) + col1)  ; Adres van tile 1
    sta door_Location + 1 ; HI 1

    lda #<(maze_layout + (row2 * 32) + col2) ; Adres van tile 2
    sta door_Location + 2 ; LO 2
    lda #>(maze_layout + (row2 * 32) + col2) ; Adres van tile 2
    sta door_Location + 3 ; HI 2

    lda #<($2000 + (row1 * 32) + col1)  ; PPU adres van tile 1
    sta door_LocationPPU ; LO 1
    lda #>($2000 + (row1 * 32) + col1)  ; PPU adres van tile 1
    sta door_LocationPPU + 1 ; HI 1

    lda #<($2000 + (row2 * 32) + col2) ; PPU adres van tile 2
    sta door_LocationPPU + 2 ; LO 2
    lda #>($2000 + (row2 * 32) + col2) ; PPU adres van tile 2
    sta door_LocationPPU + 3 ; HI 2

    ; Stelt de juiste tiles in op te drawen.
    lda #tile1
    sta door_Tiles
    lda #tile2
    sta door_Tiles + 1
.endmacro

; Initialiseer de waarden van de variabelen op 0.
SR_InitDoor:
    lda #0

    sta chosenDoor
    sta currentDoor_Option
    sta door_flags

    sta door_Location
    sta door_Location + 1
    sta door_Location + 2
    sta door_Location + 3

    sta door_LocationPPU
    sta door_LocationPPU + 1
    sta door_LocationPPU + 2
    sta door_LocationPPU + 3

    sta previousDoor_Location
    sta previousDoor_Location + 1
    sta previousDoor_Location + 2
    sta previousDoor_Location + 3

    sta door_Tiles
    sta door_Tiles + 1

    RTS

; Update het random getal.
SR_UpdateRandom:
    inc door_RandomNumberGen ; Increase met 1 elke frame

    ; ------ Vermijd patronen door de X positie van de spelers te gebruiken ------
    lda door_RandomNumberGen ; Haalt de random number op

    ; Geen clc omdat het random is dus het moet niet nauwkeurig zijn
    adc PLAYER_DATA_1 + 1 ; Voeg Xpos toe van speler 1.
    adc PLAYER_DATA_1 + 1 + PLAYER_SIZE ; Voeg Xpos toe van speler 2.
    adc PLAYER_DATA_1 + 1 + PLAYER_SIZE * 2 ; Voeg Xpos toe van speler 3.
    adc PLAYER_DATA_1 + 1 + PLAYER_SIZE * 3 ; Voeg Xpos toe van speler 4.

    sta door_RandomNumberGen ; Sla het op in door_RandomNumberGen.
    RTS


; Reveal een willekeurige deur.
.proc SR_RevealRandomDoor
    jsr SR_TrySetPreviousDoor ; Als er al een deur is geopent, moet die in previousDoor_Location zodat die wordt gesloten

    ; ------ Genereer random number in range [0, doorOptions[ op basis van door_RandomNumberGen ------
    lda door_RandomNumberGen ; Haalt de random number op
    getDoor:
        cmp #doorOptions ; Vergelijk het getal met doorOptions
        BCC doorChosen; Branch als het minder is dan doorOptions
        ; ------ Branch skipped: ------
        SEC ; Set carry flag
        sbc #doorOptions ; Verminder met doorOptions
        jmp getDoor ; Herhaal tot het getal minder is dan doorOptions
    ; ------ Branch taken: Doe verder met de gekozen deur.
    doorChosen:
        sta chosenDoor ; Sla het getal [0, doorOptions[ op in chosenDoor.

    ; ------ START OPTIES ------
    lda chosenDoor ; Haalt chosenDoor op.
    ; ------ optie 0 ------
    cmp #0 ; Checkt als chosenDoor 0 is.
    bne :++ ; Ga naar de volgende optie als het niet 0 is.
    cmp currentDoor_Option ; Checkt als de gekozen deur hetzelfde is als de huidige deur.
    bne :+ ; Ga naar de volgende optie als de gekozen deur hetzelfde is als de huidige deur. (Om herhaling te vermijden)
    lda #1 ; Wijzig chosenDoor naar de volgende optie.
    sta chosenDoor ; Wijzig chosenDoor naar de volgende optie.
    jmp :++ ; Ga naar de volgende optie.
    :
    RevealDoorAt 2, 12, 2, 13, TILE_DOOR_TOP1, TILE_DOOR_TOP2 ; Reveal de deur.
    ldx #0 ; Zet de huidige deur op 0.
    stx currentDoor_Option ; Zet de huidige deur op 0.
    jmp endSR ; Eindig RevealRandomDoor
    ; ------ optie 1 ------
    : 
    cmp #1 ; Zie optie 0 voor documentatie.
    bne :++
    cmp currentDoor_Option
    bne :+
    lda #2
    sta chosenDoor
    jmp :++
    :
    RevealDoorAt 2, 18, 2, 19,  TILE_DOOR_TOP1, TILE_DOOR_TOP2
    ldx #1
    stx currentDoor_Option
    jmp endSR
    ; ------ optie 2 ------
    :
    cmp #2 ; Zie optie 0 voor documentatie.
    bne :++
    cmp currentDoor_Option
    bne :+
    lda #3
    sta chosenDoor
    jmp :++
    :
    RevealDoorAt 28, 18, 28, 19, TILE_DOOR_BOTTOM1, TILE_DOOR_BOTTOM2
    ldx #2
    stx currentDoor_Option
    jmp endSR
    ; ------ optie 3 ------
    :
    cmp #3 ; Zie optie 0 voor documentatie.
    bne :++
    cmp currentDoor_Option
    bne :+
    lda #4
    sta chosenDoor
    jmp :++
    :
    RevealDoorAt 10, 0, 11, 0, TILE_DOOR_LEFT1, TILE_DOOR_LEFT2
    ldx #3
    stx currentDoor_Option
    jmp endSR
    ; ------ optie 4 ------
    :
    cmp #4 ; Zie optie 0 voor documentatie.
    bne :++
    cmp currentDoor_Option
    bne :+
    lda #5
    sta chosenDoor
    jmp :++
    :
    RevealDoorAt 19, 0, 20, 0, TILE_DOOR_LEFT1, TILE_DOOR_LEFT2
    ldx #4
    stx currentDoor_Option
    jmp endSR
    ; ------ optie 5 ------
    :
    cmp #5 ; Zie optie 0 voor documentatie.
    bne :++
    cmp currentDoor_Option
    bne :+
    lda #6
    sta chosenDoor
    jmp :++
    :
    RevealDoorAt 10, 31, 11, 31, TILE_DOOR_RIGHT1, TILE_DOOR_RIGHT2
    ldx #5
    stx currentDoor_Option
    jmp endSR
    ; ------ optie 6 ------
    :
    cmp #6 ; Zie optie 0 voor documentatie.
    bne :++
    cmp currentDoor_Option
    bne :+
    lda #7
    sta chosenDoor
    jmp :++
    :
    RevealDoorAt 19, 31, 20, 31, TILE_DOOR_RIGHT1, TILE_DOOR_RIGHT2
    ldx #6
    stx currentDoor_Option
    jmp endSR
    ; ------ Laatste optie 7 ------
    :
    cmp currentDoor_Option ; Zie optie 1 voor documentatie.
    bne :+ ; Ga naar optie 6 als het weer dezelfde deur is.
    lda #6
    sta chosenDoor
    jmp :--
    :
    RevealDoorAt 28, 12, 28, 13, TILE_DOOR_BOTTOM1, TILE_DOOR_BOTTOM2
    ldx #7
    stx currentDoor_Option
    jmp endSR
    ; ------ EINDE OPTIES ------

    endSR:
    ; Zet IsRevealed flag op true
    lda #%000000001
    ora door_flags
    sta door_flags
    RTS
.endproc

; Draw de deur naar het scherm als het moet.
SR_Check_ShowDoor:
    ; ------ Is deur gerevealed? ------
    lda #%000000001 ; Check de IsRevealed flag.
    bit door_flags ; Check de IsRevealed flag.
    bne :+ ; Branch als de flag 1 is.
    RTS ; Deur is nog niet gerevealed.
    :
    ; ------ Moet de deur gedrawed worden? ------
    lda #%000000010 ; Check de IsDrawn flag.
    bit door_flags ; Check de IsDrawn flag.
    beq :+ ; Branch als de flag 0 is.
    RTS ; Deur moet niet gedrawed worden.
    
    ; ------ Branch taken: Draw de deur ------
    :

    ; Stuur de locatie van de eerste tile door naar de PPU.
    lda door_LocationPPU + 1 ; HI 1
    sta PPU_ADDR
    lda door_LocationPPU ; LO 1
    sta PPU_ADDR
    ; Schrijf de eerste tile naar PPU.
    lda door_Tiles
    sta PPU_VRAM_IO

    ; Stuur de locatie van de tweede tile door naar de PPU.
    lda door_LocationPPU + 3 ; HI 2
    sta PPU_ADDR
    lda door_LocationPPU + 2 ; LO 2
    sta PPU_ADDR
    ; Schrijf de tweede tile naar PPU.
    lda door_Tiles+1
    sta PPU_VRAM_IO

    ; ------ Vorige deur behandelen ------
    lda #%00000100 ; Check als de ClearPreviousDoor flag.
    bit door_flags ; Check als de ClearPreviousDoor flag.
    beq @endPreviousDoor ; Branch als de flag 0 is.

    ; ------ Branch taken: Vervang de vorige deur met muren ------
    ; Schrijf de locatie van de vorige deur naar PPU.
    lda previousDoor_Location + 1 ; HI 1
    sta PPU_ADDR
    lda previousDoor_Location ; LO 1
    sta PPU_ADDR

    ; Vervang de deur met een muur.
    lda #TILE_WALL
    sta PPU_VRAM_IO
    ; Doe hetzelfde met de tweede tile.
    ; Schrijf de locatie van de vorige deur naar PPU.
    lda previousDoor_Location + 3 ; HI 2
    sta PPU_ADDR
    lda previousDoor_Location + 2 ; LO 2
    sta PPU_ADDR

    ; Vervang de deur met een muur.
    lda #TILE_WALL
    sta PPU_VRAM_IO

    ; Zet de ClearPreviousDoor flag op 0.
    lda #%11111011
    and door_flags
    sta door_flags


    @endPreviousDoor:
    ; Deur is gedrawed: zet de IsDrawn flag op 1.
    lda #%000000010
    ora door_flags
    sta door_flags
    RTS


SR_TrySetPreviousDoor:
    ; ------ Check als er al een deur is gerevealed, anders is er geen deur om te clearen ------
    lda #%000000001 ; Check de IsRevealed flag.
    bit door_flags ; Check de IsRevealed flag.
    bne :+ ; Branch als de flag 1 is, anders eindig de subroutine.
    jmp endSR ; Eindig de subroutine
    :
    ; ------ Branch skipped: zet previousDoor_Location ------
    ; Kopieer door_LocationPPU naar previousDoor_Location
    lda door_LocationPPU
    sta previousDoor_Location
    lda door_LocationPPU + 1
    sta previousDoor_Location + 1
    lda door_LocationPPU + 2
    sta previousDoor_Location + 2
    lda door_LocationPPU + 3
    sta previousDoor_Location + 3

    ; Clear IsDrawn flag
    lda #%11111101
    and door_flags
    sta door_flags

    ; Set ClearPreviousDoor flag
    lda #%00000100
    ora door_flags
    sta door_flags
    endSR:
    RTS

; Zet bit 1 van door_flags op 0. Zodat de deur opnieuw wordt gedrawed.
SR_RequestDoorDraw:
    lda #%11111101
    and door_flags
    sta door_flags
    RTS