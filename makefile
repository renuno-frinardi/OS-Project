# Setting up compiler and linker
CC = i686-elf-gcc
AS = i686-elf-as
QEMU = qemu-system-i386

# Setting up flags
CFLAGS_CC = -std=gnu99 -ffreestanding -Og -Wall -Wextra -g
CFLAGS_LD = -ffreestanding -O2 -nostdlib -lgcc

# Setting up path
SOURCE_DIR = src
OUTPUT_DIR = bin
BIN_NAME = os-proj.bin
ISO_NAME = os-proj.iso

# Make file command
debug-bin: kernel
	@echo Starting OS - DEBUG MODE
	@-pkill -9 -f "qemu-system-i386.*-s -S" 2>/dev/null || true
	$(QEMU) -kernel $(OUTPUT_DIR)/$(BIN_NAME) -s -S

debug-iso: iso
	@echo Starting OS - DEBUG MODE with ISO
	@-pkill -9 -f "qemu-system-i386.*-s -S" 2>/dev/null || true
	$(QEMU) -cdrom $(OUTPUT_DIR)/$(ISO_NAME) -s -S

run-bin: kernel
	@echo Starting OS - with BIN
	$(QEMU) -kernel $(OUTPUT_DIR)/$(BIN_NAME)

run-iso: iso
	@echo Starting OS - with ISO
	$(QEMU) -cdrom $(OUTPUT_DIR)/$(ISO_NAME)

iso: kernel
	@echo Creating ISO
	mkdir -p $(OUTPUT_DIR)/isodir/boot/grub
	cp $(OUTPUT_DIR)/$(BIN_NAME) $(OUTPUT_DIR)/isodir/boot/$(BIN_NAME)
	cp $(SOURCE_DIR)/grub.cfg $(OUTPUT_DIR)/isodir/boot/grub/grub.cfg
	grub-mkrescue -o $(OUTPUT_DIR)/$(ISO_NAME) $(OUTPUT_DIR)/isodir

kernel:
	@echo Creating Kernel
	@echo Assembling boot...
	$(AS) $(SOURCE_DIR)/boot.s -o $(OUTPUT_DIR)/boot.o
	@echo Assembling kernel...
	$(CC) $(CFLAGS_CC) -c $(SOURCE_DIR)/kernel.c -o $(OUTPUT_DIR)/kernel.o
	$(CC) -T $(SOURCE_DIR)/linker.ld -o $(OUTPUT_DIR)/$(BIN_NAME) \
										$(OUTPUT_DIR)/boot.o \
										$(OUTPUT_DIR)/kernel.o $(CFLAGS_LD)

clean:
	@echo Cleaning bin...
	rm -rf $(OUTPUT_DIR)/*