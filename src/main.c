/**************************************************************************//**
 * @file    main.c
 * @brief   LED Blink + UART0 Example for NUC029LAN using Nuvoton BSP StdDriver
 *
 * Target : NUC029LAN (Cortex-M0)
 * Board  : Custom board with NUC029LAN
 * LED    : P2.7 (active LOW)
 * UART0  : P0.2 = TXD0, P0.3 = RXD0 — 115200 8N1 (see UART_BAUD_RATE below)
 * Clock  : HIRC 22.1184 MHz (internal oscillator, no crystal required)
 *
 * Build  : arm-none-eabi-gcc with BSP StdDriver + CMSIS headers
 *****************************************************************************/

#include "NUC029xAN.h"   /* Device header — pulls in CMSIS core_cm0.h     */
#include "sys.h"          /* SYS_UnlockReg / SYS_LockReg, pin MFP defines  */
#include "clk.h"          /* CLK_SetHCLK, CLK_EnableModuleClock, etc.       */
#include "gpio.h"         /* GPIO_SetMode, GPIO_TOGGLE, bit-band macros     */
#include "uart.h"         /* UART_Open, UART_Write                          */

/*---------------------------------------------------------------------------
 *  LED pin definition
 *  Custom board: LED on P2.7 (active LOW)
 *---------------------------------------------------------------------------*/
#define LED_INIT()       GPIO_SetMode(P2, BIT7, GPIO_PMD_OUTPUT)
#define LED_ON()         (P27 = 0)   /* drive LOW  → LED ON  */
#define LED_OFF()        (P27 = 1)   /* drive HIGH → LED OFF */

/*---------------------------------------------------------------------------
 *  UART configuration
 *  Change UART_BAUD_RATE to reconfigure — e.g. 9600, 57600, 115200, 230400
 *---------------------------------------------------------------------------*/
#define UART_BAUD_RATE   115200UL

/*---------------------------------------------------------------------------
 *  Delay wrapper  (uses BSP SysTick delay — accurate, uses CyclesPerUs)
 *  CLK_SysTickDelay max ≈ 335 ms at 22 MHz; loop for longer delays.
 *---------------------------------------------------------------------------*/
static void delay_ms(uint32_t ms)
{
    while (ms--)
    {
        CLK_SysTickDelay(1000);   /* 1000 µs = 1 ms */
    }
}

/*---------------------------------------------------------------------------
 *  uart_puts — transmit a null-terminated string over UART0
 *  Polls TX FIFO full flag; no interrupt / DMA needed for simple logging.
 *---------------------------------------------------------------------------*/
static void uart_puts(const char *s)
{
    while (*s)
    {
        while (UART_IS_TX_FULL(UART0));        /* wait if TX FIFO full   */
        UART0->DATA = (uint8_t)(*s++);         /* write one byte         */
    }
}

/*---------------------------------------------------------------------------
 *  SYS_Init — configure clocks and peripheral pin muxing
 *---------------------------------------------------------------------------*/
static void SYS_Init(void)
{
    /*--- Unlock protected registers ----------------------------------------*/
    SYS_UnlockReg();

    /*--- Enable HIRC (22.1184 MHz internal oscillator) ---------------------*/
    CLK_EnableXtalRC(CLK_PWRCON_OSC22M_EN_Msk);
    CLK_WaitClockReady(CLK_CLKSTATUS_OSC22M_STB_Msk);

    /*--- HCLK = HIRC / 1 → CPU = 22.1184 MHz ------------------------------*/
    CLK_SetHCLK(CLK_CLKSEL0_HCLK_S_HIRC, CLK_CLKDIV_HCLK(1));
    SystemCoreClockUpdate();

    /*--- Enable UART0 clock, source = HIRC, divider = 1 -------------------*/
    CLK_EnableModuleClock(UART0_MODULE);
    CLK_SetModuleClock(UART0_MODULE, CLK_CLKSEL1_UART_S_HIRC, CLK_CLKDIV_UART(1));

    /*--- Pin mux: P0.2 = TXD0, P0.3 = RXD0 --------------------------------*/
    SYS->P0_MFP = (SYS->P0_MFP & ~(SYS_MFP_P02_Msk | SYS_MFP_P03_Msk))
                | SYS_MFP_P02_TXD0
                | SYS_MFP_P03_RXD0;

    /*--- Lock protected registers back -------------------------------------*/
    SYS_LockReg();
}

/*---------------------------------------------------------------------------
 *  main
 *---------------------------------------------------------------------------*/
int main(void)
{
    /* 1. System / clock / pin-mux init */
    SYS_Init();

    /* 2. Init UART0: 115200 8N1 (baud set via UART_BAUD_RATE above) */
    UART_Open(UART0, UART_BAUD_RATE);

    /* 3. Configure P2.7 as push-pull output, start with LED off */
    LED_INIT();
    LED_OFF();

    uart_puts("\r\nNUC029LAN Blinky ready — UART0 115200 8N1\r\n");

    /* 4. Blink loop — 500 ms ON / 500 ms OFF */
    while (1)
    {
        LED_ON();
        uart_puts("LED ON\r\n");
        delay_ms(500);

        LED_OFF();
        uart_puts("LED OFF\r\n");
        delay_ms(500);
    }

    /* Never reached */
    return 0;
}
