; Instellingen voor animaties en states van players
WALK_FRAMES     = 4     ; walkframes: tiles 1 tot 4 (D1-D4, E1-E4, F1-F4)
WALK_ANIM_SPEED = 6     ; hoeveel frames walkanimation blijft staan

FLIP_LEFT       = $40   ; sprite-attribute bit 6 staat aan = horizontaal spiegelen
FLIP_RIGHT      = $00

KNOCKED_FRAME    = 6    ; frame D6, E5, F5 in tilesheet
KNOCKED_DURATION = 180  ; hoeveel frames de speler knocked blijft

POWERUP_DURATION   = 10 ; hoe lang de powerup duurt
POWERUP_FPS       = 50  ; frames per seconde
POWERUP_TEST_MODE = 0   ; vo permenent wand powerup te doen
SHOT_SPEED        = 3 

SHOT_TILE         = $91 ; tile van het projectiel in de .chr


.segment "CODE"
.proc initiate_players
; de positie relatief tot de nametable, een tile verspringt per 8
    P1_POSX = $08
    P1_POSY = $17
    P2_POSX = $F0
    P2_POSY = $17
    P3_POSX = $08
    P3_POSY = $D7
    P4_POSX = $F0
    P4_POSY = $D7

    ldx #0                      ; alle spelergegevens eerst op 0 zetten
    lda #0                      ; (knoppen, frame, timer, flip, toestand = idle)
reset_player_data:              ; zet alle 32 bytes van player_data op 0 
    sta player_data, x
    inx
    cpx #(PLAYER_SIZE * PLAYER_COUNT)   ; 8*4 = 32 bytes
    bne reset_player_data               ; verder loopen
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

set_player_pallettes:
    lda #$0
    sta PLAYER_DATA_1 + PLAYER_PALETTE
    sta PLAYER_DATA_2 + PLAYER_PALETTE
    sta PLAYER_DATA_3 + PLAYER_PALETTE
    lda #$1                 ; player 4 gebruikt andere pallette
    sta PLAYER_DATA_4 + PLAYER_PALETTE

    rts
.endproc

.proc drawPlayers
;Teken de spelers en hun active shots
; locaties in patterntables
HOOD_SPRITE1 = $D0
HOOD_SPRITE2 = $E0
HOOD_SPRITE3 = $F0
HOOD_SPRITE4 = $D0
FACE_SPRITE = $C0

push_sprite_indexes_on_stack:
    lda #HOOD_SPRITE4        ;push sprite indexes in reverse order on stack to be used later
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
    lda PLAYER_DATA_1, y                ; laadt de y-pos van speler + Y  in A
    sta oam, x                          ; load y pos (speler) in byte 0 van huidige sprite in oam

    inx                                 ; increment x om positie te verhogen in oam naar byte 1 (tilenummer) 
    pla                                 ; haal de hood (basis frame) van de speler van de stack en steek in A
    clc                                 ; reset de carry vlag naar 0 (voor optelling)    

    ; PLAYER_FRAME is hier een constante (=3) om altijd de huidige playerframe op te halen uit PLAYER_DATA                           
    adc PLAYER_DATA_1 + PLAYER_ANIM_FRAME, y    ; y bepaalt de huidige speler. Nu bevat A het juiste tilenummer (juiste frame)
    sta oam, x                                  ; tilenummer staat nu in byte 1 van sprite

    inx                                         ; attributen
    lda PLAYER_DATA_1 + PLAYER_PALETTE, y       ; pallette van speler ophalen
    ora PLAYER_DATA_1 + PLAYER_FLIP, y          ; attribuut byte samenstellen met juiste palette en playerflip van speler (6de byte)
    sta oam, x                                  ; schrijf attribuut byte 
   
    inx                                         ; byte 3 => x-pos in oam
    iny                                         ; om byte 1 in player_data te accessen (de x-pos)
    lda PLAYER_DATA_1, y                        ; x pos in A steken van huidige speler
    sta oam, x                                  ; schrijf de x-pos

    inx                                         ; wijst naar volgende sprite z'n byte 0 voor volgende iteratie
    tya                                         ; huidige player_data offset in a steken                             
    clc                                         ; carry resetten
    adc #(PLAYER_SIZE - 1)                      ; voor volgende speler in player_data te addressen, bv in iteratie 0 => 0 + 7= 8
    tay                                         ; a weer in y steken
    cpy #(PLAYER_SIZE * PLAYER_COUNT)           ; check als y (huidige player_data offset) = player_size* player_count
    ; => gwn om te checken als alle spelers aan de beurt zijn gekomen

    bne @iter                                   ; if not, nog ke
    ldy #$00                                    ; y terug naar speler 1 voor player_data om drawface te doen

