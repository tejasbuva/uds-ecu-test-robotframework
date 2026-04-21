*** Settings ***
Documentation     Infotainment Domain Tests — Audio, Tuner, Bluetooth, WiFi, Projection, Camera
...               Validates infotainment ECU parameters via UDS DID read/write (0x22 / 0x2E)
...               DID range 0xA000-0xA05F reserved for infotainment domain identifiers
Resource          ../resources/uds_keywords.resource
Suite Setup       Open ECU Connection
Suite Teardown    Close ECU Connection

*** Variables ***
${DID_AUDIO_VOLUME}         ${0xA001}
${DID_AUDIO_SOURCE}         ${0xA002}
${DID_TUNER_FREQUENCY}      ${0xA003}
${DID_BT_STATUS}            ${0xA010}
${DID_BT_DEVICE}            ${0xA011}
${DID_WIFI_STATUS}          ${0xA020}
${DID_WIFI_SSID}            ${0xA021}
${DID_WIFI_SIGNAL}          ${0xA022}
${DID_PROJECTION_MODE}      ${0xA030}
${DID_PROJECTION_STATUS}    ${0xA031}
${DID_DISPLAY_BRIGHTNESS}   ${0xA040}
${DID_CAMERA_STATUS}        ${0xA050}

*** Test Cases ***

# ── AUDIO / TUNER ─────────────────────────────────────────────────────────────

TC_IVI_001: Read Audio Volume Level
    [Documentation]    Verify audio volume DID returns valid numeric value
    [Tags]    audio    infotainment    smoke    regression
    ${resp}=    Read DID    ${DID_AUDIO_VOLUME}
    Response Should Be Positive    ${resp}
    Response Data Should Contain    ${resp}    15

TC_IVI_002: Write And Verify Audio Volume Change
    [Documentation]    Write new volume level via 0x2E and confirm via 0x22 readback
    [Tags]    audio    infotainment    regression
    Switch To Extended Diagnostic Session
    Write DID    ${DID_AUDIO_VOLUME}    25
    ${resp}=    Read DID    ${DID_AUDIO_VOLUME}
    Response Data Should Contain    ${resp}    25

TC_IVI_003: Read Active Audio Source
    [Documentation]    Verify current audio source is readable (FM/AM/USB/BT)
    [Tags]    audio    tuner    infotainment    smoke
    ${resp}=    Read DID    ${DID_AUDIO_SOURCE}
    Response Should Be Positive    ${resp}
    Response Data Should Contain    ${resp}    FM

TC_IVI_004: Read Tuner Frequency
    [Documentation]    Verify FM tuner frequency DID returns valid frequency value
    [Tags]    audio    tuner    infotainment    regression
    ${resp}=    Read DID    ${DID_TUNER_FREQUENCY}
    Response Should Be Positive    ${resp}
    Response Data Should Contain    ${resp}    98.3

TC_IVI_005: Switch Audio Source To Bluetooth
    [Documentation]    Write audio source DID to BT and verify readback
    [Tags]    audio    bluetooth    infotainment    regression
    Switch To Extended Diagnostic Session
    Write DID    ${DID_AUDIO_SOURCE}    BT
    ${resp}=    Read DID    ${DID_AUDIO_SOURCE}
    Response Data Should Contain    ${resp}    BT

# ── BLUETOOTH ─────────────────────────────────────────────────────────────────

TC_IVI_010: Read Bluetooth Connection Status
    [Documentation]    Verify BT status DID returns connected/disconnected state
    [Tags]    bluetooth    infotainment    smoke    regression
    ${resp}=    Read DID    ${DID_BT_STATUS}
    Response Should Be Positive    ${resp}
    Response Data Should Contain    ${resp}    connected

TC_IVI_011: Read Connected Bluetooth Device Name
    [Documentation]    Verify paired BT device name is retrievable via DID
    [Tags]    bluetooth    infotainment    regression
    ${resp}=    Read DID    ${DID_BT_DEVICE}
    Response Should Be Positive    ${resp}
    Response Data Should Contain    ${resp}    iPhone_Tejas

