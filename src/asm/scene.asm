; ===========================================================================
; The story's pictures (docs/STORY.md): the opening's, on a new voyage, and the
; endings'. The picture on rows 0-5 (160A), its words under it on rows 7-10
; (320A), fire for the next page (button 2: past the opening). gs_go = 5, st_sc
; which; the BASIC's scene and sceneloop.
;
; This is in bank 1; each picture's in a bank with what's needed to show it
; (scenedir.asm says where): a font, its runs, colours and words. The opening's
; are in banks 2 and 3, after deep space's and the planet's code ($A000 on), the
; endings' in 5.
;
; The display lists are built once, as it starts: a page is only new text in
; RAM. The mode changes from 160A to 320A on row 6, which is empty (sc_mid).
;
; $9000 and $B000 are holes in MARIA's holey DMA, so it's off for rows 0-5. The
; font is 8 lines, in the first 2K of a 4K block, on the lower half of each
; 16-line row; its upper half would read the 2K after: the 8-line holes hide it.
; ===========================================================================

SC_DLL    = $1809   ; 7800basic's DLL: row 0's entry
SC_SPACE  = 4       ; (codes 0-3: bank 5's signature)
SC_WAIT   = 90      ; lines from drawscreen's end to row 6 (sc_mid): the change
                    ;  comes 5-17 lines into the 24 empty ones (measured)

SC_VAULT  = 3       ; the opening's two (0-2: the endings')
SC_AWAY   = 4

; the opening's pictures done: docked at sector 1 (saved, the port's all set up),
; and Oma Brisk on the TALK screen; after her, the port's first tab. (Bank 4 in,
; and sv_enter done.)
sc_oma
    jsr pt_enter
    jsr jb_talk
    lda #ST_PAPERS
    sta st_beat
    lda #0
    sta st_p
    lda #6
    sta tk_pg
    lda #1
    sta tk_home
    rts

sc_intro  .byte 5   ; what gs_go starts a voyage as: 5 the opening, 0 none (build/test.a78: most of the tests)

; picture st_sc's bank in, and the screen made ready (after a blank frame)
sc_enter
    ldx st_sc
    lda sd_bank,x
    jsr bank_in
sc_en_v
    lda visibleover
    bne sc_en_v
    lda #%01000000          ; 160A
    sta sCTRL
    ldx st_sc
    lda sd_font,x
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
    lda sd_clo,x
    sta sv_src
    lda sd_chi,x
    sta sv_src+1
    ldy #0
    ldx #0
sc_en_c
    lda (sv_src),y
    sta P0C1,x
    iny
    inx
    txa                     ; (each palette's 4th place isn't a colour)
    and #3
    cmp #3
    bne sc_en_c
    inx
    cpx #24
    bne sc_en_c
    lda #$08                ; the help, the words
    sta P6C2
    lda #$0E
    sta P7C2
    lda #0
    sta st_p
    lda #1
    sta sv_pf
    sta sv_pf2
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
    lda #0
    sta sc_y
sc_en_r
    ldx st_sc
    lda sd_rlo,x
    sta sv_src
    lda sd_rhi,x
    sta sv_src+1
    ldy sc_y
    lda (sv_src),y
    pha
    tya
    clc
    adc #6
    tay
    lda (sv_src),y
    sta sv_src+1
    pla
    sta sv_src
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
    ldx st_sc
    lda sd_pic,x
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
    inc sc_y
    lda sc_y
    cmp #6
    bne sc_en_r
    rts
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
    lda sd_bg,x
    sta BACKGRND
    cpx #SC_VAULT           ; button 2: on past the opening
    bcc sc_f_f
    lda sp_fire2
    beq sc_f_f
    lda sv_pf2
    bne sc_f_f
    lda #SC_AWAY
    sta st_sc
    bne sc_f_m
sc_f_f
    lda sp_fire
    beq sc_f_r
    lda sv_pf
    bne sc_f_r
    lda #SFX_BEEP
    jsr sfx
    inc st_p
    ldx st_sc
    lda st_p
    cmp sd_n,x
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
    lda sp_fire2
    sta sv_pf2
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
    lda sd_plo,x            ; (its table: the pages' low bytes, then the high)
    sta sv_src
    lda sd_phi,x
    sta sv_src+1
    ldy st_p
    lda (sv_src),y
    pha
    tya
    clc
    adc sd_n,x
    tay
    lda (sv_src),y
    sta sv_src+1
    pla
    sta sv_src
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
    ldy #10
    lda st_sc
    cmp #SC_VAULT
    bcc sc_tx_h
    ldy #SC_HELPN-1
sc_tx_h
    lda sc_s_on,y
    sta $27C9,y
    dey
    bpl sc_tx_h
    rts
SC_HELPN  = 28
sc_s_on   .byte 42,45,54,41,30,4,43,51,4,51,50,4,4,4,38,57,56,56,51,50,4,22,30,4,55,47,45,52   ; 'FIRE: GO ON   BUTTON 2: SKIP' (the endings: the first 11)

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
    cpx #SC_VAULT           ; the vault: then away
    bne sc_lv_2
    inc st_sc
    lda #5
    sta gs_go
    rts
sc_lv_2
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