; nu faces tekenen (enkel palette 1) 
@drawFace:
    lda PLAYER_DATA_1, y                ; y-pos van speler laden in reg A
    sta oam, x                          ;schrijf y-pos

    inx                                 ; tilenummer
    lda #FACE_SPRITE
    clc                                 ; clear carry voor de berekening                               
    adc PLAYER_DATA_1 + PLAYER_ANIM_FRAME, y ; tilenummer ophalen ophalen op basis van huidge frame van speler
    sta oam, x                          ;schrijf tile nummer

    inx                                 ; attributten
    lda #$01
    ora PLAYER_DATA_1 + PLAYER_FLIP, y  ; attribuut byte samen stellen met palette 1 en kijken als het geflipt moet zijn
    sta oam, x                          ; attribuut byte schrijven

    inx                                 ; x-pos
    iny                                 ; om byte 1 in player_data te accessen (de x-pos)
    lda PLAYER_DATA_1, y
    sta oam, x                          ; x-pos schrijven

    inx                                 ; wijst naar volgende sprite z'n byte 0 voor volgende iteratie
    tya  
    clc
    adc #(PLAYER_SIZE - 1)
    tay
    cpy #(PLAYER_SIZE * PLAYER_COUNT)   ; check als alle spelers aan de buurt zijn geweest
    bne @drawFace

    ldy #$00                            ; preparen vo drawShots (bij speler 1 beginnen)
@drawShots: 
; over alle shots loopen
    lda PLAYER_DATA_1 + PLAYER_SHOT_DIR, y      ; PlayerShotDirection ophalen uit playerdata van huidige spelere
    beq @hideShot                               ; player_shot_dir = 0? => geen projectile active dus hiden

    lda PLAYER_DATA_1 + PLAYER_SHOT_Y, y        ; y-pos projectile ophalen
    sta oam, x                                  ; schrijf y-pos na oam

    inx                                         ; tilenummer
    tya                                         ; Y =0, 16, 32 of 48 (offset van de players in player_data)
    ;delen door 16 met lsr om 0, 1, 2 of 3 te bekomen voor tileoffset van de shot in de tilemap
    lsr 
    lsr
    lsr
    lsr
    clc
    adc #SHOT_TILE
    sta oam, x                                  ; tile van projectile naar oam schrijven

    inx                                         ; attributes (pallete)
    tya                                         ;copy y naar a (offset van deze speler in player_data)
    lda PLAYER_DATA_1 + PLAYER_PALETTE, y
    sta oam, x

    inx                                         ; x-pos
    lda PLAYER_DATA_1 + PLAYER_SHOT_X, y
    sta oam, x                                  ; x-pos van projectile schrijven naar oam

    inx                                         ; byte 0 volgende sprite
    jmp @nextShot
@hideShot:
    lda #$FF                                    ; buiten beeld
    sta oam, x                                  ; y-pos van projectile naar oam schrijven
    inx                                         ; tilenummer skippen
    inx                                         ; attributes skippen
    inx                                         ; x-pos skippen
    inx                                         ; volgende sprite
 
