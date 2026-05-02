.model small
.stack 100h

.data
    ; AI Model Weights (10 digits x 64 pixels = 640 words)
    weight_0 DW 0, 0, -3, 6, 4, -6, -13, -2, 0, -4, -2, 20, 4, 9, -4, -2
            DW 0, 3, 12, -2, -35, 16, 8, 0, 0, 14, 8, -15, -43, 1, 9, 0
            DW 0, 20, 7, -17, -42, 6, 7, 0, 0, -5, 27, -14, -13, 11, 4, 0
            DW 0, -11, 9, -2, 17, 4, 0, -1, 0, -1, -8, 21, -3, -4, -2, -2

    weight_1 DW 0, 0, -9, 20, -76, 39, 7, -1, 0, -41, -39, -42, 28, -10, -30, -1
            DW 9, 36, -3, 70, 17, -13, -5, 0, 1, -11, -2, 4, 23, 6, 1, 0
            DW 0, -3, 17, -19, 16, 18, -19, 0, 0, -14, 5, 33, -1, -14, -48, 0
            DW 0, -17, -9, 12, 25, -7, -18, 22, 0, 3, -25, 4, 13, 11, 13, 22

    weight_2 DW 0, 3, -3, 6, 6, -6, 0, 0, -2, 23, 4, -19, 32, 0, 2, 0
            DW -1, -9, -10, -28, 27, -5, 18, 0, 0, -23, -56, -41, -26, -2, 5, 0
            DW 0, -16, -34, -12, 3, -20, -30, 0, 0, 10, 5, 42, -41, -32, -12, 0
            DW 0, 6, 7, 54, 34, 28, 16, 2, 0, 3, 22, 9, 5, 25, 42, 19

    weight_3 DW 0, 16, -18, 6, 50, 2, -1, 0, -1, 12, 16, 8, 19, 26, 28, -3
            DW 0, -12, -36, -48, 8, -26, 2, 0, 0, -17, -36, -14, 30, -42, -41, 0
            DW 0, -13, -12, 6, 7, -14, 0, 0, 0, -1, -35, -49, 10, 21, 27, 0
            DW 0, -9, 3, -22, 4, 29, 41, -10, 0, 10, 25, 11, -1, -3, 12, -22

    weight_4 DW 0, -2, -13, -40, -25, -33, -26, 6, 0, 6, -21, -21, -46, -17, -18, 6
            DW 0, 31, 22, 16, 1, 7, -7, 4, 3, 3, 39, 16, 9, 10, 47, 0
            DW 0, 14, 24, -13, 33, 21, 43, 0, 0, 57, -1, 65, 43, 13, 19, 0
            DW 0, 29, -23, 6, 1, -30, -27, -1, 0, -9, -9, -29, -18, -18, -5, 0

    weight_5 DW 0, 8, 55, -14, 9, 40, 37, -3, 0, -8, 18, 24, -4, -11, -7, 1
            DW 0, -3, 9, 9, -53, -37, -53, 0, 0, 11, 33, -7, 29, -13, -33, 0
            DW 0, 0, 4, -24, -27, -5, 30, 0, 0, -29, -21, -30, 0, 18, 2, 0
            DW 0, -12, -13, -15, -8, 0, -32, 0, 0, 6, 43, 25, -4, 14, -41, -1

    weight_6 DW 0, -1, -19, -8, -9, -22, -8, 0, 0, -13, -19, -3, -35, 3, 3, 0
            DW -1, -6, 14, -1, -26, -39, -10, 0, 0, 19, 8, 20, -11, 1, -19, 0
            DW 0, 25, 15, 26, 0, -8, 17, 0, 0, -13, 51, 17, 21, 6, 24, 0
            DW 0, -11, 19, -3, -7, 28, 12, -14, 0, -1, -17, -14, 3, 9, -3, -10

    weight_7 DW 0, 3, 11, 10, 13, 9, 23, 8, 0, 11, 24, 13, 46, -16, -5, 4
            DW 0, -32, -32, -13, 13, 22, 19, 1, 0, -16, 1, -35, 6, 19, 29, 0
            DW 0, 19, 2, -6, 14, 25, 27, 0, 0, -1, -6, 5, 14, -7, 2, 0
            DW 0, -6, -4, 17, -22, -44, -11, 0, 0, 2, 3, -30, -23, -34, -10, 0

    weight_8 DW 0, -8, 13, -18, 13, -11, -28, -1, 4, -3, 1, 10, -30, 17, 11, 0
            DW -7, -2, 21, -9, 19, 21, 18, 0, -4, 8, -18, 38, -16, -4, -1, 0
            DW 0, -1, -6, 37, 6, -21, -65, 0, 0, 1, 17, 8, 19, 3, 23, 0
            DW 0, 10, 20, -29, -28, 14, 23, -2, 0, 2, -36, -5, 25, -11, -11, -6

    weight_9 DW 0, -19, -11, 32, 17, -12, 9, -7, 0, 18, 17, 10, -15, -1, 21, -6
            DW 0, -5, 2, 6, 28, 53, 10, -4, 0, 12, 23, 33, 0, 23, 2, 0
            DW 0, -45, -19, 23, -10, -1, -8, 0, 0, -4, -44, -78, -51, -19, -40, 0
            DW 0, 19, -9, -20, -17, -21, -4, 3, 0, -15, 1, 8, 2, 11, 5, 0

    ; AI Model Biases (1 per digit)
    biases DW 0, -14, 0, 0, 9, -2, -1, 2, 10, -6

    ; --- NAYE VARIABLES ADD KARO ---
    best_score dw -32000    ; Sab se bada score track karne ke liye
    best_digit db 0         ; AI ka final answer (0-9)
    current_digit dw 0      ; Loop counter
    weight_ptr dw offset weight_0  ; Weights array ka pointer
    
    ; ==========================================
    ; VARIABLES FOR GRAPHICS & MOUSE
    ; ==========================================
    msg_welcome db 'AI Digit Recognizer Started...$'
    user_grid dw 64 dup(0)  ; The 8x8 Array for AI's Vision (64 words)

