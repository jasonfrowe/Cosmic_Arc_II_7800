; ===========================================================================
; The story's pictures (bank 5; docs/STORY.md 4): the picture on rows 0-5
; (160A), its words under it on rows 7-10 (320A), fire for the next page.
; gs_go = 5, st_sc which; the BASIC's sceneloop.
;
; The display lists are built once, as it starts: a page is only new text in
; RAM. The mode changes from 160A to 320A on row 6, which is empty (sc_mid).
;
; The bank ($8000 on): the font and the pictures' runs (tools/scenes.py), this
; from $8800, the pictures from $9000. $9000 and $B000 are holes in MARIA's
; holey DMA, so it's off for rows 0-5. The font is 8 lines, pages $80-$87, on
; the lower half of each 16-line row; its upper half would read $88-$8F, this
; code: the 8-line holes hide it.
; ===========================================================================

SC_DLL    = $1809   ; 7800basic's DLL: row 0's entry
SC_SPACE  = 4       ; (codes 0-3 are the bank's signature)
SC_WAIT   = 90      ; lines from drawscreen's end to row 6 (sc_mid): the change
                    ;  comes 5-17 lines into the 24 empty ones (measured)

sc_enter
    lda visibleover
    bne sc_enter
    lda #%01000000          ; 160A
    sta sCTRL
    lda #$80
    sta sCHARBASE
    ldx #33                 ; the holes
sc_en_h
    lda SC_DLL,x
    and #%10011111
    cpx #18
    bcc sc_en_h2
    ora #%00100000
sc_en_h2
    sta SC_DLL,x
    dex
    dex
    dex
    bpl sc_en_h
    ldx st_sc               ; the colours: 18 a picture
    lda sc_c18,x
    tax
    ldy #0
sc_en_c
    lda sc_cols,x
    sta P0C1,y
    inx
    iny
    tya                     ; (each palette's 4th place isn't a colour)
    and #3
    cmp #3
    bne sc_en_c
    iny
    cpy #24
    bne sc_en_c
    lda #$08                ; the help, the words
    sta P6C2
    lda #$0E
    sta P7C2
    lda #0
    sta st_p
    lda #1
    sta sv_pf
    jsr sc_text
    ; the words' rows: two objects of 20
    ldx #11
sc_en_t
    stx tk_i
    lda #0
    jsr sc_half
    lda #20
    jsr sc_half
    ldx tk_i
    dex
    cpx #6
    bne sc_en_t
    ; the picture: each row's runs
    ldx st_sc
    lda sc_r6,x
    sta sc_row
    lda #0
    sta sc_y
sc_en_r
    ldx sc_row
    lda sc_rlo,x
    sta sv_src
    lda sc_rhi,x
    sta sv_src+1
    ldy #0
sc_en_o
    sty sc_i
    lda (sv_src),y
    cmp #$FF
    beq sc_en_n
    sta temp3
    iny
    lda (sv_src),y
    asl
    sta temp1               ; (2 bytes a cell)
    asl
    asl
    sta temp4               ; (8 pixels)
    lda sc_y                ; + 40 x its row
    asl
    asl
    asl
    sta temp5
    asl
    asl
    adc temp5
    adc temp1
    sta temp1
    lda st_sc
    asl
    asl
    asl
    asl
    adc #$90
    sta temp2
    lda sc_y
    asl
    asl
    asl
    asl
    sta temp5
    lda #%01000000          ; (160A)
    sta temp6
    jsr plotsprite
    ldy sc_i
    iny
    iny
    bne sc_en_o
sc_en_n
    inc sc_row
    inc sc_y
    lda sc_y
    cmp #6
    bne sc_en_r
    rts
sc_c18    .byte 0, 18, 36
sc_r6     .byte 0, 6, 12
sc_row    = st_cast         ; (scratch: the cast's done, or not begun)
sc_y      = sv_t0
sc_i      = sv_t1

; row tk_i, 20 characters from column A
sc_half
    ldx tk_i
    pha
    clc
    adc sv_rowlo,x
    sta temp1
    lda sv_rowhi,x
    sta temp2
    lda #(7 << 5) | 12
    cpx #11
    bne sc_ha_p
    lda #(6 << 5) | 12
sc_ha_p
    sta temp3
    pla
    asl
    asl
    sta temp4
    stx temp5
    jmp plotcharacters

sc_frame
    lda visibleover
    bne sc_frame
    ldx st_sc               ; (sc_mid's black under the picture)
    lda sc_bg,x
    sta BACKGRND
    lda sp_fire
    beq sc_f_r
    lda sv_pf
    bne sc_f_r
    lda #SFX_BEEP
    jsr sfx
    inc st_p
    ldx st_sc
    lda st_p
    cmp sc_bn,x
    bcs sc_f_e
    jsr sc_text
    jmp sc_f_r
sc_f_e
    cpx #0                  ; the first: then everyone, on the TALK screen
    bne sc_f_m
    lda #4
    sta gs_go
    bne sc_f_r
sc_f_m
    lda #0
    sta gs_go
sc_f_r
    lda sp_fire
    sta sv_pf
    rts

; after drawscreen (the screen's just begun): 320A from row 6 on
sc_mid
    ldx #SC_WAIT
sc_md_l
    sta WSYNC
    dex
    bne sc_md_l
    lda #%01000011
    sta CTRL
    stx BACKGRND
    rts

; page st_p's words, over the last one's
sc_text
    lda #SC_SPACE
    ldx #199                ; (rows 7-11)
sc_tx_c
    sta $2728,x
    dex
    cpx #$FF
    bne sc_tx_c
    ldx st_sc
    lda sc_bf,x
    clc
    adc st_p
    tax
    lda sc_plo,x
    sta sv_src
    lda sc_phi,x
    sta sv_src+1
    ldx #7
sc_tx_r
    stx sc_i
    lda #1
    jsr sv_at
    ldy #0
sc_tx_l
    lda (sv_src),y
    bmi sc_tx_e
    sta (sv_dst),y
    iny
    bne sc_tx_l
sc_tx_e
    tya
    sec
    adc sv_src
    sta sv_src
    bcc sc_tx_n
    inc sv_src+1
sc_tx_n
    ldx sc_i
    inx
    ldy #0
    lda (sv_src),y
    cmp #$FE
    bne sc_tx_r
    ldy #SC_HELPN-1
sc_tx_h
    lda sc_s_on,y
    sta $27C9,y
    dey
    bpl sc_tx_h
    rts
SC_HELPN  = 11
sc_s_on   .byte 42,45,54,41,30,4,43,51,4,51,50   ; 'FIRE: GO ON'

; (after a blank frame) back to the maps' ways; what the story does next
sc_leave
    ldx #33
sc_lv_h
    lda SC_DLL,x
    and #%10011111
    ora #%01000000
    sta SC_DLL,x
    dex
    dex
    dex
    bpl sc_lv_h
    lda #0
    sta BACKGRND
    ldx st_sc
    bne sc_lv_1
    stx st_cast             ; everyone, from Oma Brisk (0) on
    stx tk_who
    stx tk_act
    lda #9
    sta tk_pg
    rts
sc_lv_1
    dex
    bne sc_lv_r
    lda qs_story            ; the true ending: done, THE ARK earned
    and #ST_STEP ^ $FF
    ora #ST_END
    sta qs_story
    lda #2                  ; (the relic: lit, no-one's to sell)
    sta gs_relst
    lda gs_ach3
    ora #2
    sta gs_ach3
sc_lv_r
    rts
