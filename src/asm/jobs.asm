; ===========================================================================
; Jobs (docs/QUESTS.md 2), the map's half (bank 4, before the font): what the
; person at a port offers, worked out as their TALK tab opens; a parcel
; delivered on docking; the deadline; the job's line on the sector view and
; its mark on the chart. (Taking, handing over, giving up: words.asm, bank 7.
; The job itself, the pay, standing: quest.asm, bank 1.)
;
; An offer is for this visit: it's drawn from the galaxy's seed, the person
; and the stardate, not from M_RND, so asking again (or loading the voyage)
; gives the same, and coming back, some warps later, another. Specimens: one
; kind at least that wasn't in the last lot asked for (qs_ask), so no-one can
; go and fetch them first. (Creatures already in stasis count: good planning.)
; ===========================================================================

; scratch: deep space's HUD text ($23A0-$23C1: written anew by every HUD)
jb_cur    = $23A0   ; [8] the search: sectors reached last round (a bit each),
jb_vis    = $23A8   ; [8]   all reached,
jb_nxt    = $23B0   ; [8]   reached this round
jb_lo     = $23B8   ; the offer's own random numbers (16 bits)
jb_hi     = $23B9
jb_n      = $23BA
jb_k      = $23BB
jb_s      = $23BC   ; the search: the sector being left, the way, reached
jb_x      = $23BD
jb_y      = $23BE
jb_pl     = $23BF   ; the pay, binary
jb_ph     = $23C0
jb_rt     = $23C1   ; the longest route, there and back
jb_ex     = $23CC   ; kinds not to ask for first (a bit each)
; ... and var48 on (quest.asm's page; after the offer and the news)
jb_pd     = $018A   ; [11] warps from here to each port ($FF: no way)
jb_kd     = $0195   ; [5] ... to the nearest planet with each kind
jb_ks     = $019A   ; [5] ... which planet
jb_tgt    = $019F   ; the one sector asked about,
jb_tgd    = $01A0   ;   and its distance
jb_d      = $01A1
jb_only   = $01A2   ; not 0: only jb_tgt's wanted

JB_FAR    = 8       ; an ordinary job's farthest port or planet (warps)

; the TALK screen from here: who, what they offer (the BASIC goes: gs_go = 4)
jb_talk
    jsr pt_pidx
    stx tk_who
    jsr jb_offer
    lda #0
    sta tk_act
    sta st_no
    lda #4
    sta gs_go
    rts

; docked: a parcel for this port? Delivered: paid, its news on the TALK
; screen (C = 1)
jb_dock
    lda #0
    sta tk_pg
    sta tk_home
    sta qn_n
    lda qj_st
    and #3
    cmp #JOB_PARCEL
    bne jb_dk_no
    lda qj_dst
    cmp gs_sec
    bne jb_dk_no
    jsr pt_pidx             ; (who it's for)
    txa
    jsr qj_done
    lda #QE_PARCEL
    bcc jb_dk_p
    lda #QE_AMENDS
jb_dk_p
    sta tk_ev
    lda #1
    sta tk_pg
    sta tk_home
    sec
    rts
jb_dk_no
    clc
    rts

; a stardate's gone by: too late for the job?
jb_late
    lda qj_st
    beq jb_lt_r
    bit qj_st               ; (amends: no hurry)
    bvs jb_lt_r
    lda qj_due+1            ; due < the date
    cmp gs_date+1
    bcc jb_lt_y
    bne jb_lt_r
    lda qj_due
    cmp gs_date
    bcs jb_lt_r
jb_lt_y
    lda #-4
    jsr qj_fail
    lda #MSG_LATE
    sta gs_msg
jb_lt_r
    rts

; the Ark's lost (gx_lost, its message set): the job with it. (Amends: only
; a parcel, and nobody minds.)
jb_lost
    lda qj_st
    beq jb_lt_r
    bit qj_st
    bvc jb_ls_p
    and #3
    cmp #JOB_PARCEL
    bne jb_lt_r
    jmp qj_fail
jb_ls_p
    lda #-2
    jsr qj_fail
    lda #MSG_JLOST
    sta gs_msg
    rts

; ---------------------------------------------------------------------------
; the offer of tk_who, here (jo_st 0: none)
jb_offer
    lda #0
    ldx #JOB_LEN-1
jb_of_c
    sta jo_st,x
    dex
    bpl jb_of_c
    ldx tk_who
    stx jo_who
    lda qs_stand,x
    jsr qs_level
    sta tk_lvl
    beq jb_of_go            ; (POOR: always amends to make)
    jsr qs_isshut
    bne jb_lt_r
jb_of_go
    lda gs_date+1           ; the seed: the galaxy, who, when
    asl
    asl
    asl
    eor gs_date
    eor gs_seed+2
    sta jb_hi
    lda tk_who
    asl
    asl
    asl
    sec
    adc tk_who
    asl
    eor gs_seed+1
    sta jb_lo
    lda jb_hi
    eor gs_seed+3
    sta jb_hi
    ora jb_lo               ; (never all 0)
    bne jb_of_s
    inc jb_lo
jb_of_s
    lda #1
    jsr jb_rnd
    lda #1
    jsr jb_rnd
    lda gs_sec              ; the ways from here
    sta jb_tgt
    ldx #0
    stx jb_only
    jsr jb_bfs
    lda tk_lvl
    bne jb_of_w
    jmp jb_amends
jb_of_w
    ldy #0                  ; hard: TRUSTED or better, three times in four
    lda #4
    jsr jb_rnd
    cmp #0
    beq jb_of_h
    lda tk_lvl
    cmp #2
    bcc jb_of_h
    ldy #JOB_HARD
jb_of_h
    sty jo_st
    ldx tk_who
    lda jb_typ,x
    cmp #3
    bne jb_of_t
    lda #2
    jsr jb_rnd
    clc
    adc #1
jb_of_t
    cmp #JOB_PARCEL
    beq jb_of_p
    jmp jb_spec
jb_of_p
    jmp jb_parcel
; what each gives: 1 specimens, 2 a parcel, 3 either
jb_typ    .byte 2, 2, 1, 1, 2, 2, 3, 2, 1, 3, 1

; amends, from someone in POOR standing: a free job, one of two that suit them
jb_amends
    lda #JOB_FREE
    sta jo_st
    lda #2
    jsr jb_rnd
    ldx tk_who
    cmp #0
    beq jb_am_1
    lda jb_atb,x
    bne jb_am_2
jb_am_1
    lda jb_ata,x
jb_am_2
    cmp #JOB_GIVE
    beq jb_am_g
    cmp #JOB_HUNT
    beq jb_am_h
    cmp #JOB_PARCEL
    beq jb_am_p
    jsr jb_spec
    jmp jb_am_u
jb_am_p
    jsr jb_parcel
jb_am_u
    lda #0                  ; (unpaid)
    sta jo_pay
    sta jo_pay+1
    lda jo_st
    beq jb_am_g             ; (nowhere to go for it: credits then)
    rts
jb_am_h
    lda #JOB_FREE+JOB_HUNT
    sta jo_st
    lda gs_sec
    sta jo_dst
    jsr pt_tier
    tax
    lda jb_hunt,x
    sta jo_time
    rts
jb_am_g
    lda #JOB_FREE+JOB_GIVE
    sta jo_st
    jsr pt_tier
    tax
    lda jb_give,x
    sta jo_pay
    rts
; by person: Lady Zill wants pets, Marrow pirates ...
jb_ata    .byte JOB_PARCEL, JOB_PARCEL, JOB_SPEC, JOB_SPEC, JOB_PARCEL, JOB_PARCEL, JOB_SPEC, JOB_PARCEL, JOB_SPEC, JOB_HUNT, JOB_SPEC
jb_atb    .byte JOB_GIVE, JOB_GIVE, JOB_GIVE, JOB_GIVE, JOB_HUNT, JOB_GIVE, JOB_GIVE, JOB_HUNT, JOB_GIVE, JOB_GIVE, JOB_HUNT
; by tier: pirates to destroy; credits to give (hundreds, BCD)
jb_hunt   .byte 5, 6, 8, 9
jb_give   .byte $10, $15, $20, $30

; who wants specimens: their place in qs_ask
jb_slot   .byte 0, 0, 0, 1, 0, 0, 2, 0, 3, 4, 5

jb_none
    lda #0
    sta jo_st
    rts

; a parcel: an ordinary one to a port 2-8 warps off (else any), a hard one
; to the outer rim's three
jb_parcel
    lda jo_st
    ora #JOB_PARCEL
    sta jo_st
    bmi jb_p_h
    lda #11
    jsr jb_rnd
    tax
    stx jb_k
    ldy #11
jb_p_l
    lda jb_pd,x
    cmp #2
    bcc jb_p_n
    cmp #JB_FAR+1
    bcc jb_p_y
jb_p_n
    inx
    cpx #11
    bcc jb_p_n1
    ldx #0
jb_p_n1
    dey
    bne jb_p_l
    ldy #11
jb_p_l2
    lda jb_pd,x
    beq jb_p_n2
    cmp #$FF
    bne jb_p_y
jb_p_n2
    inx
    cpx #11
    bcc jb_p_n3
    ldx #0
jb_p_n3
    dey
    bne jb_p_l2
    beq jb_none
jb_p_h
    lda #3
    jsr jb_rnd
    clc
    adc #8
    tax
    ldy #3
jb_p_hl
    lda jb_pd,x
    beq jb_p_hn
    cmp #$FF
    bne jb_p_y
jb_p_hn
    inx
    cpx #11
    bcc jb_p_hn1
    ldx #8
jb_p_hn1
    dey
    bne jb_p_hl
    jmp jb_none
jb_p_y
    stx jb_k                ; port X, A warps off
    sta jb_rt
    asl                     ; the time: twice that and 4 (Pell's favour: 3 more)
    clc
    adc #4
    ldy qs_stand+QS_PELL
    cpy #QS_TRUST
    bcc jb_p_t
    clc
    adc #3
jb_p_t
    sta jo_time
    ldy #$FF                ; its sector
jb_p_s
    iny
    lda gx_info,y
    and #3
    cmp #GT_PORT
    bne jb_p_s
    dex
    bpl jb_p_s
    sty jo_dst
    lda #4                  ; its size: hard 4, else 2 or 3
    ldy jo_st
    bmi jb_p_z
    lda #2
    jsr jb_rnd
    clc
    adc #2
jb_p_z
    sta jo_size
    lda #50                 ; 50 + 40 a warp + 30 a hold
    ldx #0
    jsr jb_pay0
    lda jb_rt
    ldx #40
    jsr jb_paymul
    lda jo_size
    ldx #30
    jsr jb_paymul
    jmp jb_payend

; specimens: ordinary, 2 or 3 of one or two kinds from planets near enough;
; hard, one each of three of the four rarer kinds
jb_spec
    lda jo_st
    ora #JOB_SPEC
    sta jo_st
    ldx tk_who              ; what they asked for last time (asked again on
    ldy jb_slot,x           ;  this visit: the time before this one)
    lda gs_date
    cmp qs_askd
    beq jb_s_same
    sta qs_askd
    lda qs_ask,y
    sta qs_asko
jb_s_same
    lda qs_asko
    sta jb_ex
    bit jo_st
    bvc jb_s_pd
    lda #3                  ; amends: two of a common kind
    jsr jb_rnd
    sta jb_k
    jsr jb_near
    bcs jb_s_nf
    ldx jb_k
    lda #2
    sta jo_want,x
    jmp jb_s_route
jb_s_nf
    jmp jb_none
jb_s_pd
    lda jo_st
    bmi jb_s_h
    lda #5
    jsr jb_rnd
    sta jb_k
    jsr jb_near             ; the first kind
    bcs jb_s_no
    lda #2
    jsr jb_rnd
    clc
    adc #2
    sta jb_n
    lda #2                  ; another?
    jsr jb_rnd
    ldx jb_k
    cmp #0
    beq jb_s_1
    dec jb_n
    lda #1
    sta jo_want,x
    lda #0
    sta jb_ex
    jsr jb_nextk
    jsr jb_near             ; (it comes round to the first if there's no other)
    ldx jb_k
jb_s_1
    lda jo_want,x
    clc
    adc jb_n
    sta jo_want,x
    bne jb_s_route
jb_s_no
    jmp jb_none
jb_s_h
    lda #4                  ; (the one left out: 1-4)
    jsr jb_rnd
    clc
    adc #1
    sta jb_n
    tax                     ; (the same three as last time? leave out another)
    lda gx_bit,x
    eor #%00011110
    cmp jb_ex
    bne jb_s_hd
    dex
    bne jb_s_hx
    ldx #4
jb_s_hx
    stx jb_n
jb_s_hd
    ldx #4
jb_s_hl
    cpx jb_n
    beq jb_s_hn
    lda jb_kd,x
    cmp #$FF
    beq jb_s_no
    lda #1
    sta jo_want,x
jb_s_hn
    dex
    bne jb_s_hl
; the time: twice the longest route (there and back), 4 a creature, 10; the
; pay: about twice their bounties here, (30 + 8 x kind) x (2 + tier) each
jb_s_route
    lda gs_sec
    sta jo_dst              ; (back here)
    sta jb_tgt
    lda #1
    sta jb_only
    lda #0
    sta jb_rt
    tax
    sta qn_x                ; (the kinds, a bit each)
    jsr jb_pay0
    lda #10
    sta jo_time
    ldx #4
jb_s_rl
    stx jb_k
    lda jo_want,x
    beq jb_s_rn
    asl                     ; 4 a creature
    asl
    adc jo_time
    sta jo_time
    lda gx_bit,x
    ora qn_x
    sta qn_x
    lda jb_ks,x             ; back from there
    jsr jb_bfs
    ldx jb_k
    lda jb_tgd
    cmp #$FF                ; (no way back)
    bne jb_s_no_far404
    jmp jb_s_no
jb_s_no_far404
    clc
    adc jb_kd,x
    cmp jb_rt
    bcc jb_s_r1
    sta jb_rt
jb_s_r1
    txa                     ; its bounty
    asl
    asl
    asl
    adc #30
    ldy jo_want,x
    sty jb_n
    tax
    stx jb_x
    jsr pt_tier
    clc
    adc #2
    sta jb_y
jb_s_r2
    lda jb_y
    ldx jb_x
    jsr jb_paymul
    dec jb_n
    bne jb_s_r2
jb_s_rn
    ldx jb_k
    dex
    bpl jb_s_rl
    lda jb_rt
    asl
    clc
    adc jo_time
    sta jo_time
    ldx tk_who
    ldy jb_slot,x
    lda qn_x
    sta qs_ask,y
    ; fall through

; the pay: half as much again from the evil, a quarter more from a FRIEND
jb_payend
    lda jb_ph
    sta jb_y
    lda jb_pl
    sta jb_x
    lsr jb_y                ; (half)
    ror jb_x
    ldx tk_who
    lda qs_side,x
    cmp #2
    bne jb_pe_f
    jsr jb_payadd
jb_pe_f
    lda tk_lvl
    cmp #3
    bne jb_pe_b
    lda jb_ph
    lsr
    sta jb_y
    lda jb_pl
    ror
    lsr jb_y
    ror
    sta jb_x
    jsr jb_payadd
jb_pe_b
    lda #0                  ; to BCD
    sta jo_pay
    sta jo_pay+1
    ldx #16
    sed
jb_pe_l
    asl jb_pl
    rol jb_ph
    lda jo_pay+1
    adc jo_pay+1
    sta jo_pay+1
    lda jo_pay
    adc jo_pay
    sta jo_pay
    dex
    bne jb_pe_l
    cld
    rts

; the pay = X:A
jb_pay0
    sta jb_pl
    stx jb_ph
    rts
; + A x X
jb_paymul
    sta M_A
    stx M_B
    lda #0
    sta M_A+1
    sta M_B+1
    sta M_CTRL
    clc
    lda M_P
    adc jb_pl
    sta jb_pl
    lda M_P+1
    adc jb_ph
    sta jb_ph
    rts
; + jb_y:jb_x
jb_payadd
    clc
    lda jb_pl
    adc jb_x
    sta jb_pl
    lda jb_ph
    adc jb_y
    sta jb_ph
    rts

; from kind jb_k on, round, the first there's a planet with near enough (else
; the first anywhere) and not in jb_ex (else any): jb_k; C = 1: none at all
jb_near
    jsr jb_nr_2
    bcc jb_nr_r
    lda #0
    sta jb_ex
jb_nr_2
    lda #JB_FAR+1
    jsr jb_nr_t
    bcc jb_nr_r
    lda #$FF
jb_nr_t
    sta jb_x
    ldy #5
jb_nr_l
    ldx jb_k
    lda jb_kd,x
    cmp jb_x
    bcs jb_nr_n
    lda gx_bit,x
    and jb_ex
    beq jb_nr_r             ; (C = 0)
jb_nr_n
    jsr jb_nextk
    dey
    bne jb_nr_l
    sec
jb_nr_r
    rts
jb_nextk
    ldx jb_k
    inx
    cpx #5
    bcc jb_nk_r
    ldx #0
jb_nk_r
    stx jb_k
    rts

; the offer's random number below A (X, Y kept)
jb_rnd
    sta M_B
    txa
    pha
    ldx #8
jb_rn_l
    lsr jb_hi
    ror jb_lo
    bcc jb_rn_n
    lda jb_hi
    eor #$B4
    sta jb_hi
jb_rn_n
    dex
    bne jb_rn_l
    pla
    tax
    lda jb_lo
    sta M_A
    lda #0
    sta M_A+1
    sta M_B+1
    sta M_CTRL
    lda M_P+1
    rts

; ---------------------------------------------------------------------------
; The shortest ways from sector A, round by round: jb_tgd the warps to
; jb_tgt; and unless jb_only, jb_pd to each port, jb_kd to the nearest planet
; with each kind (jb_ks). $FF: no way.
jb_bfs
    sta jb_y
    ldx #23
    lda #0
    sta jb_d
jb_b_c
    sta jb_cur,x            ; (and jb_vis, jb_nxt)
    dex
    bpl jb_b_c
    lda #$FF
    sta jb_tgd
    ldx jb_only
    bne jb_b_s
    ldx #15                 ; (jb_pd and jb_kd)
jb_b_f
    sta jb_pd,x
    dex
    bpl jb_b_f
jb_b_s
    jsr jb_reach            ; the first
jb_b_round
    ldx #7                  ; the last round's; any?
    lda #0
    sta jb_n
jb_b_m
    lda jb_nxt,x
    sta jb_cur,x
    ora jb_n
    sta jb_n
    lda #0
    sta jb_nxt,x
    dex
    bpl jb_b_m
    lda jb_n
    beq jb_b_r
    inc jb_d
    lda #63
    sta jb_s
jb_b_sl
    lda jb_s
    jsr jb_bit
    and jb_cur,x
    beq jb_b_sn
    ldx #7
jb_b_xl
    lda jb_s
    jsr gx_warpto           ; (X kept)
    bcs jb_b_xn
    stx jb_x
    sta jb_y
    jsr jb_bit
    and jb_vis,x
    bne jb_b_xo
    jsr jb_reach
jb_b_xo
    ldx jb_x
jb_b_xn
    dex
    bpl jb_b_xl
jb_b_sn
    dec jb_s
    bpl jb_b_sl
    bmi jb_b_round
jb_b_r
    rts

; sector A: its bit A, in byte X
jb_bit
    pha
    lsr
    lsr
    lsr
    tay
    pla
    and #7
    tax
    lda gx_bit,x
    pha
    tya
    tax
    pla
    rts

; sector jb_y reached, jb_d warps from the start
jb_reach
    lda jb_y
    jsr jb_bit
    pha
    ora jb_vis,x
    sta jb_vis,x
    pla
    ora jb_nxt,x
    sta jb_nxt,x
    lda jb_y
    cmp jb_tgt
    bne jb_r_nt
    lda jb_d
    sta jb_tgd
    lda jb_only             ; (all that's wanted: back to jb_bfs's caller)
    beq jb_r_nt
    pla
    pla
    rts
jb_r_nt
    lda jb_only
    bne jb_b_r
    ldx jb_y
    lda gx_info,x
    and #3
    cmp #GT_PLANET
    beq jb_r_pl
    cmp #GT_PORT
    bne jb_b_r
    ldy #0                  ; a port: which
jb_r_pi
    dex
    bmi jb_r_pd
    lda gx_info,x
    and #3
    cmp #GT_PORT
    bne jb_r_pi
    iny
    bne jb_r_pi
jb_r_pd
    cpy #11
    bcs jb_b_r
    lda jb_d
    sta jb_pd,y
    rts
jb_r_pl
    jsr gx_plevel           ; a planet: its band of three kinds
    tay
    ldx jb_kbase-1,y
    ldy #3
jb_r_k
    cpx #5
    bcs jb_b_r
    lda jb_kd,x
    cmp #$FF
    bne jb_r_kn
    lda jb_d
    sta jb_kd,x
    lda jb_y
    sta jb_ks,x
jb_r_kn
    inx
    dey
    bne jb_r_k
    rts
jb_kbase  .byte 0, 1, 2, 2, 3       ; (surface.asm's pl_kbase)

; ---------------------------------------------------------------------------
; the sector view's row 3, with no message: the job
;   JOB: SISTER ANSEL 1/3  BY 0060     JOB: PARCEL TO SEC 23  BY 0060
jb_line
    lda qj_st
    bne jb_ln_y
    rts
jb_ln_y
    ldx #3
    lda #1
    jsr sv_at
    lda #P_CYAN
    jsr sv_pen
    lda #<jb_s_job
    ldy #>jb_s_job
    ldx #5
    jsr sv_puts
    lda #P_WHITE
    jsr sv_pen
    lda qj_st
    and #3
    cmp #JOB_PARCEL
    beq jb_ln_p
    jsr jb_name
    lda #1
    jsr sv_skip
    jsr qj_count            ; how many aboard, of how many
    sty jb_n
    jsr tx_digit
    jsr sv_putc
    lda #("/"-32)*2
    jsr sv_putc
    lda jb_n
    jsr tx_digit
    jsr sv_putc
    jmp jb_ln_d
jb_ln_p
    lda #<jb_s_parcel
    ldy #>jb_s_parcel
    ldx #14
    jsr sv_puts
    ldx qj_dst
    inx
    txa
    jsr sv_dec2
jb_ln_d
    lda #2
    jsr sv_skip
    bit qj_st               ; (amends: no last day)
    bvc jb_ln_h
    lda #P_CYAN
    jsr sv_pen
    lda #<jb_s_am
    ldy #>jb_s_am
    ldx #6
    jmp sv_puts
jb_ln_h
    sec                     ; two days left or less: red
    lda qj_due
    sbc gs_date
    cmp #3
    lda #P_CYAN
    bcs jb_ln_c
    lda #P_RED
jb_ln_c
    jsr sv_pen
    lda #<jb_s_by
    ldy #>jb_s_by
    ldx #3
    jsr sv_puts
    lda qj_due
    sta sv_t0
    lda qj_due+1
    sta sv_t1
    jmp sv_dec4
; the job's person's name
jb_name
    lda qj_who
    asl
    clc
    adc qj_who
    asl
    asl                     ; (x 12)
    tay
    ldx #12
jb_nm_e
    lda qn_names+11,y       ; (its length: spaces off the end)
    bne jb_nm_g
    dey
    dex
    bne jb_nm_e
jb_nm_g
    stx jb_n
    lda qj_who
    asl
    clc
    adc qj_who
    asl
    asl
    adc #<qn_names
    pha
    lda #>qn_names
    adc #0
    tay
    pla
    ldx jb_n
    jmp sv_puts
jb_s_job .byte ("J"-32)*2,("O"-32)*2,("B"-32)*2,(":"-32)*2,0   ; 'JOB: ' (5)
jb_s_parcel .byte ("P"-32)*2,("A"-32)*2,("R"-32)*2,("C"-32)*2,("E"-32)*2,("L"-32)*2,0,("T"-32)*2,("O"-32)*2,0,("S"-32)*2,("E"-32)*2,("C"-32)*2,0   ; 'PARCEL TO SEC ' (14)
jb_s_by .byte ("B"-32)*2,("Y"-32)*2,0   ; 'BY ' (3)

jb_s_am .byte ("A"-32)*2,("M"-32)*2,("E"-32)*2,("N"-32)*2,("D"-32)*2,("S"-32)*2   ; 'AMENDS' (6)

; ---------------------------------------------------------------------------
; Leaving Lady Zill's port: one time in five, and once an era at most,
; something's gone: a creature the job in hand doesn't need (never a
; blinker), or a tenth of the credits aboard, 500 at most. Never the bank's,
; a kept pair, the relic or a parcel. (Before the voyage's saved.)
jb_thief
    jsr pt_pidx
    cpx #QS_ZILL
    beq jb_th_r_far956
    jmp jb_th_r
jb_th_r_far956
    jsr qs_era
    cmp qs_thief
    bne jb_th_r_far959
    jmp jb_th_r
jb_th_r_far959
    lda #5
    jsr gx_rand
    beq jb_th_r_far962
    jmp jb_th_r
jb_th_r_far962
    lda #2
    jsr gx_rand
    beq jb_th_c
    lda #5                  ; a creature, from a random kind on
    jsr gx_rand
    tax
    ldy #5
jb_th_l
    lda qj_st
    and #3
    cmp #JOB_SPEC
    beq jb_th_w
    lda #0
    beq jb_th_n
jb_th_w
    lda qj_want,x
jb_th_n
    cmp gs_stasis,x         ; (wanted < aboard: one to spare)
    bcc jb_th_k
    inx
    cpx #5
    bcc jb_th_x
    ldx #0
jb_th_x
    dey
    bne jb_th_l
jb_th_c
    lda gs_cred             ; credits / 10
    sta sv_t0
    lda gs_cred+1
    sta pt_vh
    lda gs_cred+2
    sta pt_vl
    ldx #4
jb_th_d
    lsr sv_t0
    ror pt_vh
    ror pt_vl
    dex
    bne jb_th_d
    lda sv_t0
    bne jb_th_m
    lda pt_vh
    cmp #$05
    bcc jb_th_o
jb_th_m
    lda #$05
    sta pt_vh
    lda #0
    sta pt_vl
jb_th_o
    lda pt_vh
    ora pt_vl
    beq jb_th_r             ; (nothing worth taking)
    lda pt_vh
    sta tk_tha
    lda pt_vl
    sta tk_tha+1
    jsr pt_sub
    ldx #5
    bne jb_th_s
jb_th_k
    dec gs_stasis,x
jb_th_s
    stx tk_th
    jsr qs_era
    sta qs_thief
    lda #MSG_THIEF
    sta gs_msg
jb_th_r
    rts
; what's gone (row 3): ONE GLIDER, or 0050 CREDITS, LIGHTER. LADY ZILL WAVES.
jb_thmsg
    ldx tk_th
    cpx #5
    bcs jb_tm_c
    lda #<jb_s_one
    ldy #>jb_s_one
    ldx #4
    jsr sv_puts
    ldx tk_th
    lda pt_knlo,x
    ldy pt_knhi,x
    pha
    lda jb_knln,x
    tax
    pla
    jsr sv_puts
    jmp jb_tm_l
jb_tm_c
    lda tk_tha
    jsr sv_bcd
    lda tk_tha+1
    jsr sv_bcd
    lda #<jb_s_cred
    ldy #>jb_s_cred
    ldx #8
    jsr sv_puts
jb_tm_l
    lda #<jb_s_light
    ldy #>jb_s_light
    ldx #26
    jmp sv_puts
jb_knln   .byte 6, 6, 6, 8, 6
jb_s_one .byte ("O"-32)*2,("N"-32)*2,("E"-32)*2,0   ; 'ONE ' (4)
jb_s_cred .byte 0,("C"-32)*2,("R"-32)*2,("E"-32)*2,("D"-32)*2,("I"-32)*2,("T"-32)*2,("S"-32)*2   ; ' CREDITS' (8)
jb_s_light .byte 0,("L"-32)*2,("I"-32)*2,("G"-32)*2,("H"-32)*2,("T"-32)*2,("E"-32)*2,("R"-32)*2,("."-32)*2,0,("L"-32)*2,("A"-32)*2,("D"-32)*2,("Y"-32)*2,0,("Z"-32)*2,("I"-32)*2,("L"-32)*2,("L"-32)*2,0,("W"-32)*2,("A"-32)*2,("V"-32)*2,("E"-32)*2,("S"-32)*2,("."-32)*2   ; ' LIGHTER. LADY ZILL WAVES.' (26)

; the chart: the job's sector, a ! blinking (visited yet or not)
jb_mark
    lda sv_tick
    and #16
    bne jb_mk_j
    ldx ch_blk              ; ... and Wren's blinker world, a *, in turn with it
    bmi jb_mk_r
    lda #<jb_star
    sta temp1
    lda #>jb_star
    sta temp2
    lda #(P_RED << 5) | 31
    bne jb_mk_p
jb_mk_j
    lda qj_st
    beq jb_mk_r
    ldx qj_dst
    lda #<jb_excl
    sta temp1
    lda #>jb_excl
    sta temp2
    lda #(P_GOLD << 5) | 31
jb_mk_p
    sta temp3
    lda gx_cell,x
    and #15
    sta temp4
    asl
    adc temp4
    adc #2
    asl
    asl
    sta temp4
    lda gx_cell,x
    lsr
    lsr
    lsr
    lsr
    clc
    adc #1
    sta temp5
    jmp plotcharacters
jb_mk_r
    rts
jb_excl   .byte ("!"-32)*2
jb_star   .byte ("*"-32)*2

; C = 1: what's in sector X is known: visited, or a port and Hollis Vane's
; favour, or the blinker world of Wren Adair's (ch_blk, or $FF: set as the chart opens)
ch_blk    = $23CD
ch_known
    lda gx_flag,x
    lsr
    bcs ch_kn_r
    cpx ch_blk
    beq ch_kn_r             ; (C = 1)
    lda gx_info,x
    and #3
    cmp #GT_PORT
    clc
    bne ch_kn_r
    lda qs_stand+QS_VANE
    cmp #QS_TRUST
ch_kn_r
    rts
; the chart's row 9: a blinker world (and not next door: FIRE: WARP's place)
ch_blink
    ldx sv_t3
    cpx ch_blk
    bne ch_kn_r
    ldx #9
    lda #30
    jsr sv_at
    lda #P_RED
    jsr sv_pen
    lda #<jb_s_blk
    ldy #>jb_s_blk
    ldx #8
    jmp sv_puts
jb_s_blk .byte ("B"-32)*2,("L"-32)*2,("I"-32)*2,("N"-32)*2,("K"-32)*2,("E"-32)*2,("R"-32)*2,("S"-32)*2   ; 'BLINKERS' (8)
