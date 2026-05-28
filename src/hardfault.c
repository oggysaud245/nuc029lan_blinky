/**************************************************************************//**
 * @file    hardfault.c
 * @brief   ProcessHardFault stub required by startup_NUC029xAN.S
 *
 * The BSP startup file's HardFault_Handler calls ProcessHardFault(LR, MSP, PSP).
 * When not using a Nuvoton debug monitor / ICE, we provide a minimal stub that
 * simply loops forever so you can catch hard-faults in the debugger.
 *****************************************************************************/

#include <stdint.h>

/**
 * @brief  Called by HardFault_Handler in startup_NUC029xAN.S with fault context.
 * @param  lr      Link register value at the time of fault
 * @param  msp     Main stack pointer
 * @param  psp     Process stack pointer
 * @return LR value to branch back to (return to caller of SH_DoCommand)
 */
uint32_t ProcessHardFault(uint32_t lr, uint32_t msp, uint32_t psp)
{
    /* Suppress unused-parameter warnings */
    (void)lr;
    (void)msp;
    (void)psp;

    /* Spin here — attach a debugger to inspect registers */
    while (1)
    {
        __asm volatile ("nop");
    }

    return lr;   /* unreachable, but satisfies return type */
}
