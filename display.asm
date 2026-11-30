.eqv BMP_BASE        0x10040000
.eqv BMP_W_UNITS     256
.eqv CELL_UNITS      32

.eqv BMP_PIECE_PAD   6
.eqv BMP_PIECE_SIZE  20
.eqv BMP_KING_PAD    12
.eqv BMP_KING_SIZE   8

.eqv COLOR_LIGHT     0x00F0D9B5
.eqv COLOR_DARK      0x00B58863
.eqv COLOR_SQ_NUM    0x00F0D9B5
.eqv COLOR_BLACK_PC  0x00222222
.eqv COLOR_RED_PC    0x00CC2222
.eqv COLOR_KING_MARK 0x00FFD700
.eqv COLOR_SELECT    0x0000AAFF
.eqv COLOR_MOVE      0x0066CC66
.eqv COLOR_CAPTURE   0x00FFD700

.eqv DSP_BLACK_MAN   1
.eqv DSP_BLACK_KING  2
.eqv DSP_RED_MAN     3
.eqv DSP_RED_KING    4

.data
hl_capture_only: .word 0

digit_font:
    .word 0x75557
    .word 0x26227
    .word 0x71747
    .word 0x71717
    .word 0x55711
    .word 0x74717
    .word 0x74757
    .word 0x71111
    .word 0x75757
    .word 0x75717

.text

draw_board:
    addiu $sp, $sp, -8
    sw   $ra, 4($sp)
    sw   $s0, 0($sp)
    move $s0, $a0
    jal  draw_board_console
    move $a0, $s0
    jal  draw_board_bitmap
    lw   $s0, 0($sp)
    lw   $ra, 4($sp)
    addiu $sp, $sp, 8
    jr   $ra

draw_board_console:
    addiu $sp, $sp, -24
    sw   $ra, 20($sp)
    sw   $s0, 16($sp)
    sw   $s1, 12($sp)
    sw   $s2, 8($sp)
    move $s2, $a0

    li   $s0, 0
dbc_row:
    li   $s1, 0
dbc_col:
    move $a0, $s0
    move $a1, $s1
    beqz $s2, dbc_lookup
    li   $t0, 7
    subu $a0, $t0, $s0
    subu $a1, $t0, $s1
dbc_lookup:
    jal  rowcol_to_sq
    beqz $v0, dbc_blank
    move $a0, $v0
    jal  get_piece
    la   $t0, piece_chars
    addu $t0, $t0, $v0
    lb   $a0, 0($t0)
    li   $v0, 11
    syscall
    j    dbc_sep
dbc_blank:
    li   $a0, 32
    li   $v0, 11
    syscall
dbc_sep:
    li   $a0, 32
    li   $v0, 11
    syscall
    addiu $s1, $s1, 1
    blt  $s1, 8, dbc_col
    li   $a0, 10
    li   $v0, 11
    syscall
    addiu $s0, $s0, 1
    blt  $s0, 8, dbc_row

    lw   $s2, 8($sp)
    lw   $s1, 12($sp)
    lw   $s0, 16($sp)
    lw   $ra, 20($sp)
    addiu $sp, $sp, 24
    jr   $ra

bmp_fill_rect:
    move $t0, $a1
    addu $t1, $a1, $a3
bfr_y:
    bge  $t0, $t1, bfr_done
    move $t2, $a0
    addu $t3, $a0, $a2
bfr_x:
    bge  $t2, $t3, bfr_next
    mul  $t4, $t0, BMP_W_UNITS
    addu $t4, $t4, $t2
    sll  $t4, $t4, 2
    li   $t5, BMP_BASE
    addu $t4, $t4, $t5
    sw   $t8, 0($t4)
    addiu $t2, $t2, 1
    j    bfr_x
bfr_next:
    addiu $t0, $t0, 1
    j    bfr_y
bfr_done:
    jr   $ra

bmp_draw_digit:
    la   $t0, digit_font
    sll  $t1, $a2, 2
    addu $t0, $t0, $t1
    lw   $t0, 0($t0)
    li   $t1, 0
    li   $t2, 16
bdd_row:
    bge  $t1, 5, bdd_done
    srlv $t3, $t0, $t2
    andi $t3, $t3, 7
    li   $t4, 0
    li   $t5, 4
bdd_col:
    bge  $t4, 3, bdd_next_row
    and  $t6, $t3, $t5
    beqz $t6, bdd_skip_px
    addu $t6, $a1, $t1
    mul  $t6, $t6, BMP_W_UNITS
    addu $t7, $a0, $t4
    addu $t6, $t6, $t7
    sll  $t6, $t6, 2
    li   $t7, BMP_BASE
    addu $t6, $t6, $t7
    sw   $t8, 0($t6)
bdd_skip_px:
    addiu $t4, $t4, 1
    srl  $t5, $t5, 1
    j    bdd_col
bdd_next_row:
    addiu $t1, $t1, 1
    addiu $t2, $t2, -4
    j    bdd_row
bdd_done:
    jr   $ra

