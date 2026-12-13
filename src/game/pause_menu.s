; tiles (uit tileSet2311.chr)
TILE_BLANK  = $20 ; spatie (zwart)
TILE_BORDER = $03 ; effen vlak in kleur 3 van het palet

; positie en grootte van het vakje (in tiles)
PAUSE_BOX_ROW = 10
PAUSE_BOX_COL = 8
PAUSE_BOX_W   = 16 
PAUSE_BOX_H   = 9

; positie van de tekst
PAUSE_ROW_TITLE    = 12
PAUSE_ROW_CONTINUE = 14
PAUSE_ROW_MENU     = 16
PAUSE_COL_TITLE    = 13
PAUSE_COL_TEXT     = 10


.segment "RODATA"
txt_paused:   .byte "PAUSED", 0
txt_continue: .byte "A: CONTINUE", 0
txt_menu:     .byte "B: MENU", 0

.segment "CODE"

; enter_paused: wordt 1x uitgevoerd op het moment dat we pauzeren
.proc enter_paused
	jsr ppu_off 		; renderen uit want je moet naar ppu schrijven
	jsr hide_sprites
	jsr draw_pause_box 	; teken de box (rand + vulling)
	; macros voor tekst te tekenen
	DRAW_TEXT NAMETABLE_ADDR(PAUSE_ROW_TITLE, PAUSE_COL_TITLE), txt_paused
	DRAW_TEXT NAMETABLE_ADDR(PAUSE_ROW_CONTINUE, PAUSE_COL_TEXT), txt_continue
	DRAW_TEXT NAMETABLE_ADDR(PAUSE_ROW_MENU, PAUSE_COL_TEXT), txt_menu
	rts ; terug naar main loop
.endproc

; state_paused: update terwijl gepauzeerd (1x per frame)
.proc state_paused
    ; A of Start => hervatten
	lda gamepad_new 			; knoppen die net zijn ingedrukt deze frame laden
	and #(PAD_A | PAD_START) 	; A en START button bits overhouden
	beq check_back_to_menu 		; geen van beide is ingedrukt? 
	lda #STATE_PLAYING 			; toch ingedrukt? => laadt nieuwe staat
	jmp change_state 			; change het
check_back_to_menu:
	; B => terug naar het startmenu
	lda gamepad_new
	and #PAD_B
	beq done
	lda #STATE_START_MENU
	jmp change_state
done:
	rts
.endproc


; draw_pause_box: tekent het vakje (rand + lege vulling)
; LET OP: renderen moet uit staan
.proc draw_pause_box
	; text_ppu gebruiken we hier als adres van de huidige rij
	;  reken nametable addres uit van rij 10 en kolom 8 ($2000 + 10*32 +8)
	lda #<NAMETABLE_ADDR(PAUSE_BOX_ROW, PAUSE_BOX_COL) 		; low byte van het begin van de box (rijadres)
	sta text_ppu
	lda #>NAMETABLE_ADDR(PAUSE_BOX_ROW, PAUSE_BOX_COL) 		; high byte van het begin van de box (rijadres)
	sta text_ppu+1

	ldy #0 ; Y = row nummer binnen het vakje
row_loop: 
	bit PPU_STATUS 			; zodat ppu weet om high en lowbyte uit elkaar te halen, ppu weet dat eerstvolgende PPU_ADDR write een highbyte zal zijn (zoals bij maze drawen)
	lda text_ppu+1 			; pak highbyte van het rij adres
	sta PPU_ADDR 			; stuur highbyte naar ppu
	lda text_ppu 			; haal de low byte van het rij adres
	sta PPU_ADDR 			; stuur lowbyte naar ppu (cursor begin van de rij)

	; eerste en laatste row: volledig rand
	cpy #0 					; check als het eerste rij is (y=0?)
	beq border_row 			; zo ja => doe een border row (bovenste rand van het vakje)
	cpy #(PAUSE_BOX_H - 1) 	; is dit de laaste rij?
	beq border_row 			; zo ja => doe een borde row (onderste rand van het vakje)

	; row bestaat hier uit border, lege tiles, border
	lda #TILE_BORDER 		;begint met border tile.
	sta PPU_VRAM_IO			; schrijf linker rand naar ppu
	lda #TILE_BLANK 		; laadt blank tiles voor vulling
	ldx #(PAUSE_BOX_W - 2) 	; breedte box min de randen
inner_loop:
	; de blank tiles op vullen tot x = 0!
	sta PPU_VRAM_IO
	dex
	bne inner_loop
	lda #TILE_BORDER 		; opvulling klaar => laadt nog een bordertile
	sta PPU_VRAM_IO
	jmp next_row 			; volgende rij

border_row:
	lda #TILE_BORDER
	ldx #PAUSE_BOX_W
border_loop:
	sta PPU_VRAM_IO
	dex
	bne border_loop
next_row:
	; adres van de volgende rij: +32 (16-bit optelling, zelfde als in draw_maze)
	lda text_ppu 			; lowbyte rij adres (start van de box in het begin van deze code)
	clc 					; carry clearen voor berekening
	adc #32 				; +32 = nieuwe rij 
	sta text_ppu
	bcc no_carry 			; carry = 0? high byte niet omhoog
	inc text_ppu+1			; carry =1 => high byte omhoog (want lowbyte is overflow (idk als dit juiste term is lol))
no_carry:
	iny 					; volgende rij
	cpy #PAUSE_BOX_H 		; check als we y (hudige r) = max height
	bne row_loop 			; zo nee => teken volgende row
	rts 					; box is done!!!
.endproc