.code
main proc
    mov ax, @data
    mov ds, ax

    ; ==========================================
    ; 1. ENTER VGA GRAPHICS MODE 13h
    ; ==========================================
    mov ah, 00h
    mov al, 13h
    int 10h

    ; ==========================================
    ; 2. INITIALIZE MOUSE
    ; ==========================================
    mov ax, 0000h
    int 33h
    mov ax, 0001h
    int 33h

    ; ==========================================
    ; 3. THE SMART DRAWING LOOP
    ; ==========================================
mouse_loop:
    ; (A) Check Keyboard for Enter or Esc
    mov ah, 01h             
    int 16h
    jz check_mouse          
    
    ; Key pressed! Let's read it
    mov ah, 00h
    int 16h
    
    cmp al, 0Dh             ; Is it 'Enter' key?
    je process_image_jump   ; Go to scanner trampoline
    
    cmp al, 1Bh             ; Is it 'Esc' key?
    jne check_mouse         ; If NOT escape, continue checking mouse
    jmp exit_program        ; UNCONDITIONAL JUMP to exit

process_image_jump:
    jmp process_image       ; Trampoline to bypass 127-byte limit

check_mouse:
    mov ax, 0003h
    int 33h             
    
    test bx, 1              ; Left click pressed?
    jz mouse_loop           

    shr cx, 1               ; Fix X-coordinate for Mode 13h

    ; Boundary Check (Keep mouse inside our virtual 160x160 box)
    cmp cx, 80          
    jl mouse_loop       
    cmp cx, 240         
    jg mouse_loop       
    cmp dx, 20          
    jl mouse_loop       
    cmp dx, 180         
    jg mouse_loop       

    ; ==========================================
    ; 4. SOLID 3x3 BRUSH (Lag-Free Unrolled)
    ; ==========================================
    mov ah, 0Ch         
    mov al, 0Fh         
    mov bh, 00h         ; Page 0

    ; Row 1
    int 10h             ; (x, y)
    inc cx
    int 10h             ; (x+1, y)
    inc cx
    int 10h             ; (x+2, y)

    ; Row 2
    inc dx              ; (y+1)
    int 10h             ; (x+2, y+1)
    dec cx
    int 10h             ; (x+1, y+1)
    dec cx
    int 10h             ; (x, y+1)

    ; Row 3
    inc dx              ; (y+2)
    int 10h             ; (x, y+2)
    inc cx
    int 10h             ; (x+1, y+2)
    inc cx
    int 10h             ; (x+2, y+2)

    ; Restore CX and DX
    sub cx, 2
    sub dx, 2
    jmp mouse_loop

    ; ==========================================
    ; 5. THE VRAM SCANNER (Image Compression)
    ; ==========================================
process_image:
    mov ax, 0002h           ; Hide Mouse Cursor during scan
    int 33h

    mov di, 0               ; DI will be user_grid array index
    mov dx, 30              ; Starting Y (Center of first 20x20 block)
    mov bx, 0               ; Row counter (0 to 7)

