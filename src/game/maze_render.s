; Draws de maze on the screen
; graphics tile ids
TILE_FLOOR = $00
TILE_WALL = $80
TILE_START = $30
TILE_EXIT = $30
TILE_UI = $A0
TILE_UI_BORDER = $B0

.segment "ZEROPAGE"

maze_ptr: .res 2 ; pointer naar huide cel van maze_layout (2 bytes)
maze_ppu: .res 2 ; nametable-adres van de huidige rij (raster scherm)
maze_row: .res 1 ; teller voor row
maze_col: .res 1 ; teller voor kollom

.segment "CODE"
.proc draw_maze

    ; Pointer naar het begin van maze_layout
    ;maze_layout is 16 bit address, om dit te saven in maze_ptr (2 byte) eerst opsplisten met low en highbyte
    ;maze_ptr bevat nu huidige cell
    lda #<maze_layout ; geeft low byte van het addres
    sta maze_ptr
    lda #>maze_layout ; geeft high byte van het addres
    sta maze_ptr+1

    ; ook splitsen in twee weer, huidige rij van het grid in je gameview
    ; gwn de juiste cell al selecteren om later de data (tile) er na toe te schrijven in de nametable
    lda #<NAME_TABLE_0_ADDRESS
    sta maze_ppu
    lda #>NAME_TABLE_0_ADDRESS
    sta maze_ppu+1

    ; Begin bij rij 0 
    lda #$00
    sta maze_row

row_loop: ; per rij spring je naar hier terug
    ; Stel PPU-adres in voor begin van de rij
    bit PPU_STATUS ; zodat ppu weet om high en lowbyte uit elkaar te halen, ppu weet dat eerstvolgende PPU_ADDR write een highbyte zal zijn

    ;ppu address instellen  
    lda maze_ppu+1
    sta PPU_ADDR        ; high byte eerst
    lda maze_ppu
    sta PPU_ADDR        ; dan low byte

    ; Begin bij kolom 0
    lda #$00
    sta maze_col

col_loop:
    ; Lees maze-cel (de huidige cel uit maze_layout) en telt y er bij op
    ldy #$00
    lda (maze_ptr),y

    ; Bepaal grafische tile, indien reg A waarde gelijk is, dan branchen naar die label om juiste tile te tekenen.
    ;elke blok laadt corresponding tile-ID in A
    cmp #MAZE_FLOOR
    beq draw_floor

    cmp #MAZE_WALL
    beq draw_wall

    cmp #MAZE_START
    beq draw_start

    cmp #MAZE_EXIT
    beq draw_exit

    cmp #MAZE_EXIT
    beq draw_exit

    cmp #UI_BACKGROUND
    beq draw_UI

    cmp #UI_BORDER1
    beq draw_UI_border1

    cmp #UI_BORDER2
    beq draw_UI_border2

    cmp #UI_BORDER3
    beq draw_UI_border3

    cmp #UI_BORDER4
    beq draw_UI_border4
    
    ; Onbekende waarde
    lda #TILE_FLOOR
    jmp write_tile
draw_floor:
    lda #TILE_FLOOR
    jmp write_tile

draw_wall:
    lda #TILE_WALL
    jmp write_tile
draw_UI:
    lda #TILE_UI
    jmp write_tile

draw_UI_border1:
    lda #TILE_UI_BORDER
    jmp write_tile

draw_UI_border2:
    lda #TILE_UI_BORDER +1 
    jmp write_tile

draw_UI_border3:
    lda #TILE_UI_BORDER +2
    jmp write_tile

draw_UI_border4:
    lda #TILE_UI_BORDER
    jmp write_tile

draw_start:
    lda #TILE_START
    jmp write_tile

draw_exit:
    jmp draw_wall

write_tile:
    ; Schrijf grafische tile naar PPU
    sta PPU_VRAM_IO

    ; Verhoog maze-pointer (cel uit maze_layout) zodat je volgende cel leest 
    inc maze_ptr
    bne :+              ; safety measure als lowbyte over $FF loopt, highbyte moet dan ook omhoog
    inc maze_ptr+1      ; higbyte omhoog

    :
    ; tell een collum erbij en check als je aan mazewidth zit, zoniet spring je terug naar col_loop en teken je volgende kollom
    inc maze_col
    lda maze_col
    cmp #MAZE_WIDTH
    bne col_loop

    ; Rij klaar: select volgende rij door nametable-adres plus 32 te doen (rij van nametable is 32 tiles breed)
    lda maze_ppu
    clc
    adc #32
    sta maze_ppu
    bcc increase_row     ; branch if carry clear 
    ; bij rij 7, want low-byte is dan vol, highbyte plus 1!
    inc maze_ppu+1

increase_row:
    inc maze_row
    lda maze_row
    cmp #MAZE_HEIGHT    ; check als de current rijhoogte gelijk is aan MAZE_HEIGHT, indien niet gelijk terug naar row_loop en teken volgende rij
    beq exit
    jmp row_loop
exit:
    jsr switch_attribute_table_to_maze
    rts                 ; alle rijen getekend!

.endproc
; maze_attributes gebruikte palletes zijn te vinden in palletes.s
; laad attributes van de background in
.proc switch_attribute_table_to_maze
    bit PPU_STATUS
    lda #>ATTRIBUTE_TABLE_0_ADDRESS
    sta PPU_ADDR
    lda #<ATTRIBUTE_TABLE_0_ADDRESS
    sta PPU_ADDR
    ldx #0
loop:
    lda maze_attributes, x
    sta PPU_VRAM_IO
    inx
    cpx #64
    bne loop
    rts
.endproc

