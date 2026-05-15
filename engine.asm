.model small
.stack 100h

.data
    ; ==========================================================
    ; 1. AI MODEL WEIGHTS (Strict TASM 4.1 Format)
    ; ==========================================================
    weight_0 DW 0,0,-3,6,4,-6,-13,-2,0,-4,-2,20,4,9,-4,-2,0,3,12,-2,-35,16,8,0,0,14,8,-15,-43,1,9,0,0,20,7,-17,-42,6,7,0,0,-5,27,-14,-13,11,4,0,0,-11,9,-2,17,4,0,-1,0,-1,-8,21,-3,-4,-2,-2
    weight_1 DW 0,0,-9,20,-76,39,7,-1,0,-41,-39,-42,28,-10,-30,-1,9,36,-3,70,17,-13,-5,0,1,-11,-2,4,23,6,1,0,0,-3,17,-19,16,18,-19,0,0,-14,5,33,-1,-14,-48,0,0,-17,-9,12,25,-7,-18,22,0,3,-25,4,13,11,13,22
    weight_2 DW 0,3,-3,6,6,-6,0,0,-2,23,4,-19,32,0,2,0,-1,-9,-10,-28,27,-5,18,0,0,-23,-56,-41,-26,-2,5,0,0,-16,-34,-12,3,-20,-30,0,0,10,5,42,-41,-32,-12,0,0,6,7,54,34,28,16,2,0,3,22,9,5,25,42,19
    weight_3 DW 0,16,-18,6,50,2,-1,0,-1,12,16,8,19,26,28,-3,0,-12,-36,-48,8,-26,2,0,0,-17,-36,-14,30,-42,-41,0,0,-13,-12,6,7,-14,0,0,0,-1,-35,-49,10,21,27,0,0,-9,3,-22,4,29,41,-10,0,10,25,11,-1,-3,12,-22
    weight_4 DW 0,-2,-13,-40,-25,-33,-26,6,0,6,-21,-21,-46,-17,-18,6,0,31,22,16,1,7,-7,4,3,3,39,16,9,10,47,0,0,14,24,-13,33,21,43,0,0,57,-1,65,43,13,19,0,0,29,-23,6,1,-30,-27,-1,0,-9,-9,-29,-18,-18,-5,0
    weight_5 DW 0,8,55,-14,9,40,37,-3,0,-8,18,24,-4,-11,-7,1,0,-3,9,9,-53,-37,-53,0,0,11,33,-7,29,-13,-33,0,0,0,4,-24,-27,-5,30,0,0,-29,-21,-30,0,18,2,0,0,-12,-13,-15,-8,0,-32,0,0,6,43,25,-4,14,-41,-1
    weight_6 DW 0,-1,-19,-8,-9,-22,-8,0,0,-13,-19,-3,-35,3,3,0,-1,-6,14,-1,-26,-39,-10,0,0,19,8,20,-11,1,-19,0,0,25,15,26,0,-8,17,0,0,-13,51,17,21,6,24,0,0,-11,19,-3,-7,28,12,-14,0,-1,-17,-14,3,9,-3,-10
    weight_7 DW 0,3,11,10,13,9,23,8,0,11,24,13,46,-16,-5,4,0,-32,-32,-13,13,22,19,1,0,-16,1,-35,6,19,29,0,0,19,2,-6,14,25,27,0,0,-1,-6,5,14,-7,2,0,0,-6,-4,17,-22,-44,-11,0,0,2,3,-30,-23,-34,-10,0
    weight_8 DW 0,-8,13,-18,13,-11,-28,-1,4,-3,1,10,-30,17,11,0,-7,-2,21,-9,19,21,18,0,-4,8,-18,38,-16,-4,-1,0,0,-1,-6,37,6,-21,-65,0,0,1,17,8,19,3,23,0,0,10,20,-29,-28,14,23,-2,0,2,-36,-5,25,-11,-11,-6
    weight_9 DW 0,-19,-11,32,17,-12,9,-7,0,18,17,10,-15,-1,21,-6,0,-5,2,6,28,53,10,-4,0,12,23,33,0,23,2,0,0,-45,-19,23,-10,-1,-8,0,0,-4,-44,-78,-51,-19,-40,0,0,19,-9,-20,-17,-21,-4,3,0,-15,1,8,2,11,5,0

    biases DW 0,-14,0,0,9,-2,-1,2,10,-6

    ; Logic Variables
    user_grid DW 64 DUP(0)
    best_score DW -32768
    best_digit DB 0
    current_digit DW 0
    weight_ptr DW 0
    temp_accum DW 0
    msg_res DB 'Prediction: $'
    msg_clr DB 'Draw Naturally | Enter:Scan | C:Clear$'

.code
main PROC
    MOV AX, @data
    MOV DS, AX

restart_vga:
    ; --- MANDATORY MEMORY WIPE ---
    MOV CX, 64
    MOV DI, OFFSET user_grid
wipe_array:
    MOV WORD PTR [DI], 0
    ADD DI, 2
    LOOP wipe_array

    MOV AX, 0013h
    INT 10h
    CALL draw_ui

    MOV AX, 0000h
    INT 33h
    MOV AX, 0001h
    INT 33h

mouse_loop:
    MOV AH, 01h
    INT 16h
    JZ check_mouse_status

    MOV AH, 00h
    INT 16h
    CMP AL, 13          ; Enter
    JE start_scan_jmp
    CMP AL, 'c'         ; Clear
    JE restart_vga_jmp
    CMP AL, 'C'
    JE restart_vga_jmp
    CMP AL, 27          ; Esc
    JE exit_program_jmp
    JMP mouse_loop

