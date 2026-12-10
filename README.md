# Two-Way FPGA Morse Code Translator

Boston University · EC311 Introduction to Digital Logic Design · Fall 2026

**Team** · Zuheyb, Pasha, and Mohammed

[Final PowerPoint presentation](EC311%20Final%20Presentation.pptx)

## Demo video

**Demo video link pending.** Replace this placeholder with the public URL for the project demo. The course requires a video under 10 minutes that covers the design and team contributions and shows the system operating live.

## Overview

This project turns a sequence of dot and dash button presses into readable text and translates laptop text back into Morse code. Morse provides a compact way to demonstrate sequential logic, lookup tables, message storage, and serial communication in one design. The laptop interface makes the two directions visible by displaying decoded messages and rendering FPGA-generated Morse as text and audio.

| Direction | How it works | Supported input |
| --- | --- | --- |
| FPGA → laptop | Enter Morse with the board buttons. The FPGA decodes and buffers characters, then sends the message as ASCII for the Python terminal to display. | Morse for `A–Z` and `0–9`, plus word spaces. An unrecognized nonempty pattern becomes `?`. |
| Laptop → FPGA → laptop | Type a message in Python. The FPGA returns a Morse pattern and length for each character. Python displays the symbols and plays a 600 Hz tone for each dot or dash. | `A–Z` and spaces. The host uppercases input before validation. |

Each direction supports up to 32 characters, including spaces.

## Hardware and software

- Digilent Nexys A7-100T with a 100 MHz clock and Artix-7 part `xc7a100tcsg324-1`.
- A USB data cable connected to the board's USB-JTAG/UART port.
- AMD Vivado with Artix-7 device support. The verification below uses Vivado 2024.1.
- Windows with Python 3 and the `pyserial` package. The host imports Windows' built-in `winsound` module for audio.

The board wrapper and XDC retain their `nexys4` filenames. The assignment of the clock, reset, five buttons, 16 LEDs, and UART pins matches the [Digilent Nexys A7-100T master XDC](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-A7-100T-Master.xdc).

## Vivado setup and board programming

1. Open Vivado and create a new **RTL Project**. Use a separate project directory for generated files.
2. Add every `.v` file in [src/](src/) as a **Design Source**.
3. Add [constraints/morse_nexys4.xdc](constraints/morse_nexys4.xdc) as a **Constraint**.
4. Select the **Nexys A7-100T** board if its board definition is installed. Otherwise select part `xc7a100tcsg324-1`.
5. In the Design Sources hierarchy, set **`morse_nexys4_top`** as top. The XDC binds to this wrapper's ports. The wrapper converts the active-low board reset into the core's active-high reset.
6. Click **Generate Bitstream**, which runs synthesis and implementation as needed.
7. Connect and power the board. In **Hardware Manager**, choose **Open Target → Auto Connect**, then **Program Device** with the generated `morse_nexys4_top.bit`.
8. Press and release the board's **CPU Reset** button before entering a message.

## Run the laptop interface

From the repository root in Windows PowerShell, with Python on your path:

```powershell
python -m pip install pyserial
python host/morse_interface.py
```

1. When prompted, enter the board's serial port, such as `COM3`. If several ports are listed, compare them before and after connecting the board.
2. Choose **1** for **English → Morse + Audio**. Enter a message such as `SOS HI` and wait for the Morse display and audio.
3. Choose **2** for **Morse → English**. Enter symbols on the FPGA and press **Center** to send. Type `Q` in the terminal to return to the menu.
4. Choose **3** to exit and release the serial port.

## FPGA controls

| Button | Action |
| --- | --- |
| Left | Append a dot. |
| Right | Append a dash. |
| Up | Decode and save the current letter if it contains symbols. |
| Down | Save any pending letter and append a word space if there is room. |
| Center | Save any pending letter and send the buffered message. The controller clears the message after transmission. |
| CPU Reset | Reset the translator and clear input and message state. |

LEDs 0–4 indicate how many symbols are in the current letter. LEDs 8–12 show the stored pattern bits for occupied positions, with a lit bit for a dash. The newest symbol occupies bit 0, displayed on LED 8. LED 15 indicates the controller's transmit wait state. To send `HI`, press Left four times, Up, Left twice, and Center.

