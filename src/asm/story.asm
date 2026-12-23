; ===========================================================================
; The story (docs/STORY.md), on the TALK screen (bank 7; its words:
; story/story.txt). Six chapters, in steps (qs_story, bits 0-3): each step
; waits for one person, with a standing, or something kept or aboard. Talk to
; them then, and its pages show (tk_pg 6) before anything else they have to
; say; the last one read, the next step.
;
; Lady Zill deals (tk_pg 7): the lens; the relic, if she has it; or she buys
; the relic, and that's the false ending (scene.asm). Then the true one's
; second part: everyone comes aboard (tk_pg 9), one at a time.
; ===========================================================================

; what each step waits for: who, the least standing, what else (1 one of each
; common kind kept, 2 the relic aboard), and the moment it shows. (Step 9:
; Lady Zill's deal; 11: home, port.asm.)
SY_N      = 10
sy_cs     .byte 0, 1, 2, 3, 4, 5, 6, 7, 8, ST_LENS
sy_cw     .byte QS_OMA, QS_SIX, QS_SIX, QS_ANSEL, QS_QUILL, QS_QUILL, QS_WREN, QS_WREN, QS_ZILL, QS_OMA
sy_cl     .byte 2, 0, 2, 0, 2, 0, 1, 0, 1, 0
sy_cc     .byte 0, 0, 0, 0, 0, 1, 0, 2, 0, 0
sy_cb     .byte 0, 1, 2, 3, 4, 5, 6, 7, 8, 10
SY_LENS   = 9       ; (the moment the lens is had: the step's gone on already)

; anything of the story's for tk_who now? C = 1: tk_pg set
sy_check
    ldx tk_who
    lda qs_stand,x
    jsr qs_level
    sta tk_lvl
    lda qs_story
    and #ST_STEP
    sta qn_a
    ldx #SY_N-1
sy_ck_l
    lda sy_cs,x
    cmp qn_a
    bne sy_ck_n
    lda sy_cw,x
    cmp tk_who
    bne sy_ck_n
    lda tk_lvl
    cmp sy_cl,x
    bcc sy_ck_n
    lda sy_cc,x
    beq sy_ck_y
    cmp #1
    bne sy_ck_r
    ldy #4
sy_ck_k
    lda gs_keep,y
    beq sy_ck_n
    dey
    bpl sy_ck_k
    bmi sy_ck_y
sy_ck_r
    lda gs_relst
    cmp #1
    bne sy_ck_n
sy_ck_y
    lda sy_cb,x
sy_show                     ; moment A, from its first page
    sta st_beat
    lda #0
    sta st_p
    lda #6
    sta tk_pg
    sec
    rts
sy_ck_n
    dex
    bpl sy_ck_l
    ; Lady Zill's deals
    lda tk_who
    cmp #QS_ZILL
    bne sy_ck_no
    lda tk_lvl
    beq sy_ck_no
    lda qn_a
    cmp #7
    bcc sy_ck_no
    cmp #ST_END
    bcs sy_ck_no
    lda gs_relst            ; the relic back, if she has it
    cmp #2
    bne sy_ck_z
    lda st_no
    and #1
    bne sy_ck_z
    lda #0
    beq sy_ck_d
sy_ck_z
    lda qn_a                ; the lens
    cmp #9
    bne sy_ck_no
    lda st_no
    and #2
    bne sy_ck_no
    lda #1
sy_ck_d
    sta st_deal
    lda #0
    sta tk_ev
    lda #7
    sta tk_pg
    sec
    rts
sy_ck_no
    clc
    rts

; ---- what the player asked for ----
; a moment's page: fire: the next; the last: the step's done
sy_page
    jsr sy_fire
    bne sy_r
    inc st_p
    ldx st_beat
    lda st_p
    cmp sy_bn,x
    bcs sy_pg_d
    lda #SFX_BEEP
    jmp sfx
sy_pg_d
    cpx #ST_PAPERS          ; the opening's over: to the port (the page stays,
    bne sy_pg_e             ;  for the last frame)
    dec st_p
    lda #0
    sta gs_go
    lda #SFX_BEEP
    jmp sfx
sy_pg_e
    lda #0
    sta tk_pg
    lda #SFX_CLEAR
    jsr sfx
    lda st_beat
    cmp #SY_LENS
    beq sy_pg_n
    inc qs_story
sy_pg_n
    jmp qw_act2             ; and what's next
; Z = 1: fire (the player's wish, taken)
sy_fire
    ldx tk_act
    lda #0
    sta tk_act
    cpx #1
sy_r
    rts

; a deal: fire: buy it; left (the lens): sell her the relic, asked twice;
; right: not now
sy_deal
    ldx tk_act
    lda #0
    sta tk_act
    dex
    bmi sy_r
    beq sy_dl_buy
    dex
    beq sy_dl_sell
    lda #SFX_BEEP
    jsr sfx
    lda tk_ev
    cmp #2
    bne sy_dl_no
    lda #0                  ; (SURE? no)
    sta tk_ev
    rts
sy_dl_no
    ldx st_deal
    inx
    txa                     ; (1 the relic, 2 the lens)
    ora st_no
    sta st_no
    lda #0
    sta tk_pg
    jmp qw_act2
sy_dl_buy
    jsr sy_price
    sed
    sec
    lda gs_cred+1
    sbc qn_r
    tax
    lda gs_cred
    sbc qn_x
    cld
    bcs sy_dl_y
    lda #1                  ; (not enough)
    sta tk_ev
    lda #SFX_HIT
    jmp sfx
sy_dl_y
    sta gs_cred
    stx gs_cred+1
    lda #SFX_DELIVER
    jsr sfx
    lda st_deal
    bne sy_dl_l
    lda #1                  ; the relic's aboard
    sta gs_relst
    lda #0
    sta tk_pg
    jmp qw_act2
sy_dl_l
    inc qs_story            ; the lens: ST_LENS
    lda #SY_LENS
    jmp sy_show
sy_dl_sell
    lda st_deal
    beq sy_r
    lda gs_relst
    cmp #1
    beq sy_r_far207
    jmp sy_r
sy_r_far207
    lda tk_ev
    cmp #2
    beq sy_dl_s2
    lda #2
    sta tk_ev
    lda #SFX_BEEP
    jmp sfx
sy_dl_s2
    lda #2                  ; the false ending
    sta gs_relst
    lda qs_story
    and #ST_STEP
    ora #ST_FALSE | ST_HERS
    sta qs_story
    sed
    clc
    lda gs_cred
    adc #1
    cld
    bcc sy_dl_s3
    lda #$99
sy_dl_s3
    sta gs_cred
    lda #2
    sta st_sc
    lda #1
    sta tk_home
    lda #5
    sta gs_go
    rts

; the price of st_deal: qn_x, qn_r (gs_cred, gs_cred+1's BCD)
sy_price
    ldx tk_lvl
    lda st_deal
    bne sy_pr_l
    lda qs_story            ; the relic: 5000 more than she, or a port, paid
    asl
    rol
    rol
    and #3
    clc
    adc #4
    tax
sy_pr_l
    lda sy_prh,x
    sta qn_x
    lda sy_prl,x
    sta qn_r
    rts
;                the lens, by standing;  the relic: a 1.0 voyage's, a port's, hers
sy_prh    .byte $01, $01, $00, $00,      $00, $01, $01
sy_prl    .byte $00, $00, $50, $00,      $50, $00, $50

; everyone aboard: fire: the next of them; after Lady Zill, the basket
sy_cast
    jsr sy_fire
    bne sy_cs_r
    lda #SFX_BEEP
    jsr sfx
    inc st_cast
    ldx st_cast
    cpx #11
    bcs sy_cs_e
    lda sy_order,x
    sta tk_who
    rts
sy_cs_e
    lda #1
    sta st_sc
    lda #5
    sta gs_go
sy_cs_r
    rts
sy_order  .byte QS_OMA, QS_PELL, QS_QUILL, QS_SIX, QS_VANE, QS_ANSEL, QS_JUNO, QS_DUVAL, QS_MARROW, QS_WREN, QS_ZILL

; ---- the words ----
sy_b_page
    ldx #6
    lda #P_GOLD
    jsr sy_row
    ldx st_beat
    lda sy_tlo,x
    ldy sy_thi,x
    jsr sy_line
    ldx st_beat
    lda sy_bf,x
    clc
    adc st_p
    tax
    ldy sy_phi,x
    lda sy_plo,x
    ldx #7
    jsr sy_lines
    lda st_beat
    cmp #ST_PAPERS
    bne sy_b_on
    ldx #11
    lda #P_GREY
    jsr sy_row
    lda #<sy_s_skip
    ldy #>sy_s_skip
    jmp sy_line
sy_b_on
    ldx #11
    lda #P_GREY
    jsr sy_row
    lda #<sy_s_on
    ldy #>sy_s_on
    jmp sy_line

sy_b_cast
    ldx st_cast
    cpx #10                 ; (11: she's been, and the basket's next)
    bcc sy_bc_p
    ldx sy_bf+11            ; (Lady Zill's: a page)
    lda sy_plo,x
    ldy sy_phi,x
    jmp sy_bc_l
sy_bc_p
    txa
    asl
    tax
    lda tk_lvl
    cmp #2
    bcs sy_bc_t
    inx
sy_bc_t
    lda sy_clo,x
    ldy sy_chi,x
sy_bc_l
    ldx #7
    jsr sy_lines
    jmp sy_b_on

sy_b_deal
    lda st_deal
    bne sy_bd_l
    ldy #0                  ; the relic: sold to her, or to a port
    bit qs_story
    bmi sy_bd_s
    iny
    bne sy_bd_s
sy_bd_l
    ldy #2
sy_bd_s
    lda sy_dlo,y
    pha
    lda sy_dhi,y
    tay
    pla
    ldx #6
    jsr sy_lines
    ldx #9                  ; THE LENS: 10000 CREDITS
    lda #P_CYAN
    jsr sy_row
    ldx st_deal
    lda sy_wlo,x
    ldy sy_whi,x
    jsr sy_line
    lda #P_WHITE
    jsr sv_pen
    jsr sy_price
    lda qn_x
    ora qn_r
    bne sy_bd_p
    lda #<sy_s_gift
    ldy #>sy_s_gift
    jsr sy_line
    jmp sy_bd_2
sy_bd_p
    lda qn_x
    beq sy_bd_p4            ; (a digit, or none)
    jsr tx_digit
    jsr sv_putc
sy_bd_p4
    lda qn_r
    jsr sv_bcd
    lda #0
    jsr sv_bcd
    lda #<sy_s_cred
    ldy #>sy_s_cred
    jsr sy_line
sy_bd_2
    ldx #10
    lda #P_CYAN
    jsr sy_row
    ldy #1                  ; not enough
    lda tk_ev
    cmp #1
    beq sy_bd_t
    ldy #2                  ; sure?
    cmp #2
    beq sy_bd_t
    ldy #0                  ; LEFT: SELL HER THE RELIC
    lda st_deal
    beq sy_bd_h
    lda gs_relst
    cmp #1
    bne sy_bd_h
sy_bd_t
    lda sy_elo,y
    pha
    lda sy_ehi,y
    tay
    pla
    jsr sy_line
sy_bd_h
    ldx #11
    lda #P_GREY
    jsr sy_row
    lda #<sy_s_buy
    ldy #>sy_s_buy
    jmp sy_line

; row X, column 1, palette A
sy_row
    pha
    lda #1
    jsr sv_at
    pla
    jmp sv_pen
; the line at A, Y, to its $FF
sy_line
    sty sv_src+1
    sta sv_src
    ldy #0
sy_li_l
    lda (sv_src),y
    bmi sy_li_r
    sta (sv_dst),y
    iny
    bne sy_li_l
sy_li_r
    tya
    jmp sv_skip
; a page, at A, Y, from row X on
sy_lines
    sta sv_src
    sty sv_src+1
    stx tk_i
sy_ls_r
    ldx tk_i
    lda #P_WHITE
    jsr sy_row
    ldy #0
sy_ls_c
    lda (sv_src),y
    bmi sy_ls_e
    sta (sv_dst),y
    iny
    bne sy_ls_c
sy_ls_e
    tya
    sec                     ; (past its $FF)
    adc sv_src
    sta sv_src
    bcc sy_ls_n
    inc sv_src+1
sy_ls_n
    inc tk_i
    ldy #0
    lda (sv_src),y
    cmp #$FE
    bne sy_ls_r
    rts

sy_s_on .byte ("F"-32)*2,("I"-32)*2,("R"-32)*2,("E"-32)*2,(":"-32)*2,0,("G"-32)*2,("O"-32)*2,0,("O"-32)*2,("N"-32)*2,$FF   ; 'FIRE: GO ON'
sy_s_skip .byte ("F"-32)*2,("I"-32)*2,("R"-32)*2,("E"-32)*2,(":"-32)*2,0,("G"-32)*2,("O"-32)*2,0,("O"-32)*2,("N"-32)*2,0,0,0,("B"-32)*2,("U"-32)*2,("T"-32)*2,("T"-32)*2,("O"-32)*2,("N"-32)*2,0,("2"-32)*2,(":"-32)*2,0,("S"-32)*2,("K"-32)*2,("I"-32)*2,("P"-32)*2,$FF   ; 'FIRE: GO ON   BUTTON 2: SKIP'
sy_s_buy .byte ("F"-32)*2,("I"-32)*2,("R"-32)*2,("E"-32)*2,(":"-32)*2,0,("B"-32)*2,("U"-32)*2,("Y"-32)*2,0,("I"-32)*2,("T"-32)*2,0,0,0,("R"-32)*2,("I"-32)*2,("G"-32)*2,("H"-32)*2,("T"-32)*2,(":"-32)*2,0,("N"-32)*2,("O"-32)*2,("T"-32)*2,0,("N"-32)*2,("O"-32)*2,("W"-32)*2,$FF   ; 'FIRE: BUY IT   RIGHT: NOT NOW'
sy_s_gift .byte ("A"-32)*2,0,("G"-32)*2,("I"-32)*2,("F"-32)*2,("T"-32)*2,$FF   ; 'A GIFT'
sy_s_cred .byte 0,("C"-32)*2,("R"-32)*2,("E"-32)*2,("D"-32)*2,("I"-32)*2,("T"-32)*2,("S"-32)*2,$FF   ; ' CREDITS'
sy_s_w0 .byte ("T"-32)*2,("H"-32)*2,("E"-32)*2,0,("R"-32)*2,("E"-32)*2,("L"-32)*2,("I"-32)*2,("C"-32)*2,(":"-32)*2,0,$FF   ; 'THE RELIC: '
sy_s_w1 .byte ("T"-32)*2,("H"-32)*2,("E"-32)*2,0,("L"-32)*2,("E"-32)*2,("N"-32)*2,("S"-32)*2,(":"-32)*2,0,$FF   ; 'THE LENS: '
sy_wlo    .byte <sy_s_w0, <sy_s_w1
sy_whi    .byte >sy_s_w0, >sy_s_w1
sy_s_e0 .byte ("L"-32)*2,("E"-32)*2,("F"-32)*2,("T"-32)*2,(":"-32)*2,0,("S"-32)*2,("E"-32)*2,("L"-32)*2,("L"-32)*2,0,("H"-32)*2,("E"-32)*2,("R"-32)*2,0,("T"-32)*2,("H"-32)*2,("E"-32)*2,0,("R"-32)*2,("E"-32)*2,("L"-32)*2,("I"-32)*2,("C"-32)*2,(","-32)*2,0,("1"-32)*2,("0"-32)*2,("0"-32)*2,("0"-32)*2,("0"-32)*2,$FF   ; 'LEFT: SELL HER THE RELIC, 10000'
sy_s_e1 .byte ("N"-32)*2,("O"-32)*2,("T"-32)*2,0,("E"-32)*2,("N"-32)*2,("O"-32)*2,("U"-32)*2,("G"-32)*2,("H"-32)*2,0,("C"-32)*2,("R"-32)*2,("E"-32)*2,("D"-32)*2,("I"-32)*2,("T"-32)*2,("S"-32)*2,$FF   ; 'NOT ENOUGH CREDITS'
sy_s_e2 .byte ("S"-32)*2,("E"-32)*2,("L"-32)*2,("L"-32)*2,0,("I"-32)*2,("T"-32)*2,(","-32)*2,0,("S"-32)*2,("U"-32)*2,("R"-32)*2,("E"-32)*2,("?"-32)*2,0,("L"-32)*2,("E"-32)*2,("F"-32)*2,("T"-32)*2,(":"-32)*2,0,("Y"-32)*2,("E"-32)*2,("S"-32)*2,0,0,0,("R"-32)*2,("I"-32)*2,("G"-32)*2,("H"-32)*2,("T"-32)*2,(":"-32)*2,0,("N"-32)*2,("O"-32)*2,$FF   ; 'SELL IT, SURE? LEFT: YES   RIGHT: NO'
sy_elo    .byte <sy_s_e0, <sy_s_e1, <sy_s_e2
sy_ehi    .byte >sy_s_e0, >sy_s_e1, >sy_s_e2
sy_d0 .byte ("I"-32)*2,("T"-32)*2,0,("D"-32)*2,("O"-32)*2,("E"-32)*2,("S"-32)*2,("N"-32)*2,("'"-32)*2,("T"-32)*2,0,("W"-32)*2,("O"-32)*2,("R"-32)*2,("K"-32)*2,(","-32)*2,0,("D"-32)*2,("A"-32)*2,("R"-32)*2,("L"-32)*2,("I"-32)*2,("N"-32)*2,("G"-32)*2,("."-32)*2,0,("I"-32)*2,("T"-32)*2,0,("O"-32)*2,("N"-32)*2,("L"-32)*2,("Y"-32)*2,$FF   ; 'IT DOESN'T WORK, DARLING. IT ONLY'
    .byte ("S"-32)*2,("H"-32)*2,("I"-32)*2,("N"-32)*2,("E"-32)*2,("S"-32)*2,("."-32)*2,0,("D"-32)*2,("O"-32)*2,0,("B"-32)*2,("U"-32)*2,("Y"-32)*2,0,("I"-32)*2,("T"-32)*2,0,("B"-32)*2,("A"-32)*2,("C"-32)*2,("K"-32)*2,("."-32)*2,$FF   ; 'SHINES. DO BUY IT BACK.'
    .byte $FE
sy_d1 .byte ("S"-32)*2,("U"-32)*2,("C"-32)*2,("H"-32)*2,0,("A"-32)*2,("N"-32)*2,0,("U"-32)*2,("G"-32)*2,("L"-32)*2,("Y"-32)*2,0,("L"-32)*2,("A"-32)*2,("M"-32)*2,("P"-32)*2,("."-32)*2,0,("I"-32)*2,0,("H"-32)*2,("A"-32)*2,("D"-32)*2,0,("I"-32)*2,("T"-32)*2,0,("F"-32)*2,("R"-32)*2,("O"-32)*2,("M"-32)*2,0,("A"-32)*2,$FF   ; 'SUCH AN UGLY LAMP. I HAD IT FROM A'
    .byte ("P"-32)*2,("O"-32)*2,("R"-32)*2,("T"-32)*2,("."-32)*2,0,("I"-32)*2,0,("S"-32)*2,("U"-32)*2,("P"-32)*2,("P"-32)*2,("O"-32)*2,("S"-32)*2,("E"-32)*2,0,("Y"-32)*2,("O"-32)*2,("U"-32)*2,0,("W"-32)*2,("A"-32)*2,("N"-32)*2,("T"-32)*2,0,("I"-32)*2,("T"-32)*2,0,("N"-32)*2,("O"-32)*2,("W"-32)*2,("."-32)*2,$FF   ; 'PORT. I SUPPOSE YOU WANT IT NOW.'
    .byte $FE
sy_d2 .byte ("T"-32)*2,("H"-32)*2,("E"-32)*2,0,("G"-32)*2,("L"-32)*2,("A"-32)*2,("S"-32)*2,("S"-32)*2,(","-32)*2,0,("O"-32)*2,("R"-32)*2,0,("T"-32)*2,("H"-32)*2,("E"-32)*2,0,("L"-32)*2,("A"-32)*2,("M"-32)*2,("P"-32)*2,("."-32)*2,0,("O"-32)*2,("N"-32)*2,("E"-32)*2,0,("O"-32)*2,("F"-32)*2,0,("U"-32)*2,("S"-32)*2,$FF   ; 'THE GLASS, OR THE LAMP. ONE OF US'
    .byte ("G"-32)*2,("O"-32)*2,("E"-32)*2,("S"-32)*2,0,("H"-32)*2,("O"-32)*2,("M"-32)*2,("E"-32)*2,0,("W"-32)*2,("I"-32)*2,("T"-32)*2,("H"-32)*2,0,("B"-32)*2,("O"-32)*2,("T"-32)*2,("H"-32)*2,("."-32)*2,$FF   ; 'GOES HOME WITH BOTH.'
    .byte $FE
sy_dlo    .byte <sy_d0, <sy_d1, <sy_d2
sy_dhi    .byte >sy_d0, >sy_d1, >sy_d2
