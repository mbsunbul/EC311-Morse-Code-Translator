# How the three sections work together

![Block diagram from slide 7](images/presentation-block-diagram.svg)

The diagram reuses the shapes, connections, and labels from slide 7 of the [final presentation](../EC311%20Final%20Presentation.pptx). The arrows show the signal flow at the section level. In the Verilog, [morse_project_top](../src/morse_project_top.v) connects those sections.

1. **Buttons and control.** [section1_input](../src/section1_input.v) turns button presses into events. It sends the current `pattern[4:0]` and `length[2:0]` to the decoder. Up, Down, or Enter can finish a letter.
2. **Decoder and storage.** [decoder_storage](../src/decoder_storage.v) looks up the letter and stores the ASCII byte. When Enter is pressed, the top module reads the stored bytes and hands them to the UART bridge. The controller clears the message after the bridge finishes.
3. **UART and laptop.** [part3_uart_bridge](../src/part3_uart_bridge.v) sends the decoded text. In the other direction, it takes laptop text, sends each character through [morse_encoder](../src/morse_encoder.v), and returns the pattern and length for Python to display and play.

![FPGA to laptop data flow](images/fpga-to-laptop.svg)

![Laptop to FPGA data flow](images/laptop-to-fpga.svg)

The [board wrapper](../src/morse_nexys4_top.v) connects the board pins and converts the active-low CPU Reset to the active-high reset used inside the design. The [constraint file](../constraints/morse_nexys4.xdc) assigns the pins and sets the 100 MHz clock.
