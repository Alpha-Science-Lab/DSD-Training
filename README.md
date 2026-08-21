# **DSD-101 — Digital System Design with Verilog/SystemVerilog**

A **beginner-to-intermediate Digital System Design (DSD) training repository** focused on learning **RTL design**, **simulation**, **verification**, **synthesis**, and **FPGA implementation** using Verilog/SystemVerilog.

The exercises progress from **basic combinational logic** to **sequential systems, FSMs, memories, UART communication, and integrated digital systems**.

---

## **🎯 Learning Objectives**

By completing these exercises, you will learn how to:

* Design digital circuits using **Verilog/SystemVerilog**
* Understand **combinational** and **sequential** RTL design
* Write **synthesizable RTL**
* Create **testbenches** and verify designs
* Simulate designs using **Verilator** or **Xilinx Vivado**
* Read and interpret **simulation waveforms**
* Synthesize RTL designs for an FPGA
* Understand **FPGA pin constraints and clocking**
* Deploy designs on the **Tang Nano 9K FPGA**
* Build larger systems by combining smaller RTL modules

---

## **🛠️ Tools**

### **RTL Languages**

* **Verilog**
* **SystemVerilog**

### **Simulation**

* **Verilator**
* **Xilinx Vivado**

### **FPGA**

* **Tang Nano 9K**
* **Gowin FPGA Toolchain**

The main objective is to keep the RTL as **portable as possible**, allowing the same design to be simulated first and synthesized for the Tang Nano 9K later.

---

# **📚 Exercises**

## **Exercise 01 — Basic Combinational Logic**

**Difficulty:** ⭐ **Beginner**

### **Objective**

Learn the fundamentals of **combinational RTL design**.

### **Tasks**

Implement the following using Verilog/SystemVerilog:

* AND gate
* OR gate
* NOT gate
* NAND gate
* NOR gate
* XOR gate
* XNOR gate

Create a **single top-level module** that allows the inputs and outputs to be observed.

### **Verification**

Create a testbench that checks **all possible input combinations**.

### **Simulation**

Run the testbench using Verilator or Vivado and inspect the waveform.

### **FPGA Challenge**

Connect the inputs to **switches/buttons** and the output to an **LED** on the Tang Nano 9K.

---

## **Exercise 02 — Multiplexer, Decoder and Encoder**

**Difficulty:** ⭐⭐ **Beginner**

### **Objective**

Learn how to construct common **combinational building blocks**.

### **Tasks**

Implement:

* **2:1 Multiplexer**
* **4:1 Multiplexer**
* **2-to-4 Decoder**
* **4-to-2 Encoder**
* **Priority Encoder**

### **Verification**

Write testbenches that verify **every possible input combination**.

### **FPGA Challenge**

Use switches as inputs and LEDs as outputs.

For example:

```text
SW0 ─┐
     ├── 4:1 MUX ─── LED0
SW1 ─┤
SW2 ─┤
SW3 ─┘
```

---

## **Exercise 03 — Adders and ALU**

**Difficulty:** ⭐⭐⭐ **Beginner+**

### **Objective**

Learn **arithmetic RTL design**.

### **Tasks**

Implement:

* **Half Adder**
* **Full Adder**
* **4-bit Ripple Carry Adder**
* **8-bit Adder**
* **4-bit Subtractor**
* **4-bit ALU**

The ALU should support operations such as:

| **Opcode** | **Operation** |
| ---------- | ------------- |
| `3'b000`   | ADD           |
| `3'b001`   | SUB           |
| `3'b010`   | AND           |
| `3'b011`   | OR            |
| `3'b100`   | XOR           |
| `3'b101`   | NOT           |

### **Outputs**

The ALU should provide:

* **Result**
* **Carry**
* **Zero flag**
* **Overflow flag**

### **Verification**

Create a **self-checking testbench** containing:

* Normal operations
* Boundary values
* Carry conditions
* Zero-result cases
* Overflow cases

### **FPGA Challenge**

Use switches to select the ALU operation and display the result using LEDs.

---

## **Exercise 04 — Registers and Counters**

**Difficulty:** ⭐⭐⭐

### **Objective**

Understand **sequential logic** and **clocked RTL**.

### **Tasks**

Implement:

* **D Flip-Flop**
* **4-bit Register**
* **8-bit Register**
* **Enable-controlled Register**
* **Synchronous Reset**
* **Up Counter**
* **Down Counter**
* **Up/Down Counter**

### **Concepts**

Learn:

