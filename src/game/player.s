; ---------------------------------------------------------------
; Instellingen voor animaties en toestanden
; ---------------------------------------------------------------
WALK_FRAMES     = 4 ; wandelframes: tile basis+1 t/m basis+4 (D1-D4, E1-E4, F1-F4)
WALK_ANIM_SPEED = 6 ; hoeveel frames (1/60 sec) elk wandelframe blijft staan
FLIP_LEFT       = $40 ; sprite-attribuut bit 6 = horizontaal spiegelen
FLIP_RIGHT      = $00
KNOCKED_FRAME    = 5  ; tile basis+5 (D5, E5, F5) als de speler neergeslagen is (pas aan naar de juiste tile)
KNOCKED_DURATION = 60 ; hoeveel frames de speler neergeslagen blijft (60 = 1 seconde)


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

    ldx #0                      ; NIEUW: alle spelergegevens eerst op 0 zetten
    lda #0                      ; (knoppen, frame, timer, flip, toestand = idle)
reset_player_data: ; zet alle 32 bytes van player_data op 0 (4 spelers staan achter elkaar)
    sta player_data, x
    inx
    cpx #(PLAYER_SIZE * PLAYER_COUNT) ; 8*4 = 32 bytes
    bne reset_player_data
    jmp set_players_spawn_pos

set_players_spawn_pos:
    lda #P1_POSY
    sta PLAYER_DATA_1
    lda #P1_POSX
    sta PLAYER_DATA_1 + 1

    lda #P2_POSY
    sta PLAYER_DATA_2
    lda #P2_POSX
    sta PLAYER_DATA_2 + 1

    lda #P3_POSY
    sta PLAYER_DATA_3
    lda #P3_POSX
    sta PLAYER_DATA_3 + 1

    lda #P4_POSY
    sta PLAYER_DATA_4
    lda #P4_POSX
    sta PLAYER_DATA_4 + 1
    rts
.endproc

.proc drawPlayers
; locaties in patterntables
HOOD_SPRITE1 = $D0
HOOD_SPRITE2 = $E0
HOOD_SPRITE3 = $F0
HOOD_SPRITE4 = $D0
FACE_SPRITE = $C0

push_sprite_indexes_on_stack:
    lda #HOOD_SPRITE4                ;push sprite indexes in reverse order on stack to be used later
    pha
    lda #HOOD_SPRITE3        ;p3
    pha
    lda #HOOD_SPRITE2        ;p2
    pha
    lda #HOOD_SPRITE1        ;p1
    pha

    ldy #$00 ; positie in player_data(0,8, 16 of 24: gwn de 4 spelers)
    ldx oamOffset ; positie in oam
@iter:; eerst de hood sprites schrijven
; Elke sprite in oam heeft 4 bytes:
; 0 = Y-pos, 1= tilenummer, 2 = attributen (bit 0-1= palet, bit 6 = spiegelen), 3 = x-positie
    lda PLAYER_DATA_1, y ; laadt de y-pos van speler + Y  in A
    sta oam, x           ; load y pos (speler) in byte 0 van huidige sprite in oam
    inx ; increment x om positie te verhogen in oam naar byte 1 (tilenummer) 
    pla ; haal de hood (basis frame) van de speler van de stack en steek in A
    clc ; reset de carry vlag naar 0 (voor optelling)    
    ; PLAYER_FRAME is hier een constante (=3) om altijd de huidige playerframe op te halen uit PLAYER_DATA                           
    adc PLAYER_DATA_1 + PLAYER_FRAME, y ; y bepaalt de huidige speler. Nu bevat A het juiste tilenummer (juiste frame)
    sta oam, x      ; tilenummer staat nu in byte 1 van sprite
    inx ; attributen
    tya ;copy y naar a (offset van deze speler in player_data)
    
    ; check als in A speler 4 zit? (speler 4 = offset 3 spelers verder)
    ; speler 4 gebruikt dezelfde hoodtile als speler 1 maar ander palette
    cmp #(PLAYER_SIZE * 3)    
    bne :+ ; indien speler 1, 2 of 3, spring naar eerste ":"
    lda #$01        ;indien speler 4, palette switch naar 1. De palette waarde in de attributebyte is byte 0-1.
    ora PLAYER_DATA_1 + PLAYER_FLIP, y  ; attribuut byte samenstellen met juiste palette en playerflip van speler (6de byte)
    sta oam, x ; schrijf attribuut byte 
    jmp :++ ;skip volgende :

    :               ;indien speler 1-3 (attribuut byte opmaken met palette 0)
    lda #$00
    ora PLAYER_DATA_1 + PLAYER_FLIP, y; zie code hierboven vo uitleg
    sta oam, x

    :               ;continue
    inx ; byte 3 => x-pos in oam
    iny ; om byte 1 in player_data te accessen (de x-pos)
    lda PLAYER_DATA_1, y ; x pos in A steken van huidige speler
    sta oam, x  ; schrijf de x-pos

    inx ; wijst naar volgende sprite z'n byte 0 voor volgende iteratie
    tya ; huidige player_data offset in a steken                             
    clc ; carry resetten
    adc #(PLAYER_SIZE - 1) ; voor volgende speler in player_data te addressen, bv in iteratie 0 => 0 + 7= 8
    tay ; a weer in y steken
    cpy #(PLAYER_SIZE * PLAYER_COUNT) ; check als y (huidige player_data offset) = player_size* player_count => gwn om te checken als alle
    ; spelers aan de beurt zijn gekomen
    bne @iter ; if not, nog ke
    ldy #$00 ; y terug naar speler 1 voor player_data om drawface te doen

