*** Settings ***
Documentation     LIN Bus Body Function Tests — Door Lock, Seat Heating, Massage, Mirrors, Ambient Light
...               Validates LIN body control module (BCM) commands and state feedback
...               LIN nodes: door_fl/fr/rl/rr, seat_heat_driver/passenger,
...               seat_massage_driver/passenger, mirror_fold, ambient_light, window_fl/fr
Resource          ../resources/uds_keywords.resource
Suite Setup       Open LIN Connection
Suite Teardown    Close LIN Connection

*** Test Cases ***

# ── DOOR LOCK / UNLOCK ────────────────────────────────────────────────────────

TC_LIN_001: Lock Front Left Door
    [Documentation]    Send LIN lock command to front-left door and verify state
    [Tags]    door    lin    smoke    regression
    ${resp}=    Lock Door    door_fl
    Lin Response Should Contain    ${resp}    locked

TC_LIN_002: Unlock Front Right Door
    [Documentation]    Send LIN unlock command to front-right door and verify state
    [Tags]    door    lin    regression
    ${resp}=    Unlock Door    door_fr
    Lin Response Should Contain    ${resp}    unlocked

TC_LIN_003: Lock All Doors Simultaneously
    [Documentation]    Send global lock command and verify all doors respond
    [Tags]    door    lin    smoke    regression
    ${resp}=    Lock Door    all_doors
    Lin Response Should Contain    ${resp}    locked

TC_LIN_004: Unlock All Doors And Verify Each Node
    [Documentation]    Unlock all doors then read back individual node states
    [Tags]    door    lin    regression
    Unlock Door    all_doors
    ${fl}=    Read LIN Node Status    door_fl
    Lin Response Should Contain    ${fl}    unlocked
    ${fr}=    Read LIN Node Status    door_fr
    Lin Response Should Contain    ${fr}    unlocked
    ${rl}=    Read LIN Node Status    door_rl
    Lin Response Should Contain    ${rl}    unlocked
    ${rr}=    Read LIN Node Status    door_rr
    Lin Response Should Contain    ${rr}    unlocked

TC_LIN_005: Lock Then Unlock Rear Left Door
    [Documentation]    Verify door transitions correctly between locked and unlocked states
    [Tags]    door    lin    regression
    Lock Door    door_rl
    ${locked}=    Read LIN Node Status    door_rl
    Lin Response Should Contain    ${locked}    locked
    Unlock Door    door_rl
    ${unlocked}=    Read LIN Node Status    door_rl
    Lin Response Should Contain    ${unlocked}    unlocked

# ── SEAT HEATING ──────────────────────────────────────────────────────────────

TC_LIN_010: Set Driver Seat Heating To Low
    [Documentation]    Set driver seat heating to level 1 (low) and verify
    [Tags]    seat    heating    lin    smoke    regression
    ${resp}=    Set Seat Heating    driver    1
    Lin Response Should Contain    ${resp}    low

TC_LIN_011: Set Driver Seat Heating To High
    [Documentation]    Set driver seat heating to level 3 (high) and verify
    [Tags]    seat    heating    lin    regression
    ${resp}=    Set Seat Heating    driver    3
    Lin Response Should Contain    ${resp}    high

TC_LIN_012: Set Passenger Seat Heating To Medium
    [Documentation]    Set passenger seat heating to level 2 (medium) and verify
    [Tags]    seat    heating    lin    regression
    ${resp}=    Set Seat Heating    passenger    2
    Lin Response Should Contain    ${resp}    medium

TC_LIN_013: Turn Off Driver Seat Heating
    [Documentation]    Set driver seat heating to level 0 (off) and verify deactivation
    [Tags]    seat    heating    lin    regression
    Set Seat Heating    driver    3
    ${resp}=    Set Seat Heating    driver    0
    Lin Response Should Contain    ${resp}    off

TC_LIN_014: Verify Seat Heating Level Persists After Read
    [Documentation]    Write heating level and confirm via node status readback
    [Tags]    seat    heating    lin    regression
    Set Seat Heating    passenger    2
    ${resp}=    Read LIN Node Status    seat_heat_passenger
    Lin Response Should Contain    ${resp}    2

# ── SEAT MASSAGE ──────────────────────────────────────────────────────────────

