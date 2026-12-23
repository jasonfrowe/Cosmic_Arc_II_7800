; ===========================================================================
; The people at the starports (docs/QUESTS.md): what's kept of them, bank 1.
; Each port has one (by pt_pidx, 0-10, in order of sector); each has a
; standing with the player, 0-30 points: POOR, STRANGER, TRUSTED, FRIEND.
;
; It lives in 7800basic's var0 on (the foot of the stack page: nothing else
; uses it), and in the voyage's slot of the SaveKey, in a chunk of its own
; after save.asm's 384 bytes ($180 on), with its own mark and checksum: so
; SL_VER is still 1, and a voyage saved before there were people loads with
; everyone a stranger. The seed's last three bytes tie it to its voyage (an
; older version of the game may have started another in the slot and left
; this chunk as it was).
; ===========================================================================

QS        = $0140   ; the block: a mark, a version, a checksum (2),
qs_ck     = QS+2
qs_seed   = QS+4    ; [3] gs_seed+1 on (gs_seed itself: gx_blink's)
qs_stand  = QS+7    ; [11] standing, by person
qj_st     = QS+18   ; the job in hand: 0 none, JOB_SPEC or JOB_PARCEL
                    ;   (+ JOB_HARD)
qj_who    = QS+19   ; ... whose (kept after it: the messages name them)
qj_due    = QS+20   ; [2] the last stardate for it (binary, low first)
qj_time   = QS+22   ; the stardates it was given
qj_pay    = QS+23   ; [2] credits (BCD, high first)
qj_dst    = QS+25   ; the sector it ends in
qj_size   = QS+26   ; a parcel's holds
qj_want   = QS+27   ; [5] specimens wanted, by kind (never blinkers)
qs_erano  = QS+32   ; the era qs_shut is of
qs_shut   = QS+33   ; [2] who has no more work this era (a bit each)
qs_ask    = QS+35   ; [6] the kinds each who wants specimens last asked for (a
                    ;   bit each; by jobs.asm's jb_slot), so the next are new
qs_askd   = QS+41   ; ... the stardate (low byte) of the last offer made, and
qs_asko   = QS+42   ;   what that person had asked for before it
qs_thief  = QS+43   ; the era of Lady Zill's last theft (0 at first: so none in
                    ;   the first ten stardates)
qs_keep   = QS+44   ; [2] keepsakes, by person (a bit each)
gs_ach3   = QS+46   ; achievements past the 16: earned (bit 0 KEEPSAKES, 1 THE
                    ;   ARK), and announced (bits 4, 5)
qs_story  = QS+47   ; the story (story.asm): bits 0-3 the step it's at, 4 the false
                    ;   ending seen, 6-7 who last bought the relic: 0 a port,
                    ;   in a voyage of 1.0's (no choice), 1 a port, 2 Lady Zill
ST_STEP   = $0F
ST_FALSE  = $10
ST_PORT   = $40
ST_HERS   = $80
ST_LENS   = 10      ; steps from here on: the lens is had
ST_END    = 12      ; the Ark's called
ST_PAPERS = 12      ; (st_beat) the moment that ends the opening: Oma Brisk's
; ... and not saved (the sector view's items, as tk_who):
st_no     = $22F5   ; Lady Zill's deals said no to, this visit (a bit each)
st_beat   = $22F6   ; the moment being told,
st_p      = $22F7   ;   its page
st_deal   = $22F8   ; 0 the relic, 1 the lens
st_cast   = $22F8   ; who's coming aboard
st_sc     = $22F9   ; the picture: 0 the lamp, 1 the basket, 2 the drawing room,
                    ;   3 the vault, 4 away (the opening)
JOB_SPEC   = 1
JOB_PARCEL = 2
JOB_HUNT   = 3      ; (amends only: pirates to destroy, qj_time of them; qj_due:
                    ;   gs_kills when it was taken)
JOB_GIVE   = 4      ; (an offer only: credits, jo_pay, given on the spot)
JOB_HARD   = $80
JOB_FREE   = $40    ; amends: unpaid, no last day
JOB_LEN    = 14     ; (qj_st to qj_want's end)

; ... and not saved: the offer of the person being talked to, as the job
jo_st     = $0170
jo_who    = $0171
jo_time   = $0174
jo_pay    = $0175
jo_dst    = $0177
jo_size   = $0178
jo_want   = $0179   ; [5]
; the news of how standing moved, for the TALK screen
qn_n      = $0180   ; how many
qn_who    = $0181   ; [3]
qn_dir    = $0184   ; [3] 1 up, 0 down
tk_ev     = $0187   ; what happened (QE_*)
tk_act    = $0188   ; the player's: 1 fire, 2 left, 3 right
tk_home   = $0189   ; opened by docking with a parcel: then the port's first tab
                    ; ($018A-$01A2: jobs.asm)
tk_pg     = $017E   ; the page: 0 the offer or the job, 1 the news, 2 give up?
                    ;   3 no room, 4 no credits, 5 a keepsake; story.asm's:
                    ;   6 a moment, 7 Lady Zill's deal, 9 everyone aboard
tk_rem    = $017F   ; qs_era: stardates into it
QE_PARCEL = 0
QE_SPEC   = 1
QE_GAVEUP = 2
QE_AMENDS = 3
tk_th     = $01A3   ; Lady Zill's theft, for the message: the kind, 5 credits
tk_tha    = $019F   ; [2] (jobs.asm's scratch too) ... how many (BCD)
; who's who
QS_OMA    = 0
QS_PELL   = 1
QS_QUILL  = 2
QS_ZILL   = 3
QS_SIX    = 4
QS_VANE   = 5
QS_ANSEL  = 6
QS_JUNO   = 7
QS_DUVAL  = 8
QS_MARROW = 9
QS_WREN   = 10
QS_LEN    = 48      ; (in one of the SaveKey's 64-byte pages)
QS_VER    = 2       ; (1: standing on half the scale, doubled as it's loaded)
QS_NEW    = 8       ; a stranger's standing, to start
QS_N      = 11

; (the TALK screen's: the sector view's items, rebuilt when it's back)
tk_who    = $22F0   ; the person here
tk_lvl    = $22F1   ; their level, 0-3
tk_pl     = $22F2   ; their words (people.asm)
tk_ph     = $22F3
tk_i      = $22F4

BANK_WORDS = 7
BANK_TALK  = 8

; a new voyage: everyone a stranger
qs_new
    ldx #QS_LEN-1
    lda #0
qs_nw_l
    sta QS,x
    dex
    bpl qs_nw_l
    ldx #QS_N-1
    lda #QS_NEW
qs_nw_s
    sta qs_stand,x
    dex
    bpl qs_nw_s
    rts

; A points: A = the level (0 POOR, 1 STRANGER, 2 TRUSTED, 3 FRIEND)
qs_level
    ldx #0
qs_lv_l
    cmp qs_lvat,x
    bcc qs_lv_r
    inx
    cpx #3
    bne qs_lv_l
qs_lv_r
    txa
    rts
qs_lvat   .byte 4, 14, 24
QS_MAX    = 30
QS_TRUST  = 14      ; TRUSTED: their favour's yours (QUESTS.md 3)
QS_FRIEND = 24

; ---- the jobs (docs/QUESTS.md 2; jobs.asm, words.asm) ----
; the era: the stardate / 10 (its low byte): A; tk_rem = what's over
qs_era
    lda gs_date
    sta tk_rem
    ldy gs_date+1
    ldx #0
qs_er_l
    lda tk_rem
    sec
    sbc #10
    bcs qs_er_s
    dey
    bmi qs_er_d
qs_er_s
    sta tk_rem
    inx
    bne qs_er_l
    beq qs_er_l
qs_er_d
    txa
    rts
; person X: their bit A, in byte Y
qs_bit
    txa
    lsr
    lsr
    lsr
    tay
    txa
    and #7
    tax
    lda qs_bits,x
    rts
qs_bits   .byte 1, 2, 4, 8, 16, 32, 64, 128
; tk_who has no more work this era? (A, Z: not 0, none)
qs_isshut
    jsr qs_era
    cmp qs_erano
    beq qs_is_e
    lda #0
    rts
qs_is_e
    ldx tk_who
    jsr qs_bit
    and qs_shut,y
    rts

; A = keepsakes had
qs_kept
    lda qs_keep
    sta qn_x
    lda qs_keep+1
    sta qn_r
    lda #0
    ldx #16
qs_kp_l
    lsr qn_r
    ror qn_x
    adc #0
    dex
    bne qs_kp_l
    rts

; standing: person X's goes up or down by A (0-QS_MAX kept), and the news of it
qs_move
    stx qn_x
    sta qn_a
    clc
    adc qs_stand,x
    bpl qs_mv_p
    lda #0
qs_mv_p
    cmp #QS_MAX+1
    bcc qs_mv_s
    lda #QS_MAX
qs_mv_s
    cmp qs_stand,x
    beq qs_mv_r             ; (as low or high as it goes)
    sta qs_stand,x
    ldy qn_n
    txa
    sta qn_who,y
    lda qn_a
    asl
    lda #0
    adc #0
    eor #1
    sta qn_dir,y
    inc qn_n
qs_mv_r
    rts
qn_x      = $23C2   ; (deep space's: unused)
qn_a      = $23C3
qn_r      = $23C4
; the creatures shown over their names on the TALK screen (words.asm finds
; them, talk.asm draws them)
tk_bn     = $23C5   ; how many
tk_bk     = $23C6   ; [3] the kind,
tk_bx     = $23C9   ; [3]   its x

; the job's over: no more from its person this era
qj_end
    lda #0
    sta qj_st
    jsr qs_era
    cmp qs_erano
    beq qj_en_s
    sta qs_erano
    lda #0
    sta qs_shut
    sta qs_shut+1
qj_en_s
    ldx qj_who
    jsr qs_bit
    ora qs_shut,y
    sta qs_shut,y
    rts

; the job's failed, or given up: A (< 0) to its person's standing (amends
; cost nothing, and are there to be taken up again)
qj_fail
    bit qj_st
    bvc qj_fl_p
    lda #0
    sta qj_st
    sta qn_n
    rts
qj_fl_p
    ldx #0
    stx qn_n
    ldx qj_who
    jsr qs_move
    jmp qj_end

; the job's done: paid; standing up with its person (2, a hard one 3) and
; with A, who the parcel's for ($FF: none), by 1; down
; with the opposite number (1, 2). C = 0. Amends: only back to a stranger's
; standing, C = 1
qj_done
    sta qn_r
    lda #0
    sta qn_n
    bit qj_st
    bvc qj_dn_p
    ldx qj_who
    sec
    lda #QS_NEW
    sbc qs_stand,x
    jsr qs_move
    ldx qn_r
    bmi qj_dn_f
    lda #1
    jsr qs_move
qj_dn_f
    jsr qj_end
    sec
    rts
qj_dn_p
    lda qj_pay
    sta pt_vh
    lda qj_pay+1
    sta pt_vl
    jsr pt_add
    lda #2
    bit qj_st
    bpl qj_dn_o
    lda #3
qj_dn_o
    ldx qj_who
    jsr qs_move
    ldx qj_who              ; the opposite number
    ldy qs_opp,x
    lda #0
    cpy #$FF
    beq qj_dn_r
    lda #-1
    bit qj_st
    bpl qj_dn_r
    lda #-2
qj_dn_r
    ldx qn_r
    bmi qj_dn_a
    cpy qn_r                ; (the parcel was for them: both at once)
    bne qj_dn_b
    clc
    adc #1
    jmp qj_dn_a
qj_dn_b
    pha
    tya
    pha
    lda #1
    jsr qs_move
    pla
    tay
    pla
qj_dn_a
    cmp #0
    beq qj_dn_e
    pha
    tya
    tax
    pla
    jsr qs_move
qj_dn_e
    jsr qj_end
    clc
    rts
; by person: the opposite number ($FF: none), the side (0 neutral, 1 good,
; 2 evil: people.txt's; tools/people.py checks)
qs_opp    .byte $FF, 7, 3, 2, $FF, $FF, 8, 1, 6, 10, 9
qs_side   .byte 0, 1, 1, 2, 0, 0, 1, 2, 2, 2, 1

; specimens: A = those wanted that are aboard, Y = wanted; pirates: A =
; destroyed since, Y = how many to
qj_count
    lda qj_st
    and #3
    cmp #JOB_HUNT
    bne qj_ct_s
    ldy qj_time
    sec
    lda gs_kills
    sbc qj_due
    tax
    lda gs_kills+1
    sbc qj_due+1
    bne qj_ct_h             ; (256 or more)
    txa
    cpx qj_time
    bcc qj_ct_r
qj_ct_h
    tya
qj_ct_r
    rts
qj_ct_s
    lda #0
    sta qn_x
    tay
    ldx #4
qj_ct_l
    tya
    clc
    adc qj_want,x
    tay
    lda gs_stasis,x
    cmp qj_want,x
    bcc qj_ct_a
    lda qj_want,x
qj_ct_a
    clc
    adc qn_x
    sta qn_x
    dex
    bpl qj_ct_l
    lda qn_x
    rts

; credits + the price (port.asm's pt_vh, pt_vl)
pt_add
    sed
    clc
    lda gs_cred+2
    adc pt_vl
    sta gs_cred+2
    lda gs_cred+1
    adc pt_vh
    sta gs_cred+1
    lda gs_cred
    adc #0
    sta gs_cred
    cld
    rts

; the block's checksum (from the seed on) into sl_c0, sl_c1
qs_sum
    lda #0
    sta sl_c0
    sta sl_c1
    ldx #QS_LEN-1
qs_sm_l
    lda QS,x
    clc
    adc sl_c0
    sta sl_c0
    clc
    adc sl_c1
    sta sl_c1
    dex
    cpx #3
    bne qs_sm_l
    rts

; the SaveKey's address (slot sl_s, $180 on), the RAM, the length
qs_addr
    lda sl_s
    asl
    clc
    adc #>(SL_BASE+$180)
    sta sk_addr
    lda #<(SL_BASE+$180)
    sta sk_addr+1
    lda #<QS
    sta sk_buf
    lda #>QS
    sta sk_buf+1
    lda #QS_LEN
    sta sk_len
    rts

; into slot sl_s (sl_save). C = 1: the SaveKey didn't answer
qs_save
    lda #"Q"
    sta QS
    lda #QS_VER
    sta QS+1
    ldx #2
qs_sv_l
    lda gs_seed+1,x
    sta qs_seed,x
    dex
    bpl qs_sv_l
    jsr qs_sum
    lda sl_c0
    sta qs_ck
    lda sl_c1
    sta qs_ck+1
    jsr qs_addr
    jmp sk_write

; from slot sl_s (sl_resume): not there, damaged or another voyage's:
; everyone a stranger
qs_load
    jsr qs_addr
    jsr sk_read
    bcs qs_ld_no
    lda QS
    cmp #"Q"
    bne qs_ld_no
    lda QS+1
    beq qs_ld_no
    cmp #QS_VER+1
    bcs qs_ld_no
    ldx #2
qs_ld_l
    lda gs_seed+1,x
    cmp qs_seed,x
    bne qs_ld_no
    dex
    bpl qs_ld_l
    jsr qs_sum
    lda sl_c0
    cmp qs_ck
    bne qs_ld_no
    lda sl_c1
    cmp qs_ck+1
    bne qs_ld_no
    lda QS+1
    cmp #QS_VER
    beq qs_ld_r
    ldx #QS_N-1             ; (version 1)
qs_ld_2
    asl qs_stand,x
    dex
    bpl qs_ld_2
qs_ld_r
    rts
qs_ld_no
    jmp qs_new

; the TALK screen's words: bank 7 in to write them (people.asm's), then bank
; 8, the screen's own, back. Off screen: MARIA reads the font and the
; portrait from bank 8.
tk_words
    lda visibleover
    bne tk_words
    lda #BANK_WORDS
    jsr bank_in
    jsr qw_act              ; (what the player asked for)
    jsr qw_build
    lda #BANK_TALK
    jmp bank_in
