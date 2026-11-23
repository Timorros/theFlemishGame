; Our default palette table 16 entries for tiles and 16 entries for sprites (uit het boek 5.8)
.segment "RODATA"
default_palette:
;background tile color palettes
.byte $0F,$15,$26,$37 ; bg0 purple/pink
.byte $0F,$09,$19,$29 ; bg1 green
.byte $0F,$01,$11,$21 ; bg2 blue
.byte $0F,$00,$10,$30 ; bg3 greyscale

;sprite color palette
.byte $0F,$11,$14,$16 ; p1, p2, p3
.byte $0F,$19,$30,$3d ; p4, white, black
.byte $0F,$00,$00,$00 ; sp2 teal
.byte $0F,$00,$00,$00 ; sp3 marine

welcome_txt:
.byte 'W','E','L','C', 'O', 'M', 'E', 'E', 'E',0

