# Python program

The [laptop program](../host/morse_interface.py) uses `pyserial` to find and open the board's COM port at 9600 baud. It runs on Windows because it uses `winsound` to play tones. See the [setup steps](../README.md#laptop-interface) for installation and menu options.

For English-to-Morse, the program uppercases the message and checks for letters, spaces, and a maximum length of 32 characters. It sends the text in a [UART frame](uart_protocol.md). A background thread reads the board's reply and sends completed messages to the menu. Button messages are printed as ASCII. Morse messages are shown as symbols with a slash between words.

The program plays dots for 150 ms and dashes for 450 ms at 600 Hz. Pauses between symbols, letters, and words use one, three, and seven dot lengths. Slide 16 lists Python as in progress. The laptop interface was later verified with the physical FPGA, including USB UART communication and audio playback. The [mock test](../results/README.md#python-mock) also checked message handling and requested tone timing.
