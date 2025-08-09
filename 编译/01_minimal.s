    .text
    .globl main
    
main:
    addi sp, sp, -4
    sw x1, 0(sp)
    addi sp, sp, -4
    sw x8, 0(sp)
    mv s0, sp
    li x5, 0
    mv a0, x5
    mv sp, s0
    lw x8, 0(sp)
    addi sp, sp, 4
    lw x1, 0(sp)
    addi sp, sp, 4
    ret
    mv sp, s0
    lw x8, 0(sp)
    addi sp, sp, 4
    lw x1, 0(sp)
    addi sp, sp, 4
    ret
    
