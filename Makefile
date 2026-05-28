##############################################################################
#  Makefile — NUC029LAN (Cortex-M0) with Nuvoton BSP StdDriver
#  Toolchain: arm-none-eabi-gcc
##############################################################################

# ── Project name ─────────────────────────────────────────────────────────────
TARGET := blinky

# ── Toolchain ─────────────────────────────────────────────────────────────────
PREFIX   := arm-none-eabi-
CC       := $(PREFIX)gcc
AS       := $(PREFIX)gcc -x assembler-with-cpp
OBJCOPY  := $(PREFIX)objcopy
OBJDUMP  := $(PREFIX)objdump
SIZE     := $(PREFIX)size

# ── Directories ───────────────────────────────────────────────────────────────
BUILD_DIR   := build

# ── Library root ──────────────────────────────────────────────────────────────
LIB_ROOT    := Library

CMSIS_INC   := $(LIB_ROOT)/CMSIS/Include
DEVICE_INC  := $(LIB_ROOT)/Device/Nuvoton/NUC029xAN/Include
DEVICE_SRC  := $(LIB_ROOT)/Device/Nuvoton/NUC029xAN/Source
STDDRV_INC  := $(LIB_ROOT)/StdDriver/inc
STDDRV_SRC  := $(LIB_ROOT)/StdDriver/src
GCC_SRC     := $(DEVICE_SRC)/GCC

# ── BSP startup & linker script (use official BSP GCC versions) ───────────────
ASM_SOURCES := $(GCC_SRC)/startup_NUC029xAN.S

LDSCRIPT    := $(GCC_SRC)/gcc_arm.ld

# ── C sources ─────────────────────────────────────────────────────────────────
#   Application
C_SOURCES   := src/main.c        \
               src/hardfault.c

#   BSP device
C_SOURCES   += $(DEVICE_SRC)/system_NUC029xAN.c

#   BSP StdDrivers — include all; linker --gc-sections will drop unused ones
C_SOURCES   += $(STDDRV_SRC)/sys.c    \
               $(STDDRV_SRC)/clk.c    \
               $(STDDRV_SRC)/gpio.c   \
               $(STDDRV_SRC)/uart.c   \
               $(STDDRV_SRC)/timer.c  \
               $(STDDRV_SRC)/i2c.c    \
               $(STDDRV_SRC)/spi.c    \
               $(STDDRV_SRC)/adc.c    \
               $(STDDRV_SRC)/pwm.c    \
               $(STDDRV_SRC)/wdt.c    \
               $(STDDRV_SRC)/wwdt.c   \
               $(STDDRV_SRC)/acmp.c   \
               $(STDDRV_SRC)/fmc.c    \
               $(STDDRV_SRC)/ebi.c

#   Newlib syscalls stub (needed because BSP startup calls _start)
C_SOURCES   += $(GCC_SRC)/_syscalls.c

# ── Include paths ─────────────────────────────────────────────────────────────
C_INCLUDES  := \
    -I$(CMSIS_INC)   \
    -Isrc            \
    -I$(DEVICE_INC)  \
    -I$(STDDRV_INC)

# ── CPU flags ─────────────────────────────────────────────────────────────────
CPU_FLAGS := -mcpu=cortex-m0 -mthumb -mfloat-abi=soft

# ── Compiler flags ────────────────────────────────────────────────────────────
CFLAGS := $(CPU_FLAGS)          \
          $(C_INCLUDES)         \
          -O0 -g3               \
          -Wall -Wextra         \
          -ffunction-sections   \
          -fdata-sections       \
          -fno-common           \
          -std=c11              \
          -D__STARTUP_CLEAR_BSS \
          -DUSE_ASSERT=0

# ── Assembler flags ───────────────────────────────────────────────────────────
ASFLAGS := $(CPU_FLAGS) \
           $(C_INCLUDES) \
           -g3 \
           -D__STARTUP_CLEAR_BSS

# ── Linker flags ──────────────────────────────────────────────────────────────
LDFLAGS := $(CPU_FLAGS)                         \
            -T$(LDSCRIPT)                        \
            -Wl,-Map=$(BUILD_DIR)/$(TARGET).map  \
            -Wl,--gc-sections                    \
            -Wl,--print-memory-usage             \
            -specs=nosys.specs                   \
            -lc -lgcc -lnosys

# ── Object file list ──────────────────────────────────────────────────────────
OBJECTS  := $(addprefix $(BUILD_DIR)/,$(notdir $(C_SOURCES:.c=.o)))
OBJECTS  += $(addprefix $(BUILD_DIR)/,$(notdir $(ASM_SOURCES:.S=.o)))

