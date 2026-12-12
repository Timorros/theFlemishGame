.segment "CODE"
; ppu_update: waits until next NMI, turns rendering on (if not already), uploads OAM, palette, and nametable update to PPU
.proc ppu_update
	lda #1
	sta nmi_ready
	loop:
		lda nmi_ready
		bne loop
	rts
.endproc

; ppu_off: waits until next NMI, turns rendering off (now safe to write PPU directly via PPU_VRAM_IO)
.proc ppu_off
	lda #2
	sta nmi_ready
	loop:
		lda nmi_ready
		bne loop
	rts
.endproc

.proc clear_nametable ; clear current screen
 	lda PPU_STATUS 		; reset address latch
 	lda #$20 			; set PPU address to $2000
 	sta PPU_ADDR
 	lda #$00
 	sta PPU_ADDR

 	; empty nametabled
 	lda #0
 	ldy #30 			; clear 30 rows
 	rowloop:
 		ldx #32 		; 32 columns
 		columnloop:
 			sta PPU_VRAM_IO
 			dex
 			bne columnloop
 		dey
 		bne rowloop

 	; empty attribute table
 	ldx #64 			; attribute table is 64 bytes
 	loop:
 		sta PPU_VRAM_IO
 		dex
 		bne loop
 	rts
 .endproc
 
; NAMETABLE_ADDR(rij, kolom): nametable-adres van een tile in nametable 0 calculaten
.define NAMETABLE_ADDR(row, col) (NAME_TABLE_0_ADDRESS + (row) * 32 + (col))

; vram_set_address newaddress: zet het PPU-adres (waar we naartoe schrijven),listing 6.6
.macro vram_set_address newaddress
	lda PPU_STATUS ; reset de write-latch
	lda #>newaddress ; high byte eerst
	sta PPU_ADDR
	lda #<newaddress ; dan low byte
	sta PPU_ADDR
.endmacro

; assign_16i dest, value: schrijft een 16-bit adres in 2 zeropage-bytes (low, dan high) listign 6.7
.macro assign_16i dest, value
	lda #<value
	sta dest+0
	lda #>value
	sta dest+1
.endmacro

; DRAW_TEXT adres, label: zet het PPU-adres en text_ptr goed en roept write_text aan
; voorbeeld: DRAW_TEXT NAMETABLE_ADDR(12, 13), txt_paused
; text_ptr staat in configuration.s
.macro DRAW_TEXT ppu_address, string
	vram_set_address ppu_address
	assign_16i text_ptr, string
	jsr write_text
.endmacro

; write_text: schrijft een 0 string naar de nametable (listing 6.15)
; voor het aanroepen: text_ptr wijst naar de tekst en het PPU-adres is al ingesteld
; renderen moet uit staan (call eerst ppu_off)!!!!
.segment "CODE"
.proc write_text
	ldy #0
loop:
	lda (text_ptr), y 	; volgende letter
	beq exit 			; 0 = einde van de string
	sta PPU_VRAM_IO 	; schrijf tile-ID, PPU-adres schuift zelf 1 op
	iny
	jmp loop
exit:
	rts
.endproc

; wordt gebruikt bij pauze menu, anders gaan characters er voor getekend worden!
.proc hide_sprites
	ldx #0 			; X = positite in oam
	lda #$FF 		; de value die we elke Y-positie geven aan sprites (om buiten scherm te zetten)
loop:
	sta oam, x      ; schrijf $FF in y-pos van huidige sprite
	inx
	inx
	inx
	inx              ; 4 bytes verder springen naar volgende sprite
	bne loop         ; na 64 sprites loopt X over naar 0 (64*4 = 256 lol) dan uit loop gaan
	rts
.endproc