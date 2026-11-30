.text

init_board:
    la   $t0, board
    li   $t1, 0
ib_loop:
    li   $t2, EMPTY
    slti $t3, $t1, 12
    beqz $t3, ib_not_red
    li   $t2, RED_MAN
    j    ib_store
ib_not_red:
    slti $t3, $t1, 20
    bnez $t3, ib_store
    li   $t2, BLACK_MAN
ib_store:
    addu $t4, $t0, $t1
    sb   $t2, 0($t4)
    addiu $t1, $t1, 1
    blt  $t1, 32, ib_loop
    jr   $ra

sq_to_rowcol:
    addiu $t0, $a0, -1
    srl  $v0, $t0, 2
    andi $t1, $t0, 3
    sll  $t1, $t1, 1
    andi $t2, $v0, 1
    xori $t2, $t2, 1
    addu $v1, $t1, $t2
    jr   $ra

rowcol_to_sq:
    bltz $a0, rc_bad
    bgt  $a0, 7, rc_bad
    bltz $a1, rc_bad
    bgt  $a1, 7, rc_bad
    addu $t0, $a0, $a1
    andi $t0, $t0, 1
    beqz $t0, rc_bad
    sll  $v0, $a0, 2
    srl  $t1, $a1, 1
    addu $v0, $v0, $t1
    addiu $v0, $v0, 1
    jr   $ra
rc_bad:
    li   $v0, 0
    jr   $ra

get_piece:
    la   $t0, board
    addiu $t1, $a0, -1
    addu $t0, $t0, $t1
    lb   $v0, 0($t0)
    jr   $ra

set_piece:
    la   $t0, board
    addiu $t1, $a0, -1
    addu $t0, $t0, $t1
    sb   $a1, 0($t0)
    jr   $ra

piece_owner:
    beqz $a0, po_none
    blt  $a0, RED_MAN, po_black
    li   $v0, PLAYER_RED
    jr   $ra
po_black:
    li   $v0, PLAYER_BLACK
    jr   $ra
po_none:
    li   $v0, -1
    jr   $ra

rl_add_move:
    lw   $t0, move_count
    bge  $t0, MAX_MOVES, ram_done
    sll  $t1, $t0, 2
    la   $t2, move_list
    addu $t2, $t2, $t1
    sw   $a0, 0($t2)
    la   $t2, move_is_capture
    addu $t2, $t2, $t1
    sw   $a1, 0($t2)
    addiu $t0, $t0, 1
    sw   $t0, move_count
ram_done:
    jr   $ra

rl_path_info:
    addiu $sp, $sp, -40
    sw   $ra, 32($sp)
    sw   $s7, 28($sp)
    sw   $s6, 24($sp)
    sw   $s5, 20($sp)
    sw   $s4, 16($sp)
    sw   $s3, 12($sp)
    sw   $s2, 8($sp)
    sw   $s1, 4($sp)
    sw   $s0, 0($sp)

    li   $s5, 0
    li   $s6, 0
    move $s4, $a1
    jal  sq_to_rowcol
    move $s0, $v0
    move $s1, $v1
    move $a0, $s4
    jal  sq_to_rowcol
    subu $t0, $v0, $s0
    subu $t1, $v1, $s1
    slt  $s2, $zero, $t0
    slt  $t2, $t0, $zero
    subu $s2, $s2, $t2
    slt  $s3, $zero, $t1
    slt  $t2, $t1, $zero
    subu $s3, $s3, $t2
    bgez $t0, rpi_abs
    subu $t0, $zero, $t0
rpi_abs:
    addiu $s4, $t0, -1
rpi_loop:
    blez $s4, rpi_done
    addu $s0, $s0, $s2
    addu $s1, $s1, $s3
    move $a0, $s0
    move $a1, $s1
    jal  rowcol_to_sq
    beqz $v0, rpi_next
    move $s7, $v0
    move $a0, $v0
    jal  get_piece
    beqz $v0, rpi_next
    addiu $s5, $s5, 1
    move $s6, $s7
rpi_next:
    addiu $s4, $s4, -1
    j    rpi_loop
