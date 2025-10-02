.section .text.init
    .globl _start
    .globl _trap_vector

_start:
    // Limpia mstatus
    csrw mstatus, x0

    // Configura vector de excepciones
    la   t0, _trap_vector
    csrw mtvec, t0

    // Inicializa el stack
    la   sp, __stack_top

    // Limpia la sección .bss
    la   t0, __bss_start
    la   t1, __bss_end
    beq  t0, t1, 1f
0:
    sw   x0, 0(t0)
    addi t0, t0, 4
    blt  t0, t1, 0b
1:
    // Llama a main
    call main

2:  wfi
    j 2b

// Vector de trampa mínimo
_trap_vector:
    addi sp, sp, -32
    sw   ra,  0(sp)
    sw   t0,  4(sp)
    sw   t1,  8(sp)
    sw   t2, 12(sp)
    sw   a0, 16(sp)
    sw   a1, 20(sp)
    sw   a2, 24(sp)
    sw   a3, 28(sp)

    lw   ra,  0(sp)
    lw   t0,  4(sp)
    lw   t1,  8(sp)
    lw   t2, 12(sp)
    lw   a0, 16(sp)
    lw   a1, 20(sp)
    lw   a2, 24(sp)
    lw   a3, 28(sp)
    addi sp, sp, 32

3:  wfi
    j 3b
