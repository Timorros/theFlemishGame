.segment "CODE"
.proc init_key
keyPosy = 119
keyPosx = 124
    lda #keyPosy
    sta key_state
    lda #keyPosx
    sta key_state + 1
    lda #0
    sta has_gameplaymusic_played
    rts
.endproc

.proc draw_key
keySprite = $B3
keyAttributes = $00
    ldx oamOffset
    lda key_state
    cmp #$01
    bne :+
    lda #$08
    sta oam, X
    inx
    lda #keySprite
    sta oam, X
    inx
    lda #keyAttributes
    sta oam, X
    inx
    lda #40
    sta oam, X
    inx
    stx oamOffset
    rts

    :cmp #$02
    bne :+
    lda #$08
    sta oam, X
    inx
    lda #keySprite
    sta oam, X
    inx
    lda #keyAttributes
    sta oam, X
    inx
    lda #13*8
    sta oam, X
    inx
    stx oamOffset
    rts

    :cmp #$03
    bne :+
    lda #$08
    sta oam, X
    inx
    lda #keySprite
    sta oam, X
    inx
    lda #keyAttributes
    sta oam, X
    inx
    lda #21*8
    sta oam, X
    inx
    stx oamOffset
    rts

    :cmp #$04
    bne :+
    lda #$08
    sta oam, X
    inx
    lda #keySprite
    sta oam, X
    inx
    lda #keyAttributes
    sta oam, X
    inx
    lda #29*8
    sta oam, X
    inx
    stx oamOffset
    rts

    :sta oam, X      ;ypos is already loaded
    inx
    lda #keySprite
    sta oam, X
    inx
    lda #keyAttributes
    sta oam, X
    inx
    lda key_state + 1
    sta oam, X
    inx
    stx oamOffset
    rts

.endproc

.proc update_key
    lda key_state
    cmp #$05
    bcc checkDowned         ;quit early if in inventory of a player <=> key_state == nummer van player of < #$05

    ldx #$00
    loop:
    lda player_data + 3, X  ;prevent downed players to pickup key they might have lost
    cmp #$06                ;
    beq next                ;

    lda player_data, X      ;get y component of player
    sec                     ;
    sbc #$08                ;substract 8 to check if player touches key from bottom
    cmp key_state           ;compare player ypos with key ypos
    bcs next                ;if player ypos is smaller, then certainly no collision, go to next player

    clc
    adc #$10                ;add 16 cuz we will check collision with top and compensate for previos substraction
    cmp key_state           ;compare if bottom player
    bcc next                ;if player is to high, also no collision

    lda player_data + 1, X  ;load xpos player
    sec                     ;
    sbc #$08                ;remove 8 to xpos to check if collision with right side
    cmp key_state + 1       ;see if left side player < right side key
    bcs next                ;if bigger, no collision so go to next

    clc
    adc #$10                ;add 16 to comp. prev. substraction and add 8
    cmp key_state + 1       ;compare if right side player > left side key
    bcc next                ;if player right side < key left side, go to next player

    txa                     ;x offset to a
    lsr                     ;devide by 16
    lsr                     ;
    lsr                     ;
    lsr                     ;
    clc                     ;
    adc #$01                ;add 1 to make numbering right
    sta key_state           ;save which player posseses the key
    jsr SR_StartTimer
    lda #$00                ;
    sta key_state + 1       ;empty byte 2 of key_state

    ;sound effects and music
    lda #FAMISTUDIO_SFX_CH1
    sta sfx_channel
    lda #SFX_KEY
    jsr play_sfx

    lda has_gameplaymusic_played
    bne end
    lda #1 ; song gameplay
    sta has_gameplaymusic_played
	jsr play_music
    jmp end                 ;job donne

checkDowned:
    lda key_state           ;get key_state aka who has the key
    sec                     ;
    sbc #$01                ;decrease 1 cuz key_state begins with idx 1
    clc
    asl                     ;
    asl                     ;
    asl                     ;
    asl                     ;multiplied by 16
    tax                     ;move a to x
    lda player_data + 3, X  ;get the sprite 
    cmp #$06
    bne end
    lda player_data, X
    sta key_state
    lda player_data + 1, X
    sta key_state + 1
    jmp end

    next:
    cpx #$30    ;stop when last player was checked
    beq end

    txa
    clc
    adc #$10
    tax
    jmp loop

    end:
    rts
.endproc