# Needed so make can find sources in subdirectories
vpath %.c  src                \
           $(DEVICE_SRC)      \
           $(STDDRV_SRC)      \
           $(GCC_SRC)
vpath %.S  $(GCC_SRC)

# ── Default target ────────────────────────────────────────────────────────────
.PHONY: all
all: $(BUILD_DIR)/$(TARGET).elf    \
     $(BUILD_DIR)/$(TARGET).bin    \
     $(BUILD_DIR)/$(TARGET).hex
	@echo ""
	@echo "========================================="
	@echo "  Build complete!"
	@echo "  ELF : $(BUILD_DIR)/$(TARGET).elf"
	@echo "  BIN : $(BUILD_DIR)/$(TARGET).bin"
	@echo "  HEX : $(BUILD_DIR)/$(TARGET).hex"
	@echo "========================================="
	$(SIZE) $(BUILD_DIR)/$(TARGET).elf

# ── Link ──────────────────────────────────────────────────────────────────────
$(BUILD_DIR)/$(TARGET).elf: $(OBJECTS) | $(BUILD_DIR)
	$(CC) $(OBJECTS) $(LDFLAGS) -o $@

# ── Binary output ─────────────────────────────────────────────────────────────
$(BUILD_DIR)/$(TARGET).bin: $(BUILD_DIR)/$(TARGET).elf
	$(OBJCOPY) -O binary $< $@

# ── Intel HEX output ──────────────────────────────────────────────────────────
$(BUILD_DIR)/$(TARGET).hex: $(BUILD_DIR)/$(TARGET).elf
	$(OBJCOPY) -O ihex $< $@

# ── Compile C ─────────────────────────────────────────────────────────────────
$(BUILD_DIR)/%.o: %.c | $(BUILD_DIR)
	@echo "  CC  $<"
	$(CC) $(CFLAGS) -c $< -o $@

# ── Assemble startup ──────────────────────────────────────────────────────────
$(BUILD_DIR)/%.o: %.S | $(BUILD_DIR)
	@echo "  AS  $<"
	$(AS) $(ASFLAGS) -c $< -o $@

# ── Create build dir ──────────────────────────────────────────────────────────
$(BUILD_DIR):
	mkdir -p $@

# ── Disassembly ───────────────────────────────────────────────────────────────
.PHONY: disasm
disasm: $(BUILD_DIR)/$(TARGET).elf
	$(OBJDUMP) -d -S $< > $(BUILD_DIR)/$(TARGET).lss
	@echo "Disassembly → $(BUILD_DIR)/$(TARGET).lss"

# ── Clean ─────────────────────────────────────────────────────────────────────
.PHONY: clean
clean:
	rm -rf $(BUILD_DIR)
	@echo "Cleaned."

# ── Size report ───────────────────────────────────────────────────────────────
.PHONY: size
size: $(BUILD_DIR)/$(TARGET).elf
	$(SIZE) --format=Berkeley $<

# ── Flash via Nuvoton Nu-Link (OpenOCD) ───────────────────────────────────────
#    Requires: Nuvoton OpenOCD (see README below) + udev rules installed
OPENOCD     ?= openocd
OPENOCD_DIR ?= openocd

.PHONY: flash
flash: $(BUILD_DIR)/$(TARGET).bin
	$(OPENOCD) \
	  -f $(OPENOCD_DIR)/nulink.cfg \
	  -f $(OPENOCD_DIR)/nuc029lan.cfg \
	  -c "program $(BUILD_DIR)/$(TARGET).bin verify reset exit 0x00000000"

# ── Install udev rules (run once, needs sudo) ─────────────────────────────────
.PHONY: install-udev
install-udev:
	sudo cp $(OPENOCD_DIR)/99-nulink.rules /etc/udev/rules.d/
	sudo udevadm control --reload-rules
	sudo udevadm trigger
	sudo usermod -aG plugdev $$USER
	@echo "Done. Log out and back in for group change to take effect."

# ── Help ──────────────────────────────────────────────────────────────────────
.PHONY: help
help:
	@echo "Targets:"
	@echo "  all     Build ELF + BIN + HEX (default)"
	@echo "  clean   Remove build artifacts"
	@echo "  disasm  Generate disassembly listing"
	@echo "  size    Print firmware memory usage"
	@echo "  flash   Flash via OpenOCD (CMSIS-DAP probe)"
