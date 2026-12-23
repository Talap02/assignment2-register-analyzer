section .data
    ; ==========================================================
    ; 1) Register Operations (Part A)
    ; ==========================================================
    value_a     dq 100              ; 64-bit integer (8 bytes)
    value_b     dq 250              ; 64-bit integer (8 bytes)
    value_c     dq 500              ; 64-bit integer (8 bytes)
    byte_data   db 0x3A             ; 8-bit byte (1 byte)
    word_data   dw 0x1234           ; 16-bit word (2 bytes)

    ; ==========================================================
    ; 2) Addressing Modes (Part B)
    ; ==========================================================
    numbers     dq 10, 20, 30, 40, 50 ; Array of five 64-bit integers (8 bytes each)

    ; ==========================================================
    ; 4) Bitwise Operations
    ; ==========================================================
    bit_a       db 0x3C             ; 0011 1100 in binary
    bit_b       db 0x0F             ; 0000 1111 in binary

section .bss
    ; Storage for Part 2 (Addressing Modes) results
    arr_direct      resq 1          ; Stores numbers[0] (10)
    arr_indirect    resq 1          ; Stores numbers[0] via [RBX] (10)
    arr_based       resq 1          ; Stores numbers[2] via [RBX + RCX*8] (30)
    arr_elem1       resq 1          ; Stores numbers[1] (20)
    arr_elem2       resq 1          ; Stores numbers[2] (30)
    arr_elem4       resq 1          ; Stores numbers[4] (50)

    ; Storage for Part 4 (Bitwise Operations) results
    res_and         resb 1          ; Result of AND (0x0C)
    res_or          resb 1          ; Result of OR  (0x3F)
    res_xor         resb 1          ; Result of XOR (0x33)
    res_not         resb 1          ; Result of NOT (0xC3)

section .text
    global main

main:
    mov rbp, rsp                    ; Set up stack frame for SASM debugger

    ; ==========================================================
    ; 1) Register Operations and Organization
    ; ==========================================================
    ; Part A, Task 1: Register Assignment
    mov rax, [value_a]              ; Load 64-bit value_a (100) into RAX
    mov rbx, [value_b]              ; Load 64-bit value_b (250) into RBX
    mov rcx, [value_c]              ; Load 64-bit value_c (500) into RCX
    mov al,  [byte_data]            ; Load 8-bit byte_data (0x3A) into AL
    mov dx,  [word_data]            ; Load 16-bit word_data (0x1234) into DX

    ; Part A, Task 2: Register Relationships Experiment
    mov rax, 0x123456789ABCDEF0     ; Load 64-bit pattern into RAX
    mov al,  0x55                   ; Modify AL (bits 0-7); upper 56 bits preserved
    mov ax,  0x1122                 ; Modify AX (bits 0-15); upper 48 bits preserved
    mov eax, 0xAABBCCDD             ; Modify EAX (bits 0-31); upper 32 bits zero-extended

    ; ==========================================================
    ; 2) Addressing Modes
    ; ==========================================================
    ; Part A: Register and Immediate Addressing
    mov rax, rbx                    ; Register addressing (RBX -> RAX)
    mov rcx, 100                    ; Immediate addressing (constant 100 -> RCX)
    mov rdx, 0x1234                 ; Immediate addressing (constant 0x1234 -> RDX)

    ; Part B, Task 1: Direct Memory Addressing
    mov rax, [numbers]              ; Load first element directly via label (10)
    mov [arr_direct], rax           ; Store result in memory

    ; Part B, Task 2: Register Indirect Addressing
    lea rbx, [numbers]              ; Load effective address of array into RBX
    mov rax, [rbx]                  ; Access first element indirectly through [RBX] (10)
    mov [arr_indirect], rax         ; Store result in memory

    ; Part B, Task 3: Based-Indexed Addressing
    lea rbx, [numbers]              ; Base register = start address of numbers
    mov rcx, 2                      ; Index register = 2 (third element)
    mov rax, [rbx + rcx*8]          ; Scale = 8 bytes (dq); loads numbers[2] (30)
    mov [arr_based], rax            ; Store result in memory

    ; Part B, Task 4: Displacement and Indexed Addressing
    lea rbx, [numbers]              ; Base register = start address of numbers
    mov rax, [rbx + 8]              ; Offset 1*8 = 8 bytes; loads numbers[1] (20)
    mov [arr_elem1], rax            ; Store second element
    mov rax, [rbx + 16]             ; Offset 2*8 = 16 bytes; loads numbers[2] (30)
    mov [arr_elem2], rax            ; Store third element
    mov rax, [rbx + 32]             ; Offset 4*8 = 32 bytes; loads numbers[4] (50)
    mov [arr_elem4], rax            ; Store fifth element

    ; ==========================================================
    ; 3) Processor Flags
    ; ==========================================================
    ; Part A: Zero Flag (ZF)
    mov rax, 25
    sub rax, 25                     ; 25 - 25 = 0 -> ZF=1, CF=0, SF=0, OF=0

    ; Part B & C: Carry Flag (CF) and Sign Flag (SF)
    mov ax, 3
    sub ax, 5                       ; 3 - 5 = 0xFFFE -> ZF=0, CF=1 (borrow), SF=1 (MSB=1), OF=0

    ; Part D: Overflow Flag (OF)
    mov al, 127
    add al, 1                       ; 127 + 1 = 0x80 -> ZF=0, CF=0, SF=1, OF=1 (signed overflow)

    ; ==========================================================
    ; 4) Bitwise Operations
    ; ==========================================================
    ; Part A: AND
    mov al, [bit_a]                 ; Load 0x3C (0011 1100)
    and al, [bit_b]                 ; AND with 0x0F (0000 1111) -> 0x0C (0000 1100)
    mov [res_and], al               ; Store AND result in memory

    ; Part B: OR
    mov al, [bit_a]                 ; Load 0x3C (0011 1100)
    or  al, [bit_b]                 ; OR with 0x0F (0000 1111) -> 0x3F (0011 1111)
    mov [res_or], al                ; Store OR result in memory

    ; Part C: XOR
    mov al, [bit_a]                 ; Load 0x3C (0011 1100)
    xor al, [bit_b]                 ; XOR with 0x0F (0000 1111) -> 0x33 (0011 0011)
    mov [res_xor], al               ; Store XOR result in memory

    ; Part D: NOT
    mov al, [bit_a]                 ; Load 0x3C (0011 1100)
    not al                          ; Invert all bits -> 0xC3 (1100 0011); flags unaffected
    mov [res_not], al               ; Store NOT result in memory

done:
    xor rax, rax                    ; Return exit code 0 (success)
    ret                             ; Return control to OS / SASM
