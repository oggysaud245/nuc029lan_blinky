/**
 * Linker script for NUC029LAN
 *
 * Flash:  64 KB  @ 0x00000000
 * RAM:     4 KB  @ 0x20000000   (NUC029LAN has 4 KB SRAM)
 *
 * Note: Some NUC029xAN variants have 8 KB RAM — check your part marking.
 *       NUC029LAN = 64K Flash / 4K RAM.
 *       If yours is NUC029LG (8K RAM), change RAM LENGTH to 8K below.
 */

MEMORY
{
    FLASH (rx)  : ORIGIN = 0x00000000, LENGTH = 64K
    RAM   (rwx) : ORIGIN = 0x20000000, LENGTH = 4K
}

/* Top of stack = end of RAM */
_estack = ORIGIN(RAM) + LENGTH(RAM);

SECTIONS
{
    /* ---- Vector table + code ---- */
    .text :
    {
        KEEP(*(.isr_vector))     /* vector table MUST be first */
        *(.text)
        *(.text*)
        *(.rodata)
        *(.rodata*)
        KEEP(*(.init))
        KEEP(*(.fini))

        /* ARM-specific unwinding tables (needed by GCC runtime) */
        . = ALIGN(4);
        KEEP(*(.eh_frame*))
    } > FLASH

    /* ARM to Thumb veneer glue */
    .glue_7   : { *(.glue_7)   } > FLASH
    .glue_7t  : { *(.glue_7t)  } > FLASH

    /* ---- Initialised data load address marker ---- */
    _sidata = LOADADDR(.data);

    /* ---- .data: copied from Flash to RAM at startup ---- */
    .data :
    {
        . = ALIGN(4);
        _sdata = .;
        *(.data)
        *(.data*)
        . = ALIGN(4);
        _edata = .;
    } > RAM AT > FLASH

    /* ---- .bss: zero-filled at startup ---- */
    .bss :
    {
        . = ALIGN(4);
        _sbss = .;
        *(.bss)
        *(.bss*)
        *(COMMON)
        . = ALIGN(4);
        _ebss = .;
    } > RAM

    /* ---- Heap / stack space check ---- */
    ._user_heap_stack :
    {
        . = ALIGN(8);
        PROVIDE ( end = . );
        PROVIDE ( _end = . );
        . = . + 0x100;    /* minimum heap  256 B  */
        . = . + 0x200;    /* minimum stack 512 B  */
        . = ALIGN(8);
    } > RAM

    /* ---- Discard unused sections ---- */
    /DISCARD/ :
    {
        libc.a ( * )
        libm.a ( * )
        libgcc.a ( * )
    }

    .ARM.attributes 0 : { *(.ARM.attributes) }
}
