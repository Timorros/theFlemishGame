; Our default palette table 16$00es for tiles and 16 entries for sprites (uit het boek 5.8)
.segment "RODATA"
default_palette:
;background tile color palettes
.byte $0F,$1A,$1A,$37 ; Black, dark green, dark green, light orange
.byte $0F,$00,$10,$29 ; bg1 green
.byte $0F,$24,$2C,$27 ; p1 (blue), p2 (purple), p3 (red) | need player colors again for ui
.byte $0F,$16,$26,$30 ; p4 (green), white, black

;sprite color palette
.byte $0F,$24,$2C,$27 ; p1 (blue), p2 (purple), p3 (yellow)
.byte $0F,$2A,$30,$0F ; p4 (green), white, black (mages: faces and hoods)
.byte $0F,$28,$0f,$00 ; yellow, black (key)
.byte $0F,$07,$17,$00 ; 


welcome_txt:
.byte 'W','E','L','C', 'O', 'M', 'E', 'E', 'E',0

maze_attributes:
.byte $00, %00000010, $00, %00000010, $00, %00000010, $00, %00000011   ; rij 0-3  (8 blokken van 4 × 4 tiles)
.byte $00, $00, $00, $00, $00, $00, $00, $00   ; rij 0-3  (8 blokken van 4 × 4 tiles)
.byte $00, $00, $00, $00, $00, $00, $00, $00   ; rij 0-3  (8 blokken van 4 × 4 tiles)
.byte $00, $00, $00, $00, $00, $00, $00, $00 
.byte $00, $00, $00, $00, $00, $00, $00, $00   ; rij 0-3  (8 blokken van 4 × 4 tiles)
.byte $00, $00, $00, $00, $00, $00, $00, $00 
.byte $00, $00, $00, $00, $00, $00, $00, $00   ; rij 0-3  (8 blokken van 4 × 4 tiles)
.byte $00, $00, $00, $00, $00, $00, $00, $00 

