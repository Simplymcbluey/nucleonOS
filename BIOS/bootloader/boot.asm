org 0x7C00
bits 16

%include "config.inc"

; BIOS EDD transfers must not exceed 127 sectors per request. The stage2
; destination is 0x0000:0x8000, so it must also stay below the 64 KiB offset
; boundary. The kernel destination is 0x1000:0x0000.
%if STAGE2_SECTORS > 64
    %error "Stage2 is too large for its single BIOS EDD transfer"
%endif

%if KERNEL_SECTORS > 127
    %error "Kernel is too large for its single BIOS EDD transfer"
%endif

start:
    cli

    ; Establish a known real-mode stack before CALL or BIOS INT instructions.
    ; It grows down from 0x7C00, below the boot sector and away from stage2.
    xor ax, ax
    mov ss, ax
    mov sp, 0x7C00
    mov ds, ax
    mov es, ax
    cld

    mov [bootDrive], dl

    ; BIOS disk services may rely on hardware interrupts.
    sti
    call loadStage2
    call loadKernel

    ; Do not allow an interrupt during the protected-mode transition.
    cli
    lgdt [gdtDescriptor]

    mov eax, cr0
    or eax, 1
    mov cr0, eax

    o32 jmp 0x08:protected_mode

bits 32

protected_mode:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov esp, 0x90000

    mov edi, 0xB8000
    mov ecx, 2000

clearScreen:
    mov word [edi], 0x0020
    add edi, 2
    loop clearScreen

stage2:
    jmp 0x8000

bits 16

gdStart:
    dq 0
    dq 0x00CF9A000000FFFF
    dq 0x00CF92000000FFFF

gdt_end:

gdtDescriptor:
    dw gdt_end - gdStart - 1
    dd gdStart

loadStage2:
    mov si, dap
    mov ah, 0x42
    mov dl, [bootDrive]
    int 0x13
    jc diskError
    ret

loadKernel:
    mov si, kernelDap
    mov ah, 0x42
    mov dl, [bootDrive]
    int 0x13
    jc diskError
    ret

diskError:
    cli
.halt:
    hlt
    jmp .halt

; EDD disk address packets must be 4-byte aligned.
align 4, db 0
dap:
    db 0x10
    db 0
    dw STAGE2_SECTORS
    dw 0x8000
    dw 0x0000
    dq 1

align 4, db 0
kernelDap:
    db 0x10
    db 0
    dw KERNEL_SECTORS
    dw 0x0000
    dw 0x1000
    dq KERNEL_LBA

bootDrive:
    db 0

times 510-($-$$) db 0
dw 0xAA55