; nu faces tekenen (enkel palette 1) 
@drawFace:
    lda PLAYER_DATA_1, y ; y-pos van speler laden in reg A
    sta oam, x      ;schrijf y-pos

    inx ; tilenummer
    lda #FACE_SPRITE
    clc ; clear carry voor de berekening                               
    adc PLAYER_DATA_1 + PLAYER_FRAME, y ; tilenummer ophalen ophalen op basis van huidge frame van speler
    sta oam, x      ;schrijf tile nummer

    inx ; attributten
    lda #$01
    ora PLAYER_DATA_1 + PLAYER_FLIP, y ; attribuut byte samen stellen met palette 1 en kijken als het geflipt moet zijn
    sta oam, x      ; attribuut byte schrijven

    inx ; x-pos
    iny  ; om byte 1 in player_data te accessen (de x-pos)
    lda PLAYER_DATA_1, y
    sta oam, x      ; x-pos schrijven

    inx ; wijst naar volgende sprite z'n byte 0 voor volgende iteratie
    tya  
    clc
    adc #(PLAYER_SIZE - 1)
    tay
    cpy #(PLAYER_SIZE * PLAYER_COUNT) ; check als alle spelers aan de buurt zijn geweest
    bne @drawFace
    rts
.endproc

; ---------------------------------------------------------------
; Toestanden van een speler (PSTATE_IDLE, PSTATE_WALKING, PSTATE_KNOCKED_DOWN)
;
; Elke speler zit in precies 1 toestand (PLAYER_STATE). Elke frame roept updatePlayers
; per speler de routine van de huidige toestand aan. Alle player_xxx-routines krijgen
; X = offset van de speler in player_data
; Wisselen van toestand gaat altijd via set_player_state.
; ---------------------------------------------------------------
.proc updatePlayers
    ldx #0                  ; X = offset in player_data, begin bij speler 1
@loop:
    lda PLAYER_DATA_1 + PLAYER_STATE, x ; haal de player state op
    cmp #PSTATE_IDLE 
    bne @notIdle
    jsr player_idle ; indien player state = idle
    jmp @next
@notIdle:
    cmp #PSTATE_WALKING
    bne @notWalking
    jsr player_walking ; indien player state = walking
    jmp @next
@notWalking:
    cmp #PSTATE_KNOCKED_DOWN
    bne @next              
    jsr player_knocked_down
@next:
    txa
    clc
    adc #PLAYER_SIZE        ; naar de volgende speler in player_data
    tax
    cpx #(PLAYER_SIZE * PLAYER_COUNT) ; checken als alle spelers aan de buurt zijn geweest
    bne @loop
    rts
.endproc

; set_player_state: wissel de toestand van 1 speler en voer de enter-actie uit (1x)
; In: A = nieuwe toestand (PSTATE_xxx), X = offset in player_data (blijft behouden)
.proc set_player_state
    sta PLAYER_DATA_1 + PLAYER_STATE, x
    tay                     ; Y = nieuwe toestand (om mee te vergelijken)
    lda #0
    sta PLAYER_DATA_1 + PLAYER_TIMER, x ; animatieteller altijd opnieuw beginnen

    cpy #PSTATE_WALKING
    bne @notWalking
    lda #1                  ; begin bij wandelframe 1
    sta PLAYER_DATA_1 + PLAYER_FRAME, x
    rts
@notWalking:
    cpy #PSTATE_KNOCKED_DOWN
    bne @idle
    lda #KNOCKED_FRAME      ; neergeslagen-plaatje
    sta PLAYER_DATA_1 + PLAYER_FRAME, x
    lda #KNOCKED_DURATION   ; zo lang blijft de speler liggen
    sta PLAYER_DATA_1 + PLAYER_STATE_TIMER, x
    rts
