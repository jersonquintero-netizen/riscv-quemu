CROSS := riscv64-unknown-elf
CC := $(CROSS)-gcc
AS := $(CROSS)-gcc
LD := $(CROSS)-gcc
OBJCOPY := $(CROSS)-objcopy
OBJDUMP := $(CROSS)-objdump
GDB := gdb-multiarch

ARCH := -march=rv32im_zicsr -mabi=ilp32
CFLAGS := -Wall -Wextra -ffreestanding -nostdlib -nostartfiles $(ARCH) -I./inc
LDFLAGS := -T riscv32_virt.ld -nostdlib -nostartfiles $(ARCH) -Wl,--gc-sections

SRCS_C := src/main.c src/soc_uart.c src/soc_emu_gpio.c
SRCS_S := Start.S
SRCS := $(SRCS_C) $(SRCS_S)

BUILD := build
ELF := $(BUILD)/mini_riscv.elf
BIN := $(BUILD)/mini_riscv.bin

QEMU := qemu-system-riscv32
QEMU_OPTS := -machine virt -nographic -bios none -kernel $(ELF)

.PHONY: all clean run debug dump

all: $(ELF) $(BIN)

$(BUILD):
	mkdir -p $(BUILD)

$(ELF): $(SRCS) | $(BUILD)
	$(CC) $(CFLAGS) $(SRCS) $(LDFLAGS) -o $(ELF)

$(BIN): $(ELF)
	$(OBJCOPY) -O binary $(ELF) $(BIN)

run: all
	$(QEMU) $(QEMU_OPTS)

debug: all
	$(QEMU) -S -gdb tcp::1234 $(QEMU_OPTS)

dump:
	$(OBJDUMP) -d $(ELF) | less

clean:
	rm -rf $(BUILD)