bmp_draw_sq_num:
    addiu $sp, $sp, -16
    sw   $ra, 12($sp)
    sw   $s2, 8($sp)
    sw   $s1, 4($sp)
    sw   $s0, 0($sp)

    move $s0, $a0
    move $s1, $a1
    move $s2, $a2

    li   $t8, COLOR_SQ_NUM
    li   $t0, 10
    blt  $s2, $t0, bdsn_one_digit

    div  $s2, $t0
    mflo $a2
    mfhi $s2
    addiu $a0, $s0, 1
    addiu $a1, $s1, 1
    jal  bmp_draw_digit

    li   $t8, COLOR_SQ_NUM
    addiu $a0, $s0, 5
    addiu $a1, $s1, 1
    move $a2, $s2
    jal  bmp_draw_digit
    j    bdsn_done

bdsn_one_digit:
    addiu $a0, $s0, 1
    addiu $a1, $s1, 1
    move $a2, $s2
    jal  bmp_draw_digit

bdsn_done:
    lw   $s0, 0($sp)
    lw   $s1, 4($sp)
    lw   $s2, 8($sp)
    lw   $ra, 12($sp)
    addiu $sp, $sp, 16
    jr   $ra

bmp_view_rc:
    move $v0, $a0
    move $v1, $a1
    beqz $a2, bvr_done
    li   $t0, 7
    subu $v0, $t0, $a0
    subu $v1, $t0, $a1
bvr_done:
    jr   $ra

bmp_draw_piece:
    addiu $sp, $sp, -16
    sw   $ra, 12($sp)
    sw   $s2, 8($sp)
    sw   $s1, 4($sp)
    sw   $s0, 0($sp)

    move $s0, $a0
    move $s1, $a1
    move $s2, $a2

    li   $t0, DSP_BLACK_MAN
    beq  $s2, $t0, bdp_black
    li   $t0, DSP_BLACK_KING
    beq  $s2, $t0, bdp_black
    li   $t0, DSP_RED_MAN
    beq  $s2, $t0, bdp_red
    li   $t0, DSP_RED_KING
    beq  $s2, $t0, bdp_red
    j    bdp_done
bdp_black:
    li   $t8, COLOR_BLACK_PC
    j    bdp_body
bdp_red:
    li   $t8, COLOR_RED_PC
bdp_body:
    addiu $a0, $s0, BMP_PIECE_PAD
    addiu $a1, $s1, BMP_PIECE_PAD
    li   $a2, BMP_PIECE_SIZE
    li   $a3, BMP_PIECE_SIZE
    jal  bmp_fill_rect

    li   $t0, DSP_BLACK_KING
    beq  $s2, $t0, bdp_king
    li   $t0, DSP_RED_KING
    bne  $s2, $t0, bdp_done
bdp_king:
    li   $t8, COLOR_KING_MARK
    addiu $a0, $s0, BMP_KING_PAD
    addiu $a1, $s1, BMP_KING_PAD
    li   $a2, BMP_KING_SIZE
    li   $a3, BMP_KING_SIZE
    jal  bmp_fill_rect
bdp_done:
    lw   $s0, 0($sp)
    lw   $s1, 4($sp)
    lw   $s2, 8($sp)
    lw   $ra, 12($sp)
    addiu $sp, $sp, 16
    jr   $ra

draw_board_bitmap:
    addiu $sp, $sp, -28
    sw   $ra, 24($sp)
    sw   $s5, 20($sp)
    sw   $s4, 16($sp)
    sw   $s3, 12($sp)
    sw   $s2, 8($sp)
    sw   $s1, 4($sp)
    sw   $s0, 0($sp)

    move $s0, $a0
    li   $s1, 0
dbb_row:
    li   $s2, 0
dbb_col:
    sll  $s3, $s2, 5
    sll  $s4, $s1, 5

    move $a0, $s1
    move $a1, $s2
    move $a2, $s0
    jal  bmp_view_rc

    addu $t0, $v0, $v1
    andi $t0, $t0, 1
    li   $t8, COLOR_LIGHT
    beqz $t0, dbb_bg
    li   $t8, COLOR_DARK
dbb_bg:
    move $a0, $s3
    move $a1, $s4
    li   $a2, CELL_UNITS
    li   $a3, CELL_UNITS
    jal  bmp_fill_rect

    move $a0, $s1
    move $a1, $s2
    move $a2, $s0
    jal  bmp_view_rc
    addu $t0, $v0, $v1
    andi $t0, $t0, 1
    beqz $t0, dbb_next

    move $a0, $v0
    move $a1, $v1
    jal  rowcol_to_sq
    beqz $v0, dbb_next
    move $s5, $v0

    move $a0, $s3
    move $a1, $s4
    move $a2, $s5
    jal  bmp_draw_sq_num

    move $a0, $s5
    jal  get_piece
    move $a2, $v0
    move $a0, $s3
    move $a1, $s4
    jal  bmp_draw_piece

