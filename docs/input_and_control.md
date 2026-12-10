# Section 1 · Buttons and control

The [button input module](../src/button_input.v) uses a [debouncer](../src/debouncer.v) and [single-pulse circuit](../src/single_pulse.v) for each button. Two flip-flops synchronize the input to the board clock. A counter checks that the new level is stable for about 10 ms, then the single-pulse circuit emits one clock pulse when the debounced signal rises. These circuits reuse work from Lab 3, as noted on slide 8.

![Typing, Send, Wait, and Clear](images/control-fsm.svg)

The [control FSM](../src/control_fsm.v) uses two flip-flops to remember the state and logic gates to choose the next state. It stays in **Typing** until Enter, pulses `send_msg` in **Send**, stays in **Wait** until `send_done`, and pulses `clear_msg` in **Clear** before returning to Typing. Reset also returns it to Typing. The diagram expands the four-state sequence shown on slide 8.

The [letter builder](../src/letter_builder.v) keeps a five-bit pattern and a three-bit count. The Lab 1 [multiplexer](../src/mux2.v) selects whether the pattern holds or shifts. Gate logic increments the count, and flip-flops store the new values. A sixth symbol is ignored until the letter is finished. Up finishes the letter, Down finishes it and requests a space, and Center finishes it and requests transmission.

The [LED logic](../src/led_display.v) lights LEDs 0–4 to show the symbol count. LEDs 8–12 show the pattern, starting with the newest symbol at LED 8. A lit pattern bit means dash. LED 15 shows the Wait state.
