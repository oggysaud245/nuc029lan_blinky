# NUC029LAN Blinky — Bare-Metal GCC Project

A minimal bare-metal LED blink example for the **Nuvoton NUC029LAN** (Cortex-M0)
built entirely with `arm-none-eabi-gcc` and the official Nuvoton BSP StdDriver.
No Keil, no IDE required — just `make`.

---

## Hardware

| Item | Detail |
|------|--------|
| MCU | Nuvoton NUC029LAN (Cortex-M0, 22.1184 MHz HIRC) |
| Board | Custom board with NUC029LAN |
| Debug probe | Nuvoton Nu-Link Pro (`VID:PID 0x0416:0x511c`) |
| LED pin | **P2.7** — active LOW |
| UART0 TX | **P0.2** (TXD0) |
| UART0 RX | **P0.3** (RXD0) |
| Flash | 64 KB APROM @ `0x00000000` |
| RAM | 4 KB @ `0x20000000` |

---

## Project Structure

```
project1_blinky/
├── src/
│   ├── main.c              # Application — LED blink at 1 Hz
│   └── hardfault.c         # HardFault handler stub
├── openocd/
│   ├── nulink.cfg          # OpenOCD interface — Nu-Link Pro (0x511c)
│   ├── nuc029lan.cfg       # OpenOCD target — NUC029LAN Cortex-M0
│   └── 99-nulink.rules     # udev rules for Nu-Link USB access
├── Library/                # Nuvoton BSP (CMSIS + StdDriver)
│   ├── CMSIS/
│   ├── Device/Nuvoton/NUC029xAN/
│   └── StdDriver/
├── .vscode/
│   └── launch.json         # VS Code Cortex-Debug launch configs
├── Makefile
├── build_openocd.sh        # One-time script to build Nuvoton OpenOCD
└── .gitignore
```

---

## Prerequisites

### 1 — ARM GCC Toolchain

```bash
sudo apt install gcc-arm-none-eabi binutils-arm-none-eabi
```

Verify:
```bash
arm-none-eabi-gcc --version
```

### 2 — Nuvoton OpenOCD (with Nu-Link support)

The standard `apt` OpenOCD does **not** include Nu-Link support.
Build the Nuvoton fork once with the provided script:

```bash
bash build_openocd.sh
```

This clones `openocd-nuvoton-src/`, builds with `--enable-nulink`, and installs
to `/usr/local`. Takes 2–5 minutes.

### 3 — udev Rules (run once)

```bash
make install-udev
```

Then **log out and back in** for the `plugdev` group change to take effect.
Without this, `make flash` will fail with a USB permission error unless run as root.

---

## Building

```bash
make          # → build/blinky.elf  build/blinky.bin  build/blinky.hex
make clean    # remove build/
make size     # print memory usage
make disasm   # generate build/blinky.lss disassembly
```

Example output:
```
   text    data     bss     dec     hex filename
   2564      24     748    3336     d08 build/blinky.elf
```

---

## Flashing

Connect the Nu-Link Pro, then:

```bash
make flash
```

OpenOCD will:
1. Connect via HLA/SWD to the NUC029LAN
2. Auto-erase the relevant APROM sectors
3. Write and verify `build/blinky.bin` at `0x00000000`
4. Reset the target

Expected output:
```
Info : Device Name: NUC029LAN
** Programming Finished **
** Verified OK **
** Resetting Target **
```

---

## Debugging in VS Code

### Requirements

Install the [Cortex-Debug](https://marketplace.visualstudio.com/items?itemName=marus25.cortex-debug)
VS Code extension.

### Launch Configurations (`.vscode/launch.json`)

| Config | Description |
|--------|-------------|
| **Debug NUC029LAN (Nu-Link / OpenOCD)** | Builds firmware, flashes, and starts a GDB debug session halted at `main` |
| **Flash Only (Nu-Link / OpenOCD)** | Builds and flashes without attaching the debugger |

Press **F5** (or select from the Run & Debug panel) to start.

---

## OpenOCD Config Notes

### `openocd/nulink.cfg`

Configures the Nu-Link Pro HLA interface. Uses `hla_vid_pid 0x0416 0x511c`
(PID for Nu-Link Pro in ICE mode). If your probe shows a different PID, check
with `lsusb | grep 0416` and update accordingly.

> **Note:** This OpenOCD build (`0.10.x`) only supports a single VID/PID pair
> on `hla_vid_pid`. The `adapter driver` syntax from OpenOCD ≥ 0.11 is **not**
> compatible.

### `openocd/nuc029lan.cfg`

Based on the canonical `numicroM0.cfg` from the NuEclipse IDE. Key points:

- Uses `swj_newdap` to handle HLA/JTAG/SWD dispatch automatically
- Flash banks auto-probe their size (size argument = 0)
- `cortex_m reset_config sysresetreq` is skipped for HLA adapters (unsupported)
- `hla_close` is called on GDB detach to cleanly release the Nu-Link

### NUC029LAN Flash Map

| Bank | Base Address | Description |
|------|-------------|-------------|
| `flash_aprom` | `0x00000000` | Main application flash (64 KB) |
| `flash_data` | `0x0001F000` | Data flash (4 KB) |
| `flash_ldrom` | `0x00100000` | Loader ROM (4 KB) |
| `flash_config` | `0x00300000` | Config registers |

---

## Firmware Overview (`src/main.c`)

- **Clock:** HIRC 22.1184 MHz internal oscillator (no external crystal needed)
- **LED:** P2.7, active LOW, toggled every 500 ms → 1 Hz blink
- **UART0:** P0.2 (TXD0) / P0.3 (RXD0), 115200 8N1 — prints `LED ON` / `LED OFF`
- **Delay:** `CLK_SysTickDelay()` from BSP StdDriver, 1 ms resolution

```c
// LED blinks forever at 1 Hz
while (1) {
    LED_ON();   delay_ms(500);
    LED_OFF();  delay_ms(500);
}
```

---

## Makefile Targets

| Target | Description |
|--------|-------------|
| `make` / `make all` | Build ELF + BIN + HEX |
| `make clean` | Remove `build/` directory |
| `make flash` | Flash via OpenOCD + Nu-Link Pro |
| `make size` | Print Berkeley-format size report |
| `make disasm` | Generate disassembly to `build/blinky.lss` |
| `make install-udev` | Install Nu-Link udev rules (needs sudo) |
| `make help` | Show all targets |

---

## Troubleshooting

### `Error: invalid command name "adapter"`
Your OpenOCD is ≥ 0.11 and the configs use 0.10.x syntax (or vice versa).
Check `openocd --version` and ensure you built from `openocd-nuvoton-src/`
using `build_openocd.sh`.

### `Error: Debug adapter doesn't support 'swd' transport`
The target config is using `transport select swd` instead of the HLA-compatible
`swj_newdap` pattern. Verify `nuc029lan.cfg` matches the version in this repo.

### `hla_vid_pid` warning / USB not found
Run `lsusb | grep 0416` with the probe connected and update `hla_vid_pid`
in `openocd/nulink.cfg` to match the reported PID.

### Permission denied on USB
Run `make install-udev`, then log out and back in. As a quick test:
```bash
sudo make flash
```
