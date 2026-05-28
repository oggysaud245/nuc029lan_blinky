/**
 * @file    startup_NUC029LAN.s
 * @brief   Cortex-M0 startup assembly for NUC029LAN
 *          - Defines vector table at 0x00000000
 *          - Initialises .data from Flash to RAM
 *          - Zeros .bss
 *          - Calls SystemInit (weak no-op if not provided)
 *          - Calls main()
 */

    .syntax unified
    .cpu cortex-m0
    .thumb

/* =========================================================
 *  Stack pointer initial value — provided by linker script
 * ========================================================= */
    .word   _estack

/* =========================================================
 *  Vector Table  (Cortex-M0 has 16 + 32 external IRQs)
 * ========================================================= */
    .section .isr_vector,"a",%progbits
    .type   g_pfnVectors, %object
    .size   g_pfnVectors, .-g_pfnVectors

g_pfnVectors:
    /* Cortex-M system exceptions */
    .word   _estack                  /* 0: Top of Stack                  */
    .word   Reset_Handler            /* 1: Reset                         */
    .word   NMI_Handler              /* 2: Non-Maskable Interrupt        */
    .word   HardFault_Handler        /* 3: Hard Fault                    */
    .word   0                        /* 4: Reserved                      */
    .word   0                        /* 5: Reserved                      */
    .word   0                        /* 6: Reserved                      */
    .word   0                        /* 7: Reserved                      */
    .word   0                        /* 8: Reserved                      */
    .word   0                        /* 9: Reserved                      */
    .word   0                        /* 10: Reserved                     */
    .word   SVC_Handler              /* 11: SVCall                       */
    .word   0                        /* 12: Reserved                     */
    .word   0                        /* 13: Reserved                     */
    .word   PendSV_Handler           /* 14: PendSV                       */
    .word   SysTick_Handler          /* 15: SysTick                      */

    /* NUC029LAN External Interrupts (IRQ 0–31) */
    .word   BOD_IRQHandler           /* 0:  BOD                          */
    .word   WDT_IRQHandler           /* 1:  WDT                          */
    .word   EINT0_IRQHandler         /* 2:  External Int 0               */
    .word   EINT1_IRQHandler         /* 3:  External Int 1               */
    .word   GPAB_IRQHandler          /* 4:  GPIO Port A/B                */
    .word   0                        /* 5:  Reserved                     */
    .word   0                        /* 6:  Reserved                     */
    .word   0                        /* 7:  Reserved                     */
    .word   TMR0_IRQHandler          /* 8:  Timer 0                      */
    .word   TMR1_IRQHandler          /* 9:  Timer 1                      */
    .word   0                        /* 10: Reserved                     */
    .word   0                        /* 11: Reserved                     */
    .word   UART0_IRQHandler         /* 12: UART 0                       */
    .word   UART1_IRQHandler         /* 13: UART 1                       */
    .word   SPI0_IRQHandler          /* 14: SPI 0                        */
    .word   0                        /* 15: Reserved                     */
    .word   0                        /* 16: Reserved                     */
    .word   0                        /* 17: Reserved                     */
    .word   I2C0_IRQHandler          /* 18: I2C 0                        */
    .word   I2C1_IRQHandler          /* 19: I2C 1                        */
    .word   0                        /* 20: Reserved                     */
    .word   0                        /* 21: Reserved                     */
    .word   0                        /* 22: Reserved                     */
    .word   0                        /* 23: Reserved                     */
    .word   0                        /* 24: Reserved                     */
    .word   ACMP_IRQHandler          /* 25: Analog Comparator            */
    .word   0                        /* 26: Reserved                     */
    .word   PWRWU_IRQHandler         /* 27: Power-down wake-up           */
    .word   ADC_IRQHandler           /* 28: ADC                          */
    .word   0                        /* 29: Reserved                     */
    .word   0                        /* 30: Reserved                     */
    .word   0                        /* 31: Reserved                     */

/* =========================================================
 *  Reset Handler
 * ========================================================= */
    .text
    .thumb_func
    .type   Reset_Handler, %function
    .global Reset_Handler
Reset_Handler:
    /* Copy .data from Flash (LMA) to RAM (VMA) */
    ldr     r0, =_sdata        /* destination start */
    ldr     r1, =_edata        /* destination end   */
    ldr     r2, =_sidata       /* source (in Flash) */
    movs    r3, #0
    b       copy_data_loop

copy_data:
    ldr     r4, [r2, r3]
    str     r4, [r0, r3]
    adds    r3, r3, #4

copy_data_loop:
    adds    r4, r0, r3
    cmp     r4, r1
    bcc     copy_data

    /* Zero-fill .bss */
    ldr     r2, =_sbss
    ldr     r4, =_ebss
    movs    r3, #0
    b       zero_bss_loop

zero_bss:
    str     r3, [r2]
    adds    r2, r2, #4

zero_bss_loop:
    cmp     r2, r4
    bcc     zero_bss

    /* Optional SystemInit (weak no-op defined below) */
    bl      SystemInit

    /* Jump to main */
    bl      main

    /* Infinite loop if main returns (should never happen) */
loop_forever:
    b       loop_forever

    .size   Reset_Handler, .-Reset_Handler

/* =========================================================
 *  Default (weak) handlers — can be overridden in C
 * ========================================================= */
    .macro  def_handler name
    .weak   \name
    .thumb_func
    .type   \name, %function
\name:
    b       .
    .endm

    def_handler NMI_Handler
    def_handler HardFault_Handler
    def_handler SVC_Handler
    def_handler PendSV_Handler
    def_handler SysTick_Handler
    def_handler SystemInit

    def_handler BOD_IRQHandler
    def_handler WDT_IRQHandler
    def_handler EINT0_IRQHandler
    def_handler EINT1_IRQHandler
    def_handler GPAB_IRQHandler
    def_handler TMR0_IRQHandler
    def_handler TMR1_IRQHandler
    def_handler UART0_IRQHandler
    def_handler UART1_IRQHandler
    def_handler SPI0_IRQHandler
    def_handler I2C0_IRQHandler
    def_handler I2C1_IRQHandler
    def_handler ACMP_IRQHandler
    def_handler PWRWU_IRQHandler
    def_handler ADC_IRQHandler
