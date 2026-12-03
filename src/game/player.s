.segment "CODE"
.proc initiate_players
; de positie relatief tot de nametable, een tile verspringt per 8
    P1_POSX = $08
    P1_POSY = $0F
    P2_POSX = $F0
    P2_POSY = $0F
    P3_POSX = $08
    P3_POSY = $D7
    P4_POSX = $F0
    P4_POSY = $D7

    lda #P1_POSY
    sta PLAYER_DATA_1       ;set y pos
    lda #P1_POSX
    sta PLAYER_DATA_1 + 1   ;set x pos
    lda #$00
    sta PLAYER_DATA_1 + 2   ;empty controller input
    lda #$00
    sta PLAYER_DATA_1 + 3   ;empty item
    
    lda #P2_POSY
    sta PLAYER_DATA_2
    lda #P2_POSX
    sta PLAYER_DATA_2 + 1
    lda #$00
    sta PLAYER_DATA_2 + 2
    lda #$00
    sta PLAYER_DATA_2 + 3
    
    lda #P3_POSY
    sta PLAYER_DATA_3
    lda #P3_POSX
    sta PLAYER_DATA_3 + 1
    lda #$00
    sta PLAYER_DATA_3 + 2
    lda #$00
    sta PLAYER_DATA_3 + 3
    
    lda #P4_POSY
    sta PLAYER_DATA_4
    lda #P4_POSX
    sta PLAYER_DATA_4 + 1
    lda #$00
    sta PLAYER_DATA_4 + 2
    lda #$00
    sta PLAYER_DATA_4 + 3
    rts
.endproc

.proc drawPlayers
    HOOD_SPRITE1 = $D0
    HOOD_SPRITE2 = $E0
    HOOD_SPRITE3 = $F0
    HOOD_SPRITE4 = $D0
    FACE_SPRITE = $C0

    lda #HOOD_SPRITE4                ;push sprite indexes in reverse order on stack to be used later
    pha
    lda #HOOD_SPRITE3        ;p3
    pha
    lda #HOOD_SPRITE2        ;p2
    pha
    lda #HOOD_SPRITE1        ;p1
    pha

    ldy #$00
    ldx oamOffset
    @iter:
        lda player_data, y
        sta oam, x      ;load y pos
        inx
        pla
        sta oam, x      ;load sprite
        inx
        tya
        cmp #$09        ;switch(A == 9)
        bne :+
        lda #$01        ;case true:
        sta oam, x
        jmp :++

        :               ;case false:
        lda #$00
        sta oam, x

        :               ;continue
        inx
        iny
        lda player_data, y
        sta oam, x      ;load x pos
        inx
        iny
        iny
        cpy #16
        bne @iter

        ldy #$00
    @drawFace:
        lda player_data, y
        sta oam, x      ;load y pos
        inx
        lda #FACE_SPRITE
        sta oam, x      ;load sprite
        inx
        lda #$01
        sta oam, x      ;load collor palette
        inx
        iny
        lda player_data, y
        sta oam, x      ;load x pos
        inx
        iny
        iny             ;account controller input
        cpy #16
        bne @drawFace

        rts
.endproc

