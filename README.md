# Task 4 - Document Timing and Results (Digital Controller, simulated)

All data is **synthetic** (fictional practice case). No credentials or personal data. Functional simulation only: **no physical signoff**.

The main deliverable is **`SIMULATION_REPORT.md`**: waveforms, timing assumptions, results and limitations.

## Files (all in the repo root)
- `SIMULATION_REPORT.md` - the simulation report (deliverable)
- `reference_timing_diagram.png` - reference diagram predicted from the specification
- `epwave_waveform.png` - actual EPWave waveform from the simulation
- `timing_table.csv` - step-by-step timing schedule
- `controller.v` - design under test
- `tb_controller.v` - testbench (writes `dump.vcd`)
- `controller_buggy.v` - intentionally wrong design (negative control)
- `Simulation_log.txt`, `Simulation_log_buggy.txt` - simulator logs
- `validation.csv` - expected / observed / pass-fail / evidence
- `practice-data.csv`, `data-dictionary.csv`, `validation-template.csv` - original inputs, unchanged

## How to run
EDA Playground, Icarus Verilog 12.0, compile options `-Wall -g2012`, tick **Open EPWave after run**. Paste `tb_controller.v` in the testbench box and `controller.v` in the design box, click Run.
Locally: `iverilog -g2012 -o sim.out controller.v tb_controller.v && vvp sim.out` (writes `dump.vcd`).

## Result
All 21 tests passed on the correct design; the buggy design failed 2 as expected. See `SIMULATION_REPORT.md`.
