# Verification standard — OpenSNESJoystick

Adapted from [SNEStoUSB validate.ps1](https://github.com/Akerasoft/SNEStoUSB/blob/master/validate.ps1) and the SNEStoUSB review-only evidence workflow. Target KiCad 10.0.8 and FreeCAD 26.3. Firmware compilation and USB testing are not applicable.

From a Windows checkout, run:

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\validate.ps1
```

If the CLI is not on PATH, pass -KiCadCli with its full executable path. The script records the actual version, command exit codes, logs, ERC/DRC reports, native schematic XML netlist, pin comparison, summary CSV, and SHA-256 input/output manifests in a unique validation directory. DRC requests zone refill without saving the PCB; source hashes must remain unchanged. A failed command produces a FAIL entry, not a pass. Exit 0 means automated checks passed only.

## Release gates

- KiCad ERC: zero errors/warnings; inspect exclusions and ignored rule settings.
- KiCad DRC: zero errors/warnings, unconnected items, schematic parity issues and footprint discrepancies; no ignored or excluded issues. Review actual reports and rule settings, not merely the exit code.
- Native schematic netlist must match all expected pin assignments, including explicitly unused pins; DRC parity checks against PCB.
- Independently inspect electrical mapping, ground/power integrity, decoupling and routing; test the 16-bit SNES sequence and controls on hardware. Verify actual console supply capacity, voltage drop and combined accessory current before energizing J11-J19.
- Verify vertical JST harness fit and polarity; prevent power and switch harness interchange. Verify FreeCAD enclosure/PCB fit and clearances.
- After routing and zero-issue validation, generate review-only Gerbers, drills/maps, placement CSV and IPC-D-356 netlist, hash inputs/outputs and inspect CAM layers and BOM. No manufacturing release without review and approval.
- Preserve versioned evidence and record changes and pending checks in root requirements.md. Native GitHub source files remain individual files.

## Historical run 3 baseline (superseded by native run 4)

Run 3: KiCad 10.0.8 reports zero ERC messages, zero schematic parity issues, native netlist 104/104, 34 footprint-library mismatch warnings, four capacitor silk-over-copper warnings and 82 unconnected items on the unrouted board. P0.9 now synchronizes the 32 standard footprints against the exact five captured KiCad 10.0.8 definitions, preserves all 104 numbered pad-net assignments, and moves C1/C2 to a local pad-clearance footprint. Native P0.9 validation is pending; no DRC pass is claimed. See `validation/run-04-prep.md`.


## Installed footprint evidence (v8.18)

The validation script now copies the five required installed standard footprints into `installed-footprints/` within the timestamped report folder, including their SHA-256 manifest. If the footprint collection check cannot locate them, rerun with `-FootprintDir` pointing to your installed KiCad footprints directory. Upload the complete timestamped report directory as a ZIP, including subdirectories. This capture does not alter the PCB or schematic.


## Run 3 results (2026-12-07)

See `validation/run-03-review.md` for the full evidence and DRC breakdown. All 17 output hashes, five installed footprint hashes and 11 input hashes matched. ERC and schematic parity passed; footprint synchronization, capacitor silkscreen, routing and ignored-rule review remain open.


## P0.9 source preparation

Open the project in KiCad 10.0.8, inspect the footprint updates and run the full validation script. Confirm no new pad/clearance issues, no library mismatch, no capacitor silk-over-copper, zero unconnected items after routing, and review the ignored-rule list. See `validation/run-04-prep.md`.


## Native P0.9 run 4 results (2026-12-07)

See validation/run-04-review.md for the full evidence and ignored-check lists. KiCad 10.0.8 reports ERC 0, schematic parity 0, native netlist 104/104, zero ordinary DRC violations, zero footprint errors, and 82 unconnected items. The DRC command exits 5 and the validation summary correctly marks that stage FAIL. The 34 previous footprint-library mismatch findings and four capacitor silk-over-copper findings are absent. All 17 output hashes, five installed-footprint hashes, and 11 source-input hashes after Windows CRLF normalization match; the script's source-unchanged check passes.

The PCB remains unrouted. Review each ignored ERC/DRC check, route the board, and rerun validation to zero unconnected items before mechanical, physical, and CAM release gates. No fabrication release is approved.


## PowerShell-driven routing workflow

The repository-root route-review.ps1 and validation/kicad-specctra.py implement a review-copy routing workflow modeled on SNEStoUSB capture-ground.ps1 and validate.ps1. It uses KiCad 10.0.8's bundled Python pcbnew binding to export/import Specctra DSN/SES, FreeRouting 2.0.1 or later for headless routing, and KiCad CLI for ERC, native netlist comparison, DRC and schematic parity.

Run from the repository root:

    powershell.exe -ExecutionPolicy Bypass -File .\route-review.ps1

If discovery is needed, pass -PythonExe and -FreeRoutingExe. The script copies the complete hardware project to validation/route-review-*, verifies the staged PCB hash, and never overwrites the active source board. It records the DSN, SES, candidate PCB, logs, reports, summary and input/output SHA-256 manifests. See validation/ROUTING_WORKFLOW.md for exact requirements and usage.

This workflow is committed but has not yet been executed on Windows. No routed candidate or post-routing DRC pass is claimed. The candidate must pass native DRC with zero violations and zero unconnected pads, preserve the 104/104 netlist audit, and pass the manual release gates before promotion.
