# Digital FM Modulator

## Description

This repository contains a digital FM modulator project built from MATLAB scripts and FPGA-oriented HDL.

The codebase has two main parts:

- MATLAB utilities that generate lookup tables, command tables, and quick FM analysis plots.
- Verilog/VHDL modules that implement the modulator, UART/USB control path, and test benches.

## What It Does

At a high level, the project:

- Generates sine-wave lookup tables for FPGA memory initialization.
- Builds command/status `.coe` tables used by the UART control logic.
- Demonstrates FM modulation and demodulation in MATLAB.
- Implements a digital FM signal path in Verilog using lookup-table based phase accumulation.
- Provides a USB/UART control layer for configuring the modulator and moving data into the design.

## Repository Layout

```text
src/
  matlab/
    generate_command_tables.m
    generate_sine_table.m
    demo_fm_modulation.m
    output_frequency_calculator.m
    phase_comparator.m
  fpga/
    README.md
    fm_modulator/
      *.v
      *.coe
    usb_connection/
      *.v
      *.coe
generated/
  analysis/
    result.mat
```

## MATLAB Scripts

- `src/matlab/generate_sine_table.m`
  - Creates `SineMem.coe` for the FM lookup table.
- `src/matlab/generate_command_tables.m`
  - Creates the UART command, coefficient, and result message tables used by the FPGA control logic.
- `src/matlab/demo_fm_modulation.m`
  - Runs a MATLAB FM modulation/demodulation demo and writes audio examples into `generated/audio/`.
  - If `voice.mat` is present next to the script, it will use that audio. Otherwise it falls back to a synthetic test tone.
- `src/matlab/output_frequency_calculator.m`
  - Explores how output frequency changes with input increments.
- `src/matlab/phase_comparator.m`
  - Analysis helper for the phase-comparison behavior used by the design.

## FPGA Sources

- `src/fpga/fm_modulator/`
  - Standalone FM modulator modules and simulation files.
  - `modulator.v` and `FM_Mod.v` use sine lookup tables from `.coe` files.
- `src/fpga/usb_connection/`
  - UART and command-processing logic.
  - `top_module.v` connects the control path, modulator, ADC/DAC signals, and serial interface.

## Guide

## Regenerating Tables

From MATLAB, run the scripts in `src/matlab/` to regenerate the lookup tables.

The generated `.coe` files are written directly into the FPGA source folders so they can be used by the HDL project without extra copying.

## Notes

- `generated/analysis/result.mat` is a large analysis artifact, not a required source file.
- The repository keeps the original HDL naming style where it matters for module compatibility, but the top-level layout has been cleaned into `src/` for easier browsing.
- Some HDL files are legacy RTL variants, but the main integrated path is in `src/fpga/usb_connection/top_module.v`.

## License

Released under the MIT License. See [LICENSE](LICENSE).
