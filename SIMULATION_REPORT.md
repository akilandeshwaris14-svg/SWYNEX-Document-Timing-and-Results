# Task 4 - Simulation Report: Timing and Results (Digital Controller, simulated)

All data is **synthetic** (fictional practice case). No credentials or personal data.
**No physical signoff:** this report covers functional (RTL) simulation only. It is not static timing analysis, synthesis, place-and-route or silicon signoff.

## 1. Objective
Document the waveforms and timing assumptions of the simulated digital controller built in Tasks 1 to 3, and record the simulation results with evidence.

Design under test (`controller.v`): `out <= (NOT reset) AND enable AND input_a AND input_b`, sampled on the rising clock edge.

## 2. Original-to-output workflow
`practice-data.csv` (original, unchanged) -> `tb_controller.v` (16 `run_case` lines, same order and values, plus 5 extra synthetic steps) -> simulation of `controller.v` -> `Simulation_log.txt` and `dump.vcd` waveform -> `timing_table.csv` (schedule) and `reference_timing_diagram.png` -> this report and `validation.csv`.

## 3. Tools and setup
- EDA Playground, Icarus Verilog 12.0, compile options `-Wall -g2012`
- Testbench box: `tb_controller.v`; design box: `controller.v`
- Waveform viewer: EPWave (option "Open EPWave after run")
- Change from Task 3: the testbench now writes `dump.vcd` (EDA Playground reads this name). Nothing else in the logic changed.

## 4. Timing assumptions (without physical signoff)
| Item | Assumption |
|---|---|
| Clock | 10 ns period, 50% duty, starts low, first rising edge at 5 ns |
| Delays | Zero-delay RTL simulation. No gate, wire or clock-to-q delay modelled |
| Input changes | Inputs change 1 ns after the previous check, which is 9 ns before the next rising edge |
| Sampling | The DUT samples inputs on the rising clock edge |
| Output | Registered: changes at the rising edge, one clock after inputs are applied |
| Check point | The testbench compares output 1 ns after each rising edge |
| Reset | Synchronous, active-high, highest priority |
| Unknown output | Output is `x` before the first rising edge (register not yet initialised) |
| Setup / hold | Not modelled and not verified |
| Missing input | An unknown (`x`) input is not replaced; it propagates to the output |

## 5. Timing schedule
The testbench runs 21 steps (T01 to T16 from `practice-data.csv`, then X01 to X03 extra synthetic cases). Step k has its rising edge at `5 + 10 x (k-1)` ns and is checked 1 ns later. The full table is in `timing_table.csv`. Key points:

| Step | Case | Inputs (reset, enable, a, b) | Clock edge | Checked | Expected out |
|---|---|---|---|---|---|
| 8 | T08 | 0, 1, 1, 1 | 75 ns | 76 ns | 1 |
| 16 | T16 | 1, 1, 1, 1 | 155 ns | 156 ns | 0 |
| 17 | X01_MISSING | 0, 1, 1, x | 165 ns | 166 ns | x |
| 18 | X02_ON | 0, 1, 1, 1 | 175 ns | 176 ns | 1 |
| 19 | X02_ENDROP | 0, 0, 1, 1 | 185 ns | 186 ns | 0 |
| 20 | X03_ON | 0, 1, 1, 1 | 195 ns | 196 ns | 1 |
| 21 | X03_RESET | 1, 1, 1, 1 | 205 ns | 206 ns | 0 |

## 6. Waveforms
- `reference_timing_diagram.png` is a **reference diagram predicted from the specification**. It is not simulator output.
- `epwave_waveform.png` is the **actual waveform from EPWave** for the same run. Compare it with the reference diagram. In both, the output rises at 75 ns (T08), is `x` from 165 ns to 175 ns (X01_MISSING), is high at 175 ns, low at 185 ns, high at 195 ns and low at 205 ns (X03_RESET).

## 7. Results
- Correct design: `SUMMARY total=21 passed=21 failed=0` and `ALL TESTS PASSED` (`Simulation_log.txt`).
- Negative control (`controller_buggy.v`, reset ignored): `SUMMARY total=21 passed=19 failed=2`, failing on T16 and X03_RESET (`Simulation_log_buggy.txt`). This shows the testbench detects a real bug.
- Timing consistency: the schedule predicts the last check at 206 ns. The simulator reported `$finish called at 206000 (1ps)`, which is 206 ns, so the schedule matches the simulation.

Validation tests (details in `validation.csv`):
| ID | Case | Expected | Observed | Result |
|---|---|---|---|---|
| T01 | Normal input (X02_ON, 176 ns) | out=1 | out=1 | PASS |
| T02 | Missing input (X01_MISSING, 166 ns) | out=x | out=x | PASS |
| T03 | Constraint violation, reset with all inputs 1 (X03_RESET, 206 ns) | out=0 | out=0 | PASS |
| T04 | Timing consistency | ends at 206000 ps | 206000 ps | PASS |

## 8. Limitations
- Functional simulation only. No static timing analysis, synthesis, clock-period or setup/hold checks, and no physical signoff.
- Only the 16 supplied combinations plus 5 extra synthetic steps were run.
- The testbench has the CSV rows typed in as constants; it does not read the CSV file at run time.
- `reference_timing_diagram.png` is generated from the specification, not from the simulator. Use `epwave_waveform.png` as the observed waveform.
