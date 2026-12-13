; het logo is een blok van 23 tiles breed en 13 rijen hoog ("Micro", lege rij, "Mazes")
LOGO_W   = 23
LOGO_H   = 13
LOGO_ROW = 4   ; position
LOGO_COL = 4   ; position

; PRESS START staat onder het logo
START_ROW_PRESS = 21
START_COL_PRESS = 10      


.segment "RODATA"
txt_press_start: .byte $04,$05,$06,$07,$07,$0A,$07,$08,$09,$05,$08, 0 ; geen 0 vo spatie, drawtext stopt dan

; tiles uit tileset vo logo
logo_tiles:
	.byte $10,$11,$12,$13,$14,$15,$00,$18,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.byte $20,$21,$22,$23,$24,$25,$27,$28,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.byte $30,$31,$32,$33,$34,$35,$00,$38,$00,$3A,$3B,$3C,$70,$71,$72,$73,$74,$75,$76,$77,$00,$00,$00
	.byte $40,$41,$42,$43,$44,$45,$00,$48,$49,$4A,$4B,$00,$80,$81,$82,$83,$84,$85,$86,$87,$00,$00,$00
	.byte $50,$51,$52,$53,$54,$55,$00,$58,$00,$5A,$5B,$00,$00,$91,$92,$00,$94,$95,$96,$97,$00,$00,$00
	.byte $60,$61,$62,$63,$00,$65,$00,$68,$00,$6A,$6B,$6C,$00,$A1,$A2,$00,$A4,$A5,$A6,$A7,$00,$00,$00
	.byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.byte $10,$11,$12,$13,$14,$15,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.byte $20,$21,$22,$23,$24,$25,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	.byte $30,$31,$32,$33,$34,$35,$00,$78,$79,$7A,$BC,$7B,$7C,$7D,$00,$B1,$B2,$B3,$B4,$B5,$B6,$B7,$B8
	.byte $40,$41,$42,$43,$44,$45,$C0,$88,$89,$8A,$CC,$00,$8C,$8D,$C0,$C1,$C2,$C3,$C4,$C5,$C6,$C7,$00
	.byte $50,$51,$52,$53,$54,$55,$00,$98,$99,$9A,$00,$9B,$9C,$00,$00,$D1,$D2,$D3,$00,$00,$D6,$D7,$D8
	.byte $60,$61,$62,$63,$00,$65,$00,$A8,$A9,$AA,$00,$AB,$AC,$AD,$AE,$E1,$E2,$E3,$E4,$E5,$E6,$E7,$E8

.segment "CODE"

.proc enter_start_menu
	jsr ppu_off         ; renderen uit, zodat we veilig naar de PPU kunnen schrijven
	jsr hide_sprites    ; spelers uit beeld
	jsr clear_nametable ; lege achtergrond, maze ga weg
	lda #CTRL_BG_B      ; achtergrond uit tileset B (logo en letters)
	sta ppu_ctrl        ; de NMI zet dit in PPU_CONTROL zodra renderen terug aangaat
	jsr set_menu_palette
	jsr draw_logo
	DRAW_TEXT NAMETABLE_ADDR(START_ROW_PRESS, START_COL_PRESS), txt_press_start

	lda #0 ; song intro
	jsr play_music
	rts
.endproc

; set_menu_palette: vult de hele attribute table met MENU_PALETTE (renderen moet uit staan)
.proc set_menu_palette
	bit PPU_STATUS      	; reset write-latch
	; schrijven naar attribute table (nametable 0), begint op 23C0
	lda #$23
	sta PPU_ADDR
	lda #$C0
	sta PPU_ADDR

	lda #$FF 			; ofwel %11111111 (per 4 metatiles, bits 0-1: metatile links boven, bits 2-3: metatile rechtsboven,... ) zo juiste pallette meegeven
	ldx #64             ; attribute table is 64 bytes groot (teller)
loop:
	sta PPU_VRAM_IO 	; schrijf a naar PPU_VRAM_IO (verhoogt het addres zelf met 1 na schrijven)
	dex 				; x decreasen tot de volledige attribute table aan de beurt is geweest!!!
	bne loop
	rts
.endproc

; draw_logo: tekent het logo rij per rij, renderen moet uit staan
.proc draw_logo
	lda #<logo_tiles    						; low byte van het address van logo_tiles
	sta text_ptr 								; in text_ptr opslaan
	lda #>logo_tiles 							; high byte
	sta text_ptr+1 								; high byte schrijven naar text_ptr+1 => text_ptr bevat nu address naar eerste tile.
	lda #<NAMETABLE_ADDR(LOGO_ROW, LOGO_COL) 	; rekent nametable address uit ($2000 + row * 32 + collumn)
	sta text_ppu 								; remember het nametable address om naar toe te tekenen
	lda #>NAMETABLE_ADDR(LOGO_ROW, LOGO_COL)
	sta text_ppu+1
	lda #LOGO_H
	sta temp_calc_buffer 						; row counter (hoeveel rijen er nog moeten)
row_loop:
	bit PPU_STATUS      ; reset write-latch
	; ppu address op begin van de rij zetten
	lda text_ppu+1
	sta PPU_ADDR        ; high byte eerst
	lda text_ppu
	sta PPU_ADDR        ; dan low byte

	ldy #0              ; Y = kolom in deze rij
col_loop:
	lda (text_ptr), y   ; leest byte (juiste tile_id) op text_ptr + y
	sta PPU_VRAM_IO     ; PPU-adres schuift zelf 1 op bij schrijven
	iny 				; volgende kollom
	cpy #LOGO_W 		; check als we al aan de width van logo zitten
	bne col_loop 		; nog niet gelijk aan Logo_w? => Zero flag 0 => branchen terug naar col_loop

	; rij volledig getekend nu, op naar volgende rij door text_ptr + LOGO_W te doen
	lda text_ptr
	clc
	adc #LOGO_W
	sta text_ptr
	bcc ptr_ok 			; als optelling hoger is dan 255, dan moet high byte ook omhoog. zo niet => branchen
	inc text_ptr+1 		; highbyte omhoog
ptr_ok:
	; text_ppu += 32 (volgende rij op het scherm)
	lda text_ppu
	clc
	adc #32
	sta text_ppu
	bcc ppu_ok 			; check als high byte moet verandren
	inc text_ppu+1
ppu_ok:
	dec temp_calc_buffer ; rij counter naar beneden
	bne row_loop 		; nog niet 0 => volgende rij tekenen
	rts
.endproc

; state_start_menu: update in het startmenu, checkt als start wordt gehit om game te starten in mainmenu
.proc state_start_menu
	lda gamepad_new
	and #PAD_START      ; check als start is ingedrukt
	beq done            ; nee => niets doen
	jmp start_new_game  ; ja => nieuw spel starten (staat in game_state.s)
done:
	rts
.endproc