rpi_done:
    move $v0, $s5
    move $v1, $s6

    lw   $s0, 0($sp)
    lw   $s1, 4($sp)
    lw   $s2, 8($sp)
    lw   $s3, 12($sp)
    lw   $s4, 16($sp)
    lw   $s5, 20($sp)
    lw   $s6, 24($sp)
    lw   $s7, 28($sp)
    lw   $ra, 32($sp)
    addiu $sp, $sp, 40
    jr   $ra

rl_scan_dir:
    addiu $sp, $sp, -40
    sw   $ra, 32($sp)
    sw   $s7, 28($sp)
    sw   $s6, 24($sp)
    sw   $s5, 20($sp)
    sw   $s4, 16($sp)
    sw   $s3, 12($sp)
    sw   $s2, 8($sp)
    sw   $s1, 4($sp)
    sw   $s0, 0($sp)

    move $s6, $a2
    li   $s7, 0

    li   $s2, 1
    slti $t0, $a1, 2
    beqz $t0, rsd_dr_ok
    li   $s2, -1
rsd_dr_ok:
    andi $t0, $a1, 1
    sll  $t0, $t0, 1
    addiu $s3, $t0, -1

    move $s5, $a0
    jal  get_piece
    beqz $v0, rsd_ret
    move $s4, $v0
    move $a0, $s5
    jal  sq_to_rowcol
    move $s0, $v0
    move $s1, $v1
    move $s5, $s4
    move $a0, $s4
    jal  piece_owner
    move $s4, $v0

    li   $t1, BLACK_KING
    beq  $s5, $t1, rsd_king
    li   $t1, RED_KING
    bne  $s5, $t1, rsd_man
rsd_king:
    lw   $t2, variant_flags
    andi $t2, $t2, FLAG_FLYING_KING
    sltu $s5, $zero, $t2
    j    rsd_go
rsd_man:
    li   $s5, 0
    lw   $t2, variant_flags
    andi $t2, $t2, FLAG_BACKWARD_MAN
    bnez $t2, rsd_go
    sll  $t3, $s4, 1
    addiu $t3, $t3, -1
    bne  $s2, $t3, rsd_ret
rsd_go:

rsd_step:
    addu $s0, $s0, $s2
    addu $s1, $s1, $s3
    move $a0, $s0
    move $a1, $s1
    jal  rowcol_to_sq
    beqz $v0, rsd_ret
    sw   $v0, 36($sp)
    move $a0, $v0
    jal  get_piece
    bnez $v0, rsd_blocked
    beqz $s6, rsd_noadd1
    lw   $a0, 36($sp)
    li   $a1, 0
    jal  rl_add_move
rsd_noadd1:
    beqz $s5, rsd_ret
    j    rsd_step

rsd_blocked:
    move $a0, $v0
    jal  piece_owner
    beq  $v0, $s4, rsd_ret
rsd_land:
    addu $s0, $s0, $s2
    addu $s1, $s1, $s3
    move $a0, $s0
    move $a1, $s1
    jal  rowcol_to_sq
    beqz $v0, rsd_ret
    sw   $v0, 36($sp)
    move $a0, $v0
    jal  get_piece
    bnez $v0, rsd_ret
    li   $s7, 1
    beqz $s6, rsd_ret
    lw   $a0, 36($sp)
    li   $a1, 1
    jal  rl_add_move
    beqz $s5, rsd_ret
    j    rsd_land

rsd_ret:
    move $v0, $s7
    lw   $s0, 0($sp)
    lw   $s1, 4($sp)
    lw   $s2, 8($sp)
    lw   $s3, 12($sp)
    lw   $s4, 16($sp)
    lw   $s5, 20($sp)
    lw   $s6, 24($sp)
    lw   $s7, 28($sp)
    lw   $ra, 32($sp)
    addiu $sp, $sp, 40
    jr   $ra

rl_gen_moves:
    addiu $sp, $sp, -12
    sw   $ra, 8($sp)
    sw   $s1, 4($sp)
    sw   $s0, 0($sp)
    sw   $zero, move_count
    move $s0, $a0
    li   $s1, 0
rgm_loop:
    bge  $s1, 4, rgm_done
    move $a0, $s0
    move $a1, $s1
    li   $a2, 1
    jal  rl_scan_dir
    addiu $s1, $s1, 1
    j    rgm_loop
rgm_done:
    lw   $s0, 0($sp)
    lw   $s1, 4($sp)
    lw   $ra, 8($sp)
    addiu $sp, $sp, 12
    jr   $ra