row_loop:
    cmp bx, 8
    jge done_processing     ; If 8 rows done, finish
    
    mov cx, 90              ; Starting X (Center of first 20x20 block)
    mov si, 0               ; Col counter (0 to 7)

col_loop:
    cmp si, 8
    jge next_row            ; If 8 cols done, go to next row

    ; Read Pixel from VRAM at (CX, DX)
    mov ah, 0Dh
    int 10h                 ; AL gets the color of the pixel

    cmp al, 0               ; Is it Black?
    je is_black
    
    ; It's White! Store '1' in our array to prevent ALU overflow
    mov word ptr user_grid[di], 1
    
    ; ---- WOW FACTOR: Fast 2x2 Green Block ----
    push ax
    push cx
    push dx
    
    mov ah, 0Ch
    mov al, 0Ah             ; Green
    mov bh, 00h             ; Page 0
    
    ; Scale X and Y
    mov cx, si
    shl cx, 1               ; cx = si * 2
    mov dx, bx              
    shl dx, 1               ; dx = bx * 2
    
    ; Draw 2x2 Block Fast
    int 10h                 ; Top-Left
    inc cx
    int 10h                 ; Top-Right
    inc dx
    int 10h                 ; Bottom-Right
    dec cx
    int 10h                 ; Bottom-Left
    
    pop dx
    pop cx
    pop ax
    ; ------------------------------------------
    
    jmp next_pixel          ; <--- YEH MISSING THA

is_black:                   ; <--- YEH MISSING THA
    mov word ptr user_grid[di], 0

next_pixel:                 ; <--- YEH MISSING THA
    add di, 2               ; Move array index by 2 bytes (DW)
    add cx, 20              ; Move screen X by 20 pixels
    inc si                  ; next column
    jmp col_loop

next_row:                   ; <--- YEH MISSING THA
    add dx, 20              ; Move screen Y by 20 pixels
    inc bx                  ; next row
    jmp row_loop

    ; ==========================================
    ; 6. THE AI MATH LOOP (INFERENCE ENGINE)
    ; ==========================================
done_processing:
    ; Reset variables for calculation
    mov current_digit, 0
    mov best_score, -32000
    mov weight_ptr, offset weight_0

evaluate_digit:
    cmp current_digit, 10
    jge show_result         ; If 0-9 checked, show result

    ; Load Bias into AX (Initial Score)
    mov bx, current_digit
    shl bx, 1               ; Multiply by 2 (DW offset)
    mov ax, biases[bx]      
    
    ; Setup Matrix Multiplication Loop
    mov cx, 64              ; 64 pixels to process
    mov si, weight_ptr      ; SI = Weight array index
    mov di, 0               ; DI = User drawing array index

mac_loop:
    push ax                 ; Safekeep current score
    mov ax, user_grid[di]   ; Fetch user pixel (0 or 1)
    
    ; ALU Operation: Multiply Pixel * Weight
    imul word ptr [si]      ; Result in AX
    mov bx, ax              
    
    pop ax                  ; Restore score
    add ax, bx              ; Score = Score + (Pixel * Weight)
    
    add si, 2               ; Next weight
    add di, 2               ; Next pixel
    dec cx
    jnz mac_loop            ; Repeat for all 64 pixels

    ; Advance weight pointer for the next digit
    mov weight_ptr, si

    ; Compare with best_score
    cmp ax, best_score
    jle next_digit          ; If smaller, skip

    ; New HIGHEST score found! Record it.
    mov best_score, ax
    mov bx, current_digit
    mov best_digit, bl      

next_digit:
    inc current_digit       
    jmp evaluate_digit      

    ; ==========================================
    ; 7. SHOW RESULTS ON SCREEN (GRAPHICS MODE)
    ; ==========================================
show_result:
    ; Position cursor to the right side of the screen
    mov ah, 02h             
    mov bh, 00h             
    mov dh, 10              ; Center Y
    mov dl, 30              ; Right side X
    int 10h

    ; Print Winner Digit in Yellow
    mov ah, 09h             
    mov al, best_digit      
    add al, '0'             ; Convert to ASCII
    mov bl, 0Eh             ; Yellow Color
    mov cx, 1               
    int 10h

exit_program:
    mov ah, 00h             ; Wait for final key press to exit
    int 16h
    
    ; Restore Text Mode
    mov ah, 00h
    mov al, 03h
    int 10h

    ; Graceful Exit
    mov ah, 4ch
    int 21h

main endp
end main