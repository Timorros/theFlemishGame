.segment "HEADER"
  ; .byte "NES", $1A      ; iNES header identifier
  .byte $4E, $45, $53, $1A
  .byte 2               ; 2x 16KB PRG code
  .byte 1               ; 1x  8KB CHR data
  .byte $00, $01        ; horizontal mirroring, mapper 0

.segment "TILES"
.incbin "../../assets/tileSetFinal.chr" ; copy binary file

.segment "VECTORS"
  ;; When an NMI happens (once per frame if enabled) the label nmi:
  .addr nmi
  ;; When the processor first turns on or is reset, it will jump to the label reset:
  .addr reset
  ;; External interrupt IRQ (unused)
  .addr 0

; 6502 Zero Page Memory (256 bytes)
.segment "ZEROPAGE"
  nmi_ready: .res 1           ; flag for determining if we wanna allow to render display, .res => reserving 1 byte here in zeropage for nmi_ready
  oamOffset: .res 1           ; offset used to get the next empty sprite memory location.
  spriteFlickerOffset: .res 1 ; offset used to get the next empty sprite memory location for flickering sprites

  gamepad: .res 1
  game_state: .res 1      ; in welke state zitten we
  gamepad_prev: .res 1    ; de gamepad van vorige frame
  gamepad_new: .res 1     ; gamepad van deze frame

  player_data: .res 64    ; 4 spelers x 16 bytes (zie PLAYER_SIZE in nesLib.s)

  text_ptr: .res 2        ; ptr naar tekst
  text_ppu: .res 2        ; plek in nametable waar we naartoe schrijven
  ppu_ctrl: .res 1        ; waarde die de NMI in PPU_CONTROL zet (nmi aan en welke tileset)

  key_state: .res 2         ; byte1: 1:player1, 2:player2, 3:player3, 4:player4, anything else = ypos | byte2: x position of key in world
  temp_calc_buffer: .res 3  ; for holding numbers while calculating cuz lots of instr. can use reg. a or memory address or both. only need 1 for the momemt, but could be usefull to have 2 and we have more than enough zeropage left
  
  sfx_channel: .res 1               ; Sound effects channels to use
  has_gameplaymusic_played: .res 1  ; flag if gameplay music started playing when picking up the key for first time

  wand_timer: .res 4  ;  per wand: 0 = ligt op de map, anders seconden tot hij terugkomt
  wand_frames: .res 1 ; telt frames tot 1 seconde (voor de respawn van de wands)

  player1_score: .res 1
  player2_score: .res 1
  player3_score: .res 1
  player4_score: .res 1

; Sprite OAM Data area - copied to VRAM in NMI routine
.segment "OAM"
    oam: .res 256	; sprite OAM data reserven

; Remainder of normal RAM area
.segment "BSS"
    palette: .res 32 ; current color palette buffer



.include "../helpers/nesLib.s" 
; CA65-specifc config. (famistudio)
.define FAMISTUDIO_CA65_ZP_SEGMENT ZEROPAGE
.define FAMISTUDIO_CA65_RAM_SEGMENT BSS
.define FAMISTUDIO_CA65_CODE_SEGMENT CODE

; "nes" linker config requires a STARTUP section, even if it's empty
.segment "STARTUP"