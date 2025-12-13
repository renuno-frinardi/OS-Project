/* Declaring constants for multiboot header */
.set ALIGN,     1<<0                /* align loaded modules on page boundaries */
.set MEMINFO,   1<<1                /* provide memory map */
.set FLAGS,     ALIGN | MEMINFO     /* Multiboot 'flag' field */
.set MAGIC,     0x1BADB002          /* 'magic number' helps on bootloader finding the header */
.set CHECKSUM,  -(MAGIC + FLAGS)    /* checksum of above, to prove we are multiboot */

/* Declaring other constant */
.set STACK_SIZE, 16384              /* 16 KB stack */

/* Declaring a multiboot header that marks a program as a kernel */
.section .multiboot
.align 4
.long MAGIC
.long FLAGS
.long CHECKSUM

/* Setting up stack for the kernel */
.section .bss
.align 16
stack_bottom:
.skip STACK_SIZE
stack_top:

/* Defining entry point to the kernel */
.section .text
.global _start
.type _start, @function
_start:
    mov $stack_top, %esp
    call kernel_setup
    cli
1:  hlt
    jmp 1b

.size _start, . - _start