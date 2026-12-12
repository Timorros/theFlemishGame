.segment "CODE"

; De verschillende game States
STATE_START_MENU = 0;
STATE_PLAYING = 1
STATE_PAUSED = 2
STATE_GAME_WON= 3

; start_new_game: zet alles klaar voor een nieuw spel (na de start menu) en start het
; wordt gebruikt na klikken start in main menu
.proc start_new_game
	jsr ppu_off 			; renderen uit, zodat we veilig naar de PPU kunnen schrijven
	jsr clear_nametable 	; clear het scherm
	lda #CTRL_BG_A 			;switchen naar tileset vo de game (playing)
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

; run_state: voert de update van de huidige game state uit
.proc run_state
	jsr SR_UpdateRandom 		; Random voor een random deur
	lda game_state 				;; laadt huidige game_state in a
	; vind welke state de huidige is om bijhorende code uit te voeren
	cmp #STATE_START_MENU
	bne check_playing			; indien gamestate!= STATE_START_MENU (naar volgende vergelijking)
	jmp state_start_menu 		; code uitvoeren van start menu (in start_menu.s)
check_playing:
	cmp #STATE_PLAYING 			; check als de state playing is
	bne check_paused
	jmp state_playing
check_paused:
	cmp #STATE_PAUSED 			; check als de game gepauseerd is
	bne check_game_won
	jmp state_paused
check_game_won:
	cmp #STATE_GAME_WON			; check als end screen is
	bne exit
	jmp state_game_won
exit:
	rts ; doet nog niets lolll
.endproc

; change_state: wissel naar een andere toestand en voor enter instructie van die state uit
; In reg A = nieuwe state (laadt vooraf in)
.proc change_state
	sta game_state 			; store de nieuwe gamestate
	cmp #STATE_START_MENU
	bne check_paused
	jmp enter_start_menu	; in start_menu.s
check_paused:
	cmp #STATE_PAUSED
	bne check_playing
	jmp enter_paused		; in pause_menu.s
check_playing:
	cmp #STATE_PLAYING
	bne exit
	jmp enter_playing
exit:
	rts
.endproc


; STATE_PLAYING
.proc state_playing
	; Start-knop (net ingedrukt) => pauzeren
	lda gamepad_new 
	and #PAD_START
	beq do_game_logic	; reg A zal $00 zijn als start niet is ingedrukt => branch
	lda #STATE_PAUSED
	jmp change_state
do_game_logic:
; game logica
	lda #$00
	sta oamOffset	  	; make offset 0, so sprites are not added without overriding the previous
	jsr updatePlayers 	; spelers bewegen
	jsr drawPlayers   	; sprites in OAM zetten
	jsr update_key	  	; check if a player picks up a key
	jsr draw_key	  	; add key sprite to oam
	jsr update_wands	
	jsr draw_wands
	jsr draw_wands_ui	; draw de wands in de UI boven de maze
key_taken:
	jsr SR_UpdateTimer
	jsr SR_CheckIfTimerDone ; call revealDoor hier
	rts
.endproc

; enter_playing
.proc enter_playing
	jsr ppu_off
	lda #CTRL_BG_A		;laadt TILESET A in
	sta ppu_ctrl
	jsr draw_maze
	jsr SR_RequestDoorDraw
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