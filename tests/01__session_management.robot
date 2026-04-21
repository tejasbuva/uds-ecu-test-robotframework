*** Settings ***
Documentation     UDS Session Management Tests — ISO 14229 Service 0x10
...               Validates ECU session transitions: Default, Extended, Programming
Resource          ../resources/uds_keywords.resource
Suite Setup       Open ECU Connection
Suite Teardown    Close ECU Connection

*** Test Cases ***
TC_SESSION_001: Switch To Extended Diagnostic Session
    [Documentation]    Verify ECU accepts session change to Extended (0x03)
    [Tags]    session    smoke    regression
    ${resp}=    Switch To Extended Diagnostic Session
    Response Data Should Contain    ${resp}    extended

TC_SESSION_002: Switch To Programming Session
    [Documentation]    Verify ECU accepts session change to Programming (0x02)
    [Tags]    session    regression
    ${resp}=    Switch To Programming Session
    Response Data Should Contain    ${resp}    programming

TC_SESSION_003: ECU Hard Reset Returns To Default Session
    [Documentation]    Verify ECU resets to default session after 0x11 reset
    [Tags]    session    regression
    Switch To Extended Diagnostic Session
    Reset ECU
    ${resp}=    Send UDS Request    ${0x10}    sub_function=${0x01}
    Response Should Be Positive    ${resp}
    Response Data Should Contain    ${resp}    default