.eqv EMPTY       0
.eqv BLACK_MAN   1
.eqv BLACK_KING  2
.eqv RED_MAN     3
.eqv RED_KING    4

.eqv PLAYER_BLACK 0
.eqv PLAYER_RED   1

.eqv FLAG_FORCE_CAPTURE  1
.eqv FLAG_FLYING_KING    2
.eqv FLAG_BACKWARD_MAN   4

.eqv ERR_NONE          0
.eqv ERR_OUT_OF_RANGE  1
.eqv ERR_EMPTY         2
.eqv ERR_NOT_OWN       3
.eqv ERR_OCCUPIED      4
.eqv ERR_BAD_DIRECTION 5
.eqv ERR_MUST_CAPTURE  6
.eqv ERR_CHAIN_CAPTURE 7

.eqv MAX_MOVES 16

.macro print_str (%label)
    la   $a0, %label
    li   $v0, 4
    syscall
.end_macro

.macro print_int_reg (%reg)
    move $a0, %reg
    li   $v0, 1
    syscall
.end_macro

.macro print_char (%c)
    li   $a0, %c
    li   $v0, 11
    syscall
.end_macro

.macro read_int
    jal  read_int_safe
.end_macro

.data
board:            .space 32
                  .align 2
current_player:   .word 0
variant_flags:    .word 0
selected_square:  .word -1
draw_offer_black: .word 0
draw_offer_red:   .word 0

move_count:       .word 0
move_list:        .space 64
move_is_capture:  .space 64

piece_chars:      .asciiz "0bBrR"
