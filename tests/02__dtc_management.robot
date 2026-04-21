*** Settings ***
Documentation     UDS DTC Management Tests — ISO 14229 Service 0x19 / 0x14
...               Validates fault code read, verification, and clear operations
Resource          ../resources/uds_keywords.resource
Suite Setup       Open ECU Connection
Suite Teardown    Close ECU Connection

*** Test Cases ***
TC_DTC_001: Read Stored DTCs From ECU
    [Documentation]    Verify ECU returns stored DTC list via service 0x19
    [Tags]    dtc    smoke    regression
    ${resp}=    Read DTC List
    Response Data Should Contain    ${resp}    P0100

TC_DTC_002: Verify Known DTC Is Present
    [Documentation]    Confirm specific DTC P0200 is active in ECU memory
    [Tags]    dtc    regression
    ${resp}=    Read DTC List
    Response Data Should Contain    ${resp}    P0200

TC_DTC_003: Clear All DTCs And Verify Empty
    [Documentation]    Clear DTCs via 0x14 and confirm list is empty
    [Tags]    dtc    regression
    Clear All DTCs
    ${resp}=    Read DTC List
    ${data}=    Get Response Data    ${resp}
    Should Be Empty    ${data}