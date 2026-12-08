# Native KiCad verification run 1 — 2026-12-07

User-provided report archive: 20261207-172359-91705ffc.zip. KiCad version 10.0.8. All 11 output hashes verified against archive; input source unchanged reported PASS. Original run: schematic ERC 61 (2 errors, 59 warnings); DRC 62 violations (all warnings), 82 unconnected items, 127 schematic parity issues. Native netlist export PASS; manual expected net comparison 104/104 PASS.

## Breakdown

ERC: power_pin_not_driven 2; endpoint_off_grid 26; lib_symbol_mismatch 33.
DRC: lib_footprint_mismatch 35; text_height 17; text_thickness 1; silk_overlap 2; silk_over_copper 4; nonmirrored_text_on_back_layer 3.
Parity: net_conflict 104 (100 root-sheet net naming differences, four singleton NC nets), footprint_symbol_mismatch 23 (values). Unconnected items: 82, consistent with the placement-only unrouted board.
The report lists ignored default checks (four ERC and five DRC); release gate is not satisfied. No rule severities were changed by this correction.

## R0.5/P0.7 correction candidate

- Align symbol origins and attached labels/NC markers to the 1.27 mm connection grid; confirm all 86 original schematic pin labels/NC marks retain the intended mapping.
- Model J1 pins 1 and 7 as power outputs representing the external SNES power supply; no added physical power source or change to electrical connections.
- Align PCB net names with the native root-sheet labels, preserve four distinct singleton NC nets, and synchronize PCB values to current repository schematic values. Compare all 104 PCB numbered pads to expected assignments.
- Raise silkscreen text size to at least 0.8 mm, mirror the rear attribution and relocate it for readability; move R4 reference away from C2. Verify clearance in native DRC.
- Source symbol library version aligned with schematic. Existing embedded and external definitions matched textually before corrections; native symbol-library mismatches must still be investigated using KiCad.
- The report's values differ in places from the repository source (e.g. J2 and C1); re-run from a clean checkout of the prerelease branch. The uploaded input SHA manifest has not been verified against Git blobs.

## Pending

Native validation of this correction has not been run. Native Update Symbols from Library and Update Footprints from Library / Update PCB from Schematic may be required; inspect any changes and preserve pin assignments, outline and top-entry JST geometry. Capacitor silkscreen clipping, native library consistency, actual ignored check settings, routing, 82 missing connections, power budget and physical verification remain open. Do not fabricate.
