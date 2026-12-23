; ===========================================================================
; The TALK screen (bank 8): the person at this port, from the port's TALK
; tab (port.asm: gs_go = 4, tk_who; the BASIC's talkloop). Button 2: the
; port's next tab.
;
;   0     the tab bar
;   1-4   the portrait (columns 1-7), the name, the title, the standing
;   6-8   what they say
;   9-11  the job: offered, or in hand; what the buttons do
;
; The portrait is in 320C (the write mode bit in its display list entries),
; which MARIA mixes with the text's 320A on the same lines: a byte is four
; pixels, a pair of them one of palettes 4-7's colour 2. So the text here
; keeps to palettes 0-3, and the portrait's four colours are its own.
;
; This bank: code to $9000, then the portraits and the text half of the
; font at $A000 (tools/faces.py). $9000 and $B000 are holes in MARIA's holey
; DMA (7800basic has it on, for its sprites), so the portrait's four rows
; have it turned off while the screen's up.
; ===========================================================================

TK_DLL    = $1809+3 ; 7800basic's DLL (DLLMEM $1800): row 1's entry
TK_HOLEY  = %01000000

tk_enter
    lda #%01000011          ; 320A, 1-byte characters (the map's)
    sta sCTRL
    lda #$A0                ; (the font's half, at $A000)
    sta sCHARBASE
    ldx #9
tk_en_h
    lda TK_DLL,x
    and #TK_HOLEY ^ $FF
    sta TK_DLL,x
    dex
    dex
    dex
    bpl tk_en_h
    lda tk_who              ; the portrait's colours
    asl
    asl
    tax
    lda tk_fcol,x
    sta P4C2
    lda tk_fcol+1,x
    sta P5C2
    lda tk_fcol+2,x
    sta P6C2
    lda tk_fcol+3,x
    sta P7C2
    lda #1
    sta sv_pf
    sta sv_pf2
    sta sv_dirty
    lda #6
    sta sv_pjoy
    rts

; (after the last frame's been drawn, without the portrait)
tk_leave
    ldx #9
tk_lv_h
    lda TK_DLL,x
    ora #TK_HOLEY
    sta TK_DLL,x
    dex
    dex
    dex
    bpl tk_lv_h
    rts

tk_frame
    inc sv_tick
    lda sp_fire2            ; button 2 (fresh): the next tab
    beq tk_f_b
    lda sv_pf2
    bne tk_f_b
    lda #0
    sta gs_go
    lda #SFX_BEEP
    jsr sfx
tk_f_b
    lda gs_go
    beq tk_f_p
    lda sp_fire             ; fire (fresh): take the job, hand it over; left:
    beq tk_f_l              ;  give it up (words.asm qw_act)
    lda sv_pf
    bne tk_f_l
    lda #1
    bne tk_f_a
tk_f_l
    lda sp_joy
    cmp sv_pjoy
    beq tk_f_p
    cmp #6
    bne tk_f_p
    lda #2
tk_f_a
    sta tk_act
    sta sv_dirty
tk_f_p
    lda sp_joy
    sta sv_pjoy
    lda sp_fire
    sta sv_pf
    lda sp_fire2
    sta sv_pf2
    lda sv_dirty
    beq tk_f_nd
    lda #0
    sta sv_dirty
    jsr sv_cls
    lda #3                  ; the port's frame, TALK the tab
    ldx #4
    ldy pt_ntab
    jsr sv_tabbar
    jsr tk_words
tk_f_nd
    jsr sv_rows
    lda gs_go
    bne tk_face
    rts

; the portrait: four cells, a row each
tk_face
    ldx #3
tk_fc_l
    stx tk_i
    lda tk_who
    asl
    asl
    ora tk_i
    tay
    lda tk_flo,y
    sta temp1
    lda tk_fhi,y
    sta temp2
    lda #(4 << 5) | (32 - 14)       ; (palettes 4-7; 14 bytes)
    sta temp3
    lda #4                          ; column 1
    sta temp4
    txa
    asl
    asl
    asl
    asl
    adc #16                         ; row 1 on
    sta temp5
    lda #%11000000                  ; (320C: the write mode bit)
    sta temp6
    jsr plotsprite
    ldx tk_i
    dex
    bpl tk_fc_l
    rts