@nextShot:
    tya ; 
    clc                                 ; clear carry vo berekeningen
    adc #PLAYER_SIZE                    ; adress volgende speler
    tay                                 ; a weer naar y
    cpy #(PLAYER_SIZE * PLAYER_COUNT)   ; check als alle spelers aan beurt zijn geweest
    bne @drawShots
    stx oamOffset
    rts
.endproc

; ---------------------------------------------------------------
; Toestanden van een speler (PSTATE_IDLE, PSTATE_WALKING, PSTATE_KNOCKED_DOWN)
; X = offset van de speler in player_data
; Changen van toestand is via set_player_state.
; ---------------------------------------------------------------
.proc updatePlayers
    ldx #0                              ; X = offset in player_data, begin bij speler 1
@loop:
    lda PLAYER_DATA_1 + PLAYER_STATE, x ; haal de player state op
    cmp #PSTATE_IDLE 
    bne @checkWalking
    jsr player_idle                     ; indien player state = idle
    jmp @next
@checkWalking:
    cmp #PSTATE_WALKING
    bne @checkKnockedDown
    jsr player_walking                  ;indien player state = walking
    jmp @next
@checkKnockedDown:
    cmp #PSTATE_KNOCKED_DOWN
    bne @next              
    jsr player_knocked_down
@next:
    jsr player_powerup                          ; update player powerup
    jsr player_shot_update                      ; update player wand shot

    ; previous buttons setten ;om auto fire niet mogelijk te maken bij schieten van projectile (zie player_powerup)
    lda PLAYER_DATA_1 + PLAYER_BUTTONS, x       
    sta PLAYER_DATA_1 + PLAYER_PREV_BUTTONS, x  ; voor 'net ingedrukt' volgende frame

    txa
    clc
    adc #PLAYER_SIZE                            ; naar de volgende speler in player_data
    tax
    cpx #(PLAYER_SIZE * PLAYER_COUNT)           ; checken als alle spelers aan de buurt zijn geweest
    bne @loop
    rts
.endproc

; set_player_state: wissel de toestand van 1 speler en voer de enter in corresponderende action uit
; In: A = nieuwe state, X = offset in player_data 
.proc set_player_state
    sta PLAYER_DATA_1 + PLAYER_STATE, x
    tay                                      ; Y = nieuwe state (om mee te vergelijken)
    lda #0
    sta PLAYER_DATA_1 + PLAYER_ANIM_TIMER, x ; animationcounter altijd resetten

    cpy #PSTATE_WALKING
    bne @checkKnockedDown
    ; is walking
    lda #1                                   ; begin bij frame 1 (start walking frame)
    sta PLAYER_DATA_1 + PLAYER_ANIM_FRAME, x
    rts
@checkKnockedDown:
    cpy #PSTATE_KNOCKED_DOWN
    bne @idle
    ; is knocked
    lda #KNOCKED_FRAME      
    sta PLAYER_DATA_1 + PLAYER_ANIM_FRAME, x
    lda #KNOCKED_DURATION   
    sta PLAYER_DATA_1 + PLAYER_KNOCKED_TIMER, x ; player knocked down duration schrijven

    ;hit sound effect spelen
    lda #FAMISTUDIO_SFX_CH1
    sta sfx_channel
    lda #SFX_HIT
    jsr play_sfx
    rts
