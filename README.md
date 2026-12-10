# Two-Way FPGA Morse Code Translator

**Boston University — EC311: Digital Logic Design**\
**Fall 2026 | Final Project**

**Team Members:** Pasha Mirghavamedin, Zuheyb Mohamud, and Mohammed Sunbul

![Verilog](https://img.shields.io/badge/RTL-Verilog-137477) ![Nexys A7-100T](https://img.shields.io/badge/FPGA-Nexys%20A7--100T-364e70) ![Python 3](https://img.shields.io/badge/Host-Python%203-315a8c)

[Final PowerPoint presentation](EC311%20Final%20Presentation.pptx)

[Demo](#demo-video) · [How it works](#how-it-works) · [Created vs. Implemented](#created-vs-implemented) · [Setup](#setup) · [Controls](#board-controls) · [Testing](#testing) · [Challenges and Successes](#challenges-and-successes) · [Repository](#repository-layout) · [AI Use](#ai-use)

## Demo video

[Watch our final project demonstration](https://drive.google.com/file/d/1mNIIQFmQeXoWQExyEcc5HJdj-qXewGZA/view)

The video includes a live demonstration of both translation directions and a walkthrough of our three main project sections.

## How it works

We built a translator that works in two directions. Enter dots and dashes with the FPGA buttons and read the decoded text on a laptop. Type text on the laptop and the FPGA sends back Morse code for the Python program to display and play. We chose Morse because dots and dashes are a natural fit for digital logic and give us a way to connect the gates, registers, state machines, and lookup tables we used in class.

![Presentation block diagram showing Buttons and control, Decoder and storage, and UART and laptop](docs/images/presentation-block-diagram.svg)

*Expanded system block diagram based on slide 7 of our presentation.*

| Project section | Team member | What it does |
| --- | --- | --- |
| [1. Buttons and control](docs/input_and_control.md) | Pasha Mirghavamedin | Cleans up button presses, builds the current letter, updates the LEDs, and starts transmission when Enter is pressed. |
| [2. Decoder and storage](docs/encoding_and_decoding.md) | Zuheyb Mohamud | Looks up each completed Morse letter and stores up to 32 characters, including spaces. |
| [3. UART and laptop](docs/uart_protocol.md) | Mohammed Sunbul | Sends messages over USB UART at 9600 baud. The [Python program](docs/python_interface.md) displays decoded text and plays returned Morse code. |

See [system architecture](docs/architecture.md) for the two signal paths and their Verilog modules.

### What the presentation covers

- **Characters.** Slides 5 and 16 list letters and digits. The FPGA button path decodes A–Z and 0–9. The laptop path accepts A–Z and spaces because both Python and the UART bridge filter the input. An invalid nonempty button sequence is stored as `?`.
- **Lookup tables.** Slide 9's notes describe the lookup in reverse. The implementation has two separate tables with matching Morse mappings, one to decode and one to encode.
- **Python status.** Slide 16 lists Python as in progress. The Python interface was later verified as part of the complete system on the FPGA board.
- **Timing and reset.** As shown on slide 16, separate dot and dash buttons replace telegraph press timing. The board's active-low CPU Reset is inverted in the top module because the design uses active-high reset.

## Created vs. Implemented

### What We Implemented

- Standard Morse code encoding and decoding.
- UART serial communication at 9600 baud.
- Standard Morse code timing for dots, dashes, and pauses.
- Digital logic concepts covered in EC311, including finite state machines, registers, multiplexers, and combinational logic.
- Existing Python libraries for serial communication and audio playback.

### What We Created

- A project-specific system architecture integrating both directions of Morse code translation.
- A button-based input and LED feedback system designed for our FPGA.
- A control FSM and message storage system tailored to our translator.
- A custom message framing scheme for exchanging English and Morse messages between the FPGA and laptop.
- An integrated hardware and software interface supporting text input, translation, display, and audio playback.

Our main design contribution was not inventing a new communication standard or translation algorithm, but designing and integrating existing technologies into a functional two-way FPGA Morse code translator.

## Setup

Use a Digilent Nexys A7-100T, a USB data cable, Vivado with Artix-7 support, and Windows with Python 3. The board clock is 100 MHz. Install the Python dependency from `requirements.txt`.

### Automated Vivado build

From the repository root in PowerShell with Vivado on PATH:

```powershell
vivado -mode batch -source (Resolve-Path vivado/build.tcl).Path
vivado -mode batch -source (Resolve-Path vivado/program.tcl).Path
```

The build writes `build/implementation/morse_nexys4_top.bit`. The second command needs the connected FPGA powered on.

### Manual Vivado setup

1. Create an RTL project for Nexys A7-100T or select part `xc7a100tcsg324-1`.
2. Add all 14 files in [src/](src/) as Design Sources and add [morse_nexys4.xdc](constraints/morse_nexys4.xdc) as a Constraint.
3. Set `morse_nexys4_top` as the design top and select **Generate Bitstream**.
4. Connect and power the board. In Hardware Manager, select **Open Target → Auto Connect** and **Program Device** with the generated bitstream. Press and release CPU Reset.

### Laptop interface

```powershell
python -m pip install -r requirements.txt
python host/morse_interface.py
```

Select the board's COM port. Choose **1** to send English text and hear the returned Morse. For example, `SOS HI` becomes `... --- ... / .... ..`. Choose **2** to receive decoded text from the buttons. Press Center on the FPGA to send the message and type `Q` in the terminal to return to the menu. Choose **3** to exit.

## Board controls

| Button | Action |
| --- | --- |
| Left | Enter a dot. |
| Right | Enter a dash. |
| Up | Decode and save the current letter. |
| Down | Save any pending letter and add a word space if there is room. |
| Center (Enter) | Save any pending letter and send the message. The buffer clears after sending. |
| CPU Reset | Clear the translator. |

To send **HI**, press Left four times and Up, then Left twice and Up, then Center. LEDs 0–4 show how many symbols you have entered. LEDs 8–12 show the pattern, with a lit bit for a dash and the newest symbol at LED 8. LED 15 shows that the controller is waiting for transmission to finish. Each letter can hold five symbols and each message can hold 32 characters.

## Testing

The [results](results/README.md) include four simulation logs, a waveform drawn from the control FSM trace, a Python mock test, and Vivado build, timing, utilization, and design-rule reports.

- **Simulation.** The self-checking bidirectional UART bench passed. The other three benches produced the expected traces for the control FSM, letter builder, and button-to-storage path.
- **FPGA build.** Vivado 2024.1 generated a bitstream. At 100 MHz, worst setup slack was **+3.419 ns** and worst hold slack was **+0.104 ns**. The build used **1,034 LUTs** and **1,247 flip-flops**, with zero block RAM and DSPs. See the results for the configuration-voltage and synthesis warnings.
- **Laptop.** The mocked serial test checked the frame format, input limits, parsing, and timing requested for audio.
- **Hardware verification.** The complete system was successfully tested on the Nexys A7-100T FPGA, including both translation directions, USB UART communication, and Morse code audio playback.

To reproduce the simulations, put Tcl 8.6+ and the Vivado tools on PATH and run `tclsh (Resolve-Path vivado/simulate.tcl).Path`. In Vivado, you can also add [testbenches/](testbenches/) as Simulation Sources and run each bench as the simulation top. See [troubleshooting](docs/troubleshooting.md) for common setup issues.

## Challenges and Successes

### Challenges

One of our main challenges was integrating the three sections of our project, since we initially worked on them separately. We had to make sure that our modules were compatible and that signals were being passed correctly between them.

Another challenge was establishing communication between the FPGA and the Python interface through UART, particularly when expanding our project from a one-way decoder to a two-way translator. We also encountered issues in Vivado during development that required debugging and modifications to our code.

### Successes

- Expanded our original Morse code decoder into a two-way Morse code translator.
- Successfully integrated our three individual sections into one complete design.
- Implemented Morse code audio playback through the Python interface.
- Verified our design through Verilog testbenches and successfully generated the FPGA bitstream while meeting timing requirements.

Overall, this project allowed us to apply several concepts we learned throughout EC311, including finite state machines, registers, combinational logic, and sequential logic, while also gaining experience with hardware and software integration.

## Repository layout

| Path | Contents |
| --- | --- |
| [src/](src/) | Verilog design modules |
| [testbenches/](testbenches/) | Four Verilog testbenches |
| [constraints/](constraints/) | Board pin assignments and clock constraint |
| [host/](host/) | Windows Python interface |
| [docs/](docs/) | Technical notes and diagrams |
| [results/](results/) | Verification evidence and reproduction steps |
| [vivado/](vivado/) | Build, programming, and simulation scripts |
| [requirements.txt](requirements.txt) | Python serial dependency |

## AI Use

Throughout the development of our project, we used AI tools such as ChatGPT, Claude, and Codex to assist with code generation, debugging, and integration. Since we initially worked on our three sections separately, AI was particularly helpful when combining our individual modules, resolving compatibility issues, and making sure the different sections communicated correctly.

We also used AI to help troubleshoot issues in Vivado, develop testbenches, understand simulation results, and improve communication between the FPGA and the Python interface.

Additionally, AI helped us better understand parts of our implementation, explore different solutions to problems we encountered, and identify areas that needed further development or improvement.
