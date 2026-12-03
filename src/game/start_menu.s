; positie van de teksten (rij, kolom in tiles)
START_ROW_TITLE = 11
START_COL_TITLE = 10 ; "MICRO MAZES" is 11 tiles breed: kolom 10 t/m 20
START_ROW_PRESS = 16
START_COL_PRESS = 10 ; "PRESS START" is ook 11 tiles breed, dus ze staan netjes onder elkaar

.segment "RODATA"
txt_title:       .byte "MICRO MAZES", 0
txt_press_start: .byte "PRESS START", 0

.segment "CODE"

.proc enter_start_menu
	jsr ppu_off         ; renderen uit, zodat we veilig naar de PPU kunnen schrijven
	jsr hide_sprites    ; spelers uit beeld
	jsr clear_nametable ; lege achtergrond, maze ga weg
	DRAW_TEXT NAMETABLE_ADDR(START_ROW_TITLE, START_COL_TITLE), txt_title
	DRAW_TEXT NAMETABLE_ADDR(START_ROW_PRESS, START_COL_PRESS), txt_press_start
	rts
.endproc

; state_start_menu: update in het startmenu, checkt als start wordt gehit om game te starten in mainmenu
.proc state_start_menu
	lda gamepad_new
	and #PAD_START      ; Start net ingedrukt?
	beq done            ; nee: niets doen
	jmp start_new_game  ; ja: nieuw spel starten (zet game_state op STATE_PLAYING)
done:
	rts
.endproc