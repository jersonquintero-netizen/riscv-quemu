ENTRY(_start)

MEMORY
{
  RAM (rwx) : ORIGIN = 0x80000000, LENGTH = 128M
}

__stack_size = 16K;

SECTIONS
{
  .text : {
    KEEP(*(.init))
    (.text .text.)
    (.rodata .rodata.)
  } > RAM

  .data : {
    . = ALIGN(4);
    (.data .data.)
  } > RAM

  .bss (NOLOAD) : {
    . = ALIGN(4);
    __bss_start = .;
    (.bss .bss. COMMON)
    __bss_end = .;
  } > RAM

  .stack (NOLOAD) : {
    . = ALIGN(16);
    __stack_bottom = .;
    . = . + __stack_size;
    __stack_top = .;
  } > RAM
}
