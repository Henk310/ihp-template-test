- Two protocol engines.
- Each runs a program of up to 64 instructions.
- Programs exist for UART, SPI (controller) and I2C (controller and device).

PC loads the programs over a SPI link: 32 bits per frame, mode 0, highest bit first, 5 MHz or less.

| Bits | Sent by the computer | Sent by the chip |
|---|---|---|
| 31 | 1 = write, 0 = read | 0 |
| 30 | engine 0 or 1 | 0 |
| 29 to 23 | address | 0 |
| 22 to 16 | 0 | 0 |
| 15 to 0 | data to write | answer to a read |

| Address | Content |
|---|---|
| 0 to 63 | program, 11 bits each |
| 64 | bit 0: run |
| 65 | clocks per quarter-bit, 12 bits |
| 66 | open-drain pins (15 to 8), allowed pins (7 to 0) |
| 67 | bit 7: I2C device; bits 6 to 0: its address |
| 68 | status: error (1, 0), run (2), free places (6 to 4), waiting bytes (12 to 8) |
| 69 | write: byte to the engine; read: bit 8 = a byte was waiting, then the byte |
| 70 | always 0x7B08 |

PC must fetch received bytes: 16 fit into the queue. Otherwise the engine stops with an error.

For I2C, pull-up resistors on `uio[0]` (SDA) and `uio[1]` (SCL).
