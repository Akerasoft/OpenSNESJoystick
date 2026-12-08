# Native KiCad verification run 3 — 2026-12-07

## Evidence identity

- User-provided archive: `20261207-174047-e34d8af8.zip`
- KiCad CLI version: 10.0.8
- Branch tested: `feature/prerelease1`
- Branch commit at time of report: `0d9850cdddee755393c9ab6c19706328e24507bc`
- All 17 entries in `output-hashes.json` independently matched the uploaded archive bytes.
- All five installed standard-footprint files matched `installed-footprint-hashes.json` and their output-manifest hashes.
- All 11 input hashes matched the current GitHub source files when Windows CRLF line endings were applied. This confirms the report was generated from the branch source at the stated commit.
- Script's input source unchanged check passed.

## Results

| Check | Result | Status |
|---|---:|---|
| KiCad version | 10.0.8 | PASS |
| Schematic ERC | 0 errors, 0 warnings | PASS |
| PCB schematic parity | 0 issues | PASS |
| Native netlist vs pin audit | 104/104 | PASS |
| PCB DRC warnings | 38 | FAIL release gate |
| DRC unconnected items | 82 | FAIL; board is unrouted |
| DRC footprint errors | 0 | PASS |
| Output hashes | 17/17 | PASS |
| Installed footprint hashes | 5/5 | PASS |
| Source input hashes | 11/11 | PASS after CRLF normalization |
| Source unchanged during validation | PASS | PASS |

The DRC command returned exit code 5 because of remaining DRC findings.

## DRC warning breakdown

- 34 `lib_footprint_mismatch` warnings:
  - U1, U2: 2
  - JST-XH J2-J19: 18
  - R1-R12: 12
  - C1, C2: 2
- 4 `silk_over_copper` warnings: two each on C1 and C2.
- J1 has no remaining library mismatch warning after the P0.8 custom-footprint synchronization.
- No other warning categories were reported.
- 82 unconnected items remain, expected for the current placement-only unrouted board.
- KiCad reports zero footprint errors and zero schematic parity issues.

## Ignored checks requiring review

The report lists five ignored DRC checks: footprint has no courtyard defined; track endpoint not centered on via; tuning profile track geometries; footprint doesn't match symbol footprint filters; footprint component type doesn't match footprint pads. It lists four ignored ERC checks: global label only appears once; four connection points are joined together; SPICE model issue; assigned footprint doesn't match footprint filters. The strict release policy still requires reviewing these ignored checks and restoring any checks that are applicable. No suppression changes were made by this run.

## Next engineering actions

1. Compare the 34 board footprint instances against the five captured KiCad 10.0.8 installed footprint definitions. Update only after checking pad geometry, drills, courtyard, silk and reference/value positions. Preserve all 104 electrical pad assignments and vertical top-entry JST connector selection.
2. Correct the four capacitor silk-over-copper warnings using the installed capacitor footprint's broken silkscreen geometry or an equivalent verified project footprint.
3. Re-run native ERC, DRC and netlist comparison. Require zero warnings, zero errors, zero unconnected items, zero parity issues and no unexplained ignored checks.
4. Route the board only after the placement/footprint review. Re-run DRC after routing and zone refill.
5. Continue FreeCAD interference, JST harness, SNES power/current budget and physical protocol checks before manufacturing approval.

No routing or footprint geometry changes are made by this evidence-only update. Do not fabricate.
