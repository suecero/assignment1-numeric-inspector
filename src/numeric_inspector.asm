section .data ;initialized data
byte_value db 0x2A;1 byte variable
word_value dw 0x1234;2 byte variable
dword_value dd 0x12345678;4 byte varibale
qword_value dq 0x1122334455667788;8 byte varibale
first_number dq 125;first number for arithmetic
second_number dq 8;second number for arithmetic
signed_number dq -37;negative number for arithmetic
MULTIPLIER equ 3;assembly-time constant

section .bss
byte_memory resb 1;reserve 1 byte for byte_value
word_memory resw 1;reserve 2 byte for word_value
doubleword_memory resd 1;reserve 4 byte for dword_value
quadword_memory resq 1;reserve 8 byte for qword_value
;--------------------------
add_result resq 1; 8 bytes for addition result
sub_result resq 1; 8 bytes for substriction result
imul_result resq 1; 8 bytes for multipilcation result
div_quot_result resq 1; 8 bytes for divbision quotient result
div_rem_result resq 1; 8 bytes for division remainder result
signed_result resq 1; 8 bytes for signed addition result

section .text ;main code section
global main;make main visible
main:
    mov rbp, rsp; for correct debugging
    movzx rax, byte [byte_value];load 1 byte into rax, fill upper bits with zeros
    movzx rbx, word [word_value];load 2 byte into rbx, fill upper bits with zeros

    mov ecx, [dword_value];load 4 byte into ecx, upper bits of rcx become zero

    mov rdx, [qword_value];load all 8 bytes into rdx
    mov rsi, [first_number]; load 125 into rsi
    mov rdi, [second_number]; load 8 into rdi

    ;------------------------------------

    mov [byte_memory], al;store low 8 bits of rax in memory
    mov [word_memory], bx;store low 16 bits of rbx in memory
    mov [doubleword_memory], ecx ; store low 32 bits of rcx in memory
    mov [quadword_memory], rdx;store all 64 bits rdx in memory
    
    ;-------------------------
    mov rax, [first_number]; rax=125
    add rax, [second_number];rax = 125+8=133
    mov [add_result], rax;store result in add_result
    ;-------------------------
    mov rbx, [first_number];rbx = 125
    sub rbx, [second_number];rbx = 125 - 8=117
    mov [sub_result], rbx;store result in sub_result
    ;-------------------------
    mov rcx, [first_number];rcx = 125
    imul rcx, [second_number];rcx =125*8= 1000
    mov [imul_result], rcx;store result in imul_result
    ;-------------------------
    mov rax, [first_number];rax =125
    xor rdx, rdx;rdx=0 (high 64 bits of the dividend)
    mov rbx, [second_number]; rbx = 8
    div rbx; 125/8 => rax = 15(quot), rdx=5(rem)
    mov [div_quot_result], rax ;store quotient in memory
    mov [div_rem_result], rdx;store remainder in memory
    ;-------------------------
    mov rsi, [signed_number];rsi = -37
    add rsi, [second_number];rsi = -37+8=-29
    mov [signed_result], rsi;store -29 in signed_result
    ;-------------------------
    
    xor rax, rax;rax=0,return code for succes
    ret;return from main, end of program