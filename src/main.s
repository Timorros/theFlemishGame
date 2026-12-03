.include "setup/configuration.s"
.include "setup/setup.s"

.include "helpers/controllers.s"
.include "helpers/nmi-vblank.s"
.include "helpers/ppu.s"

.include "game/maze.s"
.include "game/maze_render.s"
.include "game/game_state.s"
.include "game/pause_menu.s"
.include "game/player.s"
.include "game/timer.s"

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
    jsr SR_InitTimer
  mainloop:
    jsr SR_UpdateTimer 
    jsr run_state         ; update de huidige game state
    jsr gamepad_poll_new  ;gamepad read van arthur  
    jsr gamepad_poll      ;lees de 4 gamepads
    jsr updatePlayers     ;gebruikt gamepad data om te bewegen
    jsr drawPlayers       ;tekent player sprites
    jsr ppu_update        ; wacht op NMI en zet renderen weer aan
    jsr SR_DrawTimer
    jmp mainloop
.endproc

