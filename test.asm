.model small
.stack 100h
.data
    msg db 'Assembly Environment is 100% Ready!$'

.code
main proc
    ; Initialize data segment
    mov ax, @data
    mov ds, ax

    ; Print the message
    lea dx, msg
    mov ah, 09h
    int 21h

    ; Exit program gracefully
    mov ah, 4ch
    int 21h
main endp
end main