rl_piece_has_capture:
    addiu $sp, $sp, -12
    sw   $ra, 8($sp)
    sw   $s1, 4($sp)
    sw   $s0, 0($sp)
    move $s0, $a0
    li   $s1, 0
rph_loop:
    bge  $s1, 4, rph_no
    move $a0, $s0
    move $a1, $s1
    li   $a2, 0
    jal  rl_scan_dir
    bnez $v0, rph_yes
    addiu $s1, $s1, 1
    j    rph_loop
rph_yes:
    li   $v0, 1
    j    rph_end
rph_no:
    li   $v0, 0
rph_end:
    lw   $s0, 0($sp)
    lw   $s1, 4($sp)
    lw   $ra, 8($sp)
    addiu $sp, $sp, 12
    jr   $ra

get_valid_moves:
    addiu $sp, $sp, -16
    sw   $ra, 12($sp)
    sw   $s2, 8($sp)
    sw   $s1, 4($sp)
    sw   $s0, 0($sp)

    sw   $zero, move_count
    move $s0, $a0
    blt  $a0, 1, gvm_done
    bgt  $a0, 32, gvm_done
    jal  get_piece
    beqz $v0, gvm_done
    move $a0, $v0
    jal  piece_owner
    move $s2, $v0

    li   $s1, 0
    lw   $t0, variant_flags
    andi $t0, $t0, FLAG_FORCE_CAPTURE
    beqz $t0, gvm_gen
    move $a0, $s2
    jal  player_has_capture
    move $s1, $v0
gvm_gen:
    move $a0, $s0
    jal  rl_gen_moves
    beqz $s1, gvm_done

    lw   $t0, move_count
    li   $t1, 0
    li   $t2, 0
gvm_filter:
    bge  $t1, $t0, gvm_filter_end
    sll  $t3, $t1, 2
    la   $t4, move_is_capture
    addu $t4, $t4, $t3
    lw   $t5, 0($t4)
    beqz $t5, gvm_filter_next
    la   $t6, move_list
    addu $t6, $t6, $t3
    lw   $t7, 0($t6)
    sll  $t8, $t2, 2
    la   $t9, move_list
    addu $t9, $t9, $t8
    sw   $t7, 0($t9)
    la   $t9, move_is_capture
    addu $t9, $t9, $t8
    li   $t5, 1
    sw   $t5, 0($t9)
    addiu $t2, $t2, 1
gvm_filter_next:
    addiu $t1, $t1, 1
    j    gvm_filter
gvm_filter_end:
    sw   $t2, move_count
gvm_done:
    lw   $s0, 0($sp)
    lw   $s1, 4($sp)
    lw   $s2, 8($sp)
    lw   $ra, 12($sp)
    addiu $sp, $sp, 16
    jr   $ra

is_valid_move:
    addiu $sp, $sp, -40
    sw   $ra, 32($sp)
    sw   $s7, 28($sp)
    sw   $s6, 24($sp)
    sw   $s5, 20($sp)
    sw   $s4, 16($sp)
    sw   $s3, 12($sp)
    sw   $s2, 8($sp)
    sw   $s1, 4($sp)
    sw   $s0, 0($sp)

    move $s0, $a0
    move $s1, $a1
    move $s7, $a2

    blt  $s0, 1, ivm_range
    bgt  $s0, 32, ivm_range
    blt  $s1, 1, ivm_range
    bgt  $s1, 32, ivm_range

    move $a0, $s0
    jal  get_piece
    move $s2, $v0
    beqz $s2, ivm_empty

    move $a0, $s2
    jal  piece_owner
    lw   $t0, current_player
    bne  $v0, $t0, ivm_notown

    move $a0, $s1
    jal  get_piece
    bnez $v0, ivm_occupied

    move $a0, $s0
    jal  sq_to_rowcol
    move $s3, $v0
    move $s4, $v1
    move $a0, $s1
    jal  sq_to_rowcol
    subu $s5, $v0, $s3
    subu $s6, $v1, $s4

    move $t0, $s5
    bgez $t0, ivm_abs_r
    subu $t0, $zero, $t0
ivm_abs_r:
    move $t1, $s6
    bgez $t1, ivm_abs_c
    subu $t1, $zero, $t1
