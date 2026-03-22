
# IEEE 754 Double Precision Floating Point Subtractor

A SystemVerilog implementation of an IEEE 754 double-precision floating point subtractor, verified at RTL level and pushed through full ASIC physical design using the OpenLane flow on the sky130 PDK.

This project is focused on the complete hardware realization of floating-point subtraction, including exponent alignment, mantissa subtraction, normalization using leading-zero detection, and rounding-related handling for edge cases.

---

## What this project contains

- RTL implementation of a double-precision floating-point subtractor
- Hierarchical leading-zero detection logic
- Self-checking testbench with 50 test cases
- RTL simulation using Verilator
- Gate-level schematic inspection using Vivado
- Full ASIC implementation using OpenLane
- Complete backend reports including timing, routing, DRC, LVS, and power metrics

---

## Floating-point subtraction flow

Floating-point subtraction is not a single subtraction operation. The datapath must handle multiple stages:

1. **Compare exponents**
2. **Align mantissas**
3. **Subtract aligned mantissas**
4. **Detect leading zeros**
5. **Normalize the result**
6. **Apply rounding logic**
7. **Handle zero and boundary conditions**

This is the reason floating-point hardware is much more complex than integer arithmetic.

---

## RTL architecture

### 1. `floating_subtractor`
Top-level subtractor module.

Responsibilities:
- compare input exponents
- shift the smaller mantissa to align significands
- perform mantissa subtraction
- call the leading-zero detector
- normalize the result
- apply rounding and underflow-like handling
- generate final exponent and mantissa outputs

### 2. `lzd_53`
53-bit leading-zero detector.

Responsibilities:
- split the input into 8-bit blocks
- detect which block contains the first valid one
- generate the leading-zero count
- indicate whether the input is valid or all zero

### 3. `lzd_8`
8-bit leading-zero detector.

Responsibilities:
- perform local leading-zero detection using `casez`
- act as a compact combinational priority encoder
- support the hierarchical 53-bit detector above it

### 4. `tb`
Testbench.

Responsibilities:
- apply many corner cases and normal cases
- compare DUT output against expected values
- verify exponent alignment, subtraction, normalization, and zero-result behavior

---

## Verification coverage

The design was tested across **50 different cases**.

The testbench covers:
- equal operands
- same-exponent subtraction
- different-exponent subtraction
- large exponent differences
- mantissa alignment edge cases
- normalization requiring 1-bit, 2-bit, 3-bit, 4-bit, and larger left shifts
- zero-result cases
- tiny differences that flush to zero in this design
- cases where the larger operand appears in either input position
- large-exponent corner cases

This gives good coverage of both functional correctness and normalization behavior.

---

## Simulation

### Tool used
- **Verilator**

