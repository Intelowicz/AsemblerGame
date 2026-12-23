.intel_syntax noprefix
.global _start

.section .rodata
intro: .ascii "=== ZGADNIJ LICZBE ===\nMysle o liczbie od 1 do 100.\n"
intro_len = . - intro
prompt: .ascii "Twoj strzal: "
prompt_len = . - prompt
low: .ascii "Za malo!\n"
low_len = . - low
high: .ascii "Za duzo!\n"
high_len = . - high
win1: .ascii "Brawo! Trafiles za "
win1_len = . - win1
win2: .ascii " probami.\n"
win2_len = . - win2

.section .bss
.lcomm input, 64
.lcomm out, 32

.section .text
_start:
    lea rsi, intro
    mov edx, intro_len
    call print

    # Prosty generator: niski bit licznika TSC, zredukowany do 1..100.
    rdtsc
    xor eax, edx
    xor edx, edx
    mov ecx, 100
    div ecx
    inc edx
    mov r12d, edx                 # ukryta liczba
    xor r13d, r13d                # liczba prob

guess:
    lea rsi, prompt
    mov edx, prompt_len
    call print
    call read_number
    cmp eax, -1
    je exit
    test eax, eax
    jz guess
    inc r13d
    cmp eax, r12d
    je won
    jb too_low
    lea rsi, high
    mov edx, high_len
    call print
    jmp guess
too_low:
    lea rsi, low
    mov edx, low_len
    call print
    jmp guess

won:
    lea rsi, win1
    mov edx, win1_len
    call print
    mov eax, r13d
    lea rdi, out
    call utoa
    mov rsi, rdi
    mov edx, eax
    call print
    lea rsi, win2
    mov edx, win2_len
    call print
    mov eax, 60
    xor edi, edi
    syscall

exit:
    mov eax, 60
    xor edi, edi
    syscall

# write(1, rsi, rdx), zachowuje rsi/rdx wystarczajaco dla wywolan w tej grze
print:
    mov eax, 1
    mov edi, 1
    syscall
    ret

# Czyta linie ze stdin i zwraca dodatnia liczbe w eax.
read_number:
    mov eax, 0
    mov edi, 0
    lea rsi, input
    mov edx, 64
    syscall
    test eax, eax
    jle no_input
    mov r8d, eax
    xor eax, eax
    xor ecx, ecx
parse:
    movzx edx, byte ptr [rsi+rcx]
    cmp dl, '0'
    jb parsed
    cmp dl, '9'
    ja parsed
    imul eax, eax, 10
    sub edx, '0'
    add eax, edx
    inc ecx
    cmp ecx, r8d
    jb parse
parsed:
    ret
no_input:
    mov eax, -1
    ret

# utoa: eax=liczba, rdi=buf; zwraca dlugosc w eax, bufor od rdi
utoa:
    mov r8, rdi
    lea r9, [rdi+31]
    mov byte ptr [r9], 10
    mov ecx, 10
digits:
    xor edx, edx
    div ecx
    add dl, '0'
    dec r9
    mov [r9], dl
    test eax, eax
    jnz digits
    mov rsi, r9
    lea rax, [r8+31]
    sub rax, r9
    ret
