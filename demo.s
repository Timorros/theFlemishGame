.include "nesLib.s"

.segment "HEADER"
  ;.byte "NES", $1A      ; iNES header identifier
  .byte $4E, $45, $53, $1A
  .byte 2               ; 2x 16KB PRG code
  .byte 1               ; 1x  8KB CHR data
  .byte $01, $00        ; mapper 0, vertical mirroring

.segment "VECTORS"
  ;; When an NMI happens (once per frame if enabled) the label nmi:
  .addr nmi
  ;; When the processor first turns on or is reset, it will jump to the label reset:
  .addr reset
  ;; External interrupt IRQ (unused)
  .addr 0

; "nes" linker config requires a STARTUP section, even if it's empty
.segment "STARTUP"

; Main code segment for the program
.segment "CODE"

reset:
  sei		; disable IRQs
  cld		; disable decimal mode
  ldx #$40
  stx $4017	; disable APU frame IRQ
  ldx #$ff 	; Set up stack
  txs		;  .
  inx		; now X = 0
  stx PPU_CTRL	; disable NMI
  stx PPU_MASK 	; disable rendering
  stx APU_DM_CONTROL 	; disable DMC IRQs



;; first wait for vblank to make sure PPU is ready
vblankwait1:
  bit PPU_STATUS
  bpl vblankwait1

clear_memory:
  lda #$00
  sta $0000, x
  sta $0100, x
  sta $0200, x
  sta $0300, x
  sta $0400, x
  sta $0500, x
  sta $0600, x
  sta $0700, x
  inx
  bne clear_memory

;; second wait for vblank, PPU is ready after this
vblankwait2:
  bit PPU_STATUS
  bpl vblankwait2

main:
load_palettes:
  lda PPU_STATUS
  lda #$3f
  sta PPU_VRAM_ADDR2
  lda #$00
  sta PPU_VRAM_ADDR2

initiate_players:
  lda #$20
  sta PLAYER1_POSy
  lda #$20
  sta PLAYER1_POSX

  lda #$20
  sta PLAYER2_POSy
  lda #$80
  sta PLAYER2_POSX

  lda #$80
  sta PLAYER3_POSy
  lda #$20
  sta PLAYER3_POSX

  lda #$80
  sta PLAYER4_POSy
  lda #$80
  sta PLAYER4_POSX

  ldx #$00
@loop:
  lda palettes, x
  sta PPU_VRAM_IO
  inx
  cpx #$20
  bne @loop

enable_rendering:
  lda #%10000000	; Enable NMI
  sta PPU_CTRL
  lda #%00010000	; Enable Sprites
  sta PPU_MASK

forever:
  jmp forever          ; NMI does the work

nmi:
  ldx #$00
  stx PPU_SPRRAM_ADDR
@loop:
  lda sprites, x
  sta PPU_SPRRAMIO
  inx
  cpx #(sprites_end - sprites)   ; count computed automatically
  bne @loop

drawPlayers:
  ldy #$00
@iter:
  lda PLAYER1_POSy, y
  sta PPU_SPRRAMIO      ;load y pos
  lda #$02
  sta PPU_SPRRAMIO      ;load sprite
  tya
  lsr a
  sta PPU_SPRRAMIO      ;load collor palette
  iny
  lda PLAYER1_POSy, y
  sta PPU_SPRRAMIO      ;load x pos
  cpy #7
  iny
  bne @iter
  rti


sprites:
  ;     Y    tile attr  X     OAM entries
  .byte $60, $00, $00, $9e      ; should be letter e, but doesn't show for some reason
  .byte $6c, $01, $00, $6c      ; should be filled square, but doesn't show for some reason
  ;.byte $6c, $02, $00, $6c      ; player
sprites_end:


palettes:
  ; Background Palette
  .byte $0f, $00, $00, $00
  .byte $0f, $00, $00, $00
  .byte $0f, $00, $00, $00
  .byte $0f, $00, $00, $00

  ; Sprite Palette
  .byte $0f, $11, $31, $00    ;color palette p1, key
  .byte $0f, $14, $00, $00    ;color palette p2
  .byte $0f, $16, $00, $00    ;color palette p3
  .byte $0f, $19, $00, $00    ;color palette p4

; Character memory
.segment "CHARS"
  .byte %11111111	; E (01)
  .byte %11111111
  .byte %11000000
  .byte %11111100
  .byte %11111100
  .byte %11000000
  .byte %11111111
  .byte %11111111
  .byte $00, $00, $00, $00, $00, $00, $00, $00

  .byte %11111111	; character
  .byte %11111111
  .byte %11111111
  .byte %11111111
  .byte %11111111
  .byte %11111111
  .byte %11111111
  .byte %11111111
  .byte $00, $00, $00, $00, $00, $00, $00, $00
  
  .byte $3E,$71,$E0,$A0,$12,$5C,$3E,$7A,$00,$00,$0A,$00,$20,$01,$00,$00   ;player character