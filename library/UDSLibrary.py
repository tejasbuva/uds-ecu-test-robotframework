"""
Mock UDS (ISO 14229) + LIN Library for Robot Framework
Simulates ECU responses for UDS diagnostic and LIN body function testing.
"""

import time

# Simulated ECU state
ECU_STATE = {
    "session": "default",
    "dtcs": ["P0100", "P0200", "P0300"],
    "security_unlocked": False,
}

# Simulated Infotainment ECU state
INFOTAINMENT_STATE = {
    "audio_volume": 15,
    "audio_source": "FM",
    "tuner_frequency": 98.3,
    "bt_status": "connected",
    "bt_device": "iPhone_Tejas",
    "wifi_status": "connected",
    "wifi_ssid": "CarHotspot_VW",
    "wifi_signal": -55,
    "projection_mode": "AndroidAuto",
    "projection_status": "active",
    "display_brightness": 80,
    "camera_status": "standby",
}

# Simulated LIN bus node state (Body Control Module)
LIN_STATE = {
    "door_fl": "locked",
    "door_fr": "locked",
    "door_rl": "locked",
    "door_rr": "locked",
    "seat_heat_driver": 0,       # 0=off, 1=low, 2=med, 3=high
    "seat_heat_passenger": 0,
    "seat_massage_driver": 0,    # 0=off, 1=wave, 2=pulse, 3=lumbar
    "seat_massage_passenger": 0,
    "seat_position_driver": 50,  # 0-100%
    "mirror_fold": "unfolded",
    "ambient_light": 0,          # 0-255
    "window_fl": 100,            # 0=closed, 100=fully open
    "window_fr": 100,
}

# Infotainment DID map (0x22 service)
INFOTAINMENT_DID_MAP = {
    0xA001: lambda: str(INFOTAINMENT_STATE["audio_volume"]),
    0xA002: lambda: INFOTAINMENT_STATE["audio_source"],
    0xA003: lambda: str(INFOTAINMENT_STATE["tuner_frequency"]),
    0xA010: lambda: INFOTAINMENT_STATE["bt_status"],
    0xA011: lambda: INFOTAINMENT_STATE["bt_device"],
    0xA020: lambda: INFOTAINMENT_STATE["wifi_status"],
    0xA021: lambda: INFOTAINMENT_STATE["wifi_ssid"],
    0xA022: lambda: str(INFOTAINMENT_STATE["wifi_signal"]),
    0xA030: lambda: INFOTAINMENT_STATE["projection_mode"],
    0xA031: lambda: INFOTAINMENT_STATE["projection_status"],
    0xA040: lambda: str(INFOTAINMENT_STATE["display_brightness"]),
    0xA050: lambda: INFOTAINMENT_STATE["camera_status"],
}

# Infotainment DID write map (0x2E service)
def write_infotainment_did(did, value):
    mapping = {
        0xA001: ("audio_volume", int),
        0xA002: ("audio_source", str),
        0xA003: ("tuner_frequency", float),
        0xA010: ("bt_status", str),
        0xA020: ("wifi_status", str),
        0xA030: ("projection_mode", str),
        0xA040: ("display_brightness", int),
    }
    if did in mapping:
        key, cast = mapping[did]
        INFOTAINMENT_STATE[key] = cast(value)
        return (0x6E, "writeSuccessful")
    return (0x7F, "requestOutOfRange")


# ── UDS CORE SERVICES ─────────────────────────────────────────────────────────

def open_can_channel(channel="virtual_can0", baudrate=500000):
    print(f"[CAN] Channel {channel} opened at {baudrate} baud")
    return True

def close_can_channel():
    print("[CAN] Channel closed")

def send_uds_request(service_id, sub_function=None, data=None):
    time.sleep(0.05)

    # 0x10 - Diagnostic Session Control
    if service_id == 0x10:
        session_map = {0x01: "default", 0x02: "programming", 0x03: "extended"}
        if sub_function in session_map:
            ECU_STATE["session"] = session_map[sub_function]
            return (0x50, session_map[sub_function])
        return (0x7F, "subFunctionNotSupported")

    # 0x11 - ECU Reset
    if service_id == 0x11:
        ECU_STATE["session"] = "default"
        ECU_STATE["security_unlocked"] = False
        return (0x51, "resetSuccessful")

    # 0x19 - Read DTC Information
    if service_id == 0x19:
        return (0x59, ECU_STATE["dtcs"])

    # 0x14 - Clear DTC
    if service_id == 0x14:
        ECU_STATE["dtcs"].clear()
        return (0x54, "dtcCleared")

    # 0x22 - Read Data By Identifier (standard ECU + infotainment)
    if service_id == 0x22:
        standard_did_map = {
            0xF190: "WVWZZZ1KZAM123456",
            0xF187: "1K0907115F",
            0xF189: "0001",
        }
        if data in standard_did_map:
            return (0x62, standard_did_map[data])
        if data in INFOTAINMENT_DID_MAP:
            return (0x62, INFOTAINMENT_DID_MAP[data]())
        return (0x7F, "requestOutOfRange")

    # 0x2E - Write Data By Identifier
    if service_id == 0x2E:
        did, value = data if isinstance(data, tuple) else (data, None)
        return write_infotainment_did(did, value)

    # 0x27 - Security Access
    if service_id == 0x27:
        if sub_function == 0x01:
            return (0x67, "seed:A1B2C3D4")
        if sub_function == 0x02:
            ECU_STATE["security_unlocked"] = True
            return (0x67, "accessGranted")
        return (0x7F, "requestOutOfRange")

    # 0x31 - Routine Control
    if service_id == 0x31:
        return (0x71, "routineCompleted")

    # 0x34 - Request Download
    if service_id == 0x34:
        if ECU_STATE["session"] != "programming":
            return (0x7F, "conditionsNotCorrect")
        return (0x74, "downloadAccepted")

    return (0x7F, "serviceNotSupported")


