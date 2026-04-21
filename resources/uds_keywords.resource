*** Settings ***
Library    ../library/UDSLibrary.py

*** Keywords ***

# ── CAN / UDS ─────────────────────────────────────────────────────────────────

Open ECU Connection
    [Documentation]    Opens virtual CAN channel to ECU
    Open CAN Channel    virtual_can0    500000

Close ECU Connection
    [Documentation]    Closes CAN channel
    Close CAN Channel

Switch To Extended Diagnostic Session
    [Documentation]    Sends DSC request to switch to extended session (0x10 0x03)
    ${response}=    Send UDS Request    ${0x10}    sub_function=${0x03}
    Response Should Be Positive    ${response}
    RETURN    ${response}

Switch To Programming Session
    [Documentation]    Sends DSC request to switch to programming session (0x10 0x02)
    ${response}=    Send UDS Request    ${0x10}    sub_function=${0x02}
    Response Should Be Positive    ${response}
    RETURN    ${response}

Unlock Security Access
    [Documentation]    Performs seed-key security access (0x27)
    ${seed_resp}=    Send UDS Request    ${0x27}    sub_function=${0x01}
    Response Should Be Positive    ${seed_resp}
    ${key_resp}=    Send UDS Request    ${0x27}    sub_function=${0x02}
    Response Should Be Positive    ${key_resp}
    RETURN    ${key_resp}

Read DTC List
    [Documentation]    Reads all stored DTCs via service 0x19
    ${response}=    Send UDS Request    ${0x19}
    Response Should Be Positive    ${response}
    RETURN    ${response}

Clear All DTCs
    [Documentation]    Clears all DTCs via service 0x14
    ${response}=    Send UDS Request    ${0x14}
    Response Should Be Positive    ${response}

Read DID
    [Arguments]    ${did}
    [Documentation]    Reads a Data Identifier via service 0x22
    ${response}=    Send UDS Request    ${0x22}    data=${did}
    Response Should Be Positive    ${response}
    RETURN    ${response}

Write DID
    [Arguments]    ${did}    ${value}
    [Documentation]    Writes a Data Identifier via service 0x2E
    ${response}=    Write Infotainment DID Request    ${did}    ${value}
    Response Should Be Positive    ${response}
    RETURN    ${response}

Reset ECU
    [Documentation]    Triggers ECU hard reset via service 0x11
    ${response}=    Send UDS Request    ${0x11}
    Response Should Be Positive    ${response}

# ── LIN BUS ───────────────────────────────────────────────────────────────────

Open LIN Connection
    [Documentation]    Opens virtual LIN channel to Body Control Module
    Open LIN Channel    virtual_lin0    19200

Close LIN Connection
    [Documentation]    Closes LIN channel
    Close LIN Channel

Lock Door
    [Arguments]    ${door}
    [Documentation]    Locks a specific door via LIN — e.g. door_fl, all_doors
    ${response}=    Send LIN Command    ${door}    lock
    Lin Response Should Be Ack    ${response}
    RETURN    ${response}

Unlock Door
    [Arguments]    ${door}
    [Documentation]    Unlocks a specific door via LIN
    ${response}=    Send LIN Command    ${door}    unlock
    Lin Response Should Be Ack    ${response}
    RETURN    ${response}

Set Seat Heating
    [Arguments]    ${seat}    ${level}
    [Documentation]    Sets seat heating level — seat: driver/passenger, level: 0-3
    ${node}=    Set Variable    seat_heat_${seat}
    ${response}=    Send LIN Command    ${node}    set_level    ${level}
    Lin Response Should Be Ack    ${response}
    RETURN    ${response}

Set Seat Massage
    [Arguments]    ${seat}    ${mode}
    [Documentation]    Sets seat massage mode — seat: driver/passenger, mode: 0-3
    ${node}=    Set Variable    seat_massage_${seat}
    ${response}=    Send LIN Command    ${node}    set_mode    ${mode}
    Lin Response Should Be Ack    ${response}
    RETURN    ${response}

Set Ambient Lighting
    [Arguments]    ${brightness}
    [Documentation]    Sets ambient light brightness 0-255 via LIN
    ${response}=    Send LIN Command    ambient_light    set_brightness    ${brightness}
    Lin Response Should Be Ack    ${response}
    RETURN    ${response}

Fold Mirrors
    [Documentation]    Sends LIN command to fold side mirrors
    ${response}=    Send LIN Command    mirror_fold    fold
    Lin Response Should Be Ack    ${response}
    RETURN    ${response}

Unfold Mirrors
    [Documentation]    Sends LIN command to unfold side mirrors
    ${response}=    Send LIN Command    mirror_fold    unfold
    Lin Response Should Be Ack    ${response}
    RETURN    ${response}

Read LIN Node Status
    [Arguments]    ${node}
    [Documentation]    Reads current status of a LIN node
    ${response}=    Read Lin Status    ${node}
    Lin Response Should Be Ack    ${response}
    RETURN    ${response}
