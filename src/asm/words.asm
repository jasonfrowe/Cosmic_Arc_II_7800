; ===========================================================================
; The TALK screen's words (bank 7): written into the text rows by qw_build,
; called from bank 1 (tk_words); before it, qw_act does what the player asked
; (take the job, hand it over, give it up). The words themselves are people.asm, from
; story/people.txt (tools/people.py): a record each, name 12, title 26,
; then two lines of 38 for each level of standing.
; ===========================================================================
QW_TITLE  = 12
QW_SAYS   = 38
QW_LINE   = 38

qw_build
    lda #0
    sta tk_bn
    ldx tk_who
    lda qw_plo,x
    sta tk_pl
    lda qw_phi,x
    sta tk_ph
    lda qs_stand,x
    jsr qs_level
    sta tk_lvl
    ldx #1                  ; the name
    lda #10
    jsr sv_at
    lda #P_GOLD
    jsr sv_pen
    ldx #QW_TITLE
    jsr qw_put
    ldx #2                  ; the title
    lda #10
    jsr sv_at
    lda #P_GREY
    jsr sv_pen
    ldx #QW_SAYS-QW_TITLE
    jsr qw_put
    ldx #3                  ; STANDING  their level
    lda #10
    jsr sv_at
    lda #P_CYAN
    jsr sv_pen
    lda #<qw_s_st
    ldy #>qw_s_st
    ldx #10
    jsr sv_puts
    lda tk_lvl
    jsr qw_level
    lda tk_lvl              ; what their trust is worth: row 4
    cmp #2
    bcc qw_b_nf
    ldx #4
    lda #10
    jsr sv_at
    lda #P_GOLD
    jsr sv_pen
    ldx tk_who
    lda qw_flo,x
    ldy qw_fhi,x
    ldx #30
    jsr sv_puts
qw_b_nf
    lda tk_pg               ; what's happened, or what they say
    cmp #5
    bne qw_b_ng
    jmp qw_given
qw_b_ng
    cmp #6
    bne qw_b_n6
    jmp sy_b_page
qw_b_n6
    cmp #7
    bne qw_b_n7
    jmp sy_b_deal
qw_b_n7
    cmp #9
    bne qw_b_n9
    jmp sy_b_cast
qw_b_n9
    cmp #1
    bne qw_b_say
    jmp qw_news
qw_b_say
    ldx tk_lvl              ; what they say: rows 6-7
    beq qw_b_s
qw_b_l
    lda #2*QW_LINE
    jsr qw_add
    dex
    bne qw_b_l
qw_b_s
    ldx #6
qw_b_r
    stx tk_i
    lda #1
    jsr sv_at
    ldx #QW_LINE
    jsr qw_put
    ldx tk_i
    inx
    cpx #8
    bne qw_b_r
    ; fall through

; ---- the job (rows 9-11) ----
qw_job
    lda qj_st
    beq qw_j_o
    jmp qw_j_hand
qw_j_o
    lda tk_lvl              ; none in hand: theirs, if they've one
    bne qw_j_o1
    bit jo_st               ; (POOR: amends)
    bvc qw_j_op
    jmp qw_j_offer
qw_j_op
    ldx #9
    lda #1
    jsr sv_at
    lda #P_GOLD
    jsr sv_pen
    lda #<qw_s_poor
    ldx #>qw_s_poor
    jsr qw_line
    jmp qw_help
qw_j_o1
    jsr qs_isshut
    bne qw_j_none
    lda jo_st
    bne qw_j_offer
