import serial
import serial.tools.list_ports
import winsound
import time
import threading
import queue


BAUD_RATE = 9600
MAX_CHARS = 32

TONE_FREQUENCY = 600
DOT_DURATION = 150

PC_START = 0x02
PC_END = 0x03

ASCII_START = 0xB1
ASCII_END = 0xB2

MORSE_START = 0xA1
MORSE_END = 0xA2


def play_tone(duration_ms):
    winsound.Beep(TONE_FREQUENCY, duration_ms)


def play_morse(morse_text):

    print("\nPlaying Morse audio...")

    words = morse_text.split(" / ")

    for word_index, word in enumerate(words):
        letters = word.split()

        for letter_index, letter in enumerate(letters):

            for symbol_index, symbol in enumerate(letter):

                if symbol == ".":
                    play_tone(DOT_DURATION)

                elif symbol == "-":
                    play_tone(DOT_DURATION * 3)

                if symbol_index < len(letter) - 1:
                    time.sleep(DOT_DURATION / 1000)

            if letter_index < len(letters) - 1:
                time.sleep(3 * DOT_DURATION / 1000)

        if word_index < len(words) - 1:
            time.sleep(7 * DOT_DURATION / 1000)

    print("Audio playback complete.\n")


def pattern_to_morse(pattern, length):

    if length == 0:
        return " "

    if not 1 <= length <= 5:
        return "?"

    morse = ""

    for i in range(length - 1, -1, -1):
        bit = (pattern >> i) & 1

        if bit == 0:
            morse += "."
        else:
            morse += "-"

    return morse


def format_morse(pairs):

    words = []
    current_word = []

    for pattern, length in pairs:

        if length == 0:
            if current_word:
                words.append(" ".join(current_word))
                current_word = []
            continue

        current_word.append(
            pattern_to_morse(pattern, length)
        )

    if current_word:
        words.append(" ".join(current_word))

    return " / ".join(words)


def select_port():
    ports = list(serial.tools.list_ports.comports())

    print("\nAvailable Serial Ports:")

    if ports:
        for port in ports:
            print(f"  {port.device}: {port.description}")
    else:
        print("  No serial ports detected.")

    port_name = input(
        "\nEnter FPGA COM port (example COM3): "
    ).strip()

    return port_name


def receive_messages(ser, events, stop_event):

    mode = None
    ascii_buffer = bytearray()
    morse_pairs = []
    pending_pattern = None

    while not stop_event.is_set():

        try:
            data = ser.read(1)

            if not data:
                continue

            value = data[0]

            if mode is None:

                if value == ASCII_START:
                    mode = "ascii"
                    ascii_buffer.clear()

                elif value == MORSE_START:
                    mode = "morse"
                    morse_pairs.clear()
                    pending_pattern = None

            elif mode == "ascii":

                if value == ASCII_END:

                    message = ascii_buffer.decode(
                        "ascii", errors="replace"
                    )

                    events.put(("ascii", message))
                    mode = None

                else:
                    ascii_buffer.append(value)

            elif mode == "morse":


                if pending_pattern is None:

                    if value == MORSE_END:
                        events.put(
                            ("morse", list(morse_pairs))
                        )
                        mode = None

                    else:
                        pending_pattern = value

                else:
                    morse_pairs.append(
                        (pending_pattern, value)
                    )
                    pending_pattern = None

        except serial.SerialException as error:
            events.put(("error", str(error)))
            stop_event.set()
            break


def send_english(ser, text):

    text = text.upper()

    if not all(c in "ABCDEFGHIJKLMNOPQRSTUVWXYZ "
               for c in text):
        print(
            "Only letters A-Z and spaces are "
            "supported by the current FPGA bridge."
        )
        return False

    if len(text) > MAX_CHARS:
        print(
            f"Message too long. Maximum "
            f"{MAX_CHARS} characters."
        )
        return False

    if not text.strip():
        print("Please enter a message.")
        return False

    packet = (
        bytes([PC_START])
        + text.encode("ascii")
        + bytes([PC_END])
    )

    ser.write(packet)
    ser.flush()

    print(f"\nSent to FPGA: {text}")
    print("Waiting for FPGA translation...")

    return True


def handle_event(event):
    event_type, data = event

    if event_type == "ascii":

        print("\n" + "=" * 45)
        print("MODE 1: MORSE -> ENGLISH")
        print("=" * 45)
        print("Received from FPGA:")
        print(data)
        print("=" * 45 + "\n")

    elif event_type == "morse":

        morse_text = format_morse(data)

        print("\n" + "=" * 45)
        print("MODE 2: ENGLISH -> MORSE")
        print("=" * 45)
        print("FPGA Morse Translation:")
        print(morse_text)
        print("=" * 45)

        play_morse(morse_text)

    elif event_type == "error":
        print(f"\nSerial connection error: {data}")


def main():

    print("=" * 50)
    print("       TWO-WAY MORSE CODE TRANSLATOR")
    print("              EC311 PROJECT")
    print("=" * 50)

    port = select_port()

    try:
        ser = serial.Serial(
            port=port,
            baudrate=BAUD_RATE,
            bytesize=serial.EIGHTBITS,
            parity=serial.PARITY_NONE,
            stopbits=serial.STOPBITS_ONE,
            timeout=0.1
        )

    except serial.SerialException as error:
        print(f"\nCould not open serial port: {error}")
        return

    print(f"\nConnected to {port} at {BAUD_RATE} baud.")

    events = queue.Queue()
    stop_event = threading.Event()

    receiver = threading.Thread(
        target=receive_messages,
        args=(ser, events, stop_event),
        daemon=True
    )

    receiver.start()

    try:
        while not stop_event.is_set():

            print("\n" + "-" * 45)
            print("1. English -> Morse + Audio")
            print("2. Morse -> English (FPGA Buttons)")
            print("3. Exit")
            print("-" * 45)

            choice = input("Choose an option: ").strip()

            if choice == "1":

                text = input(
                    "\nEnter English message: "
                ).strip()

                if send_english(ser, text):

                    deadline = time.monotonic() + 15

                    while time.monotonic() < deadline:

                        try:
                            event = events.get(timeout=0.1)

                            handle_event(event)

                            if event[0] == "morse":
                                break

                            if event[0] == "error":
                                break

                        except queue.Empty:
                            continue

                    else:
                        print(
                            "\nTimeout: No Morse response "
                            "received from FPGA."
                        )

            elif choice == "2":

                print("\nFPGA button mode selected.")
                print("Enter Morse using the FPGA buttons.")
                print("Press Enter on the FPGA to send.")
                print("Type Q here to return to the menu.\n")

                input_queue = queue.Queue()

                def wait_for_input():
                    answer = input(
                        "Press Enter to check messages, "
                        "or Q to return: "
                    )
                    input_queue.put(answer)

                while not stop_event.is_set():

                    worker = threading.Thread(
                        target=wait_for_input,
                        daemon=True
                    )
                    worker.start()

                    while worker.is_alive():

                        try:
                            event = events.get(timeout=0.1)
                            handle_event(event)

                        except queue.Empty:
                            pass

                    answer = input_queue.get().strip()

                    while not events.empty():
                        handle_event(events.get_nowait())

                    if answer.lower() == "q":
                        break

            elif choice == "3":
                print("\nClosing Morse translator...")
                break

            else:
                print("Invalid option. Try again.")

    except KeyboardInterrupt:
        print("\nProgram interrupted.")

    finally:
        stop_event.set()
        ser.close()
        receiver.join(timeout=1)
        print("Serial port closed.")


if __name__ == "__main__":
    main()
