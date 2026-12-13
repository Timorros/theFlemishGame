;*****************************************************************
; Main application entry point for starup/reset
;*****************************************************************

; IRQ Clock Interrupt Routine
.segment "CODE"
irq:
	rti

.segment "CODE"
.proc reset
  sei		              ; disable IRQs (IRQ-interrupts are being ignored, so startup code isn't interrupted )
  lda #0              ; to reset next things
  sta PPU_CONTROL     ; NMI uit in PPU control
  sta PPU_MASK        ;Renderen staat nu uit
  sta APU_DM_CONTROL; ;APU can't give interrupts
  lda #$40            ; only bit 6 active
  sta JOYPAD2         ; bestuurt frame counter van APU, Bit 6 is vo frame IRQ uitschakelen
  cld                 ; disbale decimal mode
  ldx #$FF
  txs                 ; stack pointer boven aan zetten 
 
;; vBlank wait loop to make sure ppu is ready
bit PPU_STATUS  
wait_vblank:
  bit PPU_STATUS      ;check ppu status register 
  bpl wait_vblank     ; bpl instuction will jump if negative flag (bit 7) is clear

; clear ram part
lda #0 ; value for memory
ldx #0 ; index value
clear_memory:   ; clear the ram memory from $0000 to $007FF, this loop will run until x is zero again (256 times)
  sta $0000, x  ; write a to this address plus x (resets address $0000 to $00FF)
  sta $0100, x
  sta $0200, x
  sta $0300, x
  sta $0400, x
  sta $0500, x
  sta $0600, x
  sta $0700, x
  inx             ; increase x
  bne clear_memory ; check if x is zero

;;placing sprites offscreen
lda #255
ldx #0
clear_oam:
  sta oam, x      ; yPos is every 4 bits, so skip the inbetween bytes
  inx
  inx
  inx
  bne clear_oam

;; second wait for vblank, PPU is ready after this :)
vblankwait2:
  bit PPU_STATUS
  bpl vblankwait2
  ; 3 => tweede pattern table, 7 => PPU start generating NMI-interrupts
	lda #%10000000  ; tileset A inladen
	sta ppu_ctrl 
	sta PPU_CONTROL
	jmp main
.endproc

.proc init_fami_engine
  lda #1
  ; ldx #.lobyte(music_data_duck_tales)
  ; ldy #.hibyte(music_data_duck_tales)
  ldx #.lobyte(music_data_micro_mages)
  ldy #.hibyte(music_data_micro_mages)
  jsr famistudio_init

  ldx #.lobyte(sounds)
  ldy #.hibyte(sounds)
  jsr famistudio_sfx_init
  rts
.endproc