qw_j_none
    ldx #9
    lda #1
    jsr sv_at
    lda #P_CYAN
    jsr sv_pen
    lda #<qw_s_none
    ldx #>qw_s_none
    jsr qw_line
    jsr qs_era              ; (the next era's first day)
    sec
    lda #10
    sbc tk_rem
    clc
    adc gs_date
    sta sv_t0
    lda gs_date+1
    adc #0
    sta sv_t1
    jsr sv_dec4
    jmp qw_help
qw_j_offer
    lda #jo_st-qj_st
    jsr qw_task
    ldx #10
    lda #1
    jsr sv_at
    bit jo_st               ; (amends)
    bvc qw_j_pd
    lda #P_CYAN
    jsr sv_pen
    ldx #qw_s_free-qw_s_0
    jsr qw_say
    lda jo_st
    and #7
    cmp #JOB_GIVE
    beq qw_j_nh
    ldx #qw_s_unpaid-qw_s_0
    jsr qw_say
    jmp qw_j_sz
qw_j_pd
    clc                     ; by when
    lda gs_date
    adc jo_time
    sta sv_t0
    lda gs_date+1
    adc #0
    sta sv_t1
    jsr qw_by
    lda #P_CYAN
    jsr sv_pen
    ldx #qw_s_pays-qw_s_0
    jsr qw_say
    lda #P_WHITE
    jsr sv_pen
    lda jo_pay
    jsr sv_bcd
    lda jo_pay+1
    jsr sv_bcd
qw_j_sz
    lda jo_size
    beq qw_j_ns
    pha
    lda #P_WHITE
    jsr sv_pen
    lda #2
    jsr sv_skip
    pla
    jsr tx_digit
    jsr sv_putc
    lda #P_CYAN
    jsr sv_pen
    ldx #qw_s_holds-qw_s_0
    jsr qw_say
qw_j_ns
    lda jo_st
    bpl qw_j_nh
    lda #P_GOLD
    jsr sv_pen
    ldx #qw_s_hard-qw_s_0
    jsr qw_say
qw_j_nh
    lda tk_pg
    cmp #4
    bne qw_j_nm
    ldx #11
    lda #1
    jsr sv_at
    lda #P_GOLD
    jsr sv_pen
    lda #<qw_s_nocred
    ldx #>qw_s_nocred
    jsr qw_line
    rts
qw_j_nm
    cmp #3
    bne qw_j_nr
    ldx #11
    lda #1
    jsr sv_at
    lda #P_GOLD
    jsr sv_pen
    lda #<qw_s_room
    ldx #>qw_s_room
    jsr qw_line
    rts
qw_j_nr
    ldx #11
    lda #1
    jsr sv_at
    lda #P_GREY
    jsr sv_pen
    lda jo_st
    and #7
    cmp #JOB_GIVE
    bne qw_j_tk
    lda #<qw_s_donate
    ldx #>qw_s_donate
    jsr qw_line
    rts
qw_j_tk
    lda #<qw_s_take
    ldx #>qw_s_take
    jsr qw_line
    rts

; the job in hand
qw_j_hand
    lda #0
    jsr qw_task
    ldx #10
    lda #1
    jsr sv_at
    lda #P_CYAN
    jsr sv_pen
    ldx #qw_s_for-qw_s_0
    jsr qw_say
    lda #P_WHITE
    jsr sv_pen
    ldx qj_who
    jsr qw_name
    lda #2
    jsr sv_skip
    lda qj_size
    bne qw_jh_p
    jsr qj_count
    sty qn_a
    jsr tx_digit
    jsr sv_putc
    lda #("/"-32)*2
    jsr sv_putc
    lda qn_a
    jsr tx_digit
    jsr sv_putc
    jmp qw_jh_b
qw_jh_p
    jsr tx_digit
    jsr sv_putc
    ldx #qw_s_holds-qw_s_0
    jsr qw_say
qw_jh_b
    lda #2
    jsr sv_skip
    bit qj_st
    bvc qw_jh_d
    lda #P_CYAN
    jsr sv_pen
    ldx #qw_s_am-qw_s_0
    jsr qw_say
    jmp qw_jh_h
qw_jh_d
    lda qj_due
    sta sv_t0
    lda qj_due+1
    sta sv_t1
    jsr qw_by
qw_jh_h
    ldx #11
    lda #1
    jsr sv_at
    lda tk_pg
    cmp #2
    bne qw_jh_ns
    lda #P_GOLD
    jsr sv_pen
    bit qj_st               ; (amends: it costs nothing)
    bvs qw_jh_sf
    lda #<qw_s_sure
    ldx #>qw_s_sure
    jsr qw_line
    rts
qw_jh_sf
    lda #<qw_s_sure2
    ldx #>qw_s_sure2
    jsr qw_line
    rts
qw_jh_ns
    jsr qw_ready
    bcc qw_jh_g
    lda #P_GOLD
    jsr sv_pen
    lda qj_st
    and #3
    cmp #JOB_HUNT
    bne qw_jh_ha
    lda #<qw_s_report
    ldx #>qw_s_report
    jsr qw_line
    rts
qw_jh_ha
    lda #<qw_s_hand
    ldx #>qw_s_hand
    jsr qw_line
    rts
qw_jh_g
    lda #P_GREY
    jsr sv_pen
    lda #<qw_s_give
    ldx #>qw_s_give
    jsr qw_line
    rts

qw_help
    ldx #11
    lda #1
    jsr sv_at
    lda #P_GREY
    jsr sv_pen
    lda #<qw_s_tab
    ldx #>qw_s_tab
    jsr qw_line
    rts

; what the job is, row 9 (A: 0 the one in hand, or the offer's place after it)
qw_task
    sta qn_a
    ldx #9
    lda #1
    jsr sv_at
    lda #P_CYAN
    jsr sv_pen
    ldy qn_a
    lda qj_st,y
    and #7
    cmp #JOB_HUNT
    bne qw_t_nh
    ldx #qw_s_destroy-qw_s_0
    jsr qw_say
    lda #P_WHITE
    jsr sv_pen
    ldy qn_a
    lda qj_time,y
    jsr tx_digit
    jsr sv_putc
    lda #P_CYAN
    jsr sv_pen
    ldx #qw_s_pir-qw_s_0
    jmp qw_say
qw_t_nh
    cmp #JOB_GIVE
    bne qw_t_ng
    ldx #qw_s_give2-qw_s_0
    jsr qw_say
    lda #P_WHITE
    jsr sv_pen
    ldy qn_a
    lda qj_pay,y
    jsr sv_bcd
    ldy qn_a
    lda qj_pay+1,y
    jsr sv_bcd
    lda #P_CYAN
    jsr sv_pen
    ldx #qw_s_cred-qw_s_0
    jmp qw_say
qw_t_ng
    cmp #JOB_PARCEL
    bne qw_t_p_far278
    jmp qw_t_p
qw_t_p_far278
    ldx #qw_s_want-qw_s_0
    jsr qw_say
    lda #P_WHITE
    jsr sv_pen
    lda #0
    sta qn_x                ; (the kind)
    sta qn_r                ; (one's been written)
qw_t_l
    lda qn_a
    clc
    adc qn_x
    tay
    lda qj_want,y
    beq qw_t_n
    pha
    lda qn_r
    beq qw_t_f
    lda #(","-32)*2
    jsr sv_putc
    lda #1
    jsr sv_skip
qw_t_f
    inc qn_r
    pla
    pha
    jsr tx_digit
    jsr sv_putc
    lda #1
    jsr sv_skip
    ldx qn_x                ; (what one looks like, over its name: tk_beasts)
    ldy tk_bn
    txa
    sta tk_bk,y
    sec                     ; the name's middle, less half of 16
    lda sv_dst
    sbc #<($2700+3*40)
    asl
    adc qw_kln,x            ; (C = 0)
    asl
    sec
    sbc #8
    sta tk_bx,y
    inc tk_bn
    lda qw_kat,x
    clc
    adc #<qw_kinds
    pha
    lda #>qw_kinds
    adc #0
    tay
    lda qw_kln,x
    tax
    pla
    jsr sv_puts
    pla
    cmp #2
    bcc qw_t_n
    lda #("S"-32)*2
    jsr sv_putc
qw_t_n
    inc qn_x
    lda qn_x
    cmp #5
    bne qw_t_l
    rts
qw_t_p
    ldx #qw_s_parcel-qw_s_0
    jsr qw_say
    lda #P_WHITE
    jsr sv_pen
    ldy qn_a
    lda qj_dst,y
    sta qn_x
    clc
    adc #1
    jsr sv_dec2
    lda #(","-32)*2
    jsr sv_putc
    lda #1
    jsr sv_skip
    ldy qn_x                ; whose port that is
    ldx #0
qw_t_w
    dey
    bmi qw_t_wd
    lda gx_info,y
    and #3
    cmp #GT_PORT
    bne qw_t_w
    inx
    bne qw_t_w
qw_t_wd
    jmp qw_name

; BY and the date in sv_t0, sv_t1
qw_by
    lda #P_CYAN
    jsr sv_pen
    ldx #qw_s_by-qw_s_0
    jsr qw_say
    lda #P_WHITE
    jsr sv_pen
    jmp sv_dec4

; person X's name, without the spaces after it
qw_name
    lda qw_plo,x
    sta tk_pl
    lda qw_phi,x
    sta tk_ph
    sta sv_src+1
    lda tk_pl
    sta sv_src
    ldy #QW_TITLE
qw_n_l
    dey
    lda (sv_src),y
    beq qw_n_l
    iny
    tya
    tax
    lda tk_pl
    ldy tk_ph
    jmp sv_puts

; C = 1: the job's specimens are all aboard (its pirates all destroyed), and
; its person's here
qw_ready
    lda qj_st
    beq qw_r_no
    and #3
    cmp #JOB_PARCEL
    beq qw_r_no
    lda qj_who
    cmp tk_who
    bne qw_r_no
    jsr qj_count
    sty qn_a
    cmp qn_a
    rts                     ; (as many as wanted: C = 1)
qw_r_no
    clc
    rts

; ---- the news (rows 6-9): what's done, who thinks what of it ----
qw_news
    ldx #6
    lda #1
    jsr sv_at
    lda #P_GOLD
    jsr sv_pen
    ldx tk_ev
    lda qw_evs,x
    tax
    jsr qw_say
    lda tk_ev
    cmp #QE_GAVEUP          ; (or amends: unpaid)
    bcs qw_nw_s
    lda qj_pay              ; (as it was)
    jsr sv_bcd
    lda qj_pay+1
    jsr sv_bcd
    ldx #qw_s_cred-qw_s_0
    jsr qw_say
qw_nw_s
    lda #0
    sta tk_i
qw_nw_l
    ldy tk_i
    cpy qn_n
    beq qw_nw_d
    tya
    clc
    adc #7
    tax
    lda #1
    jsr sv_at
    lda #P_WHITE
    jsr sv_pen
    ldy tk_i
    ldx qn_who,y
    jsr qw_name
    ldy tk_i
    ldx #qw_s_up-qw_s_0
    lda qn_dir,y
    bne qw_nw_u
    ldx #qw_s_down-qw_s_0
qw_nw_u
    stx qn_a
    lda #P_CYAN
    jsr sv_pen
    ldx qn_a
    jsr qw_say
    ldy tk_i
    ldx qn_who,y
    lda qs_stand,x
    jsr qs_level
    jsr qw_level
    inc tk_i
    bne qw_nw_l
qw_nw_d
    ldx #11
    lda #1
    jsr sv_at
    lda #P_GREY
    jsr sv_pen
    lda #<qw_s_on
    ldx #>qw_s_on
    jsr qw_line
    rts
qw_evs    .byte qw_s_ev0-qw_s_0, qw_s_ev1-qw_s_0, qw_s_ev2-qw_s_0, qw_s_ev3-qw_s_0

; ---- what the player asked for (tk_act: 1 fire, 2 left) ----
qw_act
    lda tk_pg               ; (the story's pages: story.asm)
    cmp #6
    bne qw_ac_7
    jmp sy_page
qw_ac_7
    cmp #7
    bne qw_ac_9
    jmp sy_deal
qw_ac_9
    cmp #9
    bne qw_ac_j
    jmp sy_cast
qw_ac_j
    jsr qw_acts             ; and then: a friend, with nothing of theirs yet?
qw_act2
    lda tk_pg
    bne qw_g_r
    jsr sy_check            ; the story first
    bcs qw_g_r
    ldx tk_who
    lda qs_stand,x
    cmp #QS_FRIEND
    bcc qw_g_r
    jsr qs_bit
    sta qn_a
    and qs_keep,y
    bne qw_g_r
    lda qn_a
    ora qs_keep,y
    sta qs_keep,y
    lda #5
    sta tk_pg
    ldx tk_who
    lda qw_hull,x           ; (three come with a hull upgrade; or 500 credits,
    beq qw_g_s              ;  if it's at its most)
    lda gs_ulas
    cmp #EN_UPS
    bcs qw_g_c
    inc gs_ulas
    jsr en_setmax
    lda sp_energy
    clc
    adc #EN_STEP
    sta sp_energy
    lda #1
    bne qw_g_s
qw_g_c
    lda #$05
    sta pt_vh
    lda #0
    sta pt_vl
    jsr pt_add
    lda #2
qw_g_s
    sta tk_ev
    lda #SFX_CLEAR
    jmp sfx
qw_g_r
    rts
qw_hull   .byte 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 1     ; Tender Six, Juno Kesh, Wren Adair

; a keepsake's page (rows 6-9)
qw_given
    ldx #6
    lda #1
    jsr sv_at
    lda #P_GOLD
    jsr sv_pen
    lda #<qw_s_gift
    ldx #>qw_s_gift
    jsr qw_line
    ldx #7
    lda #1
    jsr sv_at
    lda #P_WHITE
    jsr sv_pen
    ldx tk_who
    lda qw_flo,x
    clc
    adc #30
    pha
    lda qw_fhi,x
    adc #0
    tay
    pla
    ldx #QW_LINE
    jsr sv_puts
    lda tk_ev
    beq qw_gv_n
    ldx #8
    lda #1
    jsr sv_at
    lda #P_WHITE
    jsr sv_pen
    lda #<qw_s_ghull
    ldx #>qw_s_ghull
    ldy tk_ev
    dey
    beq qw_gv_h
    lda #<qw_s_gcred
    ldx #>qw_s_gcred
qw_gv_h
    jsr qw_line
qw_gv_n
    ldx #9
    lda #1
    jsr sv_at
    lda #P_CYAN
    jsr sv_pen
    lda #<qw_s_gn
    ldx #>qw_s_gn
    jsr qw_line
    lda #P_WHITE
    jsr sv_pen
    jsr qs_kept
    jsr sv_dec2
    lda #<qw_s_of11
    ldx #>qw_s_of11
    jsr qw_line
    ldx #11
    lda #1
    jsr sv_at
    lda #P_GREY
    jsr sv_pen
    lda #<qw_s_on
    ldx #>qw_s_on
    jmp qw_line

qw_acts
    ldx tk_act
    lda #0
    sta tk_act
    dex
    bmi qw_a_x
    beq qw_a_left_far481
    jmp qw_a_left
qw_a_left_far481
    lda tk_pg               ; fire: on from the news, or a question
    beq qw_a_f
qw_a_ok
    lda #0
    sta tk_pg
    lda #SFX_BEEP
    jmp sfx
qw_a_f
    lda qj_st
    beq qw_a_take
    jsr qw_ready            ; the specimens handed over
    bcc qw_a_x
    ldx #4
qw_a_h
    sec
    lda gs_stasis,x
    sbc qj_want,x
    sta gs_stasis,x
    dex
    bpl qw_a_h
    lda #$FF
    jsr qj_done
    lda #QE_SPEC
    bcc qw_a_sp
    lda #QE_AMENDS
qw_a_sp
    ldy #SFX_CLEAR
qw_a_ev
    sta tk_ev
    lda #1
    sta tk_pg
    tya
    jmp sfx
qw_a_x
    rts
qw_a_take
    lda jo_st               ; the job taken: theirs to give, room for it
    beq qw_a_x
    lda tk_lvl
    bne qw_a_tp
    bit jo_st               ; (POOR: only amends)
    bvc qw_a_x
    lda jo_st
    and #7
    cmp #JOB_GIVE
    bne qw_a_tr
    jmp qw_a_give
qw_a_tp
    bit jo_st               ; (amends made already)
    bvs qw_a_x
    jsr qs_isshut
    bne qw_a_x
qw_a_tr
    jsr pt_holdused
    clc
    adc jo_size
    sta qn_a
    ldx gs_uhold
    lda up_holds,x
    cmp qn_a
    bcs qw_a_t
    lda #3
    sta tk_pg
    lda #SFX_HIT
    jmp sfx
qw_a_t
    ldx #JOB_LEN-1
qw_a_tl
    lda jo_st,x
    sta qj_st,x
    dex
    bpl qw_a_tl
    clc
    lda gs_date
    adc qj_time
    sta qj_due
    lda gs_date+1
    adc #0
    sta qj_due+1
    lda qj_st               ; (pirates: counted from now)
    and #3
    cmp #JOB_HUNT
    bne qw_a_tk
    lda gs_kills
    sta qj_due
    lda gs_kills+1
    sta qj_due+1
qw_a_tk
    lda #SFX_DELIVER
    jmp sfx
; a donation: there and then
qw_a_give
    sed
    sec
    lda gs_cred+2
    sbc jo_pay+1
    sta sv_t2
    lda gs_cred+1
    sbc jo_pay
    sta sv_t1
    lda gs_cred
    sbc #0
    cld
    bcs qw_a_gv
    lda #4
    sta tk_pg
    lda #SFX_HIT
    jmp sfx
qw_a_gv
    sta gs_cred
    lda sv_t1
    sta gs_cred+1
    lda sv_t2
    sta gs_cred+2
    lda tk_who
    sta qj_who
    lda jo_st
    sta qj_st
    lda #$FF
    jsr qj_done
    lda #QE_AMENDS
    ldy #SFX_CLEAR
    jmp qw_a_ev
qw_a_left
    lda tk_pg               ; left: give it up (asked twice)
    cmp #1
    bne qw_a_x_far728
    jmp qw_a_x
qw_a_x_far728
    cmp #5
    bne qw_a_n5
    jmp qw_a_x
qw_a_n5
    ldx qj_st
    bne qw_a_x_far730
    jmp qw_a_x
qw_a_x_far730
    cmp #2
    beq qw_a_g
    lda #2
    sta tk_pg
    lda #SFX_BEEP
    jmp sfx
qw_a_g
    lda #-2
    jsr qj_fail
    lda #QE_GAVEUP
    ldy #SFX_LOST
    beq qw_a_ev_far566
    jmp qw_a_ev
qw_a_ev_far566

; the string at X:A, to its $FF, to sv_dst
qw_line
    sta sv_src
    stx sv_src+1
    ldy #0
qw_ln_l
    lda (sv_src),y
    cmp #$FF
    beq qw_ln_r
    sta (sv_dst),y
    iny
    bne qw_ln_l
qw_ln_r
    tya
    jmp sv_skip
; the string at qw_s_0 + X, to its $FF, to sv_dst
qw_say
    ldy #0
qw_sy_l
    lda qw_s_0,x
    cmp #$FF
    beq qw_sy_r
    sta (sv_dst),y
    inx
    iny
    bne qw_sy_l
qw_sy_r
    tya
    jmp sv_skip

; the next X characters of the record to sv_dst
qw_put
    txa
    pha
    lda tk_pl
    ldy tk_ph
    jsr sv_puts
    pla
; the record's place on by A (X kept)
qw_add
    clc
    adc tk_pl
    sta tk_pl
    bcc qw_a_r
    inc tk_ph
qw_a_r
    rts

; level A, in its colour
qw_level
    pha
    tax
    lda qw_lvink,x
    jsr sv_pen
    pla
    asl
    asl
    asl
    adc #<qw_lv
    pha
    lda #>qw_lv
    adc #0
    tay
    pla
    ldx #8
    jmp sv_puts

qw_lvink  .byte P_GOLD, P_WHITE, P_CYAN, P_CYAN
qw_lv
    .byte ("P"-32)*2,("O"-32)*2,("O"-32)*2,("R"-32)*2,0,0,0,0   ; 'POOR    ' (8)
    .byte ("S"-32)*2,("T"-32)*2,("R"-32)*2,("A"-32)*2,("N"-32)*2,("G"-32)*2,("E"-32)*2,("R"-32)*2   ; 'STRANGER' (8)
    .byte ("T"-32)*2,("R"-32)*2,("U"-32)*2,("S"-32)*2,("T"-32)*2,("E"-32)*2,("D"-32)*2,0   ; 'TRUSTED ' (8)
    .byte ("F"-32)*2,("R"-32)*2,("I"-32)*2,("E"-32)*2,("N"-32)*2,("D"-32)*2,0,0   ; 'FRIEND  ' (8)
qw_s_st .byte ("S"-32)*2,("T"-32)*2,("A"-32)*2,("N"-32)*2,("D"-32)*2,("I"-32)*2,("N"-32)*2,("G"-32)*2,0,0   ; 'STANDING  ' (10)
; the kinds, one after another: where each starts, how long
qw_kat    .byte 0, 6, 12, 18, 26
qw_kln    .byte 6, 6, 6, 8, 6
qw_kinds .byte ("W"-32)*2,("A"-32)*2,("L"-32)*2,("K"-32)*2,("E"-32)*2,("R"-32)*2,("H"-32)*2,("O"-32)*2,("P"-32)*2,("P"-32)*2,("E"-32)*2,("R"-32)*2,("R"-32)*2,("U"-32)*2,("N"-32)*2,("N"-32)*2,("E"-32)*2,("R"-32)*2,("B"-32)*2,("U"-32)*2,("R"-32)*2,("R"-32)*2,("O"-32)*2,("W"-32)*2,("E"-32)*2,("R"-32)*2,("G"-32)*2,("L"-32)*2,("I"-32)*2,("D"-32)*2,("E"-32)*2,("R"-32)*2   ; 'WALKERHOPPERRUNNERBURROWERGLIDER' (32)
; short ones (qw_say: an offset, so 256 bytes of them), each to its $FF
qw_s_0
qw_s_ev0 .byte ("P"-32)*2,("A"-32)*2,("R"-32)*2,("C"-32)*2,("E"-32)*2,("L"-32)*2,0,("D"-32)*2,("E"-32)*2,("L"-32)*2,("I"-32)*2,("V"-32)*2,("E"-32)*2,("R"-32)*2,("E"-32)*2,("D"-32)*2,("."-32)*2,0,("P"-32)*2,("A"-32)*2,("I"-32)*2,("D"-32)*2,0,$FF   ; 'PARCEL DELIVERED. PAID '
qw_s_ev1 .byte ("H"-32)*2,("A"-32)*2,("N"-32)*2,("D"-32)*2,("E"-32)*2,("D"-32)*2,0,("O"-32)*2,("V"-32)*2,("E"-32)*2,("R"-32)*2,("."-32)*2,0,("P"-32)*2,("A"-32)*2,("I"-32)*2,("D"-32)*2,0,$FF   ; 'HANDED OVER. PAID '
qw_s_ev2 .byte ("J"-32)*2,("O"-32)*2,("B"-32)*2,0,("G"-32)*2,("I"-32)*2,("V"-32)*2,("E"-32)*2,("N"-32)*2,0,("U"-32)*2,("P"-32)*2,$FF   ; 'JOB GIVEN UP'
qw_s_want .byte ("W"-32)*2,("A"-32)*2,("N"-32)*2,("T"-32)*2,("E"-32)*2,("D"-32)*2,(":"-32)*2,0,$FF   ; 'WANTED: '
qw_s_parcel .byte ("P"-32)*2,("A"-32)*2,("R"-32)*2,("C"-32)*2,("E"-32)*2,("L"-32)*2,0,("T"-32)*2,("O"-32)*2,0,("S"-32)*2,("E"-32)*2,("C"-32)*2,0,$FF   ; 'PARCEL TO SEC '
qw_s_by .byte ("B"-32)*2,("Y"-32)*2,0,$FF   ; 'BY '
qw_s_pays .byte 0,0,("P"-32)*2,("A"-32)*2,("Y"-32)*2,("S"-32)*2,0,$FF   ; '  PAYS '
qw_s_holds .byte 0,("H"-32)*2,("O"-32)*2,("L"-32)*2,("D"-32)*2,("S"-32)*2,$FF   ; ' HOLDS'
qw_s_hard .byte 0,0,("H"-32)*2,("A"-32)*2,("R"-32)*2,("D"-32)*2,$FF   ; '  HARD'
qw_s_for .byte ("F"-32)*2,("O"-32)*2,("R"-32)*2,0,$FF   ; 'FOR '
qw_s_cred .byte 0,("C"-32)*2,("R"-32)*2,("E"-32)*2,("D"-32)*2,("I"-32)*2,("T"-32)*2,("S"-32)*2,$FF   ; ' CREDITS'
qw_s_up .byte 0,("S"-32)*2,("T"-32)*2,("A"-32)*2,("N"-32)*2,("D"-32)*2,("I"-32)*2,("N"-32)*2,("G"-32)*2,0,("U"-32)*2,("P"-32)*2,(":"-32)*2,0,$FF   ; ' STANDING UP: '
qw_s_down .byte 0,("S"-32)*2,("T"-32)*2,("A"-32)*2,("N"-32)*2,("D"-32)*2,("I"-32)*2,("N"-32)*2,("G"-32)*2,0,("D"-32)*2,("O"-32)*2,("W"-32)*2,("N"-32)*2,(":"-32)*2,0,$FF   ; ' STANDING DOWN: '
qw_s_ev3 .byte ("A"-32)*2,("M"-32)*2,("E"-32)*2,("N"-32)*2,("D"-32)*2,("S"-32)*2,0,("M"-32)*2,("A"-32)*2,("D"-32)*2,("E"-32)*2,$FF   ; 'AMENDS MADE'
qw_s_free .byte ("T"-32)*2,("O"-32)*2,0,("M"-32)*2,("A"-32)*2,("K"-32)*2,("E"-32)*2,0,("A"-32)*2,("M"-32)*2,("E"-32)*2,("N"-32)*2,("D"-32)*2,("S"-32)*2,$FF   ; 'TO MAKE AMENDS'
qw_s_unpaid .byte (","-32)*2,0,("U"-32)*2,("N"-32)*2,("P"-32)*2,("A"-32)*2,("I"-32)*2,("D"-32)*2,$FF   ; ', UNPAID'
qw_s_am .byte ("A"-32)*2,("M"-32)*2,("E"-32)*2,("N"-32)*2,("D"-32)*2,("S"-32)*2,$FF   ; 'AMENDS'
qw_s_destroy .byte ("D"-32)*2,("E"-32)*2,("S"-32)*2,("T"-32)*2,("R"-32)*2,("O"-32)*2,("Y"-32)*2,0,$FF   ; 'DESTROY '
qw_s_pir .byte 0,("P"-32)*2,("I"-32)*2,("R"-32)*2,("A"-32)*2,("T"-32)*2,("E"-32)*2,("S"-32)*2,$FF   ; ' PIRATES'
qw_s_give2 .byte ("D"-32)*2,("O"-32)*2,("N"-32)*2,("A"-32)*2,("T"-32)*2,("E"-32)*2,0,$FF   ; 'DONATE '
 if . - qw_s_0 > 256
 echo "words.asm: more than 256 bytes of short strings"
 err
 endif
; whole lines (qw_line)
qw_l_0
qw_s_take .byte ("F"-32)*2,("I"-32)*2,("R"-32)*2,("E"-32)*2,(":"-32)*2,0,("T"-32)*2,("A"-32)*2,("K"-32)*2,("E"-32)*2,0,("J"-32)*2,("O"-32)*2,("B"-32)*2,0,0,0,("B"-32)*2,("U"-32)*2,("T"-32)*2,("T"-32)*2,("O"-32)*2,("N"-32)*2,0,("2"-32)*2,(":"-32)*2,0,("N"-32)*2,("E"-32)*2,("X"-32)*2,("T"-32)*2,0,("T"-32)*2,("A"-32)*2,("B"-32)*2,$FF   ; 'FIRE: TAKE JOB   BUTTON 2: NEXT TAB'
qw_s_hand .byte ("F"-32)*2,("I"-32)*2,("R"-32)*2,("E"-32)*2,(":"-32)*2,0,("H"-32)*2,("A"-32)*2,("N"-32)*2,("D"-32)*2,0,("O"-32)*2,("V"-32)*2,("E"-32)*2,("R"-32)*2,0,0,0,("B"-32)*2,("U"-32)*2,("T"-32)*2,("T"-32)*2,("O"-32)*2,("N"-32)*2,0,("2"-32)*2,(":"-32)*2,0,("N"-32)*2,("E"-32)*2,("X"-32)*2,("T"-32)*2,0,("T"-32)*2,("A"-32)*2,("B"-32)*2,$FF   ; 'FIRE: HAND OVER   BUTTON 2: NEXT TAB'
qw_s_give .byte ("L"-32)*2,("E"-32)*2,("F"-32)*2,("T"-32)*2,(":"-32)*2,0,("G"-32)*2,("I"-32)*2,("V"-32)*2,("E"-32)*2,0,("U"-32)*2,("P"-32)*2,0,("J"-32)*2,("O"-32)*2,("B"-32)*2,0,0,0,("B"-32)*2,("U"-32)*2,("T"-32)*2,("T"-32)*2,("O"-32)*2,("N"-32)*2,0,("2"-32)*2,(":"-32)*2,0,("N"-32)*2,("E"-32)*2,("X"-32)*2,("T"-32)*2,0,("T"-32)*2,("A"-32)*2,("B"-32)*2,$FF   ; 'LEFT: GIVE UP JOB   BUTTON 2: NEXT TAB'
qw_s_sure .byte ("S"-32)*2,("U"-32)*2,("R"-32)*2,("E"-32)*2,("?"-32)*2,0,("S"-32)*2,("T"-32)*2,("A"-32)*2,("N"-32)*2,("D"-32)*2,("I"-32)*2,("N"-32)*2,("G"-32)*2,0,("G"-32)*2,("O"-32)*2,("E"-32)*2,("S"-32)*2,0,("D"-32)*2,("O"-32)*2,("W"-32)*2,("N"-32)*2,("."-32)*2,0,("L"-32)*2,("E"-32)*2,("F"-32)*2,("T"-32)*2,(":"-32)*2,0,("Y"-32)*2,("E"-32)*2,("S"-32)*2,$FF   ; 'SURE? STANDING GOES DOWN. LEFT: YES'
qw_s_room .byte ("N"-32)*2,("O"-32)*2,("T"-32)*2,0,("E"-32)*2,("N"-32)*2,("O"-32)*2,("U"-32)*2,("G"-32)*2,("H"-32)*2,0,("R"-32)*2,("O"-32)*2,("O"-32)*2,("M"-32)*2,0,("I"-32)*2,("N"-32)*2,0,("T"-32)*2,("H"-32)*2,("E"-32)*2,0,("H"-32)*2,("O"-32)*2,("L"-32)*2,("D"-32)*2,("S"-32)*2,$FF   ; 'NOT ENOUGH ROOM IN THE HOLDS'
qw_s_poor .byte ("N"-32)*2,("O"-32)*2,0,("W"-32)*2,("O"-32)*2,("R"-32)*2,("K"-32)*2,0,("F"-32)*2,("O"-32)*2,("R"-32)*2,0,("Y"-32)*2,("O"-32)*2,("U"-32)*2,("."-32)*2,0,("N"-32)*2,("O"-32)*2,("T"-32)*2,0,("A"-32)*2,("F"-32)*2,("T"-32)*2,("E"-32)*2,("R"-32)*2,0,("L"-32)*2,("A"-32)*2,("S"-32)*2,("T"-32)*2,0,("T"-32)*2,("I"-32)*2,("M"-32)*2,("E"-32)*2,("."-32)*2,$FF   ; 'NO WORK FOR YOU. NOT AFTER LAST TIME.'
qw_s_none .byte ("N"-32)*2,("O"-32)*2,0,("W"-32)*2,("O"-32)*2,("R"-32)*2,("K"-32)*2,0,("N"-32)*2,("O"-32)*2,("W"-32)*2,("."-32)*2,0,("A"-32)*2,("S"-32)*2,("K"-32)*2,0,("A"-32)*2,("G"-32)*2,("A"-32)*2,("I"-32)*2,("N"-32)*2,0,("O"-32)*2,("N"-32)*2,0,$FF   ; 'NO WORK NOW. ASK AGAIN ON '
qw_s_on .byte ("F"-32)*2,("I"-32)*2,("R"-32)*2,("E"-32)*2,(":"-32)*2,0,("G"-32)*2,("O"-32)*2,0,("O"-32)*2,("N"-32)*2,0,0,0,("B"-32)*2,("U"-32)*2,("T"-32)*2,("T"-32)*2,("O"-32)*2,("N"-32)*2,0,("2"-32)*2,(":"-32)*2,0,("N"-32)*2,("E"-32)*2,("X"-32)*2,("T"-32)*2,0,("T"-32)*2,("A"-32)*2,("B"-32)*2,$FF   ; 'FIRE: GO ON   BUTTON 2: NEXT TAB'
qw_s_tab .byte ("B"-32)*2,("U"-32)*2,("T"-32)*2,("T"-32)*2,("O"-32)*2,("N"-32)*2,0,("2"-32)*2,(":"-32)*2,0,("N"-32)*2,("E"-32)*2,("X"-32)*2,("T"-32)*2,0,("T"-32)*2,("A"-32)*2,("B"-32)*2,$FF   ; 'BUTTON 2: NEXT TAB'
qw_s_donate .byte ("F"-32)*2,("I"-32)*2,("R"-32)*2,("E"-32)*2,(":"-32)*2,0,("D"-32)*2,("O"-32)*2,("N"-32)*2,("A"-32)*2,("T"-32)*2,("E"-32)*2,0,0,0,("B"-32)*2,("U"-32)*2,("T"-32)*2,("T"-32)*2,("O"-32)*2,("N"-32)*2,0,("2"-32)*2,(":"-32)*2,0,("N"-32)*2,("E"-32)*2,("X"-32)*2,("T"-32)*2,0,("T"-32)*2,("A"-32)*2,("B"-32)*2,$FF   ; 'FIRE: DONATE   BUTTON 2: NEXT TAB'
qw_s_report .byte ("F"-32)*2,("I"-32)*2,("R"-32)*2,("E"-32)*2,(":"-32)*2,0,("R"-32)*2,("E"-32)*2,("P"-32)*2,("O"-32)*2,("R"-32)*2,("T"-32)*2,0,0,0,("B"-32)*2,("U"-32)*2,("T"-32)*2,("T"-32)*2,("O"-32)*2,("N"-32)*2,0,("2"-32)*2,(":"-32)*2,0,("N"-32)*2,("E"-32)*2,("X"-32)*2,("T"-32)*2,0,("T"-32)*2,("A"-32)*2,("B"-32)*2,$FF   ; 'FIRE: REPORT   BUTTON 2: NEXT TAB'
qw_s_nocred .byte ("N"-32)*2,("O"-32)*2,("T"-32)*2,0,("E"-32)*2,("N"-32)*2,("O"-32)*2,("U"-32)*2,("G"-32)*2,("H"-32)*2,0,("C"-32)*2,("R"-32)*2,("E"-32)*2,("D"-32)*2,("I"-32)*2,("T"-32)*2,("S"-32)*2,$FF   ; 'NOT ENOUGH CREDITS'
qw_s_sure2 .byte ("S"-32)*2,("U"-32)*2,("R"-32)*2,("E"-32)*2,("?"-32)*2,0,("I"-32)*2,("T"-32)*2,0,("C"-32)*2,("O"-32)*2,("S"-32)*2,("T"-32)*2,("S"-32)*2,0,("N"-32)*2,("O"-32)*2,("T"-32)*2,("H"-32)*2,("I"-32)*2,("N"-32)*2,("G"-32)*2,("."-32)*2,0,("L"-32)*2,("E"-32)*2,("F"-32)*2,("T"-32)*2,(":"-32)*2,0,("Y"-32)*2,("E"-32)*2,("S"-32)*2,$FF   ; 'SURE? IT COSTS NOTHING. LEFT: YES'
qw_s_gift .byte ("A"-32)*2,0,("K"-32)*2,("E"-32)*2,("E"-32)*2,("P"-32)*2,("S"-32)*2,("A"-32)*2,("K"-32)*2,("E"-32)*2,(","-32)*2,0,("F"-32)*2,("R"-32)*2,("O"-32)*2,("M"-32)*2,0,("A"-32)*2,0,("F"-32)*2,("R"-32)*2,("I"-32)*2,("E"-32)*2,("N"-32)*2,("D"-32)*2,(":"-32)*2,$FF   ; 'A KEEPSAKE, FROM A FRIEND:'
qw_s_ghull .byte ("."-32)*2,("."-32)*2,("."-32)*2,0,("A"-32)*2,("N"-32)*2,("D"-32)*2,0,("A"-32)*2,0,("H"-32)*2,("U"-32)*2,("L"-32)*2,("L"-32)*2,0,("U"-32)*2,("P"-32)*2,("G"-32)*2,("R"-32)*2,("A"-32)*2,("D"-32)*2,("E"-32)*2,$FF   ; '... AND A HULL UPGRADE'
qw_s_gcred .byte ("."-32)*2,("."-32)*2,("."-32)*2,0,("A"-32)*2,("N"-32)*2,("D"-32)*2,0,("5"-32)*2,("0"-32)*2,("0"-32)*2,0,("C"-32)*2,("R"-32)*2,("E"-32)*2,("D"-32)*2,("I"-32)*2,("T"-32)*2,("S"-32)*2,$FF   ; '... AND 500 CREDITS'
qw_s_gn .byte ("K"-32)*2,("E"-32)*2,("E"-32)*2,("P"-32)*2,("S"-32)*2,("A"-32)*2,("K"-32)*2,("E"-32)*2,("S"-32)*2,0,$FF   ; 'KEEPSAKES '
qw_s_of11 .byte ("/"-32)*2,("1"-32)*2,("1"-32)*2,$FF   ; '/11'