@idle:
    lda #0                  ; stilstaan: frame 0
    sta PLAYER_DATA_1 + PLAYER_ANIM_FRAME, x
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

    lda #PAD_U ; U ingedrukt => inladen                  
    sta PLAYER_DATA_1 + PLAYER_AIM, x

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
    lda (temp_calc_buffer), y   ;get the tile number (#$00 is walkable space)
    ;------------------------ ------------------------ ------------------------  begin rare dingen
    jsr SR_CheckExit ; Check als het spel kan eindigen 
    ;------------------------ ------------------------ ------------------------   einde rare dingen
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

    lda #PAD_D ; down is ingedrukt => inladen                      
    sta PLAYER_DATA_1 + PLAYER_AIM, x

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
    jsr SR_CheckExit
    bne @notDown  ;look if tile is walkable: if not don't move up
    lda PLAYER_DATA_1 + PLAYER_Y, x          ;load y position
    clc         ;clear carry to only add walkspeed
    adc #walkSpeed              ;move sprite up
    sta PLAYER_DATA_1 + PLAYER_Y, x          ;save new position
@notDown:
    lda PLAYER_DATA_1 + PLAYER_BUTTONS, x
    and #PAD_L ;enkel left bit overhouden
    beq @notLeft

    lda #PAD_L  ; left is ingedrukt => inladen                   
    sta PLAYER_DATA_1 + PLAYER_AIM, x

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
    jsr SR_CheckExit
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

    lda #PAD_R      ; R is ingedrukt => inladen                        
    sta PLAYER_DATA_1 + PLAYER_AIM, x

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
    jsr SR_CheckExit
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
  
;idle state
.proc player_idle                           ; voor 1 enkele speler uitvoeren
    lda PLAYER_DATA_1 + PLAYER_BUTTONS, x   ; button byte ophalen
    and #(PAD_U | PAD_D | PAD_L | PAD_R) 
    beq @done                               ; geen richting ingedrukt: idle blijven
    lda #PSTATE_WALKING                     ; wel richting ingedrukt, walking state in A laden
    jsr set_player_state 
    jsr player_move                         ; meteen al bewegen
@done:
    rts
.endproc

; walking state
.proc player_walking
    jsr player_move         ; A = 0 als er geen richting meer ingedrukt is (gestopt met bewegen), zie einde player_move
    bne @animate
    lda #PSTATE_IDLE        ; dpad niet ingedrukt => terug naar idle
    jmp set_player_state    ; (set_player_state keert zelf terug naar updatePlayers)
@animate:
    inc PLAYER_DATA_1 + PLAYER_ANIM_TIMER, x ; timer + 1
    lda PLAYER_DATA_1 + PLAYER_ANIM_TIMER, x ; timer ophalen
    cmp #WALK_ANIM_SPEED                     ; check als animation timer kleiner is dan walk_animation_speed
    bcc @done                                ; branch if carry clear, springt als timer kleiner dan 6, nog niet tijd vo volgende frame
    lda #0                                   ; timer resetten 
    sta PLAYER_DATA_1 + PLAYER_ANIM_TIMER, x ; timer resetten naar 0
    inc PLAYER_DATA_1 + PLAYER_ANIM_FRAME, x ; frame counter incrementen
    lda PLAYER_DATA_1 + PLAYER_ANIM_FRAME, x 
    cmp #(WALK_FRAMES + 1)                   ; voorbij het laatste walkingframe??
    bcc @done                                ; gaat branchen als frame kleiner is dan 5
    lda #1                                   ; ja: terug naar wandelframe 1
    sta PLAYER_DATA_1 + PLAYER_ANIM_FRAME, x 
@done:
    rts
.endproc

;knockded down state
.proc player_knocked_down
    dec PLAYER_DATA_1 + PLAYER_KNOCKED_TIMER, x     ; zet zero flag naar 1 als timer 0 is
    bne @loop                                       ; zero flag = 1 => niet branchen dus player naar idle doen
    lda #PSTATE_IDLE
    jmp set_player_state
@loop:
    rts
.endproc

; give_powerup: geef een speler de powerup (X = offset in player_data)
.proc give_powerup
    lda #POWERUP_DURATION
    sta PLAYER_DATA_1 + PLAYER_POWER_SECS, x    ; hoeveel seconde de powerup nog duurt
    lda #0 
    sta PLAYER_DATA_1 + PLAYER_POWER_FRAMES, x  ; frame counter van powerup resetten ()
    rts
.endproc

; player_powerup: powerup-timer aftellen en schieten als A net is ingedrukt
.proc player_powerup
;powerup-timer reducen
    lda PLAYER_DATA_1 + PLAYER_POWER_SECS, x ; 
    beq @done                                   ; geen powerup actief als power_secs = 0

    inc PLAYER_DATA_1 + PLAYER_POWER_FRAMES, x
    lda PLAYER_DATA_1 + PLAYER_POWER_FRAMES, x
    cmp #POWERUP_FPS
    bcc @canShoot                               ; nog geen seconde voorbij

    lda #0
    sta PLAYER_DATA_1 + PLAYER_POWER_FRAMES, x  ; frame counter resetten
    dec PLAYER_DATA_1 + PLAYER_POWER_SECS, x
    beq @done                                   ; seconden op: powerup voorbij

@canShoot:
    lda PLAYER_DATA_1 + PLAYER_STATE, x
    cmp #PSTATE_KNOCKED_DOWN
    beq @done                                   ; als player knocked is, disable powerup

    lda PLAYER_DATA_1 + PLAYER_SHOT_DIR, x
    bne @done                                   ; er is al een projectile!

    ; om auto fire (door a in te houden) tegen te gaan
    lda PLAYER_DATA_1 + PLAYER_PREV_BUTTONS, x  ; haal knoppen vorige frame op
    eor #$FF                                    ; bits omdraaien => 1 = knop was vorige frame NIET ingedrukt
    and PLAYER_DATA_1 + PLAYER_BUTTONS, x       ; bits overhouden die nu zijn ingedrukt!
    and #PAD_A                                  ; alleen A bit overhouden
    beq @done

    lda PLAYER_DATA_1 + PLAYER_AIM, x
    sta PLAYER_DATA_1 + PLAYER_SHOT_DIR, x      ; shot direction schrijven
    lda PLAYER_DATA_1 + PLAYER_Y, x
    sta PLAYER_DATA_1 + PLAYER_SHOT_Y, x        ; y-pos zetten shot
    lda PLAYER_DATA_1 + PLAYER_X, x 
    sta PLAYER_DATA_1 + PLAYER_SHOT_X, x        ; x-pos zetten shot!!!
    
    ;attack sound effect afspelen!
    lda #FAMISTUDIO_SFX_CH0
    sta sfx_channel
    lda #SFX_ATTACK
    jsr play_sfx
@done:
    rts
.endproc

; player_shot_update: beweegt het projectiel van 1 speler en controleert muren en tegenstanders
.proc player_shot_update
    lda PLAYER_DATA_1 + PLAYER_SHOT_DIR, x
    bne @shot_active                        ; check als shot_dir = 0
    rts                                     ; geen projectile actief
@shot_active:
    and #PAD_U                              ; is U shot direction?
    beq @checkDownDirection
    lda PLAYER_DATA_1 + PLAYER_SHOT_Y, x    ; y pos inladen
    sec                                     ; set carry vo aftrekking
    sbc #SHOT_SPEED                         ; substract met shot_speed
    sta PLAYER_DATA_1 + PLAYER_SHOT_Y, x    ; y pos schrijven
@checkDownDirection:                        ; zie bovenste vo uitleg
    lda PLAYER_DATA_1 + PLAYER_SHOT_DIR, x
    and #PAD_D
    beq @checkLeftDirection
    lda PLAYER_DATA_1 + PLAYER_SHOT_Y, x
    clc
    adc #SHOT_SPEED
    sta PLAYER_DATA_1 + PLAYER_SHOT_Y, x
@checkLeftDirection: ; idem
    lda PLAYER_DATA_1 + PLAYER_SHOT_DIR, x
    and #PAD_L
    beq @checkRightDirection
    lda PLAYER_DATA_1 + PLAYER_SHOT_X, x
    sec
    sbc #SHOT_SPEED
    sta PLAYER_DATA_1 + PLAYER_SHOT_X, x
@checkRightDirection:; idem
    lda PLAYER_DATA_1 + PLAYER_SHOT_DIR, x
    and #PAD_R
    beq @checkIfHit
    lda PLAYER_DATA_1 + PLAYER_SHOT_X, x
    clc
    adc #SHOT_SPEED
    sta PLAYER_DATA_1 + PLAYER_SHOT_X, x
@checkIfHit: ; checken als het muur raakt of speler
    ;check in welke tile het projectile zit (row)
    lda PLAYER_DATA_1 + PLAYER_SHOT_Y, x    ; pak y-positie
    clc                                     ; clear carry voor optellingen
    adc #$04                                ; +4 midden voor het midden van projectile te krijgen
    lsr
    lsr
    lsr                                     ; delen door 8 => tile-row vo get maze_tile_y_index
    tay                                     ; naar y voor volgende label (maze_tile_y_index)
    jsr get_maze_tile_y_index
    ; check in welke tile het projectile zit (kollom)
    lda PLAYER_DATA_1 + PLAYER_SHOT_X, x
    clc
    adc #$04                                ; +4 vo midden van het projectile te krijgen
    lsr
    lsr
    lsr                                     ; delen door 8 => tile kollom
    tay                                     ; Y = KOLLOM
    ; get_maze_tile_y_index zet addres van de rij uit maze_layout in temp_calc_buffer
    lda (temp_calc_buffer), y               ; met () haal de row op en doe die plus y(de kollom) = mazecell waarde 
    beq @checkPlayers                       ; 0 = vloer tile=> check als het spelers raakt
    ; projectile raakt een muur
    lda #0
    sta PLAYER_DATA_1 + PLAYER_SHOT_DIR, x  ; muur: projectiel is weg
    rts
; raakt het een speler?
@checkPlayers:
    stx temp_calc_buffer                    ; offset van de schutter bewaren in temp_calc_buffer (om zichzelf over te slaan)
    ldy #0
@targetLoop:
    cpy temp_calc_buffer                    ; compare y(offset) met schutter 
    beq @nextTarget                         ; dit is de player die schiet zelf (dus naar volgende gaan)

    lda PLAYER_DATA_1 + PLAYER_STATE, y
    cmp #PSTATE_KNOCKED_DOWN
    beq @nextTarget                         ; is al knocked

    ; verschil tussen projectiel-y en speler-y kleiner dan 8?
    lda PLAYER_DATA_1 + PLAYER_SHOT_Y, x    ;y-pos van projectile ophalen
    sec                                     ; set carry
    sbc PLAYER_DATA_1 + PLAYER_Y, y         ; - speler-y
    bcs @yPositive                          ; projectiel is onder de speler dus resultaat is positief gwn naar yPositive 
    ;projectile is boven de speler dus willen we absolute waarde
    eor #$FF                                ; negatief: absolute waarde
    adc #1
@yPositive:
    cmp #8                                  ; check als het minder dan 8 is het verschil tussen palyer en projectile
    bcs @nextTarget                         ; gemist
    
    ; verschil tussen projectiel-x en speler x kleiner dan 8?
    lda PLAYER_DATA_1 + PLAYER_SHOT_X, x    ; projectiel-X - speler-X < 8 ?
    sec
    sbc PLAYER_DATA_1 + PLAYER_X, y         ; - speler x
    bcs @xPositive                          ; als projectiel rechts van speler is (xpositive)
    ; projectile is links van speler dus willen we absolute waarde
    eor #$FF                                
    adc #1
@xPositive:
    cmp #8                                  ; check als verschil kleiner is dan 8
    bcs @nextTarget
    ;HIT
    lda #0                                  
    sta PLAYER_DATA_1 + PLAYER_SHOT_DIR, x  ; disable het shot
    txa
    pha                                     ; offset van de schutter bewaren op stack
    tya                                     ; offset van hit player van y naar a doen
    tax                                     ; X = hit player (moet in x zitten voor set_player_state)
    lda #PSTATE_KNOCKED_DOWN
    jsr set_player_state
    pla                                     ; offset van schutter van stack halen
    tax                                     ; terug in x zetten (voor updatePlayers correct verder te zetten)
    rts
@nextTarget:
; check als alles spelers aan beurt zijn geweest
    tya
    clc
    adc #PLAYER_SIZE
    tay
    cpy #(PLAYER_SIZE * PLAYER_COUNT)
    bne @targetLoop
    rts
.endproc

; Check als de tile een exit tile is, als het zo is, check als de speler de sleutel heeft op te winnen.
SR_CheckExit:
    cmp #MAZE_EXIT ; Is het een exit tile?
    bne @EndCheckExit ; Branch als het geen exit tile is.
    ;----------------------------------------------------------------------------------
    txa ; copy x naar a om naar stack te pushen
    pha ; push naar stack
    tya ; hetzelfde met y
    pha ; hetzelfde met y
    ;----------------------------------------------------------------------------------
    ; Wel exit tile.
    ; Sla het adres van de tile op in X en Y
    tya
    clc
    adc temp_calc_buffer
    tax ; X = LOW byte

    lda temp_calc_buffer + 1
    adc #0 ; add carry
    tay ; Y = high byte
    
    ; Nu is HI in Y en LO in X
    ;----------------------------------------------------------------------------------
    ; Vergelijk de bytes in X and Y met doorLocation
    ; Check LO tile met LO 1 van doorLocation

    txa ; Load LO in A
    cmp door_Location ; Vergelijk met eerste LO
    
    bne @CheckSecondDoor ; Branch als het niet de eerste tile is.
    ; Eerste byte is juist
    
    tya ; Get HI byte
    cmp door_Location + 1 ; Vergelijk met eerste HI
    beq @CheckPlayerHasKey ; Exit is open
    ; Niet gelijk.
    ; Gaat automatisch naar CheckSecondDoor
    ;----------------------------------------------------------------------------------
    ; Eerste niet juist, tweede tile checken dus
    @CheckSecondDoor: ; tweede tile checken

    txa ; Haalt low byte opnieuw op
    cmp door_Location + 2 ; Vergelijk met tweede LO
    bne @CantExit ; Ook niet tweede tile
    tya ; Haalt high byte op
    cmp door_Location + 3 ; Vergelijk met tweede HI
    beq @CheckPlayerHasKey ; Exit is open

    ; Gaat automatisch naar CantExit
    ;----------------------------------------------------------------------------------
    @CantExit:
    ; Fix registers
    pla
    tay
    pla
    tax
    lda (temp_calc_buffer), y   ;get the tile number again (#$00 is walkable space)
    RTS

    @CheckPlayerHasKey: ; Open exit, check key
    ; haalt X en Y registers terug op en pushed opnieuw op stack
    pla
    tay

    pla
    tax

    pha ; pushed X opnieuw op stack

    tya ; hetzelfde met y
    pha

    ; y gebruikt na deze subroutine
    ; X = speler * player_size
    ; X in A nu
    txa
    ldy #0
    ; A register = player size index
    ; Y register = proper player index
    @GetPlayerIndex:
    cmp #0
    beq :+ ; als A register 0 is
    iny
    sec ; set carry flag
    sbc #PLAYER_SIZE
    jmp @GetPlayerIndex

    : ; Conpare retrieved index with key_state
    iny ; 0-3 => 1-4 for key_state
    tya
    cmp key_state
    beq @WON
    pla
    tay
    pla
    tax
    jmp @EndCheckExit
    @WON:
    ; SPELER HEEFT GEWONNEN
    pla
    pla
    lda #STATE_GAME_WON ; begin in het startmenu
    jsr change_state
    RTS

    @EndCheckExit:
    lda (temp_calc_buffer), y   ;get the tile number again (#$00 is walkable space)
    RTS