* `posedge`
* Synchronous reset
* Enables
* Non-blocking assignments
* Clocked `always` blocks

Example:

```systemverilog
always_ff @(posedge clk) begin
    if (rst)
        count <= '0;
    else if (enable)
        count <= count + 1'b1;
end
```

### **FPGA Challenge**

Create a counter that increments **once per second** and display its value on LEDs.

---

## **Exercise 05 — Clock Divider and 7-Segment Display**

**Difficulty:** ⭐⭐⭐+

### **Objective**

Learn practical **FPGA clock handling** and **display control**.

### **Tasks**

Implement:

* **Clock divider**
* **Binary counter**
* **Binary-to-7-segment decoder**
* **7-segment display driver**

### **System Architecture**

```text
FPGA Clock
    │
    ▼
Clock Divider
    │
    ▼
Counter
    │
    ▼
7-Segment Decoder
    │
    ▼
7-Segment Display
```

### **Requirements**

Create a counter that displays:

```text
0 → 1 → 2 → ... → 9 → 0
```

### **FPGA Challenge**

Implement the design on the **Tang Nano 9K** and verify the counter using the onboard clock and display hardware.

---

## **Exercise 06 — Finite State Machine**

**Difficulty:** ⭐⭐⭐⭐

### **Objective**

Learn how to design and verify **Finite State Machines (FSMs)**.

### **Project**

Design a **traffic-light controller**.

The controller should contain states such as:

```text
RED
 │
 ▼
GREEN
 │
 ▼
YELLOW
 │
 └──────► RED
```

### **Requirements**

Implement:

* **State register**
* **Next-state logic**
* **Output logic**
* **Timer/counter**

The FSM should control:

* Red LED
* Yellow LED
* Green LED

### **Verification**

The testbench must verify:

1. Correct state transitions
2. Reset behavior
3. Timing
4. Output values

### **FPGA Challenge**

Map the traffic-light outputs to LEDs on the Tang Nano 9K.

---

## **Exercise 07 — UART Transmitter and Receiver**

**Difficulty:** ⭐⭐⭐⭐+

### **Objective**

Learn **serial communication** and **protocol-oriented RTL design**.

### **UART Configuration**

Implement a UART transmitter and receiver supporting:

* **Baud rate:** Configurable
* **Data:** 8 bits
* **Parity:** None
* **Stop bits:** 1

### **Tasks**

Implement:

* **UART TX**
* **UART RX**
* **Baud-rate generator**
* **RX/TX status signals**

### **Basic UART Frame**

```text
      START         DATA          STOP
        │          8 bits          │
        ▼            ▼             ▼
───────┐ ┌────────────────────────────
       └─┤ D0 D1 D2 D3 D4 D5 D6 D7 X X
```

### **Verification**

Create a testbench that:

1. Sends bytes through TX
2. Receives them through RX
3. Checks that the received data matches the transmitted data

### **FPGA Challenge**

Connect the UART interface to a PC and create a simple **echo system**:

```text
PC → UART RX → FPGA → UART TX → PC
```

Anything typed on the PC should be **echoed back**.

---

## **Exercise 08 — RAM and Memory Controller**

**Difficulty:** ⭐⭐⭐⭐⭐

### **Objective**

Learn **RTL memory design**.

### **Tasks**

Implement:

* **Single-port RAM**
* **Dual-port RAM**
* **Memory read/write controller**

### **Example Memory**

```text
Address : 8 bits
Data    : 8 bits
Depth   : 256
```

### **Interface**

```systemverilog
clk
we
addr
wdata
rdata
```

### **Verification**

The testbench should:

* Write multiple locations
* Read them back
* Verify stored data
* Test boundary addresses
* Test reset behavior where applicable

### **FPGA Challenge**

Build a simple **memory tester**.

Use switches/buttons to select an address and perform read/write operations.

---

## **Exercise 09 — UART-Controlled ALU System**

**Difficulty:** ⭐⭐⭐⭐⭐+

### **Objective**

Combine multiple RTL blocks into a **small digital system**.

### **System Architecture**

```text
             ┌─────────────┐
UART RX ────►│   Command   │
             │  Controller │
             └──────┬──────┘
                    │
                    ▼
             ┌─────────────┐
             │     ALU     │
             └──────┬──────┘
                    │
                    ▼
             ┌─────────────┐
             │   UART TX   │
             └─────────────┘
```

### **Features**

The PC should be able to send commands to the FPGA.

For example:

```text
ADD 10 20
SUB 50 25
AND FF 0F
OR  12 34
XOR 55 AA
```