restart_vga_jmp: JMP restart_vga
start_scan_jmp: JMP perform_scan
exit_program_jmp: JMP exit_now

check_mouse_status:
    MOV AX, 0003h
    INT 33h
    TEST BX, 1          ; Left Click
    JZ mouse_loop

    SHR CX, 1           
    CMP CX, 81
    JL mouse_loop
    CMP CX, 206
    JG mouse_loop
    CMP DX, 21
    JL mouse_loop
    CMP DX, 146
    JG mouse_loop

    ; 5x5 Fat Brush
    MOV AX, 0A000h
    MOV ES, AX
    MOV BX, DX
    SUB BX, 2
    MOV SI, 5
brush_y:
    PUSH BX
    SHL BX, 6
    MOV DI, BX
    SHL BX, 2
    ADD DI, BX
    ADD DI, CX
    SUB DI, 2
    MOV AL, 15
    MOV BP, 5
brush_x:
    MOV BYTE PTR ES:[DI], AL
    INC DI
    DEC BP
    JNZ brush_x
    POP BX
    INC BX
    DEC SI
    JNZ brush_y
    JMP mouse_loop

exit_now:
    MOV AX, 0003h
    INT 10h
    MOV AX, 4C00h
    INT 21h

perform_scan:
    MOV AX, 0002h
    INT 33h
    
    ; --- RE-CLEAN GRID BEFORE SCAN ---
    MOV CX, 64
    MOV DI, OFFSET user_grid
re_wipe:
    MOV WORD PTR [DI], 0
    ADD DI, 2
    LOOP re_wipe

    MOV DI, 0
    MOV DX, 20
scan_rows:
    CMP DX, 148
    JGE start_ai
    MOV CX, 80
scan_cols:
    CMP CX, 208
    JGE next_row_label
    PUSH CX
    PUSH DX
    CALL count_block_pixels
    POP DX
    POP CX
    
    ; Accuracy threshold: 4 pixels = Input active
    CMP AX, 4           
    JB skip_px_store
    MOV AX, 1           
    MOV user_grid[DI], AX
skip_px_store:
    ADD DI, 2
    ADD CX, 16
    JMP scan_cols
next_row_label:
    ADD DX, 16
    JMP scan_rows

start_ai:
    MOV current_digit, 0
    MOV best_score, -32768
    MOV weight_ptr, OFFSET weight_0

ai_loop:
    CMP current_digit, 10
    JGE display_output
    
    MOV BX, current_digit
    SHL BX, 1
    MOV AX, biases[BX]
    MOV temp_accum, AX
    
    MOV CX, 64
    MOV SI, weight_ptr
    MOV DI, 0
calc_dot:
    MOV AX, user_grid[DI]
    TEST AX, AX
    JZ next_dot_px
    MOV AX, [SI]
    ADD temp_accum, AX
next_dot_px:
    ADD SI, 2
    ADD DI, 2
    DEC CX
    JNZ calc_dot

    MOV weight_ptr, SI
    MOV AX, temp_accum
    
    ; Signed comparison
    CMP AX, best_score
    JLE next_ai_digit
    MOV best_score, AX
    MOV BX, current_digit
    MOV best_digit, BL
next_ai_digit:
    INC current_digit
    JMP ai_loop

display_output:
    MOV AX, 0003h
    INT 10h
    MOV AH, 09h
    MOV DX, OFFSET msg_res
    INT 21h
    MOV AL, best_digit
    ADD AL, '0'
    MOV AH, 0Eh
    INT 10h
    MOV AH, 00h
    INT 16h
    JMP restart_vga

main ENDP

draw_ui PROC
    MOV AX, 0A000h
    MOV ES, AX
    MOV DX, 20
h_lines:
    MOV BX, DX
    SHL BX, 6
    MOV DI, BX
    SHL BX, 2
    ADD DI, BX
    ADD DI, 80
    MOV AL, 8
    MOV CX, 129
    REP STOSB
    ADD DX, 16
    CMP DX, 164
    JNE h_lines
    MOV CX, 80
v_lines:
    MOV DX, 20
v_px_loop:
    MOV BX, DX
    SHL BX, 6
    MOV DI, BX
    SHL BX, 2
    ADD DI, BX
    ADD DI, CX
    MOV BYTE PTR ES:[DI], 8
    INC DX
    CMP DX, 149
    JNE v_px_loop
    ADD CX, 16
    CMP CX, 208
    JNE v_lines
    ; Line 240 Fix
    MOV AH, 02h
    MOV BH, 0
    MOV DH, 22
    MOV DL, 4
    INT 10h
    MOV DX, OFFSET msg_clr
    MOV AH, 09h
    INT 21h
    RET
draw_ui ENDP

count_block_pixels PROC
    PUSH DS
    MOV AX, 0A000h
    MOV DS, AX
    XOR AX, AX
    MOV BX, DX
    SHL BX, 6
    MOV SI, BX
    SHL BX, 2
    ADD SI, BX
    ADD SI, CX
    MOV BX, 16
cy_loop:
    PUSH SI
    MOV BP, 16
cx_loop:
    CMP BYTE PTR [SI], 15
    JNE skip_px_inc
    INC AX
skip_px_inc:
    INC SI
    DEC BP
    JNZ cx_loop
    POP SI
    ADD SI, 320
    DEC BX
    JNZ cy_loop
    POP DS
    RET
count_block_pixels ENDP

END main