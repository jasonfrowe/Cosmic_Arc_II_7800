; ===========================================================================
; The TALK screen's words (bank 7): written into the text rows by qw_build,
; called from bank 1 (tk_words). The words themselves are people.asm, from
; story/people.txt (tools/people.py): a record each, name 12, title 26,
; then three lines of 38 for each level of standing.
; ===========================================================================
QW_TITLE  = 12
QW_SAYS   = 38
QW_LINE   = 38

qw_build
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
    ldx tk_lvl
    lda qw_lvink,x
    jsr sv_pen
    lda tk_lvl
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
    jsr sv_puts
    ldx tk_lvl              ; what they say: rows 6-8
    beq qw_b_s
qw_b_l
    lda #3*QW_LINE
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
    cpx #9
    bne qw_b_r
    ldx #11                 ; the help
    lda #1
    jsr sv_at
    lda #P_GREY
    jsr sv_pen
    lda #<qw_s_help
    ldy #>qw_s_help
    ldx #18
    jmp sv_puts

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

qw_lvink  .byte P_GOLD, P_WHITE, P_CYAN, P_CYAN
qw_lv
    .byte ("P"-32)*2,("O"-32)*2,("O"-32)*2,("R"-32)*2,0,0,0,0   ; 'POOR    ' (8)
    .byte ("S"-32)*2,("T"-32)*2,("R"-32)*2,("A"-32)*2,("N"-32)*2,("G"-32)*2,("E"-32)*2,("R"-32)*2   ; 'STRANGER' (8)
    .byte ("T"-32)*2,("R"-32)*2,("U"-32)*2,("S"-32)*2,("T"-32)*2,("E"-32)*2,("D"-32)*2,0   ; 'TRUSTED ' (8)
    .byte ("F"-32)*2,("R"-32)*2,("I"-32)*2,("E"-32)*2,("N"-32)*2,("D"-32)*2,0,0   ; 'FRIEND  ' (8)
qw_s_st .byte ("S"-32)*2,("T"-32)*2,("A"-32)*2,("N"-32)*2,("D"-32)*2,("I"-32)*2,("N"-32)*2,("G"-32)*2,0,0   ; 'STANDING  ' (10)
qw_s_help .byte ("B"-32)*2,("U"-32)*2,("T"-32)*2,("T"-32)*2,("O"-32)*2,("N"-32)*2,0,("2"-32)*2,(":"-32)*2,0,("N"-32)*2,("E"-32)*2,("X"-32)*2,("T"-32)*2,0,("T"-32)*2,("A"-32)*2,("B"-32)*2   ; 'BUTTON 2: NEXT TAB' (18)
