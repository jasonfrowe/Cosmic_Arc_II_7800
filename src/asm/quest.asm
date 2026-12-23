; ===========================================================================
; The people at the starports (docs/QUESTS.md): what's kept of them, bank 1.
; Each port has one (by pt_pidx, 0-10, in order of sector); each has a
; standing with the player, 0-15 points: POOR, STRANGER, TRUSTED, FRIEND.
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
                    ; (the rest: for the jobs, 0 for now)
QS_LEN    = 48      ; (in one of the SaveKey's 64-byte pages)
QS_VER    = 1
QS_NEW    = 4       ; a stranger's standing, to start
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
qs_lvat   .byte 2, 7, 12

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
    cmp #QS_VER
    bne qs_ld_no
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
    jsr qw_build
    lda #BANK_TALK
    jmp bank_in
