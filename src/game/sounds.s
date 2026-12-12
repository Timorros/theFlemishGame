; play sound effects and music
; a = sound effect to play
; sfx_channel = sound effects channel to use

.segment "CODE"

.proc play_sfx
    sta temp_calc_buffer+9
    tya
    pha
    txa
    pha
    lda temp_calc_buffer+9
    ldx sfx_channel
    jsr famistudio_sfx_play

    pla
    tax
    pla
    tay
    rts
.endproc
.proc play_music
    sta temp_calc_buffer+2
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