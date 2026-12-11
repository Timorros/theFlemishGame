.segment "BSS"
door_RandomNumberGen: .res 1
door_Tiles: .res 2
doorOptions = 8
chosenDoor: .res 1
door_Location: .res 4
previousDoor_Location: .res 4
door_LocationPPU: .res 4 ;
door_flags: .res 1 ; OOOO O ClearPreviousDoor NeedsDraw IsRevealed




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
; Zet de locatie van de 2 tiles van de deur in door_Location (LO, HI, LO, HI)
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

    lda #<($2000 + (row1 * 32) + col1)  ; Adres van tile 1
    sta door_LocationPPU ; LO 1
    lda #>($2000 + (row1 * 32) + col1)  ; Adres van tile 1
    sta door_LocationPPU + 1 ; HI 1

    lda #<($2000 + (row2 * 32) + col2) ; Adres van tile 2
    sta door_LocationPPU + 2 ; LO 2
    lda #>($2000 + (row2 * 32) + col2) ; Adres van tile 2
    sta door_LocationPPU + 3 ; HI 2

    lda #tile1
    sta door_Tiles
    lda #tile2
    sta door_Tiles + 1
.endmacro
SR_UpdateRandom:
    inc door_RandomNumberGen
    RTS


.proc SR_RevealRandomDoor
    ; ------ is deur nog nie gerevealed ------ legacy code, gebruikt als de timer niet opnieuw moet starten
    ;lda #%000000001
    ;bit door_flags
    ;beq :+
    ;jmp endSR
    ; hier is er dubbelpunt voor die beq 2 lijnen hierboven


    jsr SR_TrySetPreviousDoor ; is er previous door
    ; ------ Genereert random number in range [0, doorOptions[ op basis van door_RandomNumberGen ------
    lda door_RandomNumberGen
    getDoor:
        cmp #doorOptions
        BCC doorChosen; branch if still more
        SEC
        sbc #doorOptions
        jmp getDoor

    doorChosen:
        sta chosenDoor

    ; ------ START OPTIES ------
    lda chosenDoor
    ; ------ option 1 ------
    cmp #0
    bne :+
    RevealDoorAt 2, 12, 2, 13, TILE_DOOR_TOP1, TILE_DOOR_TOP2
    jmp endSR
    ; ------ option 2 ------
    : 
    cmp #1
    bne :+
    RevealDoorAt 2, 18, 2, 19,  TILE_DOOR_TOP1, TILE_DOOR_TOP2
    jmp endSR
    ; ------ option 3 ------
    :
    cmp #2
    bne :+
    RevealDoorAt 28, 18, 28, 19, TILE_DOOR_BOTTOM1, TILE_DOOR_BOTTOM2
    jmp endSR
    ; ------ option 4 ------
    :
    cmp #3
    bne :+
    RevealDoorAt 10, 0, 11, 0, TILE_DOOR_LEFT1, TILE_DOOR_LEFT2
    jmp endSR
    ; ------ option 5 ------
    :
    cmp #4
    bne :+
    RevealDoorAt 10, 0, 11, 0, TILE_DOOR_LEFT1, TILE_DOOR_LEFT2
    jmp endSR
    ; ------ option 6 ------
    :
    cmp #5
    bne :+
    RevealDoorAt 10, 31, 11, 31, TILE_DOOR_RIGHT1, TILE_DOOR_RIGHT2
    jmp endSR
    ; ------ option 7 ------
    :
    cmp #6
    bne :+
    RevealDoorAt 10, 31, 11, 31, TILE_DOOR_RIGHT1, TILE_DOOR_RIGHT2
    jmp endSR
    ; ------ Laatste optie ------
    :
    RevealDoorAt 28, 12, 28, 13, TILE_DOOR_BOTTOM1, TILE_DOOR_BOTTOM2
    ; ------ EINDE OPTIES ------

    endSR:
    ; Zet IsRevealed flag op true
    lda #%000000001
    ora door_flags
    sta door_flags
    RTS
.endproc

SR_Check_ShowDoor:
    ; ------ is deur gerevealed ------
    lda #%000000001
    bit door_flags
    bne :+
    RTS
    :
    ; ------ is deur nog nie gedrawed ------
    lda #%000000010
    bit door_flags
    beq :+
    RTS
    :

    lda door_LocationPPU + 1 ; HI 1
    sta PPU_ADDR
    lda door_LocationPPU ; LO 1
    sta PPU_ADDR

    lda door_Tiles
    sta PPU_VRAM_IO

    lda door_LocationPPU + 3 ; HI 2
    sta PPU_ADDR
    lda door_LocationPPU + 2 ; LO 2
    sta PPU_ADDR
    
    lda door_Tiles+1
    sta PPU_VRAM_IO

    ; ------ check als previous door moet gecleared worden ------
    lda #%00000100
    bit door_flags
    beq @endPreviousDoor

    lda previousDoor_Location + 1 ; HI 1
    sta PPU_ADDR
    lda previousDoor_Location ; LO 1
    sta PPU_ADDR

    lda #TILE_WALL
    sta PPU_VRAM_IO

    lda previousDoor_Location + 3 ; HI 2
    sta PPU_ADDR
    lda previousDoor_Location + 2 ; LO 2
    sta PPU_ADDR
    
    lda #TILE_WALL
    sta PPU_VRAM_IO

    ; clear previous door flag
    lda #%11111011
    and door_flags
    sta door_flags


    @endPreviousDoor:
    ; deur is gedrawed
    lda #%000000010
    ora door_flags
    sta door_flags
    RTS

SR_TrySetPreviousDoor:
    ; ------ is deur gerevealed, anders is er geen deur om te clearen ------
    lda #%000000001
    bit door_flags
    bne :+
    jmp endSR
    :
    ; ------------------------------
    lda door_LocationPPU
    sta previousDoor_Location

    lda door_LocationPPU + 1
    sta previousDoor_Location + 1

    lda door_LocationPPU + 2
    sta previousDoor_Location + 2

    lda door_LocationPPU + 3
    sta previousDoor_Location + 3


    ; Clear Drawed flag
    lda #%11111101
    and door_flags
    sta door_flags

    ; set clear previous door flag
    lda #%00000100
    ora door_flags
    sta door_flags
    endSR:
    RTS

SR_RequestDoorDraw:
    lda #%11111101
    and door_flags
    sta door_flags
    RTS