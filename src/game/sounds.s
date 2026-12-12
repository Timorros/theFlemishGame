; play sound effects and music
; a = sound effect to play
; sfx_channel = sound effects channel to use

.segment "CODE"

.proc play_sfx
    sta temp_calc_buffer+2 ; save sound effect number
    tya                    ; save current register values
    pha
    txa                    ; idem
    pha                     
    lda temp_calc_buffer+2  ; get sound effect number
    ldx sfx_channel         ; choose channel to play sound effect on
    jsr famistudio_sfx_play ; execute famistudio code to play sound

    pla                     ; register values terug zetten
    tax
    pla
    tay
    rts
.endproc
.proc play_music ; zelfde comments als play_sfx
    sta temp_calc_buffer+2  ;save sound effect number
    tya 
    pha
    txa
    pha

    lda temp_calc_buffer+2
    jsr famistudio_music_play

    pla
    tax
    pla
    tay
    rts
.endproc
.proc stop_music
 sta temp_calc_buffer+2  ;save sound effect number
    tya 
    pha
    txa
    pha

    jsr famistudio_music_stop

    pla
    tax
    pla
    tay
    rts
.endproc