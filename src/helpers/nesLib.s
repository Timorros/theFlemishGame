; Define PPU Registers
PPU_CONTROL = $2000 ; PPU Control Register 1 (Write)
PPU_MASK = $2001 ; PPU Control Register 2 (Write)
PPU_STATUS = $2002; PPU Status Register (Read)
PPU_SPRRAM_ADDRESS = $2003 ; PPU SPR-RAM Address Register (Write)
PPU_SPRRAM_IO = $2004 ; PPU SPR-RAM I/O Register (Write)
PPU_SCROLL = $2005 ; PPU VRAM Address Register 1 (Write)
PPU_ADDR = $2006 ; PPU VRAM Address Register 2 (Write)
PPU_VRAM_IO = $2007 ; VRAM I/O Register (Read/Write)
SPRITE_DMA = $4014 ; Sprite DMA Register

NT_2000 = $00
NT_2400 = $01
NT_2800 = $02
NT_2C00 = $03

VRAM_DOWN = $04

OBJ_0000 = $00
OBJ_1000 = $08
OBJ_8X16 = $20
BG_0000 = $00 ;
BG_1000 = $10

VBLANK_NMI = $80

BG_OFF = $00
BG_CLIP = $08
BG_ON = $0A

OBJ_OFF = $00
OBJ_CLIP = $10
OBJ_ON = $14

; Define the APU register’s values:
APU_DM_CONTROL = $4010
APU_CLOCK = $4015

; Joystick/Controller values
JOYPAD1 = $4016
JOYPAD2 = $4017

; Gamepad bit values
PAD_A = $01
PAD_B = $02
PAD_SELECT = $04
PAD_START = $08
PAD_U = $10
PAD_D = $20
PAD_L = $40
PAD_R = $80

NAME_TABLE_0_ADDRESS = $2000
ATTRIBUTE_TABLE_0_ADDRESS = $23C0
NAME_TABLE_1_ADDRESS = $2400
ATTRIBUTE_TABLE_1_ADDRESS = $27C0

; Opbouw van de gegevens van 1 speler (offsets binnen de 10 bytes)
PLAYER_Y           = 0 ; Y-positie in pixels
PLAYER_X           = 1 ; X-positie in pixels
PLAYER_BUTTONS     = 2 ; ingedrukte knoppen (gezet door gamepad_poll)
PLAYER_FRAME       = 3 ; animatieframe: 0 = stilstaan, 1 t/m 4 = wandelen, 5 = neergeslagen
PLAYER_TIMER       = 4 ; telt frames tot het volgende animatieframe
PLAYER_FLIP        = 5 ; $00 = naar rechts kijken, $40 = naar links (gespiegeld)
PLAYER_STATE       = 6 ; toestand van de speler (PSTATE_xxx)
PLAYER_STATE_TIMER = 7 ; teller voor toestanden met een duur (neergeslagen)
PLAYER_SIZE        = 8 ; bytes per speler
PLAYER_COUNT       = 4

; Toestanden van een speler (los van de game states hierboven)
PSTATE_IDLE         = 0
PSTATE_WALKING      = 1
PSTATE_KNOCKED_DOWN = 2

; player_data wordt gereserveerd in zeropage! 
PLAYER_DATA_1 = player_data
PLAYER_DATA_2 = player_data + PLAYER_SIZE
PLAYER_DATA_3 = player_data + PLAYER_SIZE * 2
PLAYER_DATA_4 = player_data + PLAYER_SIZE * 3