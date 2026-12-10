# Section 2 · Decoder and storage

![How dot-dash input becomes a stored letter](images/morse-storage.svg)

A dot is stored as `0` and a dash as `1`. Each new symbol shifts the pattern left and enters bit 0. The length tells the lookup how many bits to read, including any leading dots. For example, `A` (`.-`) has pattern `00001` and length 2.

[decoder_storage](../src/decoder_storage.v) looks up `{length, pattern}`, as shown on slide 12. Its combinational table covers A–Z and 0–9. An invalid nonempty pattern becomes `?`. Nothing is stored for an empty letter, although Down can still append a space. The 32-byte buffer stops accepting new characters when full. If there is room for just one character and Down finishes a letter, the letter takes that slot.

Slide 9 describes the same Morse mapping in reverse. In the code, [morse_encoder](../src/morse_encoder.v) is a separate table. It converts ASCII to pattern and length and represents a space with `00 00`. Its table includes digits, but both the [UART bridge](../src/part3_uart_bridge.v) and the [Python input](../host/morse_interface.py) limit laptop requests to letters and spaces.
