.segment "HEADER"
  ; .byte "NES", $1A      ; iNES header identifier
  .byte $4E, $45, $53, $1A
  .byte 2               ; 2x 16KB PRG code
  .byte 1               ; 1x  8KB CHR data
  .byte $01, $00        ; mapper 0, vertical mirroring

; Import both the background and sprite character sets
.segment "TILES"
.incbin "example.chr" ; copy binary file

.segment "VECTORS"
  ;; When an NMI happens (once per frame if enabled) the label nmi:
  .addr nmi
  ;; When the processor first turns on or is reset, it will jump to the label reset:
  .addr reset
  ;; External interrupt IRQ (unused)
  .addr 0


; 6502 Zero Page Memory (256 bytes)
.segment "ZEROPAGE"
  nmi_ready: .res 1  ; flag for determining if we wanna allow to render display, .res => reserving 1 byte here in zeropage for nmi_ready
  gamepad: .res 1 ; stores the result of reading the game controller
  d_x: .res 1 ; x velocity of the ball??
  d_y: .res 1 ; y velocity of the ball???

; Sprite OAM Data area - copied to VRAM in NMI routine
.segment "OAM"
oam: .res 256	; sprite OAM data reserven

; Remainder of normal RAM area
.segment "BSS"
palette: .res 32 ; current color palette buffer

; IRQ Clock Interrupt Routine
.segment "CODE"
irq:
	rti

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

; "nes" linker config requires a STARTUP section, even if it's empty
.segment "STARTUP"



; Main code segment for the program (place in rom first)
.segment "CODE"
.proc reset:
  sei		; disable IRQs (IRQ-interrupts are being ignored, so startup code isn't interrupted )
  lda #0 ; to reset next things
  sta PPU_CTRL ; NMI uit in PPU control
  sta PPU_MASK ; Renderen staat nu uit
  sta APU_DM_CONTROL; ;APU can't give interrupts
  lda #$40 ; only bit 6 active
  sta JOYPAD2 ; bestuurt frame counter van APU, Bit 6 is vo frame IRQ uitschakelen
  cld ; disbale decimal mode
  ldx #$FF
  txs ; stack pointer boven aan zetten 
 
;; vBlank wait loop to make sure ppu is ready
bit PPU_STATUS  
wait_vblank:
  bit PPU_STATUS ;check ppu status register 
  bpl wait_vblank ; bpl instuction will jump if negative flag (bit 7) is clear

; clear ram part
lda #0 ; value for memory
ldx #0 ; index value
clear_memory: ; clear the ram memory from $0000 to $007FF, this loop will run until x is zero again (256 times)
  sta $0000, x ; write a to this address plus x (resets address $0000 to $00FF)
  sta $0100, x
  sta $0200, x
  sta $0300, x
  sta $0400, x
  sta $0400, x
  sta $0500, x
  sta $0600, x
  sta $0700, x
  inx ; increase x
  bne clear_memory ; check if x is zero

;;placing sprites offscreen
lda #255
ldx #0
clear_oam:
  sta oam, x ; yPos is every 4 bits, so skip the inbetween bytes
  inx
  inx
  inx
  bne clear_oam

;; second wait for vblank, PPU is ready after this :)
vblankwait2:
  bit PPU_STATUS
  bpl vblankwait2
	; NES is initialized and ready to begin
	; - enable the NMI for graphical updates and jump to our main program. Bits 3 and 7 are set in PPU_CTRL.
  ; 3 => tweede pattern table, 7 => PPU start generating NMI-interrupts
	lda #%10001000
	sta PPU_CONTROL
	jmp main
.endproc

; nmi routine - called every vBlank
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
  bne cont_render ; if A != 2 (jump naar cont_render), anders rendering uitschakelen
      lda #%00000000
      sta PPU_MASK
      ldx #0
      stx nmi_ready
      jmp ppu_update_end

cont_render:
	; transfer sprite OAM data using DMA (transfer whole OAM memory block naar ppu video memory)
	ldx #0
	stx PPU_SPRRAM_ADDRESS
	lda #>oam ; high byte van OAM address assigned aan A
	sta SPRITE_DMA ; store value A in DMA reg => trigger PPU to transfer all 256 bytes

	; transfer current palette to PPU (vram)
	lda #%10001000 ; set horizontal nametable increment
	sta PPU_CONTROL 
	lda PPU_STATUS
	lda #$3F ; set PPU address to $3F00
	sta PPU_VRAM_ADDRESS2
	stx PPU_VRAM_ADDRESS2
	ldx #0 ; transfer the 32 bytes to VRAM