@idle:
    lda #0                  ; stilstaan: frame 0
    sta PLAYER_DATA_1 + PLAYER_FRAME, x
    rts
.endproc

; player_move: beweegt de speler volgens de ingedrukte richtingen en zet de kijkrichting
; In:  X = offset in player_data (blijft behouden)
; Uit: A = 0 (Z-vlag aan) als er geen richting ingedrukt was, anders A <> 0
.proc player_move
walkSpeed = $01

    lda PLAYER_DATA_1 + PLAYER_BUTTONS, x ; laad de knoppenbyte van de huidige speler in A
    and #PAD_U ; enkel omhoog bit over laten, alles wordt 0
    beq @notUp ; als up niet wordt ingedrukt, volgende overslaan
    lda PLAYER_DATA_1 + PLAYER_Y, x  ;get ypos

    lsr         ;
    lsr         ;divide by 8
    lsr         ;
    tay         ;move a to y for iterator in func below
    jsr get_maze_tile_y_index   ;get amount of tiles on top

    lda PLAYER_DATA_1 + PLAYER_X, x      ;get x pos and calc amount of tiles left of the player
    clc
    adc #$04
    lsr         ;divide by 8
    lsr         ;
    lsr         ;
    tay         ;move a to y for indexing row adress of maze tiles below
    ;iny
    lda (temp_calc_buffer), y   ;get the tile number (#$00 is walkable space)
    bne @notUp  ;look if tile is walkable: if not don't move up
    lda PLAYER_DATA_1 + PLAYER_Y, x          ;load y position
    sec         ;set carry to make sbc work
    sbc #walkSpeed              ;move sprite up
    sta PLAYER_DATA_1 + PLAYER_Y, x          ;save new position
@notUp:
; zie vorige voor gronderige uitleg
    lda PLAYER_DATA_1 + PLAYER_BUTTONS, x ; knoppenbyte opnieuw ophalen
    and #PAD_D ; enkel down bit overhouden
    beq @notDown

    lda PLAYER_DATA_1 + PLAYER_Y, x  ;get ypos
    lsr         ;divide by 8
    lsr         ;
    lsr         ;
    tay         ;move a to y for iterator in func below
    iny         ;get the tile under you
    jsr get_maze_tile_y_index   ;get amount of tiles on top

    lda PLAYER_DATA_1 + PLAYER_X, x      ;get x pos and calc amount of tiles left of the player
    clc
    adc #$04
    lsr         ;divide by 8
    lsr         ;
    lsr         ;

    tay         ;move a to y for indexing row adress of maze tiles below
    ;iny
    lda (temp_calc_buffer), y   ;get the tile number (#$00 is walkable space)
    bne @notDown  ;look if tile is walkable: if not don't move up
    lda PLAYER_DATA_1 + PLAYER_Y, x          ;load y position
    clc         ;clear carry to only add walkspeed
    adc #walkSpeed              ;move sprite up
    sta PLAYER_DATA_1 + PLAYER_Y, x          ;save new position
@notDown:
    lda PLAYER_DATA_1 + PLAYER_BUTTONS, x
    and #PAD_L ;enkel left bit overhouden
    beq @notLeft
    lda #FLIP_LEFT          ; kijkt nu naar links (ook als er een muur is: je kijkt wel die kant op)
    sta PLAYER_DATA_1 + PLAYER_FLIP, x ; flip byte juist zetten in player_data

    lda PLAYER_DATA_1 + PLAYER_Y, x  ;get ypos
    clc
    adc #$04
    lsr         ;divide by 8
    lsr         ;
    lsr         ;
    tay         ;move a to y for iterator in func below
    ;iny
    jsr get_maze_tile_y_index   ;get amount of tiles on top

    lda PLAYER_DATA_1 + PLAYER_X, x      ;get x pos and calc amount of tiles left of the player
    lsr         ;divide by 8
    lsr         ;
    lsr         ;
    tay         ;move a to y for indexing row adress of maze tiles below
    lda (temp_calc_buffer), y   ;get the tile number (#$00 is walkable space)
    bne @notLeft  ;look if tile is walkable: if not don't move up
    lda PLAYER_DATA_1 + PLAYER_X, x          ;load y position
    sec         ;set carry to make sbc work
    sbc #walkSpeed              ;move sprite up
    sta PLAYER_DATA_1 + PLAYER_X, x          ;save new position
@notLeft:
; zie vorige vorige voor uitleg
    lda PLAYER_DATA_1 + PLAYER_BUTTONS, x
    and #PAD_R
    beq @notRight
    lda #FLIP_RIGHT         ; kijkt nu naar rechts
    sta PLAYER_DATA_1 + PLAYER_FLIP, x

    lda PLAYER_DATA_1 + PLAYER_Y, x  ;get ypos
    clc
    adc #$04
    lsr         ;divide by 8
    lsr         ;
    lsr         ;
    tay         ;move a to y for iterator in func below
    ;iny         ;get the tile under you
    jsr get_maze_tile_y_index   ;get amount of tiles on top

    lda PLAYER_DATA_1 + PLAYER_X, x      ;get x pos and calc amount of tiles left of the player
    lsr         ;divide by 8
    lsr         ;
    lsr         ;
    tay         ;move a to y for indexing row adress of maze tiles below
    iny
    lda (temp_calc_buffer), y   ;get the tile number (#$00 is walkable space)
    bne @notRight  ;look if tile is walkable: if not don't move up
    lda PLAYER_DATA_1 + PLAYER_X, x          ;load y position
    clc         ;clear carry to only add walkspeed
    adc #walkSpeed              ;move sprite up
    sta PLAYER_DATA_1 + PLAYER_X, x          ;save new position
@notRight:
    lda PLAYER_DATA_1 + PLAYER_BUTTONS, x ; knoppenbyte nog 1 keer ophalen
    and #(PAD_U | PAD_D | PAD_L | PAD_R) ; A = 0 als er geen richting ingedrukt is,
    ;om te bepalen als animatie in player_walking (@animate) verder moet lopen
    rts
.endproc

; get_maze_tile_y_index: zoekt het begin van een rij in maze_layout
; In:  Y = tile-rij (0 = eerste rij)
; Uit: temp_calc_buffer (2 bytes, zeropage) = adres van maze_layout + rij * MAZE_WIDTH
; Overschrijft A en Y! (X blijft behouden)
.proc get_maze_tile_y_index
    lda #<maze_layout
    sta temp_calc_buffer
    lda #>maze_layout
    sta temp_calc_buffer + 1

    cpy #0
    beq @done ; rij 0: niets optellen (zonder deze check zou de lus 256 keer lopen)

@loop:
    clc
    lda temp_calc_buffer
    adc #MAZE_WIDTH ; 1 rij verder (16-bit optelling)
    sta temp_calc_buffer
    lda temp_calc_buffer + 1
    adc #$00
    sta temp_calc_buffer + 1
    dey
    bne @loop ; Y keer herhalen (dey zet zelf de Z-vlag, cpy #0 is niet nodig)
@done:
    rts
.endproc
  
; --- PSTATE_IDLE: stilstaan ---
.proc player_idle ; voor 1 enkele speler
    lda PLAYER_DATA_1 + PLAYER_BUTTONS, x ; button byte ophalen
    and #(PAD_U | PAD_D | PAD_L | PAD_R) 
    beq @done               ; geen richting ingedrukt: idle blijven
    lda #PSTATE_WALKING ; wel richting ingedrukt, walking state in a laden
    jsr set_player_state    ; naar wandelen (enter-actie: frame 1)
    jsr player_move         ; en meteen in dezelfde frame al bewegen
@done:
    rts
.endproc

; --- PSTATE_WALKING: wandelen + animatie ---
.proc player_walking
    jsr player_move         ; A = 0 als er geen richting meer ingedrukt is (gestopt met bewegen), zie einde player_move
    bne @animate
    lda #PSTATE_IDLE        ; losgelaten: terug naar stilstaan
    jmp set_player_state    ; (set_player_state keert zelf terug naar updatePlayers)
@animate:
    inc PLAYER_DATA_1 + PLAYER_TIMER, x ; timer + 1
    lda PLAYER_DATA_1 + PLAYER_TIMER, x ; timer ophalen
    cmp #WALK_ANIM_SPEED  
    bcc @done               ; branch if carry clear, springt als timer kleiner dan 6, nog niet tijd vo volgende frame
    lda #0 ; timer resetten 
    sta PLAYER_DATA_1 + PLAYER_TIMER, x ; timer resetten naar 0
    inc PLAYER_DATA_1 + PLAYER_FRAME, x ;  frame counter incrementen
    lda PLAYER_DATA_1 + PLAYER_FRAME, x 
    cmp #(WALK_FRAMES + 1)  ; voorbij het laatste walkingframe??
    bcc @done               ; gaat branchen als frame kleiner is dan 5
    lda #1                  ; ja: terug naar wandelframe 1
    sta PLAYER_DATA_1 + PLAYER_FRAME, x 
@done:
    rts
.endproc

; --- PSTATE_KNOCKED_DOWN: neergeslagen, geen invoer, wacht tot de tijd om is ---
.proc player_knocked_down
    dec PLAYER_DATA_1 + PLAYER_STATE_TIMER, x
    bne @done               ; tijd nog niet om: blijven liggen
    lda #PSTATE_IDLE        ; weer opstaan
    jmp set_player_state
@done:
    rts
.endproc