ivm_abs_c:
    bne  $t0, $t1, ivm_baddir
    beqz $t0, ivm_baddir

    bne  $t0, 1, ivm_classify
    bnez $s7, ivm_chain_err
ivm_classify:
    li   $t9, 0
    li   $t1, BLACK_KING
    beq  $s2, $t1, ivm_king
    li   $t1, RED_KING
    bne  $s2, $t1, ivm_man
ivm_king:
    lw   $t2, variant_flags
    andi $t2, $t2, FLAG_FLYING_KING
    sltu $t9, $zero, $t2
    j    ivm_dist
ivm_man:
    lw   $t2, variant_flags
    andi $t2, $t2, FLAG_BACKWARD_MAN
    bnez $t2, ivm_dist
    lw   $t3, current_player
    sll  $t3, $t3, 1
    addiu $t3, $t3, -1
    slt  $t4, $zero, $s5
    sll  $t4, $t4, 1
    addiu $t4, $t4, -1
    bne  $t4, $t3, ivm_baddir

ivm_dist:
    bnez $t9, ivm_scan
    bgt  $t0, 2, ivm_baddir
ivm_scan:
    move $s2, $t9
    move $a0, $s0
    move $a1, $s1
    jal  rl_path_info
    move $s3, $v0
    move $s4, $v1
    bgt  $s3, 1, ivm_baddir
    beqz $s3, ivm_nocap

    move $a0, $s4
    jal  get_piece
    move $a0, $v0
    jal  piece_owner
    lw   $t0, current_player
    beq  $v0, $t0, ivm_baddir
    j    ivm_ok

ivm_nocap:
    bnez $s2, ivm_plain
    move $t0, $s5
    bgez $t0, ivm_abs_n
    subu $t0, $zero, $t0
ivm_abs_n:
    bne  $t0, 1, ivm_baddir
ivm_plain:
    bnez $s7, ivm_chain_err
    lw   $t0, variant_flags
    andi $t0, $t0, FLAG_FORCE_CAPTURE
    beqz $t0, ivm_ok
    lw   $a0, current_player
    jal  player_has_capture
    bnez $v0, ivm_must_cap

ivm_ok:
    li   $v0, 1
    li   $v1, ERR_NONE
    j    ivm_end

ivm_range:
    li   $v1, ERR_OUT_OF_RANGE
    j    ivm_fail
ivm_empty:
    li   $v1, ERR_EMPTY
    j    ivm_fail
ivm_notown:
    li   $v1, ERR_NOT_OWN
    j    ivm_fail
ivm_occupied:
    li   $v1, ERR_OCCUPIED
    j    ivm_fail
ivm_baddir:
    li   $v1, ERR_BAD_DIRECTION
    j    ivm_fail
ivm_must_cap:
    li   $v1, ERR_MUST_CAPTURE
    j    ivm_fail
ivm_chain_err:
    li   $v1, ERR_CHAIN_CAPTURE
ivm_fail:
    li   $v0, 0
ivm_end:
    lw   $s0, 0($sp)
    lw   $s1, 4($sp)
    lw   $s2, 8($sp)
    lw   $s3, 12($sp)
    lw   $s4, 16($sp)
    lw   $s5, 20($sp)
    lw   $s6, 24($sp)
    lw   $s7, 28($sp)
    lw   $ra, 32($sp)
    addiu $sp, $sp, 40
    jr   $ra

apply_move:
    addiu $sp, $sp, -24
    sw   $ra, 20($sp)
    sw   $s4, 16($sp)
    sw   $s3, 12($sp)
    sw   $s2, 8($sp)
    sw   $s1, 4($sp)
    sw   $s0, 0($sp)

    move $s0, $a0
    move $s1, $a1
    li   $s3, 0
    li   $s4, 0

    move $a0, $s0
    move $a1, $s1
    jal  rl_path_info
    beqz $v0, apm_move
    move $a0, $v1
    li   $a1, EMPTY
    jal  set_piece
    li   $s3, 1

apm_move:
    move $a0, $s0
    jal  get_piece
    move $s2, $v0
    move $a0, $s1
    move $a1, $s2
    jal  set_piece
    move $a0, $s0
    li   $a1, EMPTY
    jal  set_piece

    move $a0, $s1
    jal  sq_to_rowcol
    li   $t0, BLACK_MAN
    bne  $s2, $t0, apm_chk_red
    bnez $v0, apm_done
    li   $a1, BLACK_KING
    j    apm_promote
