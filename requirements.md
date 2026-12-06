# OpenSNESJoystick — Requirements

Revision 0.9 | Status: requirements interview

This file is the requirements source of truth for OpenSNESJoystick. Requirement IDs remain stable. Only items explicitly confirmed by the user are treated as confirmed. Proposed implementation details are not approved requirements, and draft design work is not verification.

## Confirmed requirements

| ID | Requirement | Status | Acceptance criteria |
|---|---|---|---|
| SYS-001 | Connect directly to an original SNES controller port | Confirmed | Completed controller presents the expected electrical interface and works on original SNES hardware |
| UX-001 | Use an arcade-style control layout | Confirmed | Enclosure has one joystick position, six action-button positions, and Start/Select positions |
| UX-002 | Provide six action buttons: A, B, X, Y, L, R | Confirmed | All six controls are present and mapped to the corresponding SNES inputs |
| UX-003 | Provide Start and Select buttons | Confirmed | Both controls are present and mapped to the corresponding SNES inputs |\n| HW-010 | Use the standard SNES serial button order: B, Y, Select, Start, Up, Down, Left, Right, A, X, L, R, followed by four logic-high unused positions | Confirmed | Shift-register parallel input mapping and serialized output order match the standard 16-position SNES controller data sequence |\n| HW-011 | Provide individual 2-pin JST connectors for the eight pushbuttons (A, B, X, Y, L, R, Start, Select) | Confirmed | PCB provides one two-position JST connector per pushbutton |\n| HW-012 | Use JST-XH 2.50 mm pitch for all eight 2-pin pushbutton connectors | Confirmed | Each pushbutton connector is a 2-position JST-XH compatible footprint with 2.50 mm pitch |\n| HW-005 | Use an original-style SNES controller plug with a permanently attached cable | Confirmed | Enclosure provides cable exit/strain relief and cable terminates in an SNES-compatible male plug |\n| HW-006 | Implement the SNES controller interface using discrete logic and Texas Instruments 4021 shift register(s), not a microcontroller | Confirmed | Schematic uses TI 4021-family parallel-in/serial-out shift-register logic to load control states and shift serial data in response to SNES latch/clock signals; no MCU is used for protocol handling |\n| HW-007 | Use two cascaded TI CD4021B 8-bit parallel-in/serial-out shift registers to provide 16 serial data positions | Confirmed | Two CD4021B devices are cascaded and the SNES data output presents all 16 positions in the required order |\n| HW-008 | Tie the four unused SNES data positions directly to VCC; do not add pull-up resistors for those unused positions | Confirmed | The four unused parallel inputs are hard-wired to the defined logic-high supply rail and have no pull-up resistors |\n| HW-009 | Bias each of the 12 active control inputs with a 10 kΩ pull-up to VCC and connect its switch to GND when pressed | Confirmed | Each active CD4021B parallel input is HIGH when released and LOW when its corresponding joystick direction or button is pressed |
| HW-001 | Use an 8-way microswitch arcade joystick | Confirmed | Four directional switch inputs represent Up, Down, Left, and Right, including diagonal combinations |
| HW-002 | Connect the joystick through a 5-pin JST header on the PCB | Confirmed | PCB includes a 5-position JST header for joystick wiring; exact pin order remains open |\n| HW-003 | Use a JST-XH 5-position header with 2.50 mm pitch for the joystick connection | Confirmed | PCB footprint and mating harness are JST-XH compatible, 5 positions, 2.50 mm pitch |\n| HW-004 | Use this joystick connector pinout: pin 1 GND, pin 2 UP, pin 3 DOWN, pin 4 LEFT, pin 5 RIGHT | Confirmed | PCB silkscreen, schematic, and harness documentation consistently identify the five signals in this order |
| CAD-001 | Create a FreeCAD enclosure for the joystick | Confirmed | Editable FreeCAD source is provided with the project |
| PCB-001 | Design the electronics in KiCad | Confirmed | Editable KiCad schematic and PCB source are provided |
| DOC-001 | Maintain this root requirements.md as the project requirements source of truth | Confirmed | Update requirement status, acceptance criteria, open decisions, verification, and revision history as the project evolves |

## Proposed design choices and derived requirements

No additional design choices have been approved yet. Any implementation proposal must remain clearly marked as proposed until accepted by the user.

## Open decisions and blockers

| ID | Question | Status |
|---|---|---|
| OPEN-001 | Which JST connector series and pitch should be used for the 5-pin joystick header? | Open |
| OPEN-001 | What is the exact joystick connector pin order (GND, Up, Down, Left, Right)? | Open |
| OPEN-001 | Which SNES controller connector/cable implementation should be used? | Open |
| OPEN-001 | Confirm exact CD4021B package/footprint and the mapping/order of the 12 buttons and four unused high bits across the two devices | Open |
| OPEN-002 | Define exact mapping from the standard serial sequence to CD4021B parallel input pins, including cascade direction and output orientation | Open |\n| OPEN-003 | What exact button switch sizes and mounting style should the enclosure support? | Open |
| OPEN-004 | What joystick mounting pattern and panel thickness are required? | Open |
| OPEN-005 | What enclosure dimensions, materials, and assembly method are preferred? | Open |

## Verification status

No schematic, PCB, enclosure, manufacturing output, or physical hardware has been verified yet.

## Change history

- 0.1 — Initial requirements baseline created from the user's confirmed interview answers: direct original-SNES connection; arcade-style layout; A/B/X/Y/L/R plus Start/Select; 8-way microswitch joystick; 5-pin JST joystick header; KiCad PCB and FreeCAD enclosure deliverables.\n- 0.2 — Confirmed JST-XH, 5-position, 2.50 mm pitch for the joystick header. Exact signal pin order remained open.\n- 0.3 — Confirmed joystick header pinout: 1 GND, 2 UP, 3 DOWN, 4 LEFT, 5 RIGHT.\n- 0.4 — Confirmed original-style SNES male plug on a permanently attached cable.\n- 0.5 — Confirmed discrete-logic protocol implementation using Texas Instruments 4021 shift-register logic; no microcontroller.\n- 0.6 — Confirmed two cascaded CD4021B devices for 16 serial positions. Confirmed four unused positions tied directly to VCC, without pull-up resistors.\n- 0.7 — Confirmed 10 kΩ pull-ups to VCC on all 12 active control inputs, with switches connecting inputs to GND when pressed.\n- 0.8 — Confirmed standard SNES serial button order and individual 2-pin JST connectors for the eight pushbuttons.\n- 0.9 — Confirmed JST-XH 2.50 mm pitch for all eight 2-pin pushbutton connectors.
