.segment "BSS"
door_RandomNumberGen: .res 1
door_Tile: .res 1
doorOptions = 4
chosenDoor: .res 1
door_Location: .res 4
door_flags: .res 1


.segment "CODE"
; Zet de locatie van de 2 tiles van de deur in door_Location (LO, HI, LO, HI)
; Update background
.macro RevealDoorAt row1, col1, row2, col2

    lda #<(maze_layout + (row1 * 32) + col1)  ; Adres van tile 1
    sta door_Location ; LO 1
    lda #>(maze_layout + (row1 * 32) + col1)  ; Adres van tile 1
    sta door_Location + 1 ; HI 1

    lda #<(maze_layout + (row2 * 32) + col2) ; Adres van tile 2
    sta door_Location + 2 ; LO 2
    lda #>(maze_layout + (row2 * 32) + col2) ; Adres van tile 2
    sta door_Location + 3 ; HI 2


    lda #>($2000 + (row1 * 32) + col1) ; HI 1
    sta PPU_ADDR
    lda #<($2000 + (row1 * 32) + col1) ; LO 1
    sta PPU_ADDR

    lda #MAZE_EXIT
    sta PPU_VRAM_IO

    lda #>($2000 + (row2 * 32) + col2) ; HI 2
    sta PPU_ADDR
    lda #<($2000 + (row2 * 32) + col2) ; LO 2
    sta PPU_ADDR
    
    lda #MAZE_EXIT
    sta PPU_VRAM_IO

.endmacro
SR_UpdateRandom:
    inc door_RandomNumberGen
    RTS


.proc SR_RevealRandomDoor
    ; ------ is deur nog nie gerevealed ------
    lda #%000000001
    bit door_flags
    beq :+
    jmp endSR
    :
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


    jsr ppu_off ; kwni je krijgt flits ma lwky nog nice

    ; ------ START OPTIES ------
    lda chosenDoor
    ; ------ option 1 ------
    cmp #0
    bne :+
    RevealDoorAt 2, 12, 2, 13
    jmp endSR
    ; ------ option 2 ------
    : 
    cmp #1
    bne :+
    RevealDoorAt 2, 18, 2, 19
    jmp endSR
    ; ------ option 3 ------
    :
    cmp #2
    bne :+
    RevealDoorAt 28, 18, 28, 19
    jmp endSR
    ; ------ option 4 ------
    :
    RevealDoorAt 28, 12, 28, 13
    ; ------ EINDE OPTIES ------

    endSR:
    lda #%000000001
    ora door_flags
    sta door_flags
    RTS
.endproc