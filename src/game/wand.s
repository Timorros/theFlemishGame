; Wand-pickups: 4 wands op fixed plekken in de maze.

WAND_COUNT           = 4
WAND_TILE            = $90  ; tile in .chr
WAND_PALETTE         = 3  
WAND_RESPAWN_SECONDS = 15 
WAND_FPS             = 50   ; frames per seconde 
WAND_PICKUP_RANGE    = 8    ; speler en wand zijn 8x8 pixels: verschil < 8 = ze raken elkaar

.segment "RODATA"
; position van elke wand. pixel = tile * 8 
wand_x: .byte (4*8)+4, (15*8)+4, (27*8)-4, (15*8)+4 
wand_y: .byte 15*8, 18*8,  15*8,  12*8

.segment "CODE"

; init_wands: alle wands liggen op de map (timer 0). Aanroepen bij een nieuw spel.
.proc init_wands
    lda #0                  ; om te schrijven naar wand_timer
    ldx #(WAND_COUNT - 1)   ; index laaste wand
@loop:
    sta wand_timer, x       ; wand_timer = 0 => wand ligt op de map
    dex
    bpl @loop               ; stopt als X onder 0 komt ( Branchen als N-flag uitstaat, bv.X = $FF zal niet branchen)
    sta wand_frames         ; resetten om seconds te counten (telt frames op voor alle wands)
    rts
.endproc

; update_wands: respawn-timers aftellen en kijken of een speler een wand pakt
.proc update_wands
    inc wand_frames         
    lda wand_frames
    cmp #WAND_FPS           ; kijken als er een seconde voorbij is
    bcc @pickups            ; branch als nog geen seconde voorbij is

    ;respawn timer van wands naar beneden doen!
    lda #0
    sta wand_frames         ; seconde-counter resetten
    ldx #(WAND_COUNT - 1)   ; index laaste wand
@tick:
    lda wand_timer, x       
    beq @tickNext           ; branch als 0 => wand is not taken
    dec wand_timer, x       ; timer decreasen
@tickNext:
    dex                     ; index voor volgende wand, om respawn timer naar beneden te doen
    bpl @tick               ; volgende wand

; kijken als iemand wand oppakt: Y = welke wand, X = offset van de speler in player_data
; loopt over elke wand en checkt dan per wand als een speler collide
@pickups:
    ldy #(WAND_COUNT - 1)   ; index laatste wand
@wandLoop:
    lda wand_timer, y       
    bne @nextWand           ; branch if wand is taken (bezig respawnen), brancht niet als timer = 0 om colision te checken

    ;loopen over spelers
    ldx #0 ; begin bij eerste speler
@playerLoop:
    lda PLAYER_DATA_1 + PLAYER_STATE, x ; player state ophalen
    cmp #PSTATE_KNOCKED_DOWN
    beq @nextPlayer                     ; knocked down spelers kunnen niets oppakken

    lda PLAYER_DATA_1 + PLAYER_POWER_SECS, x ; 
    bne @nextPlayer                     ; speler heeft al een wand

@checkCollision:   
    ; check eerst als ypos van wand tussen ypos speler-8 en ypos speler+8 ligt
    lda PLAYER_DATA_1 + PLAYER_Y, x         ; y positie van huidige speler inladen in a
    sec                                     ; set carry vo aftrekking
    sbc #WAND_PICKUP_RANGE                  ; reg A = speler Y - 8
    cmp wand_y, y                           ; compare a met y-positie van huidige wand
    bcs @nextPlayer                         ; speler Y - 8 >= wand Y: wand ligt boven de speler => geen botsing

    clc                                     ; clear carry voor optelling
    adc #(WAND_PICKUP_RANGE * 2)            ; A = speler Y + 8 (16 erbij, want 8 daarnet gesubstract)
    cmp wand_y, y
    bcc @nextPlayer                         ; speler Y + 8 < wand Y: wand ligt onder de speler => geen botsing

    ; check als xpos van wand tussen xpos speler-8 en xpos speler+8 ligt
    lda PLAYER_DATA_1 + PLAYER_X, x
    sec                                     ; set carry vo aftrekking
    sbc #WAND_PICKUP_RANGE                  ; A = speler X - 8
    cmp wand_x, y                           ; 
    bcs @nextPlayer                         ; speler X - 8 >= wand X: wand ligt links van de speler => geen botsing

    clc
    adc #(WAND_PICKUP_RANGE * 2)            ; A = speler X + 8
    cmp wand_x, y
    bcc @nextPlayer                         ; speler X + 8 < wand X: wand ligt rechts van de speler => geen botsing

    ;speler collides met wand
    jsr give_powerup                        ; X = speler: wand-powerup geven
    lda #WAND_RESPAWN_SECONDS
    sta wand_timer, y                       ; respawn timer van wand setten!
    jmp @nextWand                           ; y decrease om volgende wand te checken
@nextPlayer:                                ; wand tov volgende spelers testen
    txa
    clc
    adc #PLAYER_SIZE        ; volgende speler
    tax
    cpx #(PLAYER_SIZE * PLAYER_COUNT)
    bne @playerLoop
@nextWand:
    dey
    bpl @wandLoop
    ; alle wands zijn gecheckt, return
    rts
.endproc

; draw_wands: schrijft 4 sprites naar OAM. Een taken wand wordt buiten scherm geplaatst
.proc draw_wands
    ldx oamOffset           ; X = huidige plek in OAM
    ldy #0                  ; Y = welke wand
@loop:
    lda wand_timer, y
    bne @hide               ; wand is taken, zet buiten scherm

    lda wand_y, y           
    sta oam, x              ; byte 0: Y-pos

    inx
    lda #WAND_TILE
    sta oam, x              ; byte 1: tile

    inx
    lda #WAND_PALETTE
    sta oam, x              ; byte 2: attributen

    inx
    lda wand_x, y
    sta oam, x              ; byte 3: X-pos
    inx
    jmp @next
@hide:
    lda #$FF
    sta oam, x              ; Y = $FF => buiten beeld
    inx
    inx                     ; de andere 3 bytes skippen
    inx
    inx
@next:
    iny ; volgende wand
    cpy #WAND_COUNT
    bne @loop
    stx oamOffset ; oamOffset updaten
    rts
.endproc

.proc draw_wands_ui
; eerst UI vakje start in kollom 4, rij 1. De opvolgende UI vakjes hebben een offset van 8 tiles
    ldx oamOffset
    ldy #$00 ; player offset
@loop:
    lda PLAYER_DATA_1 + PLAYER_POWER_SECS,y
    beq @hide
    ;ypos
    lda #7
    sta oam, x
    ;tilenummer
    inx
    lda #WAND_TILE
    sta oam, x
    ;attributes
    inx
    lda #WAND_PALETTE
    sta oam, x
    ; xpos      
    ;formule (playerOffset*4) + (4*8) = x pos. (oude formule=>  (4 + playerCounter*8)* 8 = x pos))
    inx
    tya                                 ;0, 16, 32, 48
    asl
    asl                                 ; *4 => 0, 64, 128, 192 (offset na UI VAKJE speler 1)
    adc #(4*8)                          ; add UI VAKJE 1
    sta oam, x
    inx
    jmp @nextPlayer
@hide:
    lda #$FF                          ; buiten beeld
    sta oam, x
    ; skip properties
    inx
    inx
    inx
    inx
@nextPlayer:
    tya 
    clc
    adc #PLAYER_SIZE
    tay 
    cpy #(PLAYER_SIZE * PLAYER_COUNT)
    bne @loop
    stx oamOffset
    rts

.endproc