section .data
    ; ==========================================================
    ; 1) Register Operations (Part A)
    ; ==========================================================
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    ; ==========================================================
    ; 2) Addressing Modes (Part B)
    ; ==========================================================
    numbers     dq 10, 20, 30, 40, 50

    ; ==========================================================
    ; 4) Bitwise Operations
    ; ==========================================================
    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    arr_direct      resq 1      ; 10
    arr_indirect    resq 1      ; 10
    arr_based       resq 1      ; 30
    arr_elem1       resq 1      ; 20
    arr_elem2       resq 1      ; 30
    arr_elem4       resq 1      ; 50

    res_and         resb 1      ; 0x0C
    res_or          resb 1      ; 0x3F
    res_xor         resb 1      ; 0x33
    res_not         resb 1      ; 0xC3

section .text
    global main

main:
    mov rbp, rsp; for correct debugging

    ; ==========================================================
    ; 1) Register Operations and Organization
    ; ==========================================================
    ; Part A, Task 1: Register Assignment
    mov rax, [value_a]          ; RAX = 100
    mov rbx, [value_b]          ; RBX = 250
    mov rcx, [value_c]          ; RCX = 500
    mov al,  [byte_data]        ; AL  = 0x3A (младший байт RAX)
    mov dx,  [word_data]        ; DX  = 0x1234 (младшее слово RDX)

    ; Part A, Task 2: Register Relationships Experiment
    mov rax, 0x123456789ABCDEF0
    mov al,  0x55              
    mov ax,  0x1122            
    mov eax, 0xAABBCCDD        

    ; ==========================================================
    ; 2) Addressing Modes
    ; ==========================================================
    ; Part A: Register and Immediate Addressing
    mov rax, rbx                
    mov rcx, 100                
    mov rdx, 0x1234             

    ; Part B, Task 1: Direct Memory Addressing
    mov rax, [numbers]          
    mov [arr_direct], rax

    ; Part B, Task 2: Register Indirect Addressing
    lea rbx, [numbers]       
    mov rax, [rbx]           
    mov [arr_indirect], rax

    ; Part B, Task 3: Based-Indexed Addressing
    lea rbx, [numbers]
    mov rcx, 2                  
    mov rax, [rbx + rcx*8]      
    mov [arr_based], rax

    ; Part B, Task 4: Displacement and Indexed Addressing
    lea rbx, [numbers]
    mov rax, [rbx + 8]          
    mov [arr_elem1], rax
    mov rax, [rbx + 16]         
    mov [arr_elem2], rax
    mov rax, [rbx + 32]         
    mov [arr_elem4], rax

    ; ==========================================================
    ; 3) Processor Flags
    ; ==========================================================
    ; Part A: Zero Flag (ZF)
    mov rax, 25
    sub rax, 25                 

    ; Part B & C: Carry Flag (CF) and Sign Flag (SF)
    mov ax, 3
    sub ax, 5                   

    ; Part D: Overflow Flag (OF)
    mov al, 127
    add al, 1                 

    ; ==========================================================
    ; 4) Bitwise Operations
    ; ==========================================================
    ; Part A: AND
    mov al, [bit_a]           
    and al, [bit_b]            
    mov [res_and], al

    ; Part B: OR
    mov al, [bit_a]
    or  al, [bit_b]            
    mov [res_or], al

    ; Part C: XOR
    mov al, [bit_a]
    xor al, [bit_b]           
    mov [res_xor], al

    ; Part D: NOT
    mov al, [bit_a]
    not al                     
    mov [res_not], al

done:
    xor rax, rax               
      ret
