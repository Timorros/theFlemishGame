; nmi routine - called every vBlank!!!
.segment "CODE"
.proc nmi
  ; save registers values op de stack (prevent corruption, from stuff thats underway)
  pha
  txa
  pha
  tya
  pha
  ; turn off/on rendering zodat we changes kunnen writen naar video memory zonder corruption te veroorzaken
  lda nmi_ready ; if nmi_ready is set to 0 => jump naar ppu_update_end (skip writes naar video memory)
  ;if 2 => clear ppumask registers (disable rendering) => set nmi_ready naar 0
  ;if 1 => continue the rest of nmi routine
  bne :+ ; als nmi_ready NIET nul i, spring naar label hieronder, if null => jmp ppu_update_end
      jmp ppu_update_end
  :
  cmp #2 ; compare A met 2
  bne cont_render         ; if A != 2 (jump naar cont_render), anders rendering uitschakelen
      lda #%00000000
      sta PPU_MASK
      ldx #0
      stx nmi_ready
      jmp ppu_update_end

cont_render:
	; transfer sprite OAM data using DMA (transfer whole OAM memory block naar ppu video memory)
	ldx #0
	stx PPU_SPRRAM_ADDRESS
	lda #>oam               ; high byte van OAM address assigned aan A
	sta SPRITE_DMA          ; store value A in DMA reg => trigger PPU to transfer all 256 bytes

	; transfer current palette to PPU (vram)
	lda ppu_ctrl            ; horizontal nametable increment + welke pattern table, staat in zeropage
	sta PPU_CONTROL
	lda PPU_STATUS
	lda #$3F                ; set PPU address to $3F00
	sta PPU_ADDR
	stx PPU_ADDR
	ldx #0                  ; transfer the 32 bytes to VRAM

loop: ; write alle 32 palette values naar vram
  lda palette, x
  sta PPU_VRAM_IO
  inx
  cpx #32
  bcc loop

  jsr SR_DrawTimer
  jsr SR_Check_ShowDoor
  ; scroll resetten (na ALLE PPU-schrijfacties) anders kan beeld verschuiven
  lda PPU_STATUS        ; reset de write-latch
  lda #0
  sta PPU_SCROLL        ; X-scroll = 0
  sta PPU_SCROLL        ; Y-scroll = 0
  lda ppu_ctrl
  sta PPU_CONTROL       ; zet de basis-nametable (bit 0-1) terug op 0

  jsr famistudio_update ; calls famistudio play routine!
  
  ; enable rendering
  lda #%00011110
  sta PPU_MASK
  ldx #0
  stx nmi_ready         ; flag ppu update complete
ppu_update_end:         ; restore registers and return
	pla
	tay
	pla
	tax
	pla
	rti
.endproc