.proc updatePlayers
    walkSpeed = $01

    ldx #$00
    @loop:
    lda player_data + 2, x
    and #%00000001          ;button A
    beq :+

    :lda player_data + 2, x
    and #%00000010         ;button B
    beq :+

    :lda player_data + 2, x
    and #%00000100         ;button SELECT
    beq :+

    :lda player_data + 2, x
    and #%00001000         ;button START
    beq :+

    :lda player_data + 2, x
    and #%00010000         ;button UP
    beq :+
    lda player_data, x  ;get ypos
    lsr         ;
    lsr         ;divide by 8
    lsr         ;
    tay         ;move a to y for iterator in func below
    jsr get_maze_tile_y_index   ;get amount of tiles on top

    lda player_data + 1, x      ;get x pos and calc amount of tiles left of the player
    clc
    adc #$04    ;add 4 to have collision in the middle
    lsr         ;divide by 8
    lsr         ;
    lsr         ;
    tay         ;move a to y for indexing row adress of maze tiles below
    ;iny
    lda (temp_calc_buffer), y   ;get the tile number (#$00 is walkable space)
    cmp #$00    ;look if tile is walkable
    bne :+      ;if not don't move up
    lda player_data, x          ;load y position
    sec         ;set carry to make sbc work
    sbc #walkSpeed              ;move sprite up
    sta player_data, x          ;save new position

    :lda player_data + 2, x     
    and #%00100000         ;button DOWN
    beq :+

    lda player_data, x  ;get ypos
    lsr         ;divide by 8
    lsr         ;
    lsr         ;
    tay         ;move a to y for iterator in func below
    iny         ;get the tile under you
    jsr get_maze_tile_y_index   ;get amount of tiles on top

    lda player_data + 1, x      ;get x pos and calc amount of tiles left of the player
    clc
    adc #$04    ;add 4 to have collision in the middle
    lsr         ;divide by 8
    lsr         ;
    lsr         ;
    tay         ;move a to y for indexing row adress of maze tiles below
    ;iny
    lda (temp_calc_buffer), y   ;get the tile number (#$00 is walkable space)
    cmp #$00    ;look if tile is walkable
    bne :+      ;if not don't move up
    lda player_data, x          ;load y position
    clc         ;clear carry to only add walkspeed
    adc #walkSpeed              ;move sprite up
    sta player_data, x          ;save new position

    :lda player_data + 2, x
    and #%01000000         ;button LEFT
    beq :+

    lda player_data, x  ;get ypos
    clc
    adc #$04    ;add 4 to have collision in the middle
    lsr         ;divide by 8
    lsr         ;
    lsr         ;
    tay         ;move a to y for iterator in func below
    ;iny
    jsr get_maze_tile_y_index   ;get amount of tiles on top

    lda player_data + 1, x      ;get x pos and calc amount of tiles left of the player
    lsr         ;divide by 8
    lsr         ;
    lsr         ;
    dey
    tay         ;move a to y for indexing row adress of maze tiles below
    lda (temp_calc_buffer), y   ;get the tile number (#$00 is walkable space)
    cmp #$00    ;look if tile is walkable
    bne :+      ;if not don't move up
    lda player_data + 1, x          ;load y position
    sec         ;set carry to make sbc work
    sbc #walkSpeed              ;move sprite up
    sta player_data + 1, x          ;save new position

    :lda player_data + 2, x
    and #%10000000         ;button RIGHT
    beq :+

    lda player_data, x  ;get ypos
    clc
    adc #$04    ;add 4 to have collision in the middle
    lsr         ;divide by 8
    lsr         ;
    lsr         ;
    tay         ;move a to y for iterator in func below
    ;iny         ;get the tile under you
    jsr get_maze_tile_y_index   ;get amount of tiles on top

    lda player_data + 1, x      ;get x pos and calc amount of tiles left of the player
    lsr         ;divide by 8
    lsr         ;
    lsr         ;
    tay         ;move a to y for indexing row adress of maze tiles below
    iny
    lda (temp_calc_buffer), y   ;get the tile number (#$00 is walkable space)
    cmp #$00    ;look if tile is walkable
    bne :+      ;if not don't move up
    lda player_data + 1, x          ;load y position
    clc         ;clear carry to only add walkspeed
    adc #walkSpeed              ;move sprite up
    sta player_data + 1, x          ;save new position

    :inx
    inx
    inx
    inx
    cpx #16
    beq :+
    jmp @loop
    :rts
.endproc

get_maze_tile_y_index:
	lda #<maze_layout
    sta temp_calc_buffer
    lda #>maze_layout
    sta temp_calc_buffer + 1

    @loop:
        clc
        lda temp_calc_buffer
        adc #MAZE_WIDTH
        sta temp_calc_buffer
        lda temp_calc_buffer + 1
        adc #$00
        sta temp_calc_buffer + 1
        dey
        cpy #$00
        bne @loop
    
    rts