loop: ; write alle 32 palette values naar vram
  lda palette, x
  sta PPU_VRAM_IO
  inx
  cpx #32
  bcc loop

  ; enable rendering
  lda #%00011110
  sta PPU_MASK
  ldx #0
  stx nmi_ready ; flag ppu update complete
ppu_update_end: ; restore registers and return
	pla
	tay
	pla
	tax
	pla
	rti
.endproc
main:
load_palettes:
  lda $2002
  lda #$3f
  sta $2006
  lda #$00
  sta $2006
  ldx #$00

@loop:
  lda palettes, x
  sta $2007
  inx
  cpx #$20
  bne @loop

enable_rendering:
  lda #%10000000	; Enable NMI
  sta $2000
  lda #%00010000	; Enable Sprites
  sta $2001

forever:
    lda $4016
    beq looop
  jmp forever

nmi:
  ldx #$00 	; Set SPR-RAM address to 0
  stx $2003
@loop:	lda hello, x 	; Load the hello message into SPR-RAM
  sta $2004
  inx
  cpx #$1c
  bne @loop
  rti

looop:
    lda 0
    sta $2004
    inx
    cpx #$1c
    bne looop
    rti

hello:
  .byte $00, $00, $00, $00 	; Why do I need these here?
  .byte $00, $00, $00, $00
  .byte $6c, $00, $00, $6c
  .byte $6c, $01, $00, $76
  .byte $6c, $02, $00, $80
  .byte $6c, $02, $00, $8A
  .byte $6c, $03, $00, $94

palettes:
  ; Background Palette
  .byte $0f, $00, $00, $00
  .byte $0f, $00, $00, $00
  .byte $0f, $00, $00, $00
  .byte $0f, $00, $00, $00

  ; Sprite Palette
  .byte $0f, $20, $00, $00
  .byte $0f, $00, $00, $00
  .byte $0f, $00, $00, $00
  .byte $0f, $00, $00, $00

; Character memory
.segment "CHARS"
  .byte %11000011	; H (00)
  .byte %11000011
  .byte %11000011
  .byte %11111111
  .byte %11111111
  .byte %11000011
  .byte %11000011
  .byte %11000011
  .byte $00, $00, $00, $00, $00, $00, $00, $00

  .byte %11111111	; E (01)
  .byte %11111111
  .byte %11000000
  .byte %11111100
  .byte %11111100
  .byte %11000000
  .byte %11111111
  .byte %11111111
  .byte $00, $00, $00, $00, $00, $00, $00, $00

  .byte %11000000	; L (02)
  .byte %11000000
  .byte %11000000
  .byte %11000000
  .byte %11000000
  .byte %11000000
  .byte %11111111
  .byte %11111111
  .byte $00, $00, $00, $00, $00, $00, $00, $00

  .byte %01111110	; O (03)
  .byte %11100111
  .byte %11000011
  .byte %11000011
  .byte %11000011
  .byte %11000011
  .byte %11100111
  .byte %01111110
  .byte $00, $00, $00, $00, $00, $00, $00, $00



;*****************************************************************
; Some useful functions
;*****************************************************************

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
 	sta PPU_VRAM_ADDRESS2
 	lda #$00
 	sta PPU_VRAM_ADDRESS2

 	; empty nametable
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

 ;*****************************************************************
; gamepad_poll: this reads the gamepad state into the variable labelled "gamepad"
; This only reads the first gamepad, and also if DPCM samples are played they can
; conflict with gamepad reading, which may give incorrect results.
;*****************************************************************
.segment "CODE"
.proc gamepad_poll
	; strobe the gamepad to latch current button state
	lda #1
	sta JOYPAD1
	lda #0
	sta JOYPAD1
	; read 8 bytes from the interface at $4016
	ldx #8
loop:
	pha
	lda JOYPAD1
	; combine low two bits and store in carry bit
	and #%00000011
	cmp #%00000001
	pla
	; rotate carry into gamepad variable
	ror
	dex
	bne loop
	sta gamepad
	rts
.endproc


; Our default palette table 16 entries for tiles and 16 entries for sprites (uit het boek 5.8)
;.segment "RODATA"
;default_palette:
;.byte $0F,$15,$26,$37 ; bg0 purple/pink
;.byte $0F,$09,$19,$29 ; bg1 green
;.byte $0F,$01,$11,$21 ; bg2 blue
;.byte $0F,$00,$10,$30 ; bg3 greyscale
;.byte $0F,$18,$28,$38 ; sp0 yellow
;.byte $0F,$14,$24,$34 ; sp1 purple
;.byte $0F,$1B,$2B,$3B ; sp2 teal
;.byte $0F,$12,$22,$32 ; sp3 marine

;welcome_txt:
;.byte 'W','E','L','C', 'O', 'M', 'E', 0