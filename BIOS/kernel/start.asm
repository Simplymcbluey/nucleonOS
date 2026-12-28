bits 32
section .text.start
global _start
extern kernelMain
extern __bss_start
extern __bss_end

_start:
    ; The BIOS loader has already established the protected-mode stack.
    ; Clear BSS before any C++ globals (including the VGA ring buffer) are used.
    cld
    mov edi, __bss_start
    mov ecx, __bss_end
    sub ecx, edi
    xor eax, eax
    rep stosb

    call kernelMain

.hang:
    hlt
    jmp .hang
