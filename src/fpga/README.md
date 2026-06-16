# FPGA Sources

This folder contains the HDL used by the digital FM modulator project.

## Main Build Path

The primary integration path is:

- `usb_connection/top_module.v`
- `usb_connection/settings.v`
- `usb_connection/usart_hardwere.v`
- `usb_connection/BCD_to_binary.v`
- `usb_connection/phase_detector.v`
- `usb_connection/FM_mod.v`

The `usb_connection` tree ties together UART control, command parsing, and the FM modulation output path.

## FM Modulator Sources

The `fm_modulator` folder contains the lower-level FM waveform generation modules and lookup-table based examples.

The lookup tables live alongside the RTL as `.coe` files and are regenerated from the MATLAB scripts in `src/matlab/`.

## Notes

- Legacy simulation and test bench files were removed to keep the repository focused on the buildable source path.
- Some file names intentionally preserve the original project naming so they continue to match module references inside the HDL.
