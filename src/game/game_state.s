.segment "CODE"

; game States
STATE_START_MENU = 0;
STATE_PLAYING = 1
STATE_PAUSED = 2
STATE_GAME_WON= 3

; start_new_game: zet alles klaar voor een nieuw spel en start het
; Gebruikt bij het opstarten en bij 'Restart' in het pauzemenu.
.proc start_new_game
	jsr ppu_off ; renderen uit, zodat we veilig naar de PPU kunnen schrijven
	jsr clear_nametable
	jsr draw_maze
	; TODO: V speler terug op de startpositie zetten
	jsr initiate_players	;zet de players op vaste plaats declared in player.s
	; TODO: timer/score/enz. resetten
	lda #STATE_PLAYING
	sta game_state
	rts
.endproc

; run_state: voert de update van de huidige game state uit (1x per frame)
.proc run_state
	lda game_state ;; laadt huidige game_state in a
	; vind welke state de huidige is om bijhorende code uit te voeren
	cmp #STATE_START_MENU
	bne not_start_menu ; indien gamestate!= STATE_START_MENU (naar volgende vergelijking)
	jmp state_start_menu ; (de state-routine eindigt met rts en keert terug naar mainloop)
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

	cmp #STATE_PAUSED
	bne not_paused
	jmp enter_paused ; in pause_menu.s
not_paused:

	cmp #STATE_PLAYING
	bne not_playing
	jmp enter_playing
not_playing:

	; START_MENU en GAME_WON hebben nog geen enter-actie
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

	rts
.endproc

; enter_playing: wordt uitgevoerd bij het hervatten na een pauze
; Het pauzevakje staat in de nametable over de maze heen, dus we tekenen de maze opnieuw.
.proc enter_playing
	jsr ppu_off
	jsr draw_maze
	; TODO: sprites weer zichtbaar maken (zie enter_paused)
	rts
.endproc

; ---------------------------------------------------------------
; STATE_START_MENU (nog niet uitgewerkt)
; ---------------------------------------------------------------
; Plan:
;  - main zet game_state op STATE_START_MENU i.p.v. start_new_game aan te roepen
;  - enter_start_menu: ppu_off, clear_nametable, titel + "PRESS START" tekenen
;  - state_start_menu: wacht op PAD_START in gamepad_new, dan jsr start_new_game
.proc state_start_menu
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
	rts
.endproc

;  STATE_PAUSED EN ENTER_PAUSED staanin pause_menu.s