*** Settings ***
Documentation     UDS ECU Programming Sequence Tests — ISO 14229 Service 0x34
...               Validates programming session entry, security access, and download request
Resource          ../resources/uds_keywords.resource
Suite Setup       Open ECU Connection
Suite Teardown    Close ECU Connection

*** Test Cases ***
TC_PROG_001: Enter Programming Session Successfully
    [Documentation]    Verify ECU transitions to programming session
    [Tags]    programming    smoke
    ${resp}=    Switch To Programming Session
    Response Data Should Contain    ${resp}    programming

TC_PROG_002: Security Access Seed-Key Exchange
    [Documentation]    Verify seed request and key response via service 0x27
    [Tags]    programming    security    regression
    Switch To Programming Session
    ${resp}=    Unlock Security Access
    Response Data Should Contain    ${resp}    accessGranted

TC_PROG_003: Request Download Accepted In Programming Session
    [Documentation]    Verify 0x34 RequestDownload accepted after session + security
    [Tags]    programming    regression
    Switch To Programming Session
    Unlock Security Access
    ${resp}=    Send UDS Request    ${0x34}
    Response Should Be Positive    ${resp}
    Response Data Should Contain    ${resp}    downloadAccepted

TC_PROG_004: Request Download Rejected Outside Programming Session
    [Documentation]    Verify 0x34 is rejected in default session (negative response expected)
    [Tags]    programming    negative
    Reset ECU
    ${resp}=    Send UDS Request    ${0x34}
    ${code}=    Get Response Code    ${resp}
    Should Be Equal As Integers    ${code}    ${0x7F}