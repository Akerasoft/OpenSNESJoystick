# OpenSNESJoystick — Requirements

Revision 8.10 | Status: schematic approved; CD4021BE specified; English official language; compact PCB placement P0.3 drafted; routing pending; CC BY 4.0 selected

This file is the source of truth for OpenSNESJoystick requirements. Requirement IDs remain stable. Only user-confirmed choices are marked Confirmed. Product details from user-supplied images or listings are identified as such. Unverified dimensions are not manufacturing-ready. Proposed implementation details are not approved requirements, and draft design work is not verification.

## Confirmed requirements

| ID | Requirement | Status | Acceptance criteria |
|---|---|---|---|
| LANG-001 | Use English as the official language for all OpenSNESJoystick project materials and communications | Confirmed | All source files, documentation, requirements, labels, issue text, pull-request text, GitHub commit messages, release notes, and other GitHub communications must be written in English |
| LIC-001 | License original project documentation, schematics, PCB designs, CAD models, build instructions, and other project-authored design materials under Creative Commons Attribution 4.0 International (CC BY 4.0) | Confirmed | Provide a root `LICENSE` file with the CC BY 4.0 legal-code link and attribution guidance. Third-party materials remain under their respective licenses/terms; do not imply that this project grants patent or trademark rights |
| SYS-001 | Connect directly to an original SNES controller port | Confirmed | Completed controller presents the expected electrical interface and works on original SNES hardware |
| UX-001 | Use an arcade-style control layout | Confirmed | Enclosure has one joystick position, six action-button positions, and Start/Select positions |
| UX-002 | Provide six action buttons: A, B, X, Y, L, R | Confirmed | All six controls are present and mapped to the corresponding SNES inputs |
| UX-003 | Provide Start and Select buttons | Confirmed | Both controls are present and mapped to the corresponding SNES inputs |
| UX-004 | Place the joystick on the left, six action buttons on the right, and Start/Select above the action buttons | Confirmed | Top-panel layout follows this left/right/upper arrangement |
| UX-005 | Arrange the six action buttons in two rows: Y, X, L across the top and B, A, R across the bottom | Confirmed | Viewed from the front of the controller, the upper action-button row is Y/X/L from left to right and the lower row is B/A/R from left to right |
| UX-006 | Place Start and Select horizontally above the six action buttons | Confirmed | Start and Select are positioned as a horizontal pair above the action-button group |
| UX-007 | Use the same arcade pushbutton model and size for Start and Select as for the six action buttons | Confirmed | All eight positions use the selected B07TLT65XG arcade pushbutton model; nominal 33 mm caps and 28 mm panel cutouts apply, with physical fit still requiring verification |
| UX-008 | Use 40 mm center-to-center spacing between adjacent action buttons | Confirmed | Adjacent buttons in the two-row Y/X/L and B/A/R action-button group are positioned on 40 mm center spacing; final layout maintains this pitch unless a documented geometric conflict is raised for approval |
| UX-009 | Use 40 mm center-to-center spacing between the upper and lower action-button rows | Confirmed | Vertical pitch between the Y/X/L and B/A/R rows is 40 mm center-to-center |
| UX-010 | Position the joystick center 80 mm from the left edge of the enclosure | Confirmed | Measured horizontally from the enclosure's left outer edge to the joystick shaft center when viewed from the operator/front side |
| UX-011 | Position the joystick center 150 mm from the front edge of the enclosure | Confirmed | Measured from the front outer edge of the enclosure to the joystick shaft center, along the front-to-back axis |
| HW-001 | Use an 8-way microswitch arcade joystick | Confirmed | Four directional switch inputs represent Up, Down, Left, and Right, including diagonal combinations |
| HW-002 | Connect the joystick through a 5-pin JST-XH header, 2.50 mm pitch | Confirmed | PCB includes a 5-position JST-XH compatible footprint and harness |
| HW-003 | Use this joystick connector pinout: pin 1 GND, pin 2 UP, pin 3 DOWN, pin 4 LEFT, pin 5 RIGHT | Confirmed | PCB silkscreen, schematic, and harness documentation consistently identify the five signals in this order |
| HW-004 | Use an original-style SNES male plug on a permanently attached 5-conductor cable | Confirmed | The cable contains exactly five conductors for the five used controller-interface signals; it does not contain conductors for unconnected/NC positions |
| HW-005 | Implement the SNES controller interface using discrete logic and Texas Instruments 4021 shift-register logic, not a microcontroller | Confirmed | Protocol interface uses TI 4021-family parallel-in/serial-out shift-register logic; no microcontroller is used for protocol handling |
| HW-006 | Use two cascaded Texas Instruments CD4021BE 8-bit parallel-in/serial-out shift registers to provide 16 serial data positions | Confirmed | Use exactly two TI CD4021BE devices in the 16-pin plastic PDIP/N through-hole package. Cascade them to provide all 16 serial positions in the required order |
| HW-007 | Tie the four unused SNES data positions directly to VCC; do not add pull-up resistors for those positions | Confirmed | The four unused parallel inputs are hard-wired to the defined logic-high supply rail and have no pull-up resistors |
| HW-008 | Bias each of the 12 active control inputs with a 10 kΩ pull-up to VCC and connect its switch to GND when pressed | Confirmed | Each active shift-register input is HIGH when released and LOW when its corresponding joystick direction or button is pressed |
| HW-009 | Use the standard SNES serial button order: B, Y, Select, Start, Up, Down, Left, Right, A, X, L, R, followed by four logic-high unused positions | Confirmed | Shift-register parallel-input mapping and serialized output order match the standard 16-position SNES controller data sequence |
| HW-010 | Provide individual 2-pin JST connectors for the eight pushbuttons (A, B, X, Y, L, R, Start, Select) | Confirmed | PCB provides one two-position JST connector per pushbutton |
| HW-011 | Use JST-XH 2.50 mm pitch for all eight 2-pin pushbutton connectors | Confirmed | Each pushbutton connector is a 2-position JST-XH compatible footprint with 2.50 mm pitch |
| HW-012 | Wire each pushbutton using only its two switch contacts and a 2-conductor, 2-pin JST-XH harness; do not provide a third LED connection | Confirmed | One conductor carries the active-low control input and the other connects to GND. The actual button connection is 2-pin, not a 3-pin connector; no LED wiring is used |
| HW-013 | Use a 3 metre permanently attached SNES controller cable | Confirmed | Cable length from enclosure exit to SNES plug is 3 metres |
| HW-014 | Solder the five conductors of the permanently attached SNES cable directly to the PCB using five plated through-holes | Confirmed | Provide exactly five plated through-hole solder points, one each for +5V, CLOCK, LATCH, DATA, and GND. Do not provide unused/NC cable terminals or PCB connection pads; no removable cable connector is used on the PCB |
| HW-030 | Use provisional cable-wire and PCB solder-hole dimensions for layout | Design assumption accepted for preliminary layout; physical fit unverified | Assume 26 AWG stranded conductors; use five plated through-holes with 1.2 mm finished hole diameter and 2.2 mm copper pad diameter (0.5 mm nominal radial annular ring). Arrange the five holes in one straight row at 4.0 mm center-to-center pitch, ordered +5V, CLOCK, LATCH, DATA, GND from one end to the other (16 mm first-to-last center span). Recheck against the actual stripped cable conductors before fabrication; provide strain relief so cable loads are not carried by solder joints |
| HW-015 | Power the controller electronics directly from the SNES controller port | Confirmed | Controller receives its operating supply through the permanently attached SNES cable; no external power supply or battery is required |
| HW-016 | Do not include additional reverse-polarity or overcurrent protection circuitry; keep the power circuit simple | Confirmed | No dedicated reverse-polarity or overcurrent protection components are included; supply limits, correct cable wiring, and required decoupling still must be verified |
| HW-017 | Do not include a power indicator LED | Confirmed | No dedicated power-status LED is fitted to the enclosure or PCB |
| HW-018 | Review and obtain user approval for each electrical component value individually before treating it as confirmed for the schematic or bill of materials | Confirmed | Present one proposed component value at a time with its function and rationale; do not silently select or finalize unapproved values. Previously confirmed values, including the 10 kΩ active-input pull-ups, remain confirmed unless the user explicitly reopens them |
| HW-019 | Fit one 100 nF ceramic bypass capacitor between VCC and GND close to each CD4021B | Confirmed | Two 100 nF ceramic capacitors are fitted, one local to each CD4021B power-pin pair |
| HW-021 | Rate both 100 nF ceramic CD4021B bypass capacitors for 50 V | Confirmed | Both local bypass capacitors are through-hole ceramic parts rated 50 V |
| HW-022 | Select the dielectric for the 100 nF bypass capacitors based on part availability; no user preference between X7R and X5R | Confirmed | Choose an available X7R or X5R through-hole ceramic part that meets the approved 100 nF and 50 V specifications |
| HW-023 | Do not add a separate ceramic capacitor at the SNES cable power entry | Confirmed | No additional 100 nF or 1 µF entry capacitor is fitted; retain only the two approved local 100 nF CD4021B bypass capacitors |
| HW-024 | Do not add series resistors to the SNES LATCH, CLOCK, or DATA signals | Confirmed | LATCH, CLOCK, and DATA connect without added series resistors; electrical interface verification remains required before design release |
| HW-025 | Do not add pull-up resistors to the SNES LATCH, CLOCK, or DATA signals | Confirmed | No additional pull-ups are fitted on these three console-interface signals; the separately approved 10 kΩ pull-ups on the 12 active button and joystick inputs remain in place |
| HW-026 | Connect pin 9 (P/S, Parallel/Serial Control) of both CD4021B shift registers directly to the SNES LATCH signal | Confirmed | U1 pin 9 and U2 pin 9 share the SNES LATCH net; no separate reset pin or dedicated reset circuit is used for this function |
| HW-027 | Connect pin 10 (CLOCK) of both CD4021B shift registers directly to the SNES CLOCK signal | Confirmed | U1 pin 10 and U2 pin 10 share the SNES CLOCK net without separate clock-conditioning circuits; TI timing limits have been compared with the published SNES clock timing, with physical waveform verification still required |
| HW-028 | Cascade the CD4021B shift registers with U1 pin 3 (Q8) connected to U2 pin 11 (SERIAL IN), and connect U2 pin 3 (Q8) to SNES DATA | Confirmed | U2 is the first-output register: P8/pin 1=B, P7/pin 15=Y, P6/pin 14=Select, P5/pin 13=Start, P4/pin 4=Up, P3/pin 5=Down, P2/pin 6=Left, P1/pin 7=Right. U1 is the second register: P8/pin 1=A, P7/pin 15=X, P6/pin 14=L, P5/pin 13=R, and P4/pin 4, P3/pin 5, P2/pin 6, P1/pin 7 are tied HIGH. U1 pin 3 feeds U2 pin 11; U2 pin 3 drives SNES DATA. Mapping is checked against the TI pinout/logic diagram and SNES serial order; bench verification remains required |
| HW-029 | Connect U1 pin 11 (SERIAL IN) to GND | Confirmed | The serial input of the first shift register, U1, is tied to circuit GND. This supplies LOW after the 16 parallel-loaded positions have shifted through the cascade, consistent with the documented SNES post-read data state; bench verification remains required |
| HW-020 | Do not add a separate bulk capacitor across the SNES-supplied VCC and GND rails | Confirmed | The power rail uses the two approved local 100 nF CD4021B bypass capacitors and no additional bulk capacitor |
| PCB-001 | Create the electronics in KiCad | Confirmed | Editable KiCad schematic and PCB source are provided |
| CAD-001 | Create a FreeCAD enclosure for the joystick | Confirmed | Editable FreeCAD source is provided with the project |
| CAD-002 | Design the enclosure for 3D printing in ABS or ASA | Confirmed | Enclosure geometry is designed with ABS/ASA printing in mind; final print orientation, wall thicknesses, clearances, and material choice are documented before manufacture |
| CAD-003 | Use a two-piece enclosure with a removable top panel and separate bottom housing, secured with screws | Confirmed | Top panel can be detached from the bottom housing using screws for access to controls and electronics |
| CAD-004 | Use a large enclosure footprint with nominal external dimensions of 400 mm × 300 mm | Confirmed | Initial CAD envelope targets 400 mm width × 300 mm depth; dimensions are nominal and may be adjusted only with user approval if component fit or clearances require it |
| CAD-005 | Mount the electronics PCB inside the bottom housing using four M3 screws threaded directly into printed-plastic PCB standoffs | Confirmed | PCB is secured to four reinforced printed-plastic standoffs in the lower enclosure using M3 screws; no heat-set inserts or separate captive nuts are used |
| CAD-014 | Determine PCB standoff height from actual PCB solder-joint clearance and the component, connector, and wiring envelope rather than choosing a fixed height in advance | Confirmed | CAD provides adequate clearance below the PCB for solder joints and above/around it for components, connectors, and wiring; final standoff height is set after the PCB layout and component heights are known |
| CAD-015 | Mount the single rectangular PCB horizontally, parallel to the bottom enclosure floor | Confirmed | PCB is mounted flat on four printed-plastic standoffs, parallel to the bottom floor, with component and wiring clearances maintained |
| CAD-016 | Orient all plug-in connectors on the PCB toward the front of the enclosure | Confirmed | All JST control/joystick headers are placed along the PCB front-facing edge or oriented so their mating harnesses insert from the front; exact connector placement remains subject to routing and clearance review |
| CAD-006 | Route the permanently attached SNES cable through an exit at the rear center of the enclosure | Confirmed | Enclosure includes a rear-center cable exit with suitable strain relief and clearance |
| CAD-007 | Derive the bottom enclosure height from the measured joystick body depth and the PCB/component stack-up rather than selecting an arbitrary fixed height | Confirmed | Final internal height clears the actual joystick mechanism, PCB and mounted components, connectors, wiring, and required assembly access; external height is set after those dimensions are verified |
| CAD-008 | Use a nominal 5 mm top panel with reinforcement ribs on the underside | Confirmed | Top panel has a 5 mm nominal control surface and underside ribs to reinforce the joystick mounting area; rib dimensions remain a design detail to be validated in CAD |
| CAD-009 | Use 5 mm nominal wall thickness for the bottom enclosure housing | Confirmed | Bottom housing side walls are modeled at 5 mm nominal thickness; local screw bosses, ribs, and PCB standoffs may be locally reinforced as needed in CAD |
| CAD-010 | Use 5 mm nominal thickness for the bottom enclosure floor | Confirmed | Bottom floor is modeled at 5 mm nominal thickness; local PCB standoff and enclosure fastener areas may be reinforced as needed in CAD |
| CAD-011 | Use rounded exterior enclosure corners with an approximately 10 mm radius | Confirmed | Top panel and bottom housing use matching rounded external corner geometry with a nominal 10 mm plan-view radius |
| CAD-012 | Fasten the removable top panel to the bottom housing using six M3 screws distributed around the perimeter | Confirmed | The enclosure uses six M3 top-to-bottom fasteners around the perimeter; exact positions and screw length are finalized in CAD |
| CAD-013 | Form the six top-panel screw threads directly in reinforced printed-plastic bosses; do not use heat-set inserts or separate captive nuts | Confirmed | M3 screws engage threads formed directly in the printed bottom-housing bosses; boss geometry and thread preparation must be validated for the selected print material and repeated servicing |
| PCB-002 | Provide four corner mounting holes on the PCB for screw-and-standoff mounting using M3 screws | Confirmed | PCB layout includes four corner mounting holes sized for M3 screw clearance; exact hole diameter and positions are finalized against the board outline and enclosure standoffs |
| PCB-003 | Implement all electronics and connectors on one rectangular PCB | Confirmed | One rectangular KiCad PCB contains the shift-register circuit, control input circuitry, joystick header, button connectors, and SNES cable connection |
| PCB-005 | Use a rectangular PCB outline with 5 mm rounded corners | Confirmed | PCB retains a rectangular overall form with a nominal 5 mm outline corner radius while preserving four corner M3 mounting holes |
| PCB-006 | Determine the PCB dimensions from the completed component and connector layout, keeping the board as compact as practical | Confirmed | No fixed board size is imposed; board outline is sized after component placement and routing while retaining connector access, four corner M3 mounting holes, clearances, and manufacturable routing |
| PCB-007 | Use a two-layer PCB with copper on both sides | Confirmed | KiCad board uses top and bottom copper layers to support compact, reliable routing of the two CD4021B shift registers, controls, and SNES interface |
| PCB-008 | Use 1 oz (35 µm nominal) copper thickness on both PCB layers | Confirmed | Standard 1 oz copper is used on the top and bottom copper layers |
| PCB-009 | Use a nominal 1.6 mm finished PCB thickness | Confirmed | Two-layer board uses standard 1.6 mm overall substrate thickness |
| PCB-010 | Use lead-free HASL surface finish on the PCB | Confirmed | Both sides receive a lead-free hot-air-solder-leveling finish suitable for the through-hole and surface-mount components used on the board |
| PCB-011 | Use green solder mask on the PCB | Confirmed | Both PCB sides use green solder mask |
| PCB-012 | Use white PCB silkscreen for component labels and markings | Confirmed | White silkscreen includes the OpenSNESJoystick project name, connector identifiers, pin labels, and useful component/reference markings |
| PCB-013 | Use through-hole components, including DIP-packaged CD4021BE shift registers | Confirmed | Circuit components use through-hole mounting; both Texas Instruments CD4021BE devices use the 16-pin plastic PDIP/N package |
| PCB-014 | Solder both CD4021BE shift registers directly to the PCB without DIP sockets | Confirmed | Both 16-pin plastic PDIP CD4021BE packages are soldered directly into the PCB; no IC sockets are used |
| PCB-015 | Solder all other through-hole components directly to the PCB without sockets | Confirmed | All other through-hole components are mounted directly to the PCB; no component sockets are used |
| PCB-016 | Arrange the five SNES cable solder holes in one straight row | Confirmed | Exactly five plated through-holes are placed in a single straight row at 4.0 mm center-to-center pitch, ordered +5V, CLOCK, LATCH, DATA, GND from one end to the other. The first-to-last hole center span is 16 mm. No holes are provided for unconnected SNES positions 5 or 6 |
| PCB-004 | Position the PCB near the rear of the bottom housing, away from the joystick mechanism | Confirmed | PCB placement in the enclosure CAD and assembly documentation keeps the board clear of the joystick body, switches, and moving mechanism |
| DOC-001 | Maintain this root requirements.md as the project requirements source of truth | Confirmed | Update requirement status, acceptance criteria, open decisions, verification, and revision history as the project evolves |

