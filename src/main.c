/**************************************************************************//**
 * @file    main.c
 * @brief   LED Blink Example for NUC029LAN using Nuvoton BSP StdDriver
 *
 * Target : NUC029LAN (Cortex-M0)
 * Board  : NuTiny-SDK-NUC029LAN
 * LED    : P3.6 (active LOW on NuTiny-SDK-NUC029LAN)
 * Clock  : HIRC 22.1184 MHz (internal oscillator, no crystal required)
 *
 * Build  : arm-none-eabi-gcc with BSP StdDriver + CMSIS headers
 *****************************************************************************/

#include "NUC029xAN.h"   /* Device header — pulls in CMSIS core_cm0.h     */
#include "sys.h"          /* SYS_UnlockReg / SYS_LockReg                   */
#include "clk.h"          /* CLK_SetHCLK, CLK_EnableXtalRC, CLK_SysTickDelay */
#include "gpio.h"         /* GPIO_SetMode, GPIO_TOGGLE, P36 bit-band macro  */

/*---------------------------------------------------------------------------
 *  LED pin definition
 *  NuTiny-SDK-NUC029LAN: LED1 = P3.6 (active LOW)
 *  BSP bit-band alias   : P36 (from gpio.h GPIO_PIN_ADDR(3, 6))
 *---------------------------------------------------------------------------*/
#define LED_INIT()       GPIO_SetMode(P2, BIT7, GPIO_PMD_OUTPUT)
#define LED_ON()         (P27 = 0)   /* drive LOW  → LED ON  */
#define LED_OFF()        (P27 = 1)   /* drive HIGH → LED OFF */
#define LED_TOGGLE()     GPIO_TOGGLE(P27)

/*---------------------------------------------------------------------------
 *  Delay wrapper  (uses BSP SysTick delay — accurate, uses CyclesPerUs)
 *  CLK_SysTickDelay max ≈ 335 ms at 22 MHz; use a loop for longer delays.
 *---------------------------------------------------------------------------*/
static void delay_ms(uint32_t ms)
{
    while (ms--)
    {
        CLK_SysTickDelay(1000);   /* 1000 µs = 1 ms */
    }
}

/*---------------------------------------------------------------------------
 *  SYS_Init — configure clocks
 *---------------------------------------------------------------------------*/
static void SYS_Init(void)
{
    /*--- Unlock protected registers (CLK / SYS writes need this) -----------*/
    SYS_UnlockReg();

    /*--- Enable HIRC (22.1184 MHz internal oscillator) ---------------------*/
    CLK_EnableXtalRC(CLK_PWRCON_OSC22M_EN_Msk);

    /*--- Wait for HIRC to stabilise ----------------------------------------*/
    CLK_WaitClockReady(CLK_CLKSTATUS_OSC22M_STB_Msk);

    /*--- Switch HCLK to HIRC, divider = 1 → CPU = 22.1184 MHz -------------*/
    CLK_SetHCLK(CLK_CLKSEL0_HCLK_S_HIRC, CLK_CLKDIV_HCLK(1));

    /*--- Update SystemCoreClock & CyclesPerUs so delay functions work ------*/
    SystemCoreClockUpdate();

    /*--- Lock protected registers back -------------------------------------*/
    SYS_LockReg();
}

/*---------------------------------------------------------------------------
 *  main
 *---------------------------------------------------------------------------*/
int main(void)
{
    /* 1. System / clock init */
    SYS_Init();

    /* 2. Configure P3.6 as push-pull output */
    LED_INIT();

    /* 3. Start with LED off */
    LED_OFF();

    /* 4. Blink loop — 500 ms ON / 500 ms OFF */
    while (1)
    {
        LED_ON();
        delay_ms(500);

        LED_OFF();
        delay_ms(500);
    }

    /* Never reached */
    return 0;
}
