#### GPU-Inspired SIMD Execution Unit (RTL)



##### Overview



This project implements a GPU-inspired SIMD execution unit in SystemVerilog, focusing on microarchitectural concepts used in modern GPU and CPU compute pipelines.

The design emphasizes correctness, control-datapath separation, backpressure handling, and verification, rather than raw feature count.



The execution unit supports vector operations across multiple lanes, opcode-based instruction decoding, per-lane masking, multi-cycle execution, and valid/ready handshaking.

The entire design is verified using a self-checking testbench and waveform analysis.



##### Key Features



* Parameterized SIMD datapath (configurable lanes and data width)
* Opcode-based instruction decoding
* Per-lane masking via gated write-back
* Multi-cycle execution support for variable-latency operations
* Valid/ready backpressure to prevent data corruption
* Control and datapath separation for clean architecture
* Synchronous reset and NOP instruction
* Verified using SystemVerilog testbench, assertions, and GTKWave



##### Architecture Overview



The design is divided into two primary blocks:



###### Control Unit



The control unit is responsible for:



* Instruction validity tracking
* Valid/ready handshake management
* Pipeline stall and backpressure handling
* Commit control for datapath updates
* Instruction semantics such as NOP and multi-cycle operations



The control logic ensures that results are committed only when downstream logic is ready, modeling realistic pipeline behavior.



###### Datapath



The datapath implements:



* SIMD arithmetic and logic operations
* Per-lane write control using a lane mask
* Register-based result storage
* Parameterized vector width and lane count



The datapath does not interpret instruction flow or timing.

It executes only when enabled by the control unit.



##### Instruction Set



Opcode	Instruction	Latency	Description

00	VADD	1 cycle	Vector addition

01	VMUL	Multi-cycle	Vector multiplication (variable latency)

10	VAND	1 cycle	Bitwise AND

11	NOP	1 cycle	No operation (control-only)



##### Lane Masking Semantics



Each SIMD lane has an associated mask bit:



* lane\_mask\[i] = 1 → lane may update
* lane\_mask\[i] = 0 → lane retains previous value



Lane masking is implemented by gating register writes in the datapath.

It does not trigger recomputation, and it does not override pipeline stalls.



"Masking affects which lanes write during commit,

while backpressure controls whether any lane may commit."



This matches how masking and predication are handled in real GPU architectures.



##### Backpressure and Handshaking



The execution unit uses a valid/ready protocol:



* in\_valid / in\_ready for instruction acceptance
* out\_valid / out\_ready for result delivery



If out\_ready is deasserted:



* The pipeline stalls
* No result registers update
* All SIMD lanes retain their current values



This prevents partial updates and ensures precise architectural state.



##### Reset and NOP Handling



* A synchronous active-high reset initializes all pipeline state
* The NOP instruction advances the pipeline without modifying datapath state
* Reset and NOP handling demonstrate control-only instruction behavior



##### Verification Strategy



The design is verified using:



* Directed instruction tests for all opcodes
* Tests covering stalls, reset behavior, masking, and multi-cycle execution
* Assertions to ensure outputs remain stable during backpressure
* Waveform inspection using GTKWave



The verification environment is designed to catch deadlocks, overwrite bugs, and handshake errors, mirroring real RTL verification practices.



##### Simulation Instructions



>>iverilog -g2012 -o sim/top.vvp rtl/\*.sv tb/tb\_top.sv

>>vvp sim/top.vvp

>>gtkwave sim/wave.vcd



##### Design Philosophy



This project prioritizes:



* Correct microarchitectural behavior over visual tricks
* Clear separation of responsibilities between control and datapath
* Conservative commit logic to model real hardware pipelines
* Explainability in interviews and design reviews



The execution unit is intentionally scoped to demonstrate hardware thinking, not to emulate a full GPU.



###### What This Project Is (and Is Not)



This project is:



* A GPU-inspired SIMD execution unit
* A demonstration of pipeline control, masking, and verification
* Suitable for RTL / silicon / microarchitecture interviews



This project is not:



* A full GPU
* A CUDA runtime
* A performance-optimized accelerator



Author Notes



This project was built incrementally with a focus on understanding architectural trade-offs, debugging handshake deadlocks, and validating correctness through waveform-level analysis.

