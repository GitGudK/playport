.intel_syntax noprefix
.code16
.text
.global _start

# A DOS .COM program is loaded at offset 0x100.
.macro display message
    .byte 0xba  # MOV DX, immediate word
    .word \message - _start + 0x100
    mov ah, 0x09
    int 0x21
.endm

.macro read_key
    mov ah, 0x08
    int 0x21
.endm

_start:
    display intro
    read_key
    cmp al, '2'
    jne lost

    display relay
    read_key
    cmp al, '1'
    jne lost

    display launch
    read_key
    cmp al, '2'
    jne lost

    display victory
    mov ax, 0x4c00
    int 0x21

lost:
    display defeat
    mov ax, 0x4c01
    int 0x21

intro:
    .ascii "BEACON RESCUE\r\n\r\n"
    .ascii "Your ship can send one rescue signal before the battery dies.\r\n"
    .ascii "The beacon log says EAST. Which receiver do you try?\r\n"
    .ascii "1 West   2 East\r\n$"
relay:
    .ascii "\r\nEast responds. The relay manual says to use the lower frequency.\r\n"
    .ascii "1 Low   2 High\r\n$"
launch:
    .ascii "\r\nThe signal is clear. Rescue asks you to confirm channel two.\r\n"
    .ascii "1 Channel one   2 Channel two\r\n$"
victory:
    .ascii "\r\nRescue received your signal. You win!\r\n$"
defeat:
    .ascii "\r\nThe battery ran out before rescue got your signal.\r\n$"
