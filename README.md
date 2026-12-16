# Assignment 1: Numeric Data Inspector

## A. Project Overview

This assignment introduces x86-64 assembly language programming using NASM. The "Numeric Data Inspector" is a small program that demonstrates how values of various sizes are stored in memory, moved between memory and registers, and used in arithmetic operations.

Implemented functionality:

- declaration of 1, 2, 4, and 8 byte variables, as well as a constant (using the `equ` directive)
- loading values into registers using `mov` and `movzx` instructions
- copying loaded values into specific memory areas within the `.bss` section
- addition, subtraction, multiplication, and unsigned division
- signed addition involving a negative number

There is no console input or output. All results are verified using the SASM debugger.

## B. Environment and Program Structure

Environment: Windows 11, SASM IDE, NASM assembler (Intel syntax), x86-64 mode.

Program sections:

- .data - contains variables that have initial values (byte_value, first_number, etc.).
- .bss - reserves space for variables without initial values (copies and results).
- .text - contains executable instructions.

Entry point: The `global main` directive makes the `main` label visible to the linker. Execution of our code begins at the `main:` label and concludes with the `ret` instruction, with the `rax` register holding a return code of 0.

Registers and memory: Registers are small, high-speed storage locations situated within the CPU. Random-access memory (RAM) has a much larger capacity but operates more slowly; it is accessed via addresses. Typically, a program reads a value from RAM into a register, performs operations on it, and then writes the result back to memory.

## C. Data Representation

### Declared data

| Variable | Directive | Size (bytes) | Hexadecimal | Decimal |
|---|---|---:|---|---:|
| byte_value | db | 1 | 0x2A | 42 |
| word_value | dw | 2 | 0x1234 | 4660 |
| dword_value | dd | 4 | 0x12345678 | 305419896 |
| qword_value | dq | 8 | 0x1122334455667788 | 1234605616436508552 |
| first_number | dq | 8 | 0x000000000000007D | 125 |
| second_number | dq | 8 | 0x0000000000000008 | 8 |
| signed_number | dq | 8 | 0xFFFFFFFFFFFFFFDB | -37 |

The directives `db`, `dw`, `dd`, and `dq` stand for "define byte," "define word," "define doubleword," and "define quadword," respectively, and allocate 1, 2, 4, and 8 bytes of memory for each value.

A variable occupies space in memory, has an address, and can change its value during program execution. A constant-for example, `MULTIPLIER equ 3` is replaced by its value during the assembly stage; it does not occupy space in memory and cannot be changed.

### Binary and hexadecimal representation

| Value | Binary | Hexadecimal |
|---:|---:|---|
| 42 | 101010 | 0x2A |
| 125 | 1111101 | 0x7D |
| 8 | 00001000 | 0x08 |
| 4660 | 1001000110100 | 0x1234 |

### Signed integers

Negative numbers are stored using two's complement representation: the positive value is taken, all its bits are inverted, and 1 is added to the result. For the number -37 (represented in an 8-bit format):

```
37 = 0010 0101
invert bits = 1101 1010
add 1 = 1101 1011 = 0xDB
```

In a 64-bit representation, the higher-order bits are filled with ones: 0xFFFFFFFFFFFFFFDB

### Representation of qword_value in little-endian format

The value qword_value = 0x1122334455667788 is stored starting with the least significant byte:

| Offset | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Byte | 88 | 77 | 66 | 55 | 44 | 33 | 22 | 11 |

Bytes of a qword value in little-endian order (from least significant to most significant)

## Analysis of Data Representation

1\. What is the difference between binary, decimal, and hexadecimal number systems? They use different bases. The binary system has a base of 2 (digits 0-1), the decimal system has a base of 10 (digits 0-9), and the hexadecimal system has a base of 16 (digits 0-9 and letters A-F). One hexadecimal digit corresponds to exactly 4 bits, making the hexadecimal system a compact way to represent binary data.

2\. Convert 42 from decimal to binary and hexadecimal. 42 = 32 + 8 + 2 = 101010 in binary. 42 = 2 × 16 + 10 = 0x2A in hexadecimal.

3\. How many bits are contained in a byte, word, doubleword, and quadword? A byte contains 8 bits, a word contains 16, a doubleword contains 32, and a quadword contains 64.

4\. What is the difference between signed and unsigned integers? Unsigned integers are either zero or positive numbers. Signed integers can also be negative, with the most significant bit indicating the sign. In an 8-bit representation, the range for unsigned integers is 0 to 255, while for signed integers, it is -128 to 127.

5\. How is a negative integer represented using two's complement? You invert all the bits of the corresponding positive number and add 1. For example, the number 37 is 00100101; therefore, -37 is 11011011.

6\. Why does x86-64 use little-endian byte ordering? This is a design decision inherited from earlier Intel processors and retained to ensure backward compatibility. The advantage of this approach is that the least significant part of a value is always located at the same address, regardless of how many bytes are being read. For example, the value qword_value = 0x1122334455667788 is stored in memory as 88 77 66 55 44 33 22 11.

