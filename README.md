# UDS ECU & Infotainment Test Suite — Robot Framework

Automated test suite for validating **UDS (ISO 14229)** diagnostic protocol, **infotainment domain parameters**, and **LIN bus body control functions** on automotive ECUs using Robot Framework.

Designed to reflect real-world automotive test engineering practices across CAN, LIN, and infotainment domains.

---

## Test Coverage

| File | Domain | Services / Nodes | Tests |
|------|--------|-----------------|-------|
| `01__session_management.robot` | UDS Core | 0x10, 0x11 | TC_SESSION_001–003 |
| `02__dtc_management.robot` | UDS Diagnostics | 0x19, 0x14 | TC_DTC_001–003 |
| `03__ecu_programming.robot` | UDS Programming | 0x27, 0x34 | TC_PROG_001–004 |
| `04__infotainment_domain.robot` | IVI — Audio, BT, WiFi, Projection, Camera | 0x22, 0x2E | TC_IVI_001–050 |
| `05__lin_body_functions.robot` | LIN BCM — Doors, Seat Heat/Massage, Mirrors, Lighting | LIN nodes | TC_LIN_001–051 |

**Total: 35 test cases across 5 domains**

---

## UDS Service Coverage

| Service ID | Description | Tested |
|-----------|-------------|--------|
| 0x10 | Diagnostic Session Control | ✅ |
| 0x11 | ECU Reset | ✅ |
| 0x14 | Clear DTC Information | ✅ |
| 0x19 | Read DTC Information | ✅ |
| 0x22 | Read Data By Identifier | ✅ |
| 0x27 | Security Access (Seed-Key) | ✅ |
| 0x2E | Write Data By Identifier | ✅ |
| 0x31 | Routine Control | ✅ |
| 0x34 | Request Download | ✅ |

---

## LIN Body Control Coverage

| Node | Commands | Tests |
|------|----------|-------|
| `door_fl/fr/rl/rr` | lock, unlock | TC_LIN_001–005 |
| `all_doors` | lock, unlock (global) | TC_LIN_003–004 |
| `seat_heat_driver/passenger` | set_level (0=off, 1=low, 2=med, 3=high) | TC_LIN_010–014 |
| `seat_massage_driver/passenger` | set_mode (0=off, 1=wave, 2=pulse, 3=lumbar) | TC_LIN_020–024 |
| `mirror_fold` | fold, unfold | TC_LIN_030–032 |
| `ambient_light` | set_brightness (0–255) | TC_LIN_040–042 |
| `window_fl/fr` | set_position (0–100%) | TC_LIN_050–051 |

---

## Stack

- **Robot Framework** 7.x
- **Python** 3.x
- **Mock UDS + LIN Library** — simulates ECU and BCM responses without hardware dependency
- Designed to be extended with `python-can` and `python-lin` for real hardware integration

---

## Setup

```bash
pip install -r requirements.txt
```

---

## Run Tests

```bash
# Run entire suite
robot tests/

# Run by tag
robot --include smoke tests/
robot --include regression tests/
robot --include dtc tests/
robot --include bluetooth tests/
robot --include lin tests/
robot --include seat tests/
robot --include door tests/

# Run a single file
robot tests/04__infotainment_domain.robot
robot tests/05__lin_body_functions.robot
```

---

## Project Structure

```
uds-ecu-test-suite/
│
├── requirements.txt
├── README.md
│
├── library/
│   └── UDSLibrary.py          # Mock UDS + LIN Python library
│
├── resources/
│   └── uds_keywords.resource  # Reusable Robot Framework keywords
│
└── tests/
    ├── 01__session_management.robot   # UDS session control
    ├── 02__dtc_management.robot       # DTC read/clear
    ├── 03__ecu_programming.robot      # Security access + flashing
    ├── 04__infotainment_domain.robot  # IVI: Audio, BT, WiFi, Projection, Camera
    └── 05__lin_body_functions.robot   # LIN BCM: doors, seat heat/massage, mirrors
```

---

## Author

**Tejas Sunil Buva** — Automotive ECU & Infotainment Test Engineer  
M.Sc. Electrical Engineering & IT — Deggendorf Institute of Technology, Germany