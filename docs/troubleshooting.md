# Troubleshooting

| Symptom | Check |
| --- | --- |
| Vivado reports unresolved modules | Add all 14 files in `src/` as Design Sources. Keep benches under Simulation Sources. Set the synthesis top to `morse_nexys4_top`. |
| Board or part is unavailable | Install Artix-7 support. Select Nexys A7-100T or its exact part `xc7a100tcsg324-1`. Add the included XDC. |
| Hardware Manager finds no target | Verify board power and the USB data cable on the programming port. Check that Vivado cable drivers are installed and other hardware sessions are closed. |
| COM port missing or access denied | Compare Windows Device Manager ports before and after connection. Close serial monitors and other copies of the host. |
| Host reports missing `serial` | Run `python -m pip install -r requirements.txt` using the same interpreter that launches the menu. |
| No Morse response | Check the COM port, program the correct bitstream, reset the board, and retry a single request such as `A`. A serial monitor must use 9600 8N1 and the binary [packet format](uart_protocol.md). |
| Unexpected button output | Hold and release each button distinctly. Up commits a letter, Down commits it and adds space, and Center commits and sends. More than five symbol presses do not extend a letter. |
| Text appears but audio is silent | Check Windows audio output and volume. The host uses `winsound.Beep` and requires Windows. |
| Vivado warns about configuration voltage | See the [recorded DRC](../results/implementation/drc.rpt). The supplied XDC leaves configuration-bank voltage properties unset. |