7\. Explain the difference between a CPU register and a memory location. A register is located inside the processor, is identified by a name (e.g., rax, rbx), and operates very quickly; however, the number of registers is limited. A memory location is situated in the system's RAM, is identified by an address (e.g., [add_result]), and operates more slowly, but there are many more such locations available.

8\. What happens when a value is loaded into a 64-bit register using MOVZX? The smaller value is placed into the lower-order bits, while all the remaining higher-order bits are filled with zeros. When the value 0x2A is loaded using MOVZX, the RAX register takes on the value 0x000000000000002A.

9\. What is the difference between MOV and MOVZX? The MOV instruction copies data between operands of the same size. The MOVZX instruction copies a smaller-sized value into a larger-sized register, performing zero-extension in the process. A special case: when executing a MOV instruction into a 32-bit register (for example, ecx), the upper 32 bits of the rcx register are also zeroed out.

10\. What is the role of the instruction pointer and general-purpose registers in program execution? The instruction pointer (RIP) stores the address of the next instruction. The processor (CPU) reads this instruction, decodes it, executes it, and updates the value of the RIP. General-purpose registers (RAX, RBX, RCX, etc.) store data, addresses, and intermediate results used by the instructions.

## D. Implementation and Results

### Data Transfer Instructions

- The instructions `movzx rax, byte [byte_value]` and `movzx rbx, word [word_value]` load 1 and 2 bytes, respectively, with zero-extension.
- The instruction `mov ecx, [dword_value]` loads 4 bytes and zeroes out the upper portion of the `rcx` register.
- The instruction `mov rdx, [qword_value]` loads all 8 bytes.
- Instructions such as `mov [byte_memory], al` (and others like them) store values from registers into memory. In this example, `[byte_memory]` is a memory operand, while `al` is a register operand.

### Arithmetic instructions

- add adds the second operand to the value in a register.
- sub subtracts the second operand from the value in a register.
- imul multiplies the value in a register by the second operand (signed multiplication).
- div rbx divides a 128-bit value, represented by the register pair rdx:rax, by the value in the rbx register. Before the operation is performed, the rdx register is cleared (set to zero). The quotient is placed in the rax register, and the remainder is placed in the rdx register.

### Expected and actual results

| Operation | Variable | Expected | Actual |
|---|---|---:|---:|
| Store byte | byte_memory | 0x2A | 0x2A |
| Store word | word_memory | 0x1234 | 0x1234 |
| Store doubleword | doubleword_memory | 0x12345678 | 0x12345678 |
| Store quadword | quadword_memory | 0x1122334455667788 | 0x1122334455667788 |
| 125 + 8 | add_result | 133 | 133 |
| 125 - 8 | sub_result | 117 | 117 |
| 125 × 8 | imul_result | 1000 | 1000 |
| 125 / 8, quotient | div_quot_result | 15 | 15 |
| 125 / 8, remainder | div_rem_result | 5 | 5 |
| -37 + 8 | signed_result | -29 | -29 |

### Screenshots

#### 1. Values loaded into registers
![Values loaded into registers](docs/screenshots/1registersLoaded.png)

#### 2. Values stored in memory
![Values stored in memory](docs/screenshots/2memoryStored.png)

#### 3. Arithmetic results
![Arithmetic results](docs/screenshots/3arithmeticResults.png)

#### 4. Negative result
![Negative result](docs/screenshots/4negativeResult.png)

#### 5. Little-endian bytes of qword_value
![Little-endian bytes of qword_value](docs/screenshots/5end.png)

## E. Assembly and Execution Instructions

- Install SASM.
- In the SASM settings, select NASM as the assembler and x64 as the operating mode.
- Open the file `src/numeric_inspector.asm`.
- Click "Build" to assemble the program, and "Run" to execute it.
- To view the values, set a breakpoint, press F5, and enable the display of registers and memory via the "Debug" menu.

## F. Reflection

I learned how a program functions at a low level: what is typically a single line of code here involves loading data into a register, performing a calculation, and saving the result back. Memory stores data, while registers hold what the processor is currently working on; instructions then move and manipulate this data.

One challenge was that code could assemble successfully and yet still be incorrect, for instance, some code was placed before the `main:` label and, as a result, never executed. It was also quite difficult because you have to know the specific names of the registers and some of them have a special purpose, for example, `rip` and `rsp`, and the whole approach is vastly different from high-level programming languages. Then there was the "Memory" window: at first, I didn't know what to enter, but I eventually figured out how to specify the name, format, and size. In `qword_value`, I initially only saw `0x88`; once I set the array size to 8, all the bytes became visible, which helped me understand the little-endian format. Compared to Python or C++, it requires more code, but you get to see exactly what the computer is actually doing.