dbb_next:
    addiu $s2, $s2, 1
    blt  $s2, 8, dbb_col
    addiu $s1, $s1, 1
    blt  $s1, 8, dbb_row

    lw   $t0, selected_square
    li   $t1, -1
    beq  $t0, $t1, dbb_done
    move $a0, $s0
    jal  bmp_highlight_moves
dbb_done:
    jal  draw_turn_indicator
    lw   $s0, 0($sp)
    lw   $s1, 4($sp)
    lw   $s2, 8($sp)
    lw   $s3, 12($sp)
    lw   $s4, 16($sp)
    lw   $s5, 20($sp)
    lw   $ra, 24($sp)
    addiu $sp, $sp, 28
    jr   $ra

bmp_highlight_moves:
    addiu $sp, $sp, -24
    sw   $ra, 20($sp)
    sw   $s4, 16($sp)
    sw   $s3, 12($sp)
    sw   $s2, 8($sp)
    sw   $s1, 4($sp)
    sw   $s0, 0($sp)

    move $s0, $a0
    lw   $s1, selected_square

    blt  $s1, 1, bhm_done
    bgt  $s1, 32, bhm_done

    move $a0, $s1
    jal  get_piece
    beqz $v0, bhm_done
    move $a0, $v0
    jal  piece_owner
    lw   $t0, current_player
    bne  $v0, $t0, bhm_done

    move $a0, $s1
    jal  sq_to_rowcol
    move $a0, $v0
    move $a1, $v1
    move $a2, $s0
    jal  bmp_view_rc
    sll  $s4, $v0, 5
    sll  $s3, $v1, 5

    li   $t8, COLOR_SELECT
    move $a0, $s3
    move $a1, $s4
    li   $a2, CELL_UNITS
    li   $a3, CELL_UNITS
    jal  bmp_fill_rect

    move $a0, $s3
    move $a1, $s4
    move $a2, $s1
    jal  bmp_draw_sq_num

    move $a0, $s1
    jal  get_piece
    move $a2, $v0
    move $a0, $s3
    move $a1, $s4
    jal  bmp_draw_piece

    move $a0, $s1
    jal  get_valid_moves

    li   $s2, 0
bhm_loop:
    lw   $t0, move_count
    bge  $s2, $t0, bhm_done

    sll  $t1, $s2, 2
    lw   $t3, hl_capture_only
    beqz $t3, bhm_draw
    la   $t4, move_is_capture
    addu $t4, $t4, $t1
    lw   $t5, 0($t4)
    beqz $t5, bhm_skip
bhm_draw:
    la   $t2, move_list
    addu $t2, $t2, $t1
    lw   $a0, 0($t2)

    jal  sq_to_rowcol
    move $a0, $v0
    move $a1, $v1
    move $a2, $s0
    jal  bmp_view_rc
    sll  $s4, $v0, 5
    sll  $s3, $v1, 5

    li   $t8, COLOR_MOVE
    sll  $t1, $s2, 2
    la   $t4, move_is_capture
    addu $t4, $t4, $t1
    lw   $t5, 0($t4)
    beqz $t5, bhm_fill_dest
    li   $t8, COLOR_CAPTURE
bhm_fill_dest:
    addiu $a0, $s3, BMP_PIECE_PAD
    addiu $a1, $s4, BMP_PIECE_PAD
    li   $a2, BMP_PIECE_SIZE
    li   $a3, BMP_PIECE_SIZE
    jal  bmp_fill_rect

bhm_skip:
    addiu $s2, $s2, 1
    j    bhm_loop
bhm_done:
    lw   $s0, 0($sp)
    lw   $s1, 4($sp)
    lw   $s2, 8($sp)
    lw   $s3, 12($sp)
    lw   $s4, 16($sp)
    lw   $ra, 20($sp)
    addiu $sp, $sp, 24
    jr   $ra

draw_turn_indicator:
    addiu $sp, $sp, -12
    sw    $ra,  8($sp)
    sw    $s1,  4($sp)
    sw    $s0,  0($sp)

    lw    $t0, current_player
    li    $s1, COLOR_RED_PC
    bnez  $t0, dti_do_draw
    li    $s1, COLOR_BLACK_PC

dti_do_draw:
    li    $s0, 0

dti_loop:
    li    $t0, 22
    bge   $s0, $t0, dti_done

    li    $t0, 22
    subu  $t0, $t0, $s0
    li    $t1, 12
    mul   $t0, $t0, $t1
    li    $t1, 22
    div   $t0, $t1
    mflo  $t0

    beqz  $t0, dti_next

    li    $a0, 240
    subu  $a0, $a0, $t0
    li    $a1, 229
    addu  $a1, $a1, $s0
    sll   $a2, $t0, 1
    li    $a3, 1
    move  $t8, $s1
    jal   bmp_fill_rect

dti_next:
    addiu $s0, $s0, 1
    j     dti_loop

dti_done:
    lw    $s0,  0($sp)
    lw    $s1,  4($sp)
    lw    $ra,  8($sp)
    addiu $sp, $sp, 12
    jr    $ra
