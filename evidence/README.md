# Verification evidence (not game code)
These scripts model the documented rules so the claims can be checked. They are not an implementation of the game.

Environment used: Python 3.12.3, Node v22.24.0, Linux. Standard libraries only.

| Command | Inputs | Expected | Saved output |
|---|---|---|---|
| `python3 verify_model.py` | seeds fixed in the script | `FAILED CHECKS: 0` | model_output.txt |
| `node verify_vectors.js` | four vector inputs | hashes equal the documented ones | js_output.txt |
| `python3 extra_checks.py` | dates 2027-2029; seeds 1-50 | no date fails all 20 seeds | extra_output.txt |
| `python3 check_docs.py <docs> [1.1 docs]` | unzipped documentation | `FAILED: []` | check_output.txt |

external_links.txt lists how far each link was checked. Future Godot evidence must add: scripts, seeds, Godot version, device, exact command, full output and date.
