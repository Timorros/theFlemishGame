.include "setup/configuration.s"
.include "setup/setup.s"

.include "game/sounds.s"
.include "helpers/controllers.s"
.include "helpers/nmi-vblank.s"
.include "helpers/ppu.s"
.segment "CODE"
.include "helpers/famistudio_ca65.s"
.include "helpers/musicMainMenuAndGameplay.s"
.include "helpers/sfxGenerated2.s"

.include "game/maze.s"
.include "game/maze_render.s"
.include "game/game_state.s"
.include "game/pause_menu.s"
.include "game/start_menu.s"
.include "game/player.s"
.include "game/timer.s"
.include "game/door.s"
.include "game/key.s"
.include "game/wand.s"
.include "game/victory_screen.s"
.include "game/credits_screen.s"

.include "../assets/palletes.s"

.segment "CODE"
.proc main
  jsr init_fami_engine
  ldx #0
  paletteloop:
    lda default_palette, x
    sta palette, x
    inx
    cpx #32
    bcc paletteloop

    lda #STATE_START_MENU ; begin in het startmenu
    jsr change_state
  mainloop:
    jsr gamepad_poll_new  ; lees controllers
    jsr run_state         ; update de huidige game state
    jsr ppu_update        ; wacht op NMI en zet renderen weer aan
    jmp mainloop
.endproc

