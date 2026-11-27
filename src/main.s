.include "setup/configuration.s"
.include "setup/setup.s"

.include "helpers/controllers.s"
.include "helpers/nmi-vblank.s"
.include "helpers/ppu.s"

.include "game/maze.s"
.include "game/maze_render.s"
.include "game/player.s"

.include "../assets/palletes.s"
;.include "../assets/maze_data.s"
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
    ; draw maze
    jsr draw_maze
    ; update ppu
 	  jsr ppu_update
    jsr initiate_players
  mainloop:
    lda nmi_ready
    cmp #0
    bne mainloop
    jsr gamepad_poll
    jsr updatePlayers
    jsr drawPlayers
    lda #1
    sta nmi_ready
    jmp mainloop
.endproc