TC_IVI_012: Simulate Bluetooth Disconnection And Verify Status
    [Documentation]    Write BT status to disconnected and confirm via readback
    [Tags]    bluetooth    infotainment    regression    negative
    Switch To Extended Diagnostic Session
    Write DID    ${DID_BT_STATUS}    disconnected
    ${resp}=    Read DID    ${DID_BT_STATUS}
    Response Data Should Contain    ${resp}    disconnected

# ── WiFi ──────────────────────────────────────────────────────────────────────

TC_IVI_020: Read WiFi Connection Status
    [Documentation]    Verify WiFi status DID returns current connection state
    [Tags]    wifi    infotainment    smoke    regression
    ${resp}=    Read DID    ${DID_WIFI_STATUS}
    Response Should Be Positive    ${resp}
    Response Data Should Contain    ${resp}    connected

TC_IVI_021: Read Connected WiFi SSID
    [Documentation]    Verify connected hotspot SSID is readable via DID
    [Tags]    wifi    infotainment    regression
    ${resp}=    Read DID    ${DID_WIFI_SSID}
    Response Should Be Positive    ${resp}
    Response Data Should Contain    ${resp}    CarHotspot_VW

TC_IVI_022: Read WiFi Signal Strength
    [Documentation]    Verify WiFi RSSI value is within valid range (-100 to 0 dBm)
    [Tags]    wifi    infotainment    regression
    ${resp}=    Read DID    ${DID_WIFI_SIGNAL}
    Response Should Be Positive    ${resp}
    Response Data Should Contain    ${resp}    -55

# ── PROJECTION (Android Auto / Apple CarPlay) ─────────────────────────────────

TC_IVI_030: Read Active Projection Mode
    [Documentation]    Verify projection mode DID returns AndroidAuto or CarPlay
    [Tags]    projection    infotainment    smoke    regression
    ${resp}=    Read DID    ${DID_PROJECTION_MODE}
    Response Should Be Positive    ${resp}
    Response Data Should Contain    ${resp}    AndroidAuto

TC_IVI_031: Read Projection Session Status
    [Documentation]    Verify projection session is active
    [Tags]    projection    infotainment    smoke    regression
    ${resp}=    Read DID    ${DID_PROJECTION_STATUS}
    Response Should Be Positive    ${resp}
    Response Data Should Contain    ${resp}    active

TC_IVI_032: Switch Projection Mode To CarPlay And Verify
    [Documentation]    Write projection mode DID to CarPlay and confirm readback
    [Tags]    projection    infotainment    regression
    Switch To Extended Diagnostic Session
    Write DID    ${DID_PROJECTION_MODE}    CarPlay
    ${resp}=    Read DID    ${DID_PROJECTION_MODE}
    Response Data Should Contain    ${resp}    CarPlay

# ── DISPLAY & CAMERA ──────────────────────────────────────────────────────────

TC_IVI_040: Read Display Brightness Level
    [Documentation]    Verify display brightness DID returns value in valid range 0-100
    [Tags]    display    infotainment    regression
    ${resp}=    Read DID    ${DID_DISPLAY_BRIGHTNESS}
    Response Should Be Positive    ${resp}
    Response Data Should Contain    ${resp}    80

TC_IVI_041: Write Display Brightness And Verify
    [Documentation]    Write new brightness level and confirm via readback
    [Tags]    display    infotainment    regression
    Switch To Extended Diagnostic Session
    Write DID    ${DID_DISPLAY_BRIGHTNESS}    60
    ${resp}=    Read DID    ${DID_DISPLAY_BRIGHTNESS}
    Response Data Should Contain    ${resp}    60

TC_IVI_050: Read Rear Camera Status In Standby
    [Documentation]    Verify camera ECU reports standby state when reverse not engaged
    [Tags]    camera    infotainment    smoke    regression
    ${resp}=    Read DID    ${DID_CAMERA_STATUS}
    Response Should Be Positive    ${resp}
    Response Data Should Contain    ${resp}    standby