TC_LIN_020: Activate Driver Seat Wave Massage
    [Documentation]    Set driver seat massage to mode 1 (wave) and verify
    [Tags]    seat    massage    lin    smoke    regression
    ${resp}=    Set Seat Massage    driver    1
    Lin Response Should Contain    ${resp}    wave

TC_LIN_021: Activate Driver Seat Pulse Massage
    [Documentation]    Set driver seat massage to mode 2 (pulse) and verify
    [Tags]    seat    massage    lin    regression
    ${resp}=    Set Seat Massage    driver    2
    Lin Response Should Contain    ${resp}    pulse

TC_LIN_022: Activate Driver Seat Lumbar Massage
    [Documentation]    Set driver seat massage to mode 3 (lumbar support) and verify
    [Tags]    seat    massage    lin    regression
    ${resp}=    Set Seat Massage    driver    3
    Lin Response Should Contain    ${resp}    lumbar

TC_LIN_023: Activate Passenger Seat Wave Massage
    [Documentation]    Set passenger seat massage to mode 1 (wave) and verify
    [Tags]    seat    massage    lin    regression
    ${resp}=    Set Seat Massage    passenger    1
    Lin Response Should Contain    ${resp}    wave

TC_LIN_024: Deactivate Seat Massage And Verify Off State
    [Documentation]    Turn off massage mode and confirm ECU reports off state
    [Tags]    seat    massage    lin    regression
    Set Seat Massage    driver    2
    ${resp}=    Set Seat Massage    driver    0
    Lin Response Should Contain    ${resp}    off

# ── MIRROR CONTROL ────────────────────────────────────────────────────────────

TC_LIN_030: Fold Side Mirrors
    [Documentation]    Send LIN fold command to mirror node and verify folded state
    [Tags]    mirror    lin    smoke    regression
    ${resp}=    Fold Mirrors
    Lin Response Should Contain    ${resp}    folded

TC_LIN_031: Unfold Side Mirrors
    [Documentation]    Send LIN unfold command and verify mirrors return to deployed position
    [Tags]    mirror    lin    regression
    Fold Mirrors
    ${resp}=    Unfold Mirrors
    Lin Response Should Contain    ${resp}    unfolded

TC_LIN_032: Verify Mirror State Transitions Correctly
    [Documentation]    Confirm mirror transitions fold → unfold → fold without error
    [Tags]    mirror    lin    regression
    ${r1}=    Fold Mirrors
    Lin Response Should Contain    ${r1}    folded
    ${r2}=    Unfold Mirrors
    Lin Response Should Contain    ${r2}    unfolded
    ${r3}=    Fold Mirrors
    Lin Response Should Contain    ${r3}    folded

# ── AMBIENT LIGHTING ──────────────────────────────────────────────────────────

TC_LIN_040: Set Ambient Lighting To Full Brightness
    [Documentation]    Set ambient light to maximum (255) and verify via readback
    [Tags]    ambient    lighting    lin    smoke    regression
    ${resp}=    Set Ambient Lighting    255
    Lin Response Should Contain    ${resp}    255

TC_LIN_041: Set Ambient Lighting To Low Level
    [Documentation]    Set ambient light to dim setting (30) and verify
    [Tags]    ambient    lighting    lin    regression
    ${resp}=    Set Ambient Lighting    30
    Lin Response Should Contain    ${resp}    30

TC_LIN_042: Turn Off Ambient Lighting
    [Documentation]    Set ambient brightness to 0 and confirm lights off
    [Tags]    ambient    lighting    lin    regression
    Set Ambient Lighting    200
    ${resp}=    Set Ambient Lighting    0
    Lin Response Should Contain    ${resp}    0

# ── WINDOW CONTROL ────────────────────────────────────────────────────────────

TC_LIN_050: Set Front Left Window To Half Open
    [Documentation]    Set window position to 50% and verify via node status
    [Tags]    window    lin    regression
    ${resp}=    Send LIN Command    window_fl    set_position    50
    Lin Response Should Be Ack    ${resp}
    Lin Response Should Contain    ${resp}    50

TC_LIN_051: Close Front Right Window Fully
    [Documentation]    Set window position to 0% (fully closed) and verify
    [Tags]    window    lin    regression
    ${resp}=    Send LIN Command    window_fr    set_position    0
    Lin Response Should Be Ack    ${resp}
    Lin Response Should Contain    ${resp}    0
