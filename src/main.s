.include "setup/configuration.s"
.include "setup/setup.s"

.include "helpers/controllers.s"
.include "helpers/nmi-vblank.s"
.include "helpers/ppu.s"

.include "game/maze.s"
.include "game/maze_render.s"
.include "game/game_state.s"
.include "game/pause_menu.s"

.include "../assets/palletes.s"

.segment "CODE"
.proc main
  ldx #0
  paletteloop:
    lda default_palette, x
    sta palette, x
    inx
    cpx #32
    bcc paletteloop

    jsr start_new_game

  mainloop:
    jsr gamepad_poll_new ; lees de controller (gamepad en gamepad_new)
    jsr run_state        ; update de huidige game state
    jsr ppu_update       ; wacht op NMI en zet renderen weer aan
    jmp mainloop
.endproc