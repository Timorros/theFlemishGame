.include "setup/configuration.s"
.include "setup/setup.s"

.include "helpers/controllers.s"
.include "helpers/nmi-vblank.s"
.include "helpers/ppu.s"

.include "../assets/palletes.s"

;**************************************************************
; Main application logic section includes the game loop
;**************************************************************
.segment "CODE"
.proc main
  ldx #0
  paletteloop:
    lda default_palette, x
    sta palette, x
    inx
    cpx #32
    bcc paletteloop

    ; clear 1st name table
    jsr clear_nametable

    lda PPU_STATUS
    lda #$20
    sta PPU_VRAM_ADDRESS2
    lda #$8A
    sta PPU_VRAM_ADDRESS2
    ldx #0
  textloop:
    lda welcome_txt, x
    sta PPU_VRAM_IO
    inx
    cmp #0
    beq :+
    jmp textloop
    :
    ; get the screen to render
 	  jsr ppu_update
  mainloop:
    lda nmi_ready
    cmp #0
    bne mainloop
    lda #1
    sta nmi_ready
    jmp mainloop
.endproc

