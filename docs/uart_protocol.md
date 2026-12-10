# Section 3 · UART and laptop

![How the letter A is sent, from slide 10](images/presentation-uart-byte.svg)

The byte diagram reuses slide 10 of the [final presentation](../EC311%20Final%20Presentation.pptx). The [UART modules](../src/part3_uart_bridge.v) use 9600 baud, eight data bits, no parity, and one stop bit. A low start bit comes first, then the eight bits from lowest to highest, then a high stop bit. A counter sets the bit time from the 100 MHz board clock. The transmitter signals when a byte is done, and the receiver checks the stop bit before marking a byte as valid.

![Three UART message formats](images/uart-packets.svg)

| Direction | Bytes in hexadecimal | Meaning |
| --- | --- | --- |
| Laptop → FPGA | `02 41 20 54 03` | Request to translate `A T` |
| FPGA → laptop, Morse | `A1 01 02 00 00 01 01 A2` | Pattern and length for each character, displayed as `.- / -` |
| FPGA → laptop, decoded text | `B1 48 49 B2` | ASCII message `HI` |

The bytes on either end mark one complete message. A Morse response sends one pattern byte and one length byte per character. The bridge stores at most 32 accepted characters per laptop request. The FPGA waits for transmission to finish before clearing a button message. The laptop sends one request at a time and waits for a Morse reply. The link does not send a checksum or a separate acknowledgment.
