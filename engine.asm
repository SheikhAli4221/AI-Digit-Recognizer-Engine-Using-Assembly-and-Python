.model small
.stack 500h         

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
    msg_res DB 'AI Prediction: $'
    msg_clr DB 'Draw Naturally | Enter:Scan | C:Clear$'

.code
; =================================================================================
; MODULE: MAIN RUNTIME SYSTEM
1; Controls Segment Initialization, Event Orchestration, and Core Process Lifecycles
; =================================================================================
main PROC
    MOV AX, @data
    MOV DS, AX

; ---------------------------------------------------------------------------------
; SUB-MODULE: VGA GRAPHICS & SOFTWARE ENVIRONMENT INITIALIZATION
; Flushes historical keystroke data structures, wipes data buffers, sets up 13h video
; ---------------------------------------------------------------------------------
restart_vga:
    ; Buffer Flush
    MOV AH, 0Ch
    MOV AL, 0
    INT 21h

    ; Clear Grid Array
    MOV CX, 64
    MOV DI, OFFSET user_grid
clear_loop:
    MOV WORD PTR [DI], 0
    ADD DI, 2
    LOOP clear_loop

    ; Mode 13h
    MOV AX, 0013h
    INT 10h
    CALL draw_ui

    ; Init Mouse
    MOV AX, 0
    INT 33h
    MOV AX, 1
    INT 33h

; ---------------------------------------------------------------------------------
; SUB-MODULE: ASYNCHRONOUS EVENT MONITORING LOOP
; Intercepts real-time physical keyboard interrupts and redirects to operational loops
; ---------------------------------------------------------------------------------
mouse_loop:
    MOV AH, 01h         
    INT 16h
    JZ check_mouse_now

    MOV AH, 00h         
    INT 16h
    CMP AL, 13          ; Enter
    JE go_to_scan
    CMP AL, 'c'
    JE go_to_restart
    CMP AL, 'C'
    JE go_to_restart
    CMP AL, 27          ; Esc
    JE go_to_exit
    JMP mouse_loop

; ---------------------------------------------------------------------------------
; INTER-SEGMENT MEMORY TRAMPOLINES
; Required to resolve short/near unconditional jump displacement limitations in 16-bit real mode
; ---------------------------------------------------------------------------------
go_to_restart: JMP restart_vga
go_to_scan: JMP perform_scan
go_to_exit: JMP exit_now

; ---------------------------------------------------------------------------------
; SUB-MODULE: PHYSICAL MOUSE COORDINATE RESOLUTION & GRAPHICS INJECTION ENGINE
; Tracks continuous hardware mouse states, performs matrix scaling, and draws onto VRAM
; ---------------------------------------------------------------------------------
check_mouse_now:
    MOV AX, 3
    INT 33h
    TEST BX, 1          
    JZ mouse_loop

    ; !!! CRITICAL HARDWARE COMPENSATOR !!!
    ; In VGA Mode 13h, the Microsoft Mouse Driver preserves an internal 640-pixel coordinate grid 
    ; horizontally. Shifting right by 1 bit performs a high-speed division by 2 to perfectly map 
    ; the mouse position onto the actual 320-pixel physical screen buffer.
    SHR CX, 1           
    
    ; Spatial Bounding Box: Restricts mouse draw capabilities strictly to the 8x8 drawable canvas area
    CMP CX, 81
    JL mouse_loop
    CMP CX, 206
    JG mouse_loop
    CMP DX, 21
    JL mouse_loop
    CMP DX, 146
    JG mouse_loop

    ; !!! TRICKY VRAM ROW ADDRESS CALCULATION !!!
    ; Standard addressing formula: Offset = (Y * 320) + X. 
    ; To avoid the processing cost of the hardware IMUL instruction, this routine uses bit shifts:
    ; (Y * 64) + (Y * 256) = Y * 320.
    MOV AX, 0A000h
    MOV ES, AX
    MOV BX, DX
    SUB BX, 2
    MOV SI, 5
brush_y:
    PUSH BX
    SHL BX, 6           ; BX = Y * 64
    MOV DI, BX          ; Cache partial calculation
    SHL BX, 2           ; BX = (Y * 64) * 4 = Y * 256
    ADD DI, BX          ; DI = (Y * 256) + (Y * 64) = Y * 320 (Perfect Row Offset)
    ADD DI, CX          ; Append Horizontal X coordinate
    SUB DI, 2           ; Re-center brush horizontally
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

; ---------------------------------------------------------------------------------
; SUB-MODULE: SYSTEM TERMINATION CLEANUP
; Restores text processing environment configurations before surrendering processing context
; ---------------------------------------------------------------------------------
exit_now:
    MOV AX, 0003h
    INT 10h
    MOV AX, 4C00h
    INT 21h

; =================================================================================
; MODULE: SCREEN MATRIX DIGITIZATION ENGINE (IMAGE SCANNER)
; Processes visual canvas regions block-by-block and scales them into quantitative inputs
; =================================================================================
perform_scan:
    MOV AX, 2           ; Hide mouse
    INT 33h
    MOV DI, 0
    MOV DX, 20
scan_row:
    CMP DX, 148
    JGE run_inference
    MOV CX, 80
scan_col:
    CMP CX, 208
    JGE next_row_lbl
    PUSH CX
    PUSH DX
    CALL count_pixels
    POP DX
    POP CX
    
    ; !!! ADVANCED THREE-LEVEL QUANTIZED FEATURE SCALING !!!
    ; Converts variable screen line widths into static mathematical features for the model.
    ; This approach acts as a structural filter to minimize noise variations from drawing styles.
    CMP AX, 2           ; Less than 2 pixels? -> Assign feature state 0 (Uncolored Space)
    JB set_empty
    CMP AX, 12          ; Between 2 and 12 pixels? -> Assign feature state 1 (Light Ink Input)
    JBE set_medium
    MOV AX, 3           ; Heavy stroke intersection (>12 px) -> Assign feature state 3 (Heavy Ink Input)
    JMP store_px_val
set_medium:
    MOV AX, 1
    JMP store_px_val
set_empty:
    XOR AX, AX
store_px_val:
    MOV user_grid[DI], AX
    ADD DI, 2
    ADD CX, 16
    JMP scan_col
next_row_lbl:
    ADD DX, 16
    JMP scan_row

; =================================================================================
; MODULE: NEURAL NETWORK INFERENCE ENGINE (MATRIX COMPUTATION MACHINE)
; Calculates the linear activation equations for all digits using vector dot-products
; =================================================================================
run_inference:
    MOV current_digit, 0
    MOV best_score, -32768
    MOV weight_ptr, OFFSET weight_0

eval_digit:
    CMP current_digit, 10
    JGE show_results
    MOV BX, current_digit
    SHL BX, 1
    MOV AX, biases[BX]
    MOV temp_accum, AX
    MOV CX, 64
    MOV SI, weight_ptr
    MOV DI, 0
dot_p:
    MOV AX, user_grid[DI]
    
    ; !!! NEURAL NETWORK PERFORMANCE OPTIMIZATION !!!
    ; Evaluates if input feature is zero. If true, skipping the multiplication phase 
    ; bypassing the execution latency of the IMUL instruction entirely for blank grid cells.
    TEST AX, AX
    JZ skip_dot
    
    MOV BX, [SI]
    IMUL BX             ; Signed Multiplication: AX = Weight * Input Feature State
    ADD temp_accum, AX
skip_dot:
    ADD SI, 2
    ADD DI, 2
    DEC CX
    JNZ dot_p
    
    ; Softmax Approximation Tracking: Compares result and stores max activation classification record
    MOV weight_ptr, SI
    MOV AX, temp_accum
    CMP AX, best_score
    JLE nxt_digit
    MOV best_score, AX
    MOV BX, current_digit
    MOV best_digit, BL
nxt_digit:
    INC current_digit
    JMP eval_digit

; ---------------------------------------------------------------------------------
; SUB-MODULE: DATA TRANSFORMATION & USER OUTPUT DISPLAY ROUTINE
; Converts internal prediction digits into ASCII characters and outputs them to screen
; ---------------------------------------------------------------------------------
show_results:
    MOV AX, 0003h       ; Text Mode
    INT 10h
    MOV AH, 9
    MOV DX, OFFSET msg_res
    INT 21h
    
    MOV AL, best_digit
    ADD AL, '0'         ; Mathematical conversion from raw integer to displayable ASCII code
    MOV AH, 0Eh
    INT 10h
    
    MOV AH, 00h
    INT 16h
    JMP restart_vga

main ENDP

; =================================================================================
; MODULE: INTERFACE LAYOUT RENDERER (UI ENGINE)
; Draws structural grid border graphics boundaries inside the 0A000h Video Segment
; =================================================================================
draw_ui PROC
    MOV AX, 0A000h
    MOV ES, AX
    MOV DX, 20
h_grid:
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
    JNE h_grid
    MOV CX, 80
v_grid:
    MOV DX, 20
v_px:
    MOV BX, DX
    SHL BX, 6
    MOV DI, BX
    SHL BX, 2
    ADD DI, BX
    ADD DI, CX
    MOV BYTE PTR ES:[DI], 8
    INC DX
    CMP DX, 149
    JNE v_px
    ADD CX, 16
    CMP CX, 208
    JNE v_grid
    
    MOV AH, 02h
    MOV BH, 0
    MOV DH, 22
    MOV DL, 4
    INT 10h
    MOV DX, OFFSET msg_clr
    MOV AH, 9
    INT 21h
    RET
draw_ui ENDP

; =================================================================================
; MODULE: SUB-GRID DENSITY PIXEL SAMPLER
; Sweeps local 16x16 pixel macro-blocks to analyze active drawing weight profiles
; =================================================================================
count_pixels PROC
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
    JNE s_px
    INC AX
s_px:
    INC SI
    DEC BP
    JNZ cx_loop
    pop SI
    ADD SI, 320         ; Steps downstream exactly one full row height inside linear VRAM
    DEC BX
    JNZ cy_loop
    POP DS
    RET
count_pixels ENDP

END main