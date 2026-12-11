.segment "CODE"

; game States
STATE_START_MENU = 0;
STATE_PLAYING = 1
STATE_PAUSED = 2
STATE_GAME_WON= 3

; start_new_game: zet alles klaar voor een nieuw spel en start het
; wordt gebruikt bij het opstarten en bij restart in pauzemenu.
.proc start_new_game
	jsr ppu_off ; renderen uit, zodat we veilig naar de PPU kunnen schrijven
	jsr clear_nametable
	lda #CTRL_BG_A ; tileset vo de game (playing)
	sta ppu_ctrl
	jsr draw_maze
	jsr SR_InitTimer
	jsr initiate_players	;zet de players op vaste plaats declared in player.s
	jsr init_key
	jsr init_wands
	lda #STATE_PLAYING
	sta game_state
	rts
.endproc

; run_state: voert de update van de huidige game state uit (1x per frame)
.proc run_state
	jsr SR_UpdateRandom ; Random voor een random deur
	lda game_state ;; laadt huidige game_state in a
	; vind welke state de huidige is om bijhorende code uit te voeren
	cmp #STATE_START_MENU
	bne not_start_menu ; indien gamestate!= STATE_START_MENU (naar volgende vergelijking)
	jmp state_start_menu ; in start_menu.s
not_start_menu:
	cmp #STATE_PLAYING
	bne not_playing
	jmp state_playing
not_playing:
	cmp #STATE_PAUSED
	bne not_paused
	jmp state_paused
not_paused:
	cmp #STATE_GAME_WON
	bne not_game_won
	jmp state_game_won
not_game_won:
	rts ; doet nog niets lolll
.endproc

; change_state: wissel naar een andere toestand
; In: A = nieuwe state (STATE_xxx)
.proc change_state
	sta game_state ; A blijft behouden na een sta, dus we kunnen er nog mee vergelijken
	cmp #STATE_START_MENU
	bne not_start_menu
	jmp enter_start_menu ; in start_menu.s
not_start_menu:
	cmp #STATE_PAUSED
	bne not_paused
	jmp enter_paused ; in pause_menu.s
not_paused:
	cmp #STATE_PLAYING
	bne not_playing
	jmp enter_playing
not_playing:
	; START_MENU en GAME_WON hebben nog geen enter-actie
	jsr ppu_off
	jsr clear_nametable
	jsr enter_game_won
	rts
.endproc


; STATE_PLAYING
.proc state_playing
	; Start-knop (net ingedrukt) => pauzeren
	lda gamepad_new
	and #PAD_START
	beq not_pause_pressed
	lda #STATE_PAUSED
	jmp change_state ; change_state keert zelf terug naar mainloop
not_pause_pressed:
; game logica
	lda #$00
	sta oamOffset	  ; make offset 0, so sprites are not added without overriding the previous
	jsr updatePlayers ; spelers bewegen
	jsr drawPlayers   ; sprites in OAM zetten
	jsr update_key	  ; check if a player picks up a key
	jsr draw_key	  ; add key sprite to oam
	jsr update_wands
	jsr draw_wands
key_taken:
	jsr SR_UpdateTimer
	jsr SR_CheckIfTimerDone ; call revealDoor hier
	rts
.endproc

; enter_playing
.proc enter_playing
	jsr ppu_off
	lda #CTRL_BG_A
	sta ppu_ctrl
	jsr draw_maze
	rts
.endproc
playerHeight = $40
.proc enter_game_won
	ldx #0

	lda #$20
	pha
	lda #$40
	pha
	lda #$60
	pha
	lda #$80
	pha
	@loop:

	lda #playerHeight
	sta player_data, x
	pla
	clc
	adc #$10
	sta player_data+1, x
	tax
	lda #$10
	txa
	cpx #$40
	bne @loop

	lda key_state
	sec
	sbc #$01
	lsr
	lsr
	lsr
	lsr
	tax
	lda #playerHeight - 8
	sta player_data, x
	rts
.endproc
; ---------------------------------------------------------------
; STATE_GAME_WON (nog niet uitgewerkt)
; ---------------------------------------------------------------
; Plan:
;  - state_playing roept change_state met STATE_GAME_WON aan als de speler de uitgang bereikt
;  - enter_game_won: ppu_off, clear_nametable, "YOU WIN" tekenen
;  - state_game_won: wacht op PAD_START, dan terug naar het startmenu of jsr start_new_game
.proc state_game_won
	jsr drawPlayers

	rts
.endproc

;  STATE_PAUSED EN ENTER_PAUSED staanin pause_menu.s