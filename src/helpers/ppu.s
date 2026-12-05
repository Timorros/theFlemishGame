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
 	lda PPU_STATUS ; reset address latch
 	lda #$20 ; set PPU address to $2000
 	sta PPU_ADDR
 	lda #$00
 	sta PPU_ADDR

 	; empty nametabled
 	lda #0
 	ldy #30 ; clear 30 rows
 	rowloop:
 		ldx #32 ; 32 columns
 		columnloop:
 			sta PPU_VRAM_IO
 			dex
 			bne columnloop
 		dey
 		bne rowloop

 	; empty attribute table
 	ldx #64 ; attribute table is 64 bytes
 	loop:
 		sta PPU_VRAM_IO
 		dex
 		bne loop
 	rts
 .endproc
 
 ; NAMETABLE_ADDR(rij, kolom): nametable-adres van een tile in nametable 0 calculaten
.define NAMETABLE_ADDR(row, col) (NAME_TABLE_0_ADDRESS + (row) * 32 + (col))

; DRAW_TEXT adres, label: zet text_ptr/text_ppu goed en roept draw_text aan
; voorbeeld: DRAW_TEXT NT_ADDR(12, 13), txt_paused
; text_ptr en text_ppu staan in configuration.s
.macro DRAW_TEXT ppu_address, string
	lda #<(string) ; lowbyte van het adres van de tekst in rom
	sta text_ptr ; store die in pointer
	lda #>(string) ; nu highbyte
	sta text_ptr+1
	lda #<(ppu_address); lowbyte van plek op het scherm
	sta text_ppu ; store in pointer
	lda #>(ppu_address) ; highbyte
	sta text_ppu+1
	jsr draw_text ; tekst tekenen
.endmacro

; draw_text: schrijft een 0-terminated string naar de nametable
; LET OP: renderen moet uit staan (roep eerst ppu_off aan)
.segment "CODE"
.proc draw_text
	bit PPU_STATUS ; reset de write-latch
	lda text_ppu+1
	sta PPU_ADDR ; high byte eerst
	lda text_ppu
	sta PPU_ADDR ; dan low byte
	ldy #0
loop:
	lda (text_ptr), y ; volgende letter
	beq done ; 0 = einde van de string
	sta PPU_VRAM_IO ; schrijf tile-ID, PPU-adres schuift zelf 1 op
	iny
	bne loop
done:
	rts
.endproc

; wordt gebruikt bij pauze menu, anders gaan characters er voor getekend worden!
.proc hide_sprites
	ldx #0 ; X = positite in oam
	lda #$FF ; de value die we elke Y-positie geven aan sprites (om buiten scherm te zetten)
loop:
	sta oam, x       ; schrijf $FF in y-pos van huidige sprite
	inx
	inx
	inx
	inx              ; 4 bytes verder springen naar volgende sprite
	bne loop         ; na 64 sprites loopt X over naar 0 (64*4 = 256 lol) dan uit loop gaan
	rts
.endproc