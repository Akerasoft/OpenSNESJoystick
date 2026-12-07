# JST-XH PCB connector selection

## Selected PCB headers

The PCB uses the JST XH **top-entry / vertical through-hole** header series. No side-entry or right-angle PCB headers are used.

| Refdes | JST manufacturer model | Circuits | Pitch | KiCad footprint |
|---|---|---:|---:|---|
| J2 | B5B-XH-A | 5 | 2.50 mm | `Connector_JST:JST_XH_B5B-XH-A_1x05_P2.50mm_Vertical` |
| J3–J10 | B2B-XH-A | 2 each | 2.50 mm | `Connector_JST:JST_XH_B2B-XH-A_1x02_P2.50mm_Vertical` |

The JST XH datasheet identifies B2B-XH-A and B5B-XH-A as top-entry header models. The side-entry models S2B-XH-A-1 and S5B-XH-A-1 are intentionally not used.

Manufacturer datasheet: https://www.jst.com/wp-content/uploads/2021/01/eXH-new.pdf

## Orientation and placement

All eighteen PCB header footprints are placed at 0° rotation. Pin 1 is the leftmost pad in the board's top view. The plugs insert vertically from above the PCB; they do not mate horizontally from the front edge. The connector row was re-spaced using the official KiCad footprint courtyard extents, targeting a 1.5 mm nominal courtyard gap between adjacent headers.

The button headers remain 2-position / 2-wire connections only. The joystick header remains 5-position with pinout 1 GND, 2 UP, 3 DOWN, 4 LEFT, 5 RIGHT. The SNES cable remains five direct-solder through-holes and is not a JST connector.

## Harness parts and mechanical verification

The mating wire housings, crimp terminals, cable wire gauge, and insertion/removal clearance inside the enclosure still require confirmation against the actual harness and enclosure. The PCB header family and orientation are selected; do not infer that the cable-side housings have been physically validated.

## R0.4 / P0.6 — Separate accessory power outputs

Nine separate optional power outputs J11-J19, each JST-XH B2B-XH-A, vertical 2.50 mm through-hole, pin 1 = SNES VCC (+5 V), pin 2 = GND. J11 joystick; J12 B; J13 Y; J14 Select; J15 Start; J16 A; J17 X; J18 L; J19 R. The existing switch connectors J2-J10 remain unchanged. No third switch pin, separate supply, or additional protection is introduced. Leave accessory loads unplugged until their voltage, polarity, current limiting where required, and total SNES controller-port current budget (including cable voltage drop) are verified. Identical two-pin switch and power housings are not electrically interchangeable; label both harness ends and verify before plugging in.

The nine headers occupy a second front row at y = 5.8 mm, x = 12.0 to 91.2 mm (9.9 mm pitch). The signal row remains at y = 13.5 mm. Board dimensions remain provisional 105 × 75 mm. The source has 35 electrical footprints plus four board-only mounting holes; 104 numbered pads (100 connected, four NC) match the manual pin-to-net CSV. The original 86 pad assignments are unchanged. Generated PCB reference/value coordinates were converted from board-absolute to footprint-local; signal reference labels were moved below the signal row. Structural checks are not KiCad ERC/DRC, native netlist export or fabrication validation. Board remains unrouted.
