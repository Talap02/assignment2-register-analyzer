# Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations

## A. Project Overview

This project implements the **Register and Memory Operations Analyzer** (`register_analyzer.asm`), an x86-64 assembly program written in NASM (Intel syntax) using the SASM IDE. The assignment explores low-level processor architecture concepts, including:

* General-purpose register sizes and overlapping relationships (`64-bit`, `32-bit`, `16-bit`, and `8-bit`).
* Roles of special-purpose and segment registers (`RIP`, `RFLAGS`, `RSP`, `RBP`, `CS`, `DS`, `SS`, `ES`).
* Register, immediate, direct, register-indirect, based-indexed, and displacement memory addressing modes.
* How arithmetic instructions affect the processor status flags (`ZF`, `CF`, `SF`, and `OF`).
* Bitwise manipulation using `AND`, `OR`, `XOR`, and `NOT`.

All calculations and memory operations are executed via NASM instructions and verified directly inside the SASM debugger using breakpoints, register inspection, and memory watch windows.

---

## B. Register Organization

### General-Purpose Registers and Sub-Register Relationships

In x86-64, general-purpose registers (`RAX`, `RBX`, `RCX`, `RDX`, etc.) are 64 bits wide, but their lower portions can be accessed as smaller overlapping sub-registers:

| 64-bit (8 bytes) | 32-bit (4 bytes) | 16-bit (2 bytes) | 8-bit High | 8-bit Low |
| :--- | :--- | :--- | :--- | :--- |
| `RAX` | `EAX` | `AX` | `AH` | `AL` |
| `RBX` | `EBX` | `BX` | `BH` | `BL` |
| `RCX` | `ECX` | `CX` | `CH` | `CL` |
| `RDX` | `EDX` | `DX` | `DH` | `DL` |

#### Register Modification Experiment Results

Starting with `RAX = 0x123456789ABCDEF0`, modifying smaller sub-registers produces the following behavior:

1. **`mov al, 0x55`** → `RAX = 0x123456789ABCDE55` (only bits `0–7` change; upper 56 bits preserved).
2. **`mov ax, 0x1122`** → `RAX = 0x123456789ABC1122` (only bits `0–15` change; upper 48 bits preserved).
3. **`mov eax, 0xAABBCCDD`** → `RAX = 0x00000000AABBCCDD` (upper 32 bits are **cleared / zero-extended**).

**Why writing to `EAX` clears the upper 32 bits of `RAX`:**  
For backward compatibility with 16-bit architectures, writing to 8-bit (`AL`, `AH`) and 16-bit (`AX`) registers preserves the remaining upper bits. However, in x86-64, writing to any 32-bit register (`EAX`, `EBX`, etc.) automatically **zero-extends** the result to 64 bits by clearing the upper 32 bits. This avoids partial-register dependency stalls in modern CPU pipelines and simplifies hardware execution.

### Special-Purpose and Segment Registers

| Register | Name | Purpose |
| :--- | :--- | :--- |
| `RIP` | Instruction Pointer | Stores the memory address of the **next** instruction to be fetched and executed. |
| `RFLAGS` | Processor Flags | Stores status and control flags (including `ZF`, `CF`, `SF`, `OF`) updated by arithmetic/logic operations. |
| `RSP` | Stack Pointer | Points to the current top of the runtime stack. |
| `RBP` | Base Pointer | Serves as the fixed reference point for the current stack frame (local variables and parameters). |
| `CS` | Code Segment | Identifies the memory segment containing executable instructions. |
| `DS` | Data Segment | Identifies the memory segment for static/global data. |
| `SS` | Stack Segment | Identifies the memory segment holding the stack. |
| `ES` | Extra Segment | Auxiliary segment register historically used for string/memory operations. |

* **General-purpose registers** (`RAX`–`RDX`, `RSI`, `RDI`, `R8`–`R15`) are used for everyday arithmetic, logic, counters, and pointers.
* **Special-purpose registers** (`RIP`, `RFLAGS`, `RSP`, `RBP`, and segment registers `CS`, `DS`, `SS`, `ES`) control program flow, CPU state, stack management, and memory segmentation. *(Segment registers were observed conceptually and not modified in code.)*
* **How `RIP` changes:** As each instruction is executed, `RIP` automatically increments by the byte length of that instruction to point to the next instruction in memory. Control-flow instructions (such as jumps, calls, or `ret`) overwrite `RIP` with the target address.

### SASM Register Experiment Screenshots

1. **Initial 64-bit value (`RAX = 0x123456789ABCDEF0`):**  
   ![Initial RAX value](docs/screenshots/01_rax_init.png)

2. **After modifying `AL` (`mov al, 0x55` → `0x123456789ABCDE55`):**  
   ![After modifying AL](docs/screenshots/02_al_change.png)

3. **After modifying `AX` (`mov ax, 0x1122` →