### Command used
```bash
verilator --binary --timing --trace -j $(nproc) *.sv -top tb
````

### Run the simulation

```bash
./obj_dir/Vtb
```

The testbench prints the result of each case and allows direct comparison with the expected output.

---

## Gate-level schematic

### Tool used

* **Vivado**

Vivado was used to inspect the synthesized gate-level structure. This is useful for:

* understanding how the RTL maps into logic
* checking the structure of the LZD
* visualizing the datapath complexity
* confirming how combinational logic is transformed by synthesis

---

## ASIC implementation

### Tool used

* **OpenLane**
* **sky130_fd_sc_hd** standard cell library

The design was taken through the OpenLane physical design flow and completed successfully.

---

## OpenLane flow summary

The flow included:

* linting
* synthesis
* static timing analysis
* floorplanning
* IO placement
* tap/decap insertion
* power distribution network generation
* global placement
* detailed placement
* clock tree synthesis
* routing
* parasitic extraction
* signoff STA
* IR drop estimation
* GDS generation
* LVS
* DRC
* antenna checking
* final report generation

---

## Backend results snapshot

### Overall run

* **Design:** `float_subtractor`
* **Flow status:** completed
* **Run time:** `0h10m19s0ms`
* **Routed runtime:** `0h7m22s0ms`

### Physical size

* **Die area:** `0.062463771 mm²`
* **Core area:** `53920.464 µm²`
* **Cell density:** `41351.9705 cells/mm²`

### Placement and utilization

* **OpenDP utilization:** `41.68%`
* **FP core utilization setting:** `40%`
* **Placement target density:** `0.55`

### Synthesis / cell count

* **Synthesis cell count:** `2316`
* **Total cells after backend:** `8870`

### Timing

* **Worst negative slack (WNS):** `-0.06 ns`
* **Total negative slack (TNS):** `-0.06 ns`
* **Critical path:** `17.39 ns`
* **Suggested clock period:** `30 ns`
* **Suggested clock frequency:** `33.33333333 MHz`

### Routing

* **Total wire length:** `115438`
* **Vias:** `23641`
* **HPWL:** `95420493`

### DRC / LVS / signoff checks

* **tritonRoute violations:** `0`
* **Short violations:** `0`
* **Metal spacing violations:** `0`
* **Off-grid violations:** `0`
* **Minimum hole violations:** `0`
* **Other violations:** `0`
* **Magic violations:** `0`
* **Pin antenna violations:** `0`
* **Net antenna violations:** `0`
* **LVS total errors:** `0`
* **CVC total errors:** `0`
* **KLayout violations:** `0`

### Power

* **Typical internal power:** `0.00113 µW`
* **Typical switching power:** `0.00182 µW`
* **Typical leakage power:** `1.48E-08 µW`

### Routing layer usage

* **Layer 1:** `0%`
* **Layer 2:** `47.73%`
* **Layer 3:** `46.94%`
* **Layer 4:** `23.6%`
* **Layer 5:** `28.22%`
* **Layer 6:** `0.41%`

### Netlist statistics

* **Wires count:** `3034`
* **Wire bits:** `3350`
* **Public wires count:** `12`
* **Public wire bits:** `328`
* **Processes count:** `0`
* **Memories count:** `0`

### Logic cell breakdown

* **AND:** `24`
* **DFF:** `79`
* **NAND:** `125`
* **NOR:** `414`
* **OR:** `57`
* **XOR:** `990`
* **MUX:** `990`
* **XNOR:** `128`
* **Inputs:** `64`
* **Outputs:** `60`
* **Logic level:** `79`

### Physical helper cells

* **Decap cells:** `1177`
* **Well tap cells:** `1914`
* **Diode cells:** `2583`
* **Fill cells:** `2457`
* **Non-physical cells:** `739`

---

## OpenLane configuration used

* **STD_CELL_LIBRARY:** `sky130_fd_sc_hd`
* **SYNTH_STRATEGY:** `AREA 0`
* **CLOCK_PERIOD:** `30`
* **FP_ASPECT_RATIO:** `1`
* **FP_CORE_UTIL:** `40`
* **FP_PDN_HPITCH:** `153.18`
* **FP_PDN_VPITCH:** `153.6`
* **GRT_ADJUSTMENT:** `0.3`
* **GRT_REPAIR_ANTENNAS:** `1`
* **MAX_FANOUT_CONSTRAINT:** `10`
* **PL_TARGET_DENSITY:** `0.55`
* **RUN_HEURISTIC_DIODE_INSERTION:** `1`

---

## Notes on the implementation

The leading-zero detection is implemented hierarchically using smaller blocks. This style is synthesizable and efficient, but synthesis may still map parts of the logic into ROM-like or mux-heavy structures depending on the coding style and optimization strategy.

The design is intended to be combinational, but physical design and synthesis can still restructure logic for area, timing, and routing efficiency.

---

## Repository structure

A typical setup for this project contains:

* RTL source files
* testbench
* simulation scripts
* OpenLane configuration
* synthesis reports
* timing reports
* routing reports
* final layout outputs
* signoff reports

---

## Example use cases

This project is useful for understanding:

* floating-point datapath design
* hardware normalization logic
* leading-zero detection
* RTL verification methodology
* ASIC backend flow
* OpenLane signoff metrics

---



## Author

Jagrat Kaushal

```
```
