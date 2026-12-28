ENTRY(_start)

SECTIONS
{
    . = 0x10000;

    .text : ALIGN(4096)
    {
        *(.text.start)
        *(.text*)
    }

    .rodata : ALIGN(4096)
    {
        *(.rodata*)
    }

    .data : ALIGN(4096)
    {
        *(.data*)
    }

    .bss : ALIGN(4096)
    {
        __bss_start = .;
        *(.bss*)
        *(COMMON)
        __bss_end = .;
    }

    __kernel_end = .;

    /*
     * The BIOS bootloader places the stack at 0x90000.
     * Reserve 0x80000-0x90000 for stack growth and keep the
     * loaded kernel plus BSS below that region.
     */
    ASSERT(__kernel_end <= 0x80000,
           "Kernel image/BSS overlaps the reserved BIOS stack region")
}
