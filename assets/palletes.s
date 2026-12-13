; Our default palette table 16$00es for tiles and 16 entries for sprites (uit het boek 5.8)
.segment "RODATA"
default_palette:
;background tile color palettes
.byte $0F,$1A,$17,$27 ; zwart, groen, bruin, geel  (maze bushes en deur)
.byte $0F,$00,$17,$27 ; zwart, grijs, bruin, geel  
.byte $0F,$24,$2C,$27 ; zwart, paars, cyan, oranje (colors for ui borders)
.byte $0F,$16,$26,$30 ; zwart, rood, lichtrood, wit (logo start screen)

;sprite color palette
.byte $0F,$24,$2C,$27 ; zwart, paars, cyan, oranje (hoods van p1, p2, p3)
.byte $0F,$2A,$30,$0F ; zwart, groen, wit, zwart (p4 hood, gezichten)
.byte $0F,$28,$0F,$00 ; zwart, geel, zwart, donkergrijs (key)
.byte $0F,$07,$17,$00 ; zwart, donkerbruin, oranje, donkergrijs

welcome_txt:
.byte 'W','E','L','C', 'O', 'M', 'E', 'E', 'E',0

maze_attributes:
.byte $00, %00000010, $00, %00000010, $00, %00000010, $00, %00000000   ; rij 0-3  (8 blokken van 4 × 4 tiles)
.byte $00, $00, $00, $00, $00, $00, $00, $00   ; rij 0-3  (8 blokken van 4 × 4 tiles)
.byte $00, $00, $00, $00, $00, $00, $00, $00   ; rij 0-3  (8 blokken van 4 × 4 tiles)
.byte $00, $00, $00, $00, $00, $00, $00, $00 
.byte $00, $00, $00, $00, $00, $00, $00, $00   ; rij 0-3  (8 blokken van 4 × 4 tiles)
.byte $00, $00, $00, $00, $00, $00, $00, $00 
.byte $00, $00, $00, $00, $00, $00, $00, $00   ; rij 0-3  (8 blokken van 4 × 4 tiles)
.byte $00, $00, $00, $00, $00, $00, $00, $00 