The FPGA performs the requested operation and sends the result back.

### **Concepts**

This exercise combines:

* UART
* FSM
* ALU
* Registers
* Command parsing
* Sequential logic
* Combinational logic

### **Verification**

Create a testbench that sends commands and **automatically checks the responses**.

---

# **🧪 Simulation Workflow**

Every exercise should follow the same basic workflow:

```text
            RTL Design
                │
                ▼
            Testbench
                │
                ▼
            Simulation
                |
                ▼
        Verilator / Vivado
                |
                ▼
             Waveform
                │
                ▼
            Debug / Fix
                │
                ▼
           Verified RTL
```

## **Verilator**

A typical simulation flow:

```bash
verilator --binary --trace \
    --top-module tb \
    rtl/*.sv \
    tb/tb.sv

./obj_dir/Vtb
```

For waveform debugging, generate a **VCD/FST waveform** and inspect it using a waveform viewer such as GTKWave.

## **Vivado**

For Vivado simulation:

1. Create a Vivado project.
2. Add the RTL source files.
3. Add the testbench.
4. Set the simulation top module.
5. Run **Behavioral Simulation**.
6. Inspect the waveform.
7. Fix RTL issues.
8. Repeat until verified.

---

# **⚙️ FPGA Implementation Flow**

After simulation passes, implement the design on the **Tang Nano 9K**.

```text
Verilog/SystemVerilog
          │
          ▼
      Simulation
          │
          ▼
     RTL Verified
          │
          ▼
      Synthesis
          │
          ▼
    Place & Route
          │
          ▼
   Bitstream/Image
          │
          ▼
     Tang Nano 9K
          │
          ▼
    Hardware Test
```

**FPGA implementation should only begin after the RTL has been successfully simulated.**

---

# **📁 Recommended Repository Structure**

```text
DSD-101/
│
├── README.md
│
├── 01_basic_logic/
│   ├── rtl/
│   ├── tb/
│   └── README.md
│
├── 02_mux_decoder_encoder/
│   ├── rtl/
│   ├── tb/
│   └── README.md
│
├── 03_adder_alu/
│   ├── rtl/
│   ├── tb/
│   └── README.md
│
├── 04_register_counter/
│   ├── rtl/
│   ├── tb/
│   └── README.md
│
├── 05_clock_7seg/
│   ├── rtl/
│   ├── tb/
│   └── README.md
│
├── 06_fsm/
│   ├── rtl/
│   ├── tb/
│   └── README.md
│
├── 07_uart/
│   ├── rtl/
│   ├── tb/
│   └── README.md
│
├── 08_ram/
│   ├── rtl/
│   ├── tb/
│   └── README.md
│
└── 09_uart_alu/
    ├── rtl/
    ├── tb/
    └── README.md
```

---

# **📈 Difficulty Progression**

| **Exercise** | **Topic**                 | **Difficulty** |
| ------------ | ------------------------- | -------------- |
| **01**       | Basic Combinational Logic | ⭐              |
| **02**       | MUX / Decoder / Encoder   | ⭐⭐             |
| **03**       | Adders / ALU              | ⭐⭐⭐            |
| **04**       | Registers / Counters      | ⭐⭐⭐            |
| **05**       | Clock Divider / 7-Segment | ⭐⭐⭐+           |
| **06**       | Finite State Machine      | ⭐⭐⭐⭐           |
| **07**       | UART                      | ⭐⭐⭐⭐+          |
| **08**       | RAM / Memory Controller   | ⭐⭐⭐⭐⭐          |
| **09**       | UART-Controlled ALU       | ⭐⭐⭐⭐⭐+         |

---

# **✅ Recommended Rules**

For **every exercise**:

1. Write the RTL.
2. Write a testbench.
3. Simulate with Verilator or Vivado.
4. Inspect waveforms.
5. Fix all simulation failures.
6. Keep the RTL synthesizable.
7. Synthesize the verified design.
8. Check synthesis warnings.
9. Add Tang Nano 9K constraints.
10. Program the FPGA and test on real hardware.

---

# **🎓 Final Goal**

By the end of **DSD-101**, you should be comfortable going from:

```text
Digital Design Concept
        ↓
Verilog/SystemVerilog RTL
        ↓
Testbench
        ↓
Simulation
        ↓
Waveform Debugging
        ↓
Synthesis
        ↓
FPGA Implementation
        ↓
Tang Nano 9K Hardware
```

**The goal is not simply to write Verilog code, but to learn the complete digital design → verification → synthesis → FPGA workflow.**