## Selected parts and dimensional references

| ID | Selected part / reference | Status | Details and verification |
|---|---|---|---|
| PART-001 | Arcade pushbutton supplied by the user: [Amazon ASIN B07TLT65XG](https://www.amazon.com/dp/B07TLT65XG) | Selected; dimensions transcribed from user-supplied diagram | Diagram labels: 33 mm button-top diameter, 28 mm lower-body diameter, 40 mm overall height. User selected a nominal 28 mm panel mounting hole based on the lower-body dimension; physical fit and panel-thickness compatibility remain to be verified. |
| PART-002 | Actual electrical connection of the selected pushbutton | Clarified directly by user | The button uses two switch contacts and a 2-wire / 2-pin JST cable; it does not have a 3-pin connector. Keep the previously recorded physical dimensions unchanged: 33 mm button-top diameter, 28 mm lower-body diameter, and 40 mm overall height. Do not depict or specify a third LED terminal or LED wire. |
| PART-003 | SJ@JX Sanwa-style arcade joystick supplied by the user: [Amazon ASIN B086ZRDWBH](https://www.amazon.com/dp/B086ZRDWBH) | Selected; partial mounting dimensions supplied by user | Listing identifies it as a Sanwa-style microswitch joystick with 4/8-way gate options and 5V LED. User supplied 54 mm × 95 mm for four screw locations, center-to-center, with 95 mm front-to-back, and selected M3 screws. Remaining mechanical dimensions and screw-hole clearance need verification. Do not assume a Sanwa JLF mounting pattern. |

## Sanwa dimensional reference (research only; not an approved substitute for SJ@JX measurements)

The closest genuine Sanwa analogue identified for the SJ@JX B086ZRDWBH is the JLF-TP-8YT. Sanwa's 2019–2020 parts catalogue describes the JLF-TP-8YT-SK as a flat-plate joystick with four microswitches on one base and lists a mounting size of 85 mm × 40 mm. Focus Attack lists the JLF-P1 plate's outside dimensions as 95 mm × 53 mm × 1.6 mm. Slagcoin's comparison chart lists the JLF plate-to-base dimension as approximately 36 mm. These are reference values for the Sanwa JLF only; they do not establish the SJ@JX body depth or mounting-hole geometry. The user-confirmed SJ@JX screw-center spacing of 95 mm × 54 mm conflicts with the JLF's published 85 mm × 40 mm mounting size, so the two patterns must not be treated as interchangeable without physical verification.

References: [Sanwa Denshi parts catalogue (JLF series, mounting size)](https://rs2006.co.jp/e/sanwaseimitsu/Sanwa2019.pdf), [Focus Attack JLF-P1 plate dimensions](https://support.focusattack.com/hc/en-us/articles/360015744451-Sanwa-JLF-P1-Mounting-Plate-Measurements), [Slagcoin joystick dimensions chart](https://www.slagcoin.com/joystick/chart.html).

## Open decisions and blockers

| ID | Question | Status |
|---|---|---|
| OPEN-001 | Verify that a nominal 28 mm panel mounting hole fits the selected B07TLT65XG pushbutton in the 5 mm reinforced top panel; confirm supported panel thickness and detailed body clearance | Open; nominal 28 mm cutout and 5 mm panel selected, physical fit still requires verification |
| OPEN-002 | Confirm M3 screw clearance-hole diameter, shaft opening, mounting height, actual SJ@JX body depth from the panel mounting surface to the lowest joystick component, and compatibility with the selected 5 mm panel thickness | Open; 54 mm × 95 mm center-to-center spacing and M3 screw size supplied. Sanwa JLF reference plate-to-base dimension is approximately 36 mm, but this must not be assumed for SJ@JX |
| OPEN-003 | Confirm whether the supplied joystick's 5-pin cable connector mates directly with the specified PCB JST-XH 2.50 mm header; otherwise define an adapter harness | Open; connector housing and pitch are not yet verified |

| OPEN-005 | Verify the SNES port supply tolerance and available current, DATA input/output levels and loading, decoupling implementation, and physical CLOCK/LATCH waveforms | Open; nominal +5 V pin and protocol timing reviewed; CD4021B timing limits are compatible on paper. Actual port supply/current and signal waveforms still require measurement or authoritative specification before release |
| OPEN-006 | Confirm final enclosure external dimensions after component layout and verify rear-center cable exit and strain-relief geometry | Open; nominal 400 mm × 300 mm footprint selected; ABS/ASA, two-piece screw-fastened construction, bottom-housing PCB mounting near the rear, four-corner PCB mounting, and rear-center cable exit selected |
| OPEN-009 | Define the exact M3 PCB mounting-hole clearance diameter, printed-standoff pilot/thread geometry, standoff height, and screw engagement depth | Open; four M3 screws threading directly into reinforced printed-plastic PCB standoffs confirmed; standoff height will be derived from solder-joint and component/connector clearances after PCB layout |
| OPEN-013 | Finalize the exact PCB width and height after schematic capture, component placement, routing, and enclosure fit review | Open; board size will be determined by the completed layout, keeping it as compact as practical while preserving the four mounting holes and front-facing connectors |
| OPEN-011 | Calculate the final bottom enclosure height after measuring the joystick body and completing the PCB/component stack-up | Open; use approximately 36 mm as a provisional Sanwa JLF plate-to-base reference for preliminary CAD only; actual SJ@JX body depth and the PCB/component stack-up must be verified before finalizing or manufacturing the enclosure |
| OPEN-012 | Define the six top-panel M3 fastener locations, screw length, printed-boss pilot/thread geometry, and engagement depth | Open; six perimeter M3 screws threading directly into printed-plastic bosses confirmed |
| OPEN-014 | Complete individual user review and approval of every electrical component value not already confirmed before finalizing the schematic and bill of materials | Open; approved values are represented in the draft; resistor tolerance/power and physical packages for resistors/capacitors remain unselected |
| OPEN-016 | Create the two-layer KiCad PCB layout from the user-approved schematic; assign and verify through-hole footprints, place the ICs, resistors, capacitors, eight button headers, joystick header, five cable solder holes, and four M3 mounting holes; then route and run PCB design checks | P0.3 compact placement draft created at a provisional 105 × 75 mm (55.3% less board area than P0.2). The user requested a smaller PCB but has not approved the exact outline dimensions. Preserve approved electrical connectivity, front-facing connector orientation, rear cable entry, five-hole cable row, four corner mounting holes, and enclosure/joystick clearances. Routing, KiCad DRC, and enclosure interference checks remain open; do not fabricate |
| OPEN-015 | Archive the exact user-validated KiCad schematic and its validation record in the project repository | User reports that the schematic has been validated. The exact validated source and ERC/netlist results have not yet been added to the repository; preserve the user's validation status and archive the source before PCB layout is treated as traceable to the approved schematic |

| OPEN-007 | Verify exact SNES plug pin numbering/orientation, cable conductor colours, actual conductor gauge, and mapping of the five used signals to the five PCB plated through-hole solder points | Open; five-hole straight-row arrangement and 4.0 mm pitch approved. Preliminary layout assumes 26 AWG stranded wire, 1.2 mm finished holes, and 2.2 mm pads. Actual wire fit, plug orientation, and conductor-to-pad mapping must be checked against the cable before fabrication |
| OPEN-008 | Confirm connector orientation and cable-side mating housings for all JST-XH connectors | Open |

## Verification status

The CD4021B pin assignments, P/S control behavior, positive-edge serial shifting, Q8 output, and P8-to-P1 serial direction were checked against the Texas Instruments CD4021B datasheet. The selected cascade and parallel-input mapping were cross-checked against the documented SNES serial order: B, Y, Select, Start, Up, Down, Left, Right, A, X, L, R, followed by four HIGH positions. The SNES protocol reference describes a positive 12 µs latch pulse, a 6 µs delay to the clock train, sixteen 12 µs clock periods, and data sampling on falling clock edges. TI specifies at 5 V a 3 MHz maximum clock frequency, 180 ns minimum clock pulse width, 160 ns minimum P/S pulse width, and 280 ns P/S removal time. These figures indicate timing compatibility on paper; clock rise/fall time, actual SNES port supply/current, DATA loading/levels, and the complete circuit still require bench verification. References: [TI CD4021B datasheet](https://www.ti.com/lit/ds/symlink/cd4021b.pdf), [SNES controller pinout and protocol](https://www.kaiserland77.com/wikines77/images/4/4f/SNES_Pinouts_%26_Protocol.pdf), [Super Famicom controller port pinout](https://wiki.superfamicom.org/schematics-ports-and-pinouts).

The repository root `LICENSE` file applies CC BY 4.0 to original project-authored documentation and design materials, including schematics, PCB designs, CAD models, build instructions, and related documentation. Third-party datasheets, library content, and other external assets remain under their own terms. Software/firmware, if later added, should be reviewed separately. The editable KiCad project source package is recorded as `hardware/OpenSNESJoystick_KiCad_Project.zip`. The user explicitly approved the schematic review. No separate KiCad ERC report or KiCad-exported netlist is recorded here; preserve the exact approved schematic source and archive those validation outputs when available. No PCB layout, enclosure CAD, manufacturing output, or physical hardware has been verified. The pushbutton dimensions are transcribed from the user-supplied diagram, not measured from a physical part. The joystick selection is recorded, but the mounting geometry and exact mating connector have not been verified. Do not release enclosure or PCB manufacturing files until the relevant mechanical and electrical blockers are resolved.


P0.3 placement verification: the provisional rounded-rectangle board outline is 105 × 75 mm with 5 mm corner radii, reducing board area by 55.3% from P0.2's 160 × 110 mm outline. All 26 schematic component footprints and four board-only M3 mounting holes are placed. The five SNES cable holes remain in one 4.0 mm-pitch row, and all JST-XH mating openings face the enclosure front. A structural comparison found that all 82 connected pad-to-net assignments are unchanged from P0.2; the 86 schematic pin rows include four NC positions. Conservative footprint bounding-box checks found no component overlaps and all placed footprints remain within the board outline. This is not a KiCad DRC result, routed PCB, FreeCAD interference check, or fabrication approval. The 105 × 75 mm outline remains provisional pending user review and mechanical verification.

## Change history

- 0.1 — Initial requirements baseline: direct original-SNES connection; arcade-style layout; A/B/X/Y/L/R plus Start/Select; 8-way microswitch joystick; 5-pin JST joystick header; KiCad PCB and FreeCAD enclosure deliverables.
- 0.2 — Confirmed JST-XH, 5-position, 2.50 mm pitch for the joystick header.
- 0.3 — Confirmed joystick header pinout: 1 GND, 2 UP, 3 DOWN, 4 LEFT, 5 RIGHT.
- 0.4 — Confirmed original-style SNES male plug on a permanently attached cable.
- 0.5 — Confirmed discrete-logic protocol implementation using Texas Instruments 4021 shift-register logic; no microcontroller.
- 0.6 — Confirmed two cascaded CD4021B devices for 16 serial positions. Confirmed four unused positions tied directly to VCC, without pull-up resistors.
- 0.7 — Confirmed 10 kΩ pull-ups to VCC on all 12 active control inputs, with switches connecting inputs to GND when pressed.
- 0.8 — Confirmed standard SNES serial order and individual 2-pin JST connectors for the eight pushbuttons.
- 0.9 — Confirmed JST-XH 2.50 mm pitch for all eight 2-pin pushbutton connectors.
- 1.0 — Recorded selected Amazon pushbutton product (ASIN B07TLT65XG); dimensions awaited.
- 1.1 — Recorded dimensions from the user-supplied button diagram: 33 mm top, 28 mm lower body, 40 mm overall height. Recorded three button terminals.
- 1.2 — Confirmed switch-only wiring using a 2-pin JST-XH harness.
- 7.8 — User clarified that the selected button's actual connection is two switch contacts with a 2-wire / 2-pin JST cable, not a 3-pin connector. The 33 mm cap, 28 mm lower-body diameter, and 40 mm overall height remain unchanged; remove all third-pin/LED-terminal depictions from schematics and harness drawings.
- 7.9 — User clarified that the permanently attached SNES cable has exactly five conductors. Unconnected/NC positions are not wires and must not be represented by PCB pads, plated through-holes, or cable solder terminals. The PCB cable interface is limited to five solder connections; exact plug pin numbering, wire colours, and signal-to-pad mapping remain open.
- 8.0 — User approved using five plated through-hole solder points for the five SNES cable conductors (+5V, CLOCK, LATCH, DATA, GND). No holes or pads are provided for NC positions.
- 8.1 — At the user's request, selected a preliminary cable assumption of 26 AWG stranded conductors and five 1.2 mm finished plated through-holes with 2.2 mm copper pads. This is a layout estimate only; verify actual wire fit before PCB fabrication and retain cable strain relief.
- 8.2 — Cross-checked the CD4021B pinout, P/S mode, positive-edge shifting, parallel-input order, cascade, and 16-position SNES sequence against the TI datasheet and SNES protocol references. Closed the schematic-level serial mapping review; retained bench verification and SNES port power/current checks as open work.
- 8.3 — User approved five SNES cable plated through-holes in one straight row at 4.0 mm center-to-center pitch, ordered +5V, CLOCK, LATCH, DATA, GND; first-to-last center span is 16 mm. No holes for NC positions. Cable gauge, wire colours, plug orientation, and final hole fit remain to be verified.
- 8.4 — Generated the first editable KiCad schematic source draft with custom TI-accurate CD4021B symbols, 12 active-input pull-ups, two bypass capacitors, eight 2-pin button headers, one 5-pin joystick header, and five direct-solder SNES cable pads. Added a pin-to-net audit schedule and custom cable-pad footprint. Structural checks passed; KiCad ERC and native netlist validation remained open at that revision.
- 8.5 — User reports that the schematic has now been validated. Updated the project status accordingly and set the next stage to PCB footprint assignment, placement, routing, and design checks. The exact validated schematic file and validation record still need to be archived in GitHub before PCB work is based on that precise revision.
- 1.3 — Selected a nominal 28 mm panel mounting hole for the arcade buttons based on the diagram's 28 mm lower-body dimension; physical fit and panel-thickness compatibility remain to be verified.
- 1.4 — Recorded selected SJ@JX Sanwa-style joystick (ASIN B086ZRDWBH), with four microswitches, 8-way operation, and a 5-pin directional cable. Exact mounting pattern and mating connector remain open.
- 1.5 — User supplied 54 mm × 95 mm for the four corner screw locations on the SJ@JX joystick. Units confirmed as millimetres; orientation and center-to-center interpretation remained open.
- 1.6 — Confirmed that the 95 mm screw spacing runs front-to-back.
- 1.7 — Confirmed that both 54 mm and 95 mm screw spacings are center-to-center.
- 1.8 — Selected M3 screws for the SJ@JX joystick's four mounting points; clearance-hole diameter remains to be confirmed.
- 1.9 — Selected ABS/ASA as the intended 3D-printing material family for the enclosure.
- 2.0 — Confirmed a two-piece enclosure: removable top panel and separate bottom housing, secured with screws.
- 2.1 — Selected a large nominal enclosure footprint of 400 mm × 300 mm.
- 2.2 — Confirmed control placement: joystick on the left, six action buttons on the right, and Start/Select above the action-button group.
- 2.3 — Confirmed electronics PCB mounting inside the bottom housing using screws and PCB standoffs.
- 2.4 — Confirmed four corner PCB mounting holes; screw size and hole diameter remained open.
- 2.5 — Confirmed M3 screws for the four PCB mounting points; exact clearance-hole diameter and matching standoff hardware remain open.
- 2.6 — Confirmed a single rectangular PCB containing all electronics and connectors.
- 2.7 — Confirmed PCB placement near the rear of the bottom housing, away from the joystick mechanism.
- 2.8 — Confirmed the permanently attached SNES cable exits at the rear center of the enclosure.
- 2.9 — Confirmed a 3 metre permanently attached SNES controller cable.
- 3.0 — Confirmed the SNES cable conductors are soldered directly to the PCB; exact cable pinout and pad mapping remain open.
- 3.1 — Confirmed the controller is powered directly from the SNES controller port; supply voltage/current limits and power circuitry remain to be verified.
- 3.2 — Confirmed a simple power circuit without dedicated reverse-polarity or overcurrent protection; electrical limits, correct wiring, and decoupling still require verification.
- 3.3 — Confirmed no dedicated power indicator LED.
- 3.4 — Confirmed the custom six-button layout: Y/X/L across the top row and B/A/R across the bottom row.
- 3.5 — Confirmed Start and Select are positioned horizontally above the six action buttons.
- 3.6 — Confirmed Start and Select use the same selected arcade pushbutton model and size as the six action buttons; all eight button positions use identical hardware.
- 3.7 — Confirmed 40 mm center-to-center spacing between adjacent action buttons.
- 3.8 — Confirmed 40 mm center-to-center spacing between the upper and lower action-button rows.
- 3.9 — Confirmed the joystick shaft center is 80 mm from the enclosure's left outer edge; its front-to-back position remained open.
- 4.0 — Confirmed the joystick shaft center is 150 mm from the enclosure's front outer edge.
- 4.1 — Confirmed that bottom enclosure height will be derived from actual SJ@JX joystick body depth and the PCB/component stack-up; no arbitrary height is selected before measurements.
- 4.2 — Researched the Sanwa JLF-TP-8YT as the closest genuine Sanwa analogue. Recorded JLF reference values (85 × 40 mm mounting size, 95 × 53 × 1.6 mm plate outline, approximately 36 mm plate-to-base) separately from SJ@JX requirements; the differing mounting dimensions and unverified SJ@JX body depth remain explicit blockers.
- 4.3 — Approved approximately 36 mm Sanwa JLF plate-to-base depth as a provisional reference for preliminary CAD clearance only; actual SJ@JX body depth remains unverified and must be measured before final enclosure height or manufacturing release.
- 4.4 — Confirmed a nominal 5 mm top panel with underside reinforcement ribs. Exact rib dimensions and fit of the selected SJ@JX joystick and B07TLT65XG buttons through the 5 mm panel remain subject to CAD and physical verification.
- 4.5 — Confirmed 5 mm nominal thickness for the bottom enclosure side walls; local screw bosses, ribs, and PCB standoffs may be reinforced as required.
- 4.6 — Confirmed 5 mm nominal thickness for the bottom enclosure floor; local PCB standoff and enclosure fastener areas may be reinforced as needed.
- 4.7 — Confirmed matching rounded exterior corners on the top panel and bottom housing, with an approximately 10 mm plan-view radius.
- 4.8 — Confirmed six M3 screws distributed around the perimeter to fasten the removable top panel to the bottom housing.
- 4.9 — Confirmed that the six M3 screws thread directly into reinforced printed-plastic bosses; heat-set inserts and separate captive nuts are not used. Pilot/thread geometry and engagement depth remain to be designed and validated.
- 5.0 — Confirmed that the four PCB mounting M3 screws also thread directly into reinforced printed-plastic standoffs; no heat-set inserts or separate captive nuts are used. PCB clearance-hole diameter, standoff height, pilot/thread geometry, and engagement depth remain to be designed and validated.
- 5.1 — Confirmed PCB standoff height will be determined from PCB underside solder-joint clearance and the actual component, connector, and wiring envelope, not selected as a fixed value before PCB layout.
- 5.2 — Confirmed the single rectangular PCB is mounted horizontally, parallel to the bottom enclosure floor.
- 5.3 — Confirmed all plug-in PCB connectors face toward the front of the enclosure; exact placement remains subject to wiring and clearance review.
- 5.4 — Confirmed a rectangular PCB outline with rounded corners; exact PCB corner radius will be set during layout.
- 5.5 — Confirmed a nominal 5 mm PCB outline corner radius.
- 5.6 — Confirmed that exact PCB dimensions will be determined by component placement and routing, keeping the board as compact as practical; final width and height remain open until layout and enclosure fit review.
- 5.7 — Confirmed a two-layer PCB with copper on both sides.
- 5.8 — Confirmed standard 1 oz copper thickness on both PCB layers.
- 5.9 — Confirmed nominal 1.6 mm finished PCB thickness.
- 6.0 — Confirmed lead-free HASL surface finish.
- 6.1 — Confirmed green solder mask color.
- 6.2 — Confirmed white silkscreen for component labels and markings, including the OpenSNESJoystick project name and connector labels.
- 6.3 — Confirmed through-hole component mounting, including DIP-packaged Texas Instruments CD4021B shift registers.
- 6.4 — Confirmed both CD4021B chips are soldered directly to the PCB without DIP sockets.
- 6.5 — Confirmed all other through-hole components are also soldered directly to the PCB without sockets.
- 6.6 — Confirmed that every not-yet-approved electrical component value must be presented to the user individually for approval before being finalized; existing confirmed values remain in force.
- 6.7 — Approved one 100 nF ceramic VCC-to-GND bypass capacitor placed close to each CD4021B (two total).
- 6.8 — Declined the proposed additional 10 µF bulk capacitor; no separate bulk capacitor is included.
- 6.9 — Approved 50 V voltage rating for both 100 nF through-hole ceramic CD4021B bypass capacitors.
- 7.0 — No preference between X7R and X5R dielectric for the 100 nF bypass capacitors; select based on availability while meeting the approved value, voltage rating, and through-hole requirement.
- 7.1 — Declined an additional ceramic capacitor at the SNES cable power entry; retain only the two approved local 100 nF CD4021B bypass capacitors.
- 7.2 — Declined series resistors on the SNES LATCH, CLOCK, and DATA signals; electrical interface verification remains open.
- 7.3 — Declined additional pull-up resistors on SNES LATCH, CLOCK, and DATA; the 10 kΩ pull-ups on the 12 active control inputs remain unchanged.
- 7.4 — Approved direct connection of CD4021B pin 9 (P/S) on both U1 and U2 to the shared SNES LATCH signal.
- 7.5 — Approved direct connection of CD4021B pin 10 (CLOCK) on both U1 and U2 to the shared SNES CLOCK signal.
- 7.6 — Approved cascade direction U1 pin 3 (Q8) to U2 pin 11 (SERIAL IN), with U2 pin 3 (Q8) driving SNES DATA; U2 is assigned to the first eight serial positions and U1 to the next eight.
- 7.7 — Approved tying U1 pin 11 (SERIAL IN) directly to GND.

- 8.7 — User approved the schematic review. The approved schematic is the electrical baseline for PCB placement; the exact validated source revision and validation outputs remain to be archived for traceability.
- 8.8 — User selected Creative Commons Attribution 4.0 International (CC BY 4.0). Added the root `LICENSE` file and documented the license scope for original project-authored hardware and documentation materials.
- 8.9 — User specified the exact shift-register part number CD4021BE and confirmed English as the official language for all project materials and GitHub communications. Recorded the TI 16-pin plastic PDIP/N package and English-only project communication requirement.
- 8.10 — User requested a smaller PCB. Created provisional placement draft P0.3 at 105 × 75 mm, a 55.3% reduction in board area from P0.2. Preserved all 82 connected pad-to-net assignments and all required connectors, mounting holes, and five SNES cable solder holes. Routing, DRC, and enclosure clearance checks remain open.
