.segment "HEADER"
  ; .byte "NES", $1A      ; iNES header identifier
  .byte $4E, $45, $53, $1A
  .byte 2               ; 2x 16KB PRG code
  .byte 1               ; 1x  8KB CHR data
  .byte $00, $00        ; horizontal mirroring, mapper 0

.segment "TILES"
.incbin "../../assets/example.chr" ; copy binary file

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
  gamepad1: .res 1 ; stores the result of reading the game controller
  gamepad2: .res 1 ; stores the result of reading the game controller
  gamepad3: .res 1 ; stores the result of reading the game controller
  gamepad4: .res 1 ; stores the result of reading the game controller
  oamOffset: .res 1 ; offset used to get the next empty sprite memory location
  
; Sprite OAM Data area - copied to VRAM in NMI routine
.segment "OAM"
    oam: .res 256	; sprite OAM data reserven

; Remainder of normal RAM area
.segment "BSS"
    palette: .res 32 ; current color palette buffer

.include "../helpers/nesLib.s" 

; "nes" linker config requires a STARTUP section, even if it's empty
.segment "STARTUP"