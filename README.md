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

3. **After modifying `AX` (`mov ax, 0x1122` → `0x123456789ABC1122`):**  
   ![After modifying AX](docs/screenshots/03_ax_change.png)

4. **After modifying `EAX` (`mov eax, 0xAABBCCDD` → `0x00000000AABBCCDD`):**  
   ![After modifying EAX](docs/screenshots/04_eax_zero_ext.png)

---

## C. Addressing Modes

### Register and Immediate Addressing

* **Register addressing** copies data between two CPU registers (`mov rax, rbx`: destination = `RAX`, source = `RBX`).
* **Immediate addressing** loads a constant value directly into a register (`mov rcx, 100`, `mov rdx, 0x1234`: destinations = `RCX`/`RDX`, sources = constants `100` and `0x1234`).

### Memory Addressing Modes

For the array `numbers dq 10, 20, 30, 40, 50`, each 64-bit integer (`dq`) occupies **8 bytes**. The CPU calculates the effective memory address using the formula:

$$\text{Effective Address} = \text{Base} + (\text{Index} \times \text{Scale}) + \text{Displacement}$$

* **Base:** Register holding the starting address of the array (`rbx`).
* **Index:** Register holding the zero-based element index (`rcx`).
* **Scale:** Element size in bytes (`1`, `2`, `4`, or `8`; here `8` for `dq`).
* **Displacement:** Constant byte offset added to the address (`8`, `16`, `32`).

| Task | Addressing Mode | Instruction | Element Accessed | Stored Variable | Expected Value |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Task 1 | Direct | `mov rax, [numbers]` | `numbers[0]` | `arr_direct` | `10` |
| Task 2 | Register Indirect | `lea rbx, [numbers]` / `mov rax, [rbx]` | `numbers[0]` | `arr_indirect` | `10` |
| Task 3 | Based-Indexed | `mov rax, [rbx + rcx*8]` (`rcx = 2`) | `numbers[2]` | `arr_based` | `30` |
| Task 4a | Displacement | `mov rax, [rbx + 8]` | `numbers[1]` | `arr_elem1` | `20` |
| Task 4b | Displacement | `mov rax, [rbx + 16]` | `numbers[2]` | `arr_elem2` | `30` |
| Task 4c | Displacement | `mov rax, [rbx + 32]` | `numbers[4]` | `arr_elem4` | `50` |

---

## D. Processor Flags

Arithmetic instructions update individual bits in the `RFLAGS` register:

* **ZF (Zero Flag):** Set to `1` when the result of an operation is zero.
* **CF (Carry Flag):** Set to `1` when an **unsigned** operation produces a carry out of the most significant bit (addition) or requires a borrow (subtraction).
* **SF (Sign Flag):** Equals the most significant bit (MSB) of the result (`1` if negative in two's complement, `0` otherwise).
* **OF (Overflow Flag):** Set to `1` when a **signed** arithmetic operation exceeds the representable range (e.g., adding two positive signed numbers yields a negative result).

### Flag Analysis Table

| Operation | Result | ZF | CF | SF | OF |
| :--- | :--- | :---: | :---: | :---: | :---: |
| `25 - 25` (64-bit) | `0` | `1` | `0` | `0` | `0` |
| `3 - 5` (16-bit) | `0xFFFE` | `0` | `1` | `1` | `0` |
| `127 + 1` (8-bit) | `0x80` | `0` | `0` | `1` | `1` |

* **Why `25 - 25` sets `ZF = 1`:** Subtracting a number from itself yields `0`, so the Zero Flag becomes `1`.
* **Why `3 - 5` (16-bit) sets `CF = 1` and `SF = 1`:** Treating `3` and `5` as unsigned integers, subtracting a larger number from a smaller one requires a borrow (`CF = 1`). The resulting bit pattern `0xFFFE` has its MSB set to `1`, so `SF = 1`.
* **Why `127 + 1` (8-bit) sets `OF = 1` and `SF = 1`:** In 8-bit signed two's complement, the maximum positive value is `+127` (`0x7F`). Adding `1` wraps around to `0x80` (`-128`), causing signed overflow (`OF = 1`) and setting the sign bit (`SF = 1`), while no unsigned carry occurs (`CF = 0`).

### Unsigned Carry (`CF`) vs. Signed Overflow (`OF`)

`CF` monitors whether a result fits within the **unsigned** range ($0$ to $2^n - 1$), whereas `OF` monitors whether a result fits within the **signed** two's complement range ($-2^{n-1}$ to $2^{n-1} - 1$).

### SASM RFLAGS Screenshots

1. **Zero Flag (`ZF = 1`) after `sub rax, 25`:**  
   ![Zero Flag ZF=1](docs/screenshots/05_flags_zf.png)

2. **Carry Flag (`CF = 1`) and Sign Flag (`SF = 1`) after `sub ax, 5`:**  
   ![Carry and Sign Flags CF=1 SF=1](docs/screenshots/06_flags_cf_sf.png)

3. **Overflow Flag (`OF = 1`) and Sign Flag (`SF = 1`) after `add al, 1`:**  
   ![Overflow Flag OF=1](docs/screenshots/07_flags_of.png)

---

## E. Bitwise Operations

Using `bit_a = 0x3C` (`0011 1100`) and `bit_b = 0x0F` (`0000 1111`) inside the 8-bit register `AL`:

| Operation | Operand A (Hex / Bin) | Operand B (Hex / Bin) | Result (Hex / Bin) | Description |
| :--- | :--- | :--- | :--- | :--- |
| **AND** | `0x3C` (`0011 1100`) | `0x0F` (`0000 1111`) | `0x0C` (`0000 1100`) | Result bit is `1` only if both corresponding bits are `1` (bits 2 and 3 remain set). |
| **OR** | `0x3C` (`0011 1100`) | `0x0F` (`0000 1111`) | `0x3F` (`0011 1111`) | Result bit is `1` if at least one corresponding bit is `1` (bits 0–5 are set). |
| **XOR** | `0x3C` (`0011 1100`) | `0x0F` (`0000 1111`) | `0x33` (`0011 0011`) | Result bit is `1` when corresponding bits differ (bits 0, 1, 4, and 5 differ). |
| **NOT** | `0x3C` (`0011 1100`) | — | `0xC3` (`1100 0011`) | Inverts every bit (`0 → 1`, `1 → 0`). |

* **Why `NOT` does not modify processor flags:** The `NOT` instruction performs a one's complement bit inversion rather than an arithmetic operation, so by x86-64 architectural design it leaves `ZF`, `CF`, `SF`, and `OF` unchanged.

### SASM Memory Verification Screenshot (Arrays & Bitwise Results)

![Memory verification results](docs/screenshots/08_memory_results.png)

---

## F. Instructions to Compile and Run

1. **Required Environment:** SASM (SimpleASM) with **NASM** assembler configured in **x64** mode.
2. **Configure SASM:** Open `Settings → Settings → Build`, set **Mode** to `x64` and **Assembler** to `NASM`, then click **OK**.
3. **Open Project File:** Open `src/register_analyzer.asm` via `File → Open`.
4. **Assemble & Run / Debug:**
   * Press **F9** (`Build → Build`) to assemble and link the program.
   * Place breakpoints after key instructions (register modifications, `sub`/`add` flag operations, and `done:`) and press **F5** (`Debug → Debug`) to step through execution.
   * Open `Debug → Show registers` and `Debug → Show memory` (`Ctrl + M`) to inspect registers, `RFLAGS`, and stored `.bss` variables.

---

## G. Reflection

Working on this assignment gave me a much clearer understanding of how x86-64 registers are structured internally—especially how overlapping sub-registers (`AL`, `AX`, `EAX`, `RAX`) interact and why writing to a 32-bit register automatically clears the upper 32 bits. Implementing the four memory addressing modes demonstrated how high-level array indexing translates directly into base, index, scale, and displacement calculations in hardware, while inspecting `RFLAGS` clarified the practical difference between unsigned carry (`CF`) and signed overflow (`OF`).

Bitwise operations (`AND`, `OR`, `XOR`, `NOT`) showed how individual bits can be masked, combined, toggled, or inverted directly at the byte level, which is useful in low-level programming, flags management, and data encoding. The main challenge during implementation was placing breakpoints on the exact line *after* each arithmetic instruction in SASM so that flags could be observed before being overwritten, as well as configuring the memory watch window to display 1-byte bitwise results cleanly alongside 8-byte array elements.

---

## Acknowledgment

Parts of this documentation (`README.md`), including structure formatting and explanatory drafts, were prepared and refined with the assistance of an AI tool (Google Gemini). All assembly source code (`src/register_analyzer.asm`) was compiled, debugged, and verified with screenshots directly inside SASM.