# ── INFOTAINMENT HELPERS ──────────────────────────────────────────────────────

def read_infotainment_did(did_hex):
    """Read an infotainment DID directly by hex value."""
    return send_uds_request(0x22, data=did_hex)

def write_infotainment_did_request(did_hex, value):
    """Write an infotainment DID via 0x2E service."""
    return send_uds_request(0x2E, data=(did_hex, value))

def get_infotainment_state(key):
    """Return current value of an infotainment state variable."""
    if key not in INFOTAINMENT_STATE:
        raise KeyError(f"Unknown infotainment state key: {key}")
    return INFOTAINMENT_STATE[key]


# ── LIN BUS OPERATIONS ────────────────────────────────────────────────────────

def open_lin_channel(channel="virtual_lin0", baudrate=19200):
    print(f"[LIN] Channel {channel} opened at {baudrate} baud")
    return True

def close_lin_channel():
    print("[LIN] Channel closed")

def send_lin_command(node, command, value=None):
    """
    Simulate sending a LIN command to a body control node.
    node: e.g. 'door_fl', 'seat_driver', 'mirror'
    command: e.g. 'lock', 'unlock', 'set_heat', 'set_massage'
    value: optional parameter (e.g. heat level 0-3)
    """
    time.sleep(0.03)

    # Door lock/unlock
    if node in ("door_fl", "door_fr", "door_rl", "door_rr"):
        if command in ("lock", "unlock"):
            LIN_STATE[node] = command + "ed"
            return ("ACK", f"{node}:{LIN_STATE[node]}")
        return ("NACK", "unknownCommand")

    # All doors at once
    if node == "all_doors":
        if command in ("lock", "unlock"):
            for door in ("door_fl", "door_fr", "door_rl", "door_rr"):
                LIN_STATE[door] = command + "ed"
            return ("ACK", f"all_doors:{command}ed")
        return ("NACK", "unknownCommand")

    # Seat heating
    if node in ("seat_heat_driver", "seat_heat_passenger"):
        if command == "set_level" and value is not None:
            level = int(value)
            if 0 <= level <= 3:
                LIN_STATE[node] = level
                label = {0: "off", 1: "low", 2: "medium", 3: "high"}[level]
                return ("ACK", f"{node}:{label}")
            return ("NACK", "valueOutOfRange")
        return ("NACK", "unknownCommand")

    # Seat massage
    if node in ("seat_massage_driver", "seat_massage_passenger"):
        if command == "set_mode" and value is not None:
            mode = int(value)
            if 0 <= mode <= 3:
                LIN_STATE[node] = mode
                label = {0: "off", 1: "wave", 2: "pulse", 3: "lumbar"}[mode]
                return ("ACK", f"{node}:{label}")
            return ("NACK", "valueOutOfRange")
        return ("NACK", "unknownCommand")

    # Mirror fold/unfold
    if node == "mirror_fold":
        if command in ("fold", "unfold"):
            LIN_STATE["mirror_fold"] = command + "ed" if command == "fold" else "unfolded"
            return ("ACK", f"mirror:{LIN_STATE['mirror_fold']}")
        return ("NACK", "unknownCommand")

    # Ambient lighting
    if node == "ambient_light":
        if command == "set_brightness" and value is not None:
            brightness = int(value)
            if 0 <= brightness <= 255:
                LIN_STATE["ambient_light"] = brightness
                return ("ACK", f"ambient_light:{brightness}")
            return ("NACK", "valueOutOfRange")
        return ("NACK", "unknownCommand")

    # Window control
    if node in ("window_fl", "window_fr"):
        if command == "set_position" and value is not None:
            pos = int(value)
            if 0 <= pos <= 100:
                LIN_STATE[node] = pos
                return ("ACK", f"{node}:position={pos}%")
            return ("NACK", "valueOutOfRange")
        return ("NACK", "unknownCommand")

    return ("NACK", "unknownNode")


def read_lin_status(node):
    """Read current status of a LIN node."""
    if node not in LIN_STATE:
        raise KeyError(f"Unknown LIN node: {node}")
    return ("ACK", str(LIN_STATE[node]))

def lin_response_should_be_ack(response_tuple):
    """Assert LIN response is ACK."""
    code, data = response_tuple
    if code != "ACK":
        raise AssertionError(f"Expected ACK but got {code}: {data}")

def lin_response_should_contain(response_tuple, expected):
    """Assert LIN response data contains expected string."""
    _, data = response_tuple
    if expected not in str(data):
        raise AssertionError(f"Expected '{expected}' in LIN response but got '{data}'")


# ── SHARED ASSERTION HELPERS ──────────────────────────────────────────────────

def response_should_be_positive(response_tuple):
    code, data = response_tuple
    if code == 0x7F:
        raise AssertionError(f"Negative UDS response received: NRC={data}")
    return True

def response_data_should_contain(response_tuple, expected):
    _, data = response_tuple
    if isinstance(data, list):
        if expected not in data:
            raise AssertionError(f"Expected '{expected}' not found in {data}")
    else:
        if expected not in str(data):
            raise AssertionError(f"Expected '{expected}' not found in '{data}'")

def response_data_should_equal(response_tuple, expected):
    _, data = response_tuple
    if str(data) != str(expected):
        raise AssertionError(f"Expected '{expected}' but got '{data}'")

def get_response_data(response_tuple):
    return response_tuple[1]

def get_response_code(response_tuple):
    return response_tuple[0]