apm_chk_red:
    li   $t0, RED_MAN
    bne  $s2, $t0, apm_done
    li   $t1, 7
    bne  $v0, $t1, apm_done
    li   $a1, RED_KING
apm_promote:
    move $a0, $s1
    jal  set_piece
    li   $s4, 1
apm_done:
    move $v0, $s3
    move $v1, $s4

    lw   $s0, 0($sp)
    lw   $s1, 4($sp)
    lw   $s2, 8($sp)
    lw   $s3, 12($sp)
    lw   $s4, 16($sp)
    lw   $ra, 20($sp)
    addiu $sp, $sp, 24
    jr   $ra

can_chain:
    j    rl_piece_has_capture

player_has_capture:
    addiu $sp, $sp, -12
    sw   $ra, 8($sp)
    sw   $s1, 4($sp)
    sw   $s0, 0($sp)
    move $s1, $a0
    li   $s0, 1
phc_loop:
    bgt  $s0, 32, phc_no
    move $a0, $s0
    jal  get_piece
    beqz $v0, phc_next
    move $a0, $v0
    jal  piece_owner
    bne  $v0, $s1, phc_next
    move $a0, $s0
    jal  rl_piece_has_capture
    bnez $v0, phc_yes
phc_next:
    addiu $s0, $s0, 1
    j    phc_loop
phc_yes:
    li   $v0, 1
    j    phc_end
phc_no:
    li   $v0, 0
phc_end:
    lw   $s0, 0($sp)
    lw   $s1, 4($sp)
    lw   $ra, 8($sp)
    addiu $sp, $sp, 12
    jr   $ra

player_has_any_move:
    addiu $sp, $sp, -12
    sw   $ra, 8($sp)
    sw   $s1, 4($sp)
    sw   $s0, 0($sp)
    move $s1, $a0
    li   $s0, 1
pham_loop:
    bgt  $s0, 32, pham_no_move
    move $a0, $s0
    jal  get_piece
    beqz $v0, pham_next
    move $a0, $v0
    jal  piece_owner
    bne  $v0, $s1, pham_next
    move $a0, $s0
    jal  rl_gen_moves
    lw   $t0, move_count
    bgtz $t0, pham_found
pham_next:
    addiu $s0, $s0, 1
    j    pham_loop
pham_found:
    li   $v0, 1
    j    pham_end
pham_no_move:
    li   $v0, 0
pham_end:
    lw   $s0, 0($sp)
    lw   $s1, 4($sp)
    lw   $ra, 8($sp)
    addiu $sp, $sp, 12
    jr   $ra

check_winner:
    addiu $sp, $sp, -24
    sw   $ra, 20($sp)
    sw   $s3, 16($sp)
    sw   $s2, 12($sp)
    sw   $s1, 8($sp)
    sw   $s0, 4($sp)

    li   $s0, 0
    li   $s1, 0
    li   $s2, 1
cw_count:
    bgt  $s2, 32, cw_counted
    move $a0, $s2
    jal  get_piece
    beqz $v0, cw_cnext
    move $a0, $v0
    jal  piece_owner
    li   $t0, PLAYER_BLACK
    beq  $v0, $t0, cw_is_black
    addiu $s1, $s1, 1
    j    cw_cnext
cw_is_black:
    addiu $s0, $s0, 1
cw_cnext:
    addiu $s2, $s2, 1
    j    cw_count
cw_counted:
    beqz $s1, cw_black_wins
    beqz $s0, cw_red_wins

    lw   $s3, current_player
    move $a0, $s3
    jal  player_has_any_move
    beqz $v0, cw_blocked
    li   $v0, -1
    j    cw_end
cw_black_wins:
    li   $v0, PLAYER_BLACK
    j    cw_end
cw_red_wins:
    li   $v0, PLAYER_RED
    j    cw_end
cw_blocked:
    xori $v0, $s3, 1
cw_end:
    lw   $s0, 4($sp)
    lw   $s1, 8($sp)
    lw   $s2, 12($sp)
    lw   $s3, 16($sp)
    lw   $ra, 20($sp)
    addiu $sp, $sp, 24
    jr   $ra