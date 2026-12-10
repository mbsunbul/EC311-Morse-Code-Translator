# Verification results

The evidence below comes from Vivado 2024.1 and a Python mock of the existing host interface. The verification covers behavioral simulation, the constrained FPGA build, and software packet handling. The completed system was also tested on the Nexys A7-100T FPGA in both translation directions, including USB UART communication and Morse code audio playback.

## Behavioral simulation

| Bench | Evidence type | Observed result |
| --- | --- | --- |
| [control_fsm_tb](simulation/control_fsm_tb.txt) | Inspected monitor trace | Enter advanced through Send and Wait. Send completion pulsed Clear and returned the controller to Typing. Reset returned it to Typing during a later send. |
| [letter_builder_tb](simulation/letter_builder_tb.txt) | Inspected monitor trace | The pattern and count shifted as expected, stopped at five symbols, and cleared on the clear and reset cases. |
| [sections_1_2_tb](simulation/sections_1_2_tb.txt) | Inspected printed trace | Bounced inputs produced `SOS HI`. Busy blocked editing, and send completion emptied storage. |
| [morse_project_top_tb](simulation/morse_project_top_tb.txt) | Self-checking byte comparisons | Printed PASS for both UART directions, an input of 32 characters with A–Z and a space, and repeated transfers. |

![Control FSM waveform reconstructed from the simulator trace](simulation/control-fsm-waveform.svg)

The waveform plots timestamped values printed by the control testbench. The excerpts retain the simulation output from the time-resolution line through `$finish`. The integration bench uses shortened UART and debounce timing for behavioral simulation.

## FPGA implementation

The target is `xc7a100tcsg324-1`, with `morse_nexys4_top` as the top and a 10 ns input clock. The build procedure synthesizes, places, routes, checks design rules, and writes the bitstream.

- [Synthesis and implementation summary](implementation/build-summary.txt)
- [Routed timing summary](implementation/timing_summary.rpt)
- [Post-route utilization](implementation/utilization.rpt)
- [Routing status](implementation/route_status.rpt)
- [Design-rule check](implementation/drc.rpt)

The automated run generated a bitstream and routed all 1,999 routable nets with zero routing errors. At 100 MHz the worst setup slack was **+3.419 ns** and the worst hold slack was **+0.104 ns**. External I/O delays are unspecified in the original XDC. The final DRC reported one warning for unset configuration-bank voltage properties and zero errors. Synthesis warned about set/reset priority on the UART receive buffer and implemented the buffer in registers.

| Resource | Used | Available | Utilization |
| --- | ---: | ---: | ---: |
| Slice LUTs (all logic) | 1,034 | 63,400 | 1.63% |
| Slice flip-flops | 1,247 | 126,800 | 0.98% |
| LUTs used as memory | 0 | 19,000 | 0% |
| Block RAM tiles | 0 | 135 | 0% |
| DSP slices | 0 | 240 | 0% |
| Bonded I/O blocks | 25 | 210 | 11.90% |
| Global clock buffers | 1 | 32 | 3.13% |

## Python mock

[Mock test script](simulation/mock_serial.py) and [recorded output](simulation/python-mock.txt). The test runs the existing host code against scripted byte streams, checks the outbound frame and formatted response, and checks the requested tone lengths and pauses with audio and sleep mocked.

## Reproduce

Run these commands from the repository root with the Vivado 2024.1 tools on PATH and Tcl 8.6+ for simulation.

```powershell
tclsh (Resolve-Path vivado/simulate.tcl)
vivado -mode batch -source (Resolve-Path vivado/build.tcl)
python results/simulation/mock_serial.py
```

Vivado generates the reports and bitstream under `build/implementation/`. XSim writes per-bench logs under `build/simulation/`. The recorded reports here are text evidence and exclude bitstreams, simulation databases and other generated directories.
