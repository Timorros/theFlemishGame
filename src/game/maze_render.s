; Draws de maze on the screen
; graphics tile ids
TILE_FLOOR = $20
TILE_WALL = $60
TILE_START = $30
TILE_EXIT = $30

.segment "ZEROPAGE"

maze_ptr: .res 2
maze_ppu: .res 2 ; huidig nametable-adres van de rij
maze_row: .res 1
maze_col: .res 1

.segment "CODE"
; draw_maze: tekent maze_layout in nametable 0
; LET OP: renderen moet uit staan (of je moet in vBlank zitten) als je deze aanroept.
; Een volledige maze past niet in een vBlank, dus roep eerst ppu_off aan
; (bij het opstarten staat renderen al uit).
.proc draw_maze

    ; Pointer naar het begin van maze_layout
    lda #<maze_layout
    sta maze_ptr
    lda #>maze_layout
    sta maze_ptr+1

    lda #<NAME_TABLE_0_ADDRESS
    sta maze_ppu
    lda #>NAME_TABLE_0_ADDRESS
    sta maze_ppu+1

    ; Begin bij rij 0
    lda #$00
    sta maze_row

row_loop:
    ; Stel PPU-adres in voor begin van de rij
    bit PPU_STATUS

    lda maze_ppu+1
    sta PPU_ADDR     ; high byte eerst
    lda maze_ppu
    sta PPU_ADDR      ; dan low byte

    lda #>NAME_TABLE_0_ADDRESS
    sta PPU_SCROLL

    ; Begin bij kolom 0
    lda #$00
    sta maze_col

col_loop:

    ; Lees logische maze-cel
    ldy #$00
    lda (maze_ptr),y

    ; Bepaal grafische tile
    cmp #MAZE_FLOOR
    beq draw_floor

    cmp #MAZE_WALL
    beq draw_wall

    cmp #MAZE_START
    beq draw_start

    cmp #MAZE_EXIT
    beq draw_exit

    ; Onbekende waarde
    lda #TILE_FLOOR
    jmp write_tile

draw_floor:
    lda #TILE_FLOOR
    jmp write_tile

draw_wall:
    lda #TILE_WALL
    jmp write_tile

draw_start:
    lda #TILE_START
    jmp write_tile

draw_exit:
    lda #TILE_EXIT

write_tile:

    ; Schrijf grafische tile naar PPU
    sta PPU_VRAM_IO

    ; Verhoog maze-pointer
    inc maze_ptr
    bne pointer_ok
    inc maze_ptr+1

pointer_ok:

    ; Volgende kolom
    inc maze_col

    lda maze_col
    cmp #MAZE_WIDTH
    bne col_loop

    ; Rij klaar: nametable-adres + 32 (16-bit optelling)
    lda maze_ppu
    clc
    adc #32
    sta maze_ppu
    bcc high_ok
    inc maze_ppu+1

high_ok:
    ; Volgende rij
    inc maze_row

    lda maze_row
    cmp #MAZE_HEIGHT
    bne row_loop

    rts

.endproc