## System architecture

```mermaid
flowchart LR
    Buttons["Board buttons"] --> Input["Section 1 · Button input and control"]
    Input -->|"pattern, length, letter and space events"| Storage["Section 2 · Decoder and storage"]
    Input -->|"send request"| Core["morse_project_top · Message capture"]
    Storage -->|"ASCII bytes and message length"| Core
    Core -->|"packed message and send pulse"| UART["Section 3 · UART bridge"]
    UART -->|"busy / idle"| Core
    Core -->|"send done"| Input
    UART -->|"ASCII character"| Encoder["Morse encoder"]
    Encoder -->|"pattern, length, valid"| UART
    UART <-->|"USB UART"| Laptop["Python terminal and audio"]
```

The input stage synchronizes and debounces each push button, converts a press into a one-clock pulse, and builds a five-bit pattern with a separate symbol count. At a letter boundary, `decoder_storage` looks up the combination of count and pattern and appends the resulting ASCII byte. On send, the core reads the stored bytes, packs them for the UART bridge, and waits for the bridge before signaling the input controller to clear the message. In the reverse direction the bridge collects a host frame, passes each accepted byte to the combinational encoder, and serializes the returned pairs.

### UART protocol

Both endpoints use **9600 baud, 8 data bits, no parity, and 1 stop bit (8N1)**. UART data bits travel least-significant bit first. The table shows on-wire frame bytes in hexadecimal.

| Frame | Start | Payload | End |
| --- | --- | --- | --- |
| Laptop text request | `02` | Up to 32 uppercase ASCII letters or spaces | `03` |
| FPGA decoded text | `B1` | Buffered ASCII, up to 32 characters | `B2` |
| FPGA Morse response | `A1` | One pattern byte followed by one length byte per character | `A2` |

Morse patterns are right-aligned. Read from bit `length - 1` down to bit 0, with `0` for dot and `1` for dash. A space is the pair `00 00`. For example, sending `02 41 03` for `A` yields `A1 01 02 A2`, which Python displays as `.-`.

## Repository layout

```text
.
├── src/                           FPGA design sources
├── testbenches/                   Vivado behavioral simulations
├── constraints/
│   └── morse_nexys4.xdc           Board pins and 100 MHz clock
├── host/
│   └── morse_interface.py         Windows laptop interface
├── EC311 Final Presentation.pptx
├── README.md
└── .gitignore
```

| File | Module or role |
| --- | --- |
| [morse_nexys4_top.v](src/morse_nexys4_top.v) | `morse_nexys4_top` wraps the translator for the board and inverts CPU Reset. |
| [morse_project_top.v](src/morse_project_top.v) | `morse_project_top` connects input, storage, encoding, and UART. Its capture FSM copies the buffered message into a packed vector. |
| [section1_input.v](src/section1_input.v) | `section1_input` ties button events to the control FSM, letter builder, and LEDs. |
| [button_input.v](src/button_input.v) | `button_input` instantiates one debounce and pulse chain per push button. |
| [debouncer.v](src/debouncer.v) | `debouncer` synchronizes the input and requires a stable level for about 10 ms at 100 MHz. |
| [single_pulse.v](src/single_pulse.v) | `single_pulse` emits a one-clock pulse on a debounced rising edge. |
| [control_fsm.v](src/control_fsm.v) | `control_fsm` sequences Typing → Send → Wait → Clear. |
| [letter_builder.v](src/letter_builder.v) | `letter_builder` shifts in dots and dashes and tracks up to five symbols. |
| [led_display.v](src/led_display.v) | `led_display` maps symbol count, pattern, and busy status onto board LEDs. |
| [decoder_storage.v](src/decoder_storage.v) | `decoder_storage` decodes pattern/length pairs and stores up to 32 ASCII bytes. |
| [morse_encoder.v](src/morse_encoder.v) | `morse_encoder` maps ASCII to pattern, length, and validity. The lookup includes letters, digits, and space. |
| [part3_uart_bridge.v](src/part3_uart_bridge.v) | `part3_uart_bridge` handles message framing and buffering. `uart_byte_tx` serializes bytes and `uart_byte_rx` samples incoming frames. |
| [dff.v](src/dff.v) | `dff` is a D flip-flop with active-high asynchronous reset. |
| [mux2.v](src/mux2.v) | `mux2` is a gate-level two-input multiplexer used by the letter builder. |
| [morse_interface.py](host/morse_interface.py) | Lists serial ports, validates and frames outbound text, parses returned messages, formats Morse, and plays audio. |

## Team contributions

The presentation's block diagram (slide 7) credits the following project sections.

| Team member | Project section |
| --- | --- |
| Pasha | Buttons and control |
| Zuheyb | Decoder and storage |
| Mohammed | UART and laptop interface |

The presentation credits Lab 3 for the debouncer and single-pulse circuits and Lab 1 for the multiplexer.

## Testing

In Vivado, add all files in [testbenches/](testbenches/) as **Simulation Sources**. Select a bench as the simulation top, choose **Run Simulation → Run Behavioral Simulation**, and run until `$finish` (enter `run all` in the simulator Tcl console as needed). Keep `morse_nexys4_top` as the design top for synthesis.

| Testbench | What to check | Vivado 2024.1 result |
| --- | --- | --- |
| [control_fsm_tb.v](testbenches/control_fsm_tb.v) | Inspect state and output transitions under Enter, send completion, and reset. | Trace showed the expected Typing → Send → Wait → Clear sequence and reset. |
| [letter_builder_tb.v](testbenches/letter_builder_tb.v) | Inspect pattern shifting, length, the five-symbol limit, clear, and reset. | Trace showed the expected values and held the pattern on a sixth press. |
| [sections_1_2_tb.v](testbenches/sections_1_2_tb.v) | Check simulated switch bounce, stored text, busy gating, and clear after send completion. | Printed `SOS HI`, retained it during busy, and cleared it on completion. |
| [morse_project_top_tb.v](testbenches/morse_project_top_tb.v) | Check UART frame bytes for a 32-character request covering all 26 letters and a space, button-entered text, and repeated transfers. | Self-checking bench printed `PASS`. |

**FPGA build.** Vivado 2024.1 elaborated, synthesized, placed, and routed `morse_nexys4_top` for `xc7a100tcsg324-1` and generated a bitstream. The routed design met the specified 100 MHz timing constraint with +3.419 ns worst setup slack and +0.104 ns worst hold slack. The XDC does not specify external I/O delays. The final design-rule check reported zero errors and one warning for unset `CFGBVS` and `CONFIG_VOLTAGE` properties. Synthesis also warned about the UART receive buffer's set/reset priority and implemented that buffer in registers.

**Host check.** A Python check with a mocked serial port verified syntax, framing, parsing, input validation, the message length limit, and Morse formatting. Physical board operation, real USB serial traffic, and audible playback require a hardware check.

For a hardware smoke test, select laptop mode 2 and send `HI` with the FPGA buttons. Then select mode 1 and send `SOS HI`; expect `... --- ... / .... ..` and the corresponding audio.

## Limitations and development challenges

- The button path uses separate dot and dash buttons. Press duration has no Morse meaning. The debouncer addresses mechanical switch bounce.
- The FPGA stores five symbols per letter and ignores additional symbols until the next letter. The message buffer stops accepting characters when all 32 slots are occupied.
- The slides list digit support broadly. The FPGA decoder and standalone encoder include `0–9`, but the laptop input path accepts only letters and spaces in both Python and the bridge. Slide 16 describes the Python program as in progress. The supplied script's packet handling was checked with a mock.
- UART uses start and end markers without a checksum or an acknowledgment from the laptop. The host waits up to 15 seconds for a Morse response.
- The board's active-low CPU Reset and the design's active-high internal reset required a polarity conversion in the board wrapper. The press-triggered input and serial counters also operate on different time scales, so simulation uses shortened debounce and UART timing parameters.

## AI Use

Throughout the development of our project, we used AI tools such as ChatGPT and Codex to assist with our individual sections, integrate our modules into a complete system, and troubleshoot issues that arose during development. AI also helped us improve portions of our code, debug integration and communication issues, and organize and document our final project.