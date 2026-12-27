*** Settings ***
Documentation     Test conversions of time
Resource          ../resource.robot
Library           ../utilities/ConversionLibrary.py
Library           ../utilities/FitsLibrary.py


*** Variables ***
# an image without an observation time
&{HEADER}    CTYPE1='RA---SIN'    CRVAL1=150.0    CRPIX1=11.0    CDELT1=-0.000138888888889    CUNIT1='deg'
...    CTYPE2='DEC--SIN'    CRVAL2=40.0    CRPIX2=11.0    CDELT2=0.000138888888889    CUNIT2='deg'    RADESYS='ICRS'    BUNIT='Jy/beam'
# around the start of the daylight saving time in London, and after its end in New York
@{TIMES}    2026-03-29T00:59:59.500    2026-03-29T01:00:00.123456    2026-11-01T06:30:00
${TIME_WARNING}    css:.time-label-warning
${REFERENCE_ISO}    data:testid:animator-relative-reference-iso
${REFERENCE_MJD}    data:testid:animator-relative-reference-mjd


*** Test Cases ***
Time conversion
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    variable_source_09.fits
    Append Image    variable_source_04.fits
    Append Image    variable_source_10.fits
    Append Image    variable_source_08.fits
    Mouse Over    ${VIEWER_11_CANVAS}
    Click Element    data:testid:image-list-3-matching-t

    # switch to the animator widget and enable its settings dialog
    Click Element    //*[normalize-space(text())='Animator']
    Click Element    data:testid:animator-0-header-settings-button
    
    # switch to ISO 8601 time format
    Click Element    data:testid:animator-time-label-format
    Click Element    //*[normalize-space(text())='ISO 8601']
    # set precision to seconds
    Click Element    data:testid:animator-iso-time-precision
    Click Element    //*[normalize-space(text())='Seconds']
    # check format: time zone UTC (skip custom time zone test), precision seconds
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    2026-01-01T16:00:00Z

    # switch to MJD time format
    Click Element    data:testid:animator-time-label-format
    Click Element    //*[normalize-space(text())='Modified Julian Date (MJD)']
    # set precision to 
    Click Element    data:testid:animator-numeric-time-precision
    Click Element    //*[@id="bp6-tab-panel_animatorSettingsTabs_time-series"]/div/section[3]/div/div/div/select/option[11]
    # check format: scale UTC
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    61041.666666667
    # check format: scale TAI
    Click Element    data:testid:animator-time-scale
    Click Element    //*[normalize-space(text())='TAI']
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    61041.667094907
    # check format: scale TT
    Click Element    data:testid:animator-time-scale
    Click Element    //*[normalize-space(text())='TT']
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    61041.667467407
    # check format: scale TCG
    Click Element    data:testid:animator-time-scale
    Click Element    //*[normalize-space(text())='TCG']
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    61041.667479881

    # switch to JD time format
    Click Element    data:testid:animator-time-label-format
    Click Element    //*[normalize-space(text())='Julian Date (JD)']
    # check format: scale UTC
    Click Element    data:testid:animator-time-scale
    Click Element    //*[normalize-space(text())='UTC']
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    2461042.166666667
    # check format: scale TAI
    Click Element    data:testid:animator-time-scale
    Click Element    //*[normalize-space(text())='TAI']
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    2461042.167094907
    # check format: scale TT
    Click Element    data:testid:animator-time-scale
    Click Element    //*[normalize-space(text())='TT']
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    2461042.167467407
    # check format: scale TCG
    Click Element    data:testid:animator-time-scale
    Click Element    //*[normalize-space(text())='TCG']
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    2461042.167479881
    
    # switch to relative time format
    Click Element    data:testid:animator-time-label-format
    Click Element    //*[normalize-space(text())='Relative']
    # set scale to UTC
    Click Element    data:testid:animator-time-scale
    Click Element    //*[normalize-space(text())='UTC']
    # set relative unit to hours
    Click Element    data:testid:animator-relative-time-unit
    Click Element    //*[normalize-space(text())='Hours']
    # check format: reference as first observation
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    0.000000000 h
    
    # check format: reference as time-series image with reference image as "variable_source_08.fits"
    Click Element    data:testid:animator-relative-reference
    Click Element    //*[normalize-space(text())='Time-series image']
    Click Element    data:testid:animator-relative-reference-image
    Click Element    //*[@id="bp6-tab-panel_animatorSettingsTabs_time-series"]/div/section[2]/div[3]/div/div/select/option[2]
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    -21.333333333 h

    # check format: reference as a custom epoch of MJD 65000
    Click Element    data:testid:animator-relative-reference
    Click Element    //*[normalize-space(text())='Custom epoch']
    Input Text    data:testid:animator-relative-reference-mjd    65000
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    -95000.000000000 h

    # test workspace snapshot
    Test Workspace Snapshot
    [Teardown]    Kill carta_backend And Close Browser


Precision Of Time Labels
    [Setup]    Setup Generated Image Test
    Load Time Series    @{TIMES}
    Time Labels Should Be    03-29 00:59    03-29 01:00    11-01 06:30
    Select Time Option    time-label-format    ISO 8601
    # the shortest one that is different for all images
    Time Labels Should Be    2026-03-29T00Z    2026-03-29T01Z    2026-11-01T06Z
    Page Should Not Contain Element    ${TIME_WARNING}
    FOR    ${precision}    ${first}    ${second}    ${third}    IN
    ...    Years    2026    2026    2026
    ...    Months    2026-03    2026-03    2026-11
    ...    Days    2026-03-29    2026-03-29    2026-11-01
        Select Time Option    iso-time-precision    ${precision}
        Time Labels Should Be    ${first}    ${second}    ${third}
        Page Should Contain    Some observations share a tick label. Increase the precision.
    END
    FOR    ${precision}    ${first}    ${second}    ${third}    IN
    ...    Hours    2026-03-29T00Z    2026-03-29T01Z    2026-11-01T06Z
    ...    Minutes    2026-03-29T00:59Z    2026-03-29T01:00Z    2026-11-01T06:30Z
    ...    Seconds    2026-03-29T00:59:59Z    2026-03-29T01:00:00Z    2026-11-01T06:30:00Z
    ...    Milliseconds    2026-03-29T00:59:59.500Z    2026-03-29T01:00:00.123Z    2026-11-01T06:30:00.000Z
    ...    Microseconds    2026-03-29T00:59:59.500000Z    2026-03-29T01:00:00.123456Z    2026-11-01T06:30:00.000000Z
        Select Time Option    iso-time-precision    ${precision}
        Time Labels Should Be    ${first}    ${second}    ${third}
        Page Should Not Contain    Some observations share a tick label.
    END
    [Teardown]    Teardown Load Image Test


Compact Time Labels
    [Documentation]    The automatic labels only have the parts that are needed to distinguish the images.
    [Setup]    Setup Generated Image Test
    Load Time Series    2026-03-29T10:00:05    2026-03-29T10:30:00
    Time Labels Should Be    10:00    10:30
    Load Time Series    2026-03-29T10:00:05    2026-03-29T10:00:40
    Time Labels Should Be    10:00:05    10:00:40
    Load Time Series    2026-03-29T10:00:05    2026-05-02T10:00:05
    Time Labels Should Be    03-29    05-02
    Load Time Series    2025-03-29T10:00:05    2026-03-29T10:00:05
    Time Labels Should Be    2025-03-29    2026-03-29
    [Teardown]    Teardown Load Image Test


Time Zones Of Labels
    [Setup]    Setup Generated Image Test
    Load Time Series    @{TIMES}
    Select Time Option    time-label-format    ISO 8601
    Select Time Option    iso-time-precision    Seconds
    Select Time Option    time-zone    Browser local time
    ${zone}=    Get Value    data:testid:animator-browser-iana-time-zone
    Labels Should Be In Time Zone    ${zone}
    Select Time Option    time-zone    Custom IANA time zone
    FOR    ${zone}    IN    Europe/London    America/New_York    Asia/Kolkata
        Type Time Zone    ${zone}
        Labels Should Be In Time Zone    ${zone}
        Page Should Not Contain Element    ${TIME_WARNING}
    END
    Type Time Zone    Europe/Nowhere
    Element Text Should Be    ${TIME_WARNING}    Invalid IANA time zone; labels fall back to UTC.
    Time Labels Should Be    2026-03-29T00:59:59Z    2026-03-29T01:00:00Z    2026-11-01T06:30:00Z
    [Teardown]    Teardown Load Image Test


Decimal Places And Units Of Time
    [Setup]    Setup Generated Image Test
    Load Time Series    @{TIMES}
    @{dates}=    Evaluate    [robot.libraries.BuiltIn.BuiltIn().run_keyword('Get Modified Julian Date', time) for time in $TIMES]    modules=robot.libraries.BuiltIn
    FOR    ${format}    ${offset}    IN    Modified Julian Date (MJD)    ${0}    Julian Date (JD)    ${2400000.5}
        Select Time Option    time-label-format    ${format}
        # as many decimal places as needed for the difference of 0.6 seconds
        FOR    ${option}    ${places}    IN    0    0    3    3    9    9    Automatic    7
            Select Time Option    numeric-time-precision    ${option}
            Time Labels Should Be    @{{[f'{date + $offset:.{$places}f}' for date in $dates]}}
        END
    END
    Select Time Option    time-label-format    Relative
    Select Time Option    numeric-time-precision    3
    FOR    ${unit}    ${symbol}    ${per_day}    IN    Seconds    s    ${86400}    Minutes    min    ${1440}    Hours    h    ${24}
    ...    Days    d    ${1}    Years    yr    ${1/365.25}
        Select Time Option    relative-time-unit    ${unit}
        Relative Times Should Be    ${dates}    ${dates}[0]    ${per_day}    ${symbol}
    END
    [Teardown]    Teardown Load Image Test


Reference Of Relative Time
    [Setup]    Setup Generated Image Test
    Load Time Series    @{TIMES}
    @{dates}=    Evaluate    [robot.libraries.BuiltIn.BuiltIn().run_keyword('Get Modified Julian Date', time) for time in $TIMES]    modules=robot.libraries.BuiltIn
    Select Time Option    time-label-format    Relative
    Select Time Option    numeric-time-precision    3
    Select Time Option    relative-time-unit    Hours
    Relative Times Should Be    ${dates}    ${dates}[0]    ${24}    h
    Select Time Option    relative-reference    Time-series image
    Select From List By Index    data:testid:animator-relative-reference-image    2
    Relative Times Should Be    ${dates}    ${dates}[2]    ${24}    h
    # 2026-03-29 has the MJD 61128
    Select Time Option    relative-reference    Custom epoch
    Type Reference Time    2026-03-29T12:00:00
    Element Attribute Value Should Be    ${REFERENCE_MJD}    value    61128.5
    Relative Times Should Be    ${dates}    ${61128.5}    ${24}    h
    # TAI is 37 seconds ahead of UTC, so that the same clock time is earlier
    Select Time Option    time-scale    TAI
    Element Attribute Value Should Be    ${REFERENCE_ISO}    value    2026-03-29T12:00:37.000000
    Type Reference Time    2026-03-29T12:00:00
    Relative Times Should Be    ${dates}    ${{61128.5 - 37 / 86400}}    ${24}    h
    Select Time Option    time-scale    UTC
    Fill Input Field    ${REFERENCE_MJD}    61100.25
    Element Attribute Value Should Be    ${REFERENCE_ISO}    value    2026-03-01T06:00:00.000000
    Relative Times Should Be    ${dates}    ${61100.25}    ${24}    h
    # texts that are no complete time
    FOR    ${text}    IN    2026-03-29 00:00    2026-03-29    2026-03-29T25:00:00    yesterday
        Type Reference Time    ${text}
        Page Should Contain    Enter a UTC date-time such as 2026-07-20T12:30:00.000000
        Relative Times Should Be    ${dates}    ${61100.25}    ${24}    h
    END
    [Teardown]    Teardown Load Image Test


Observation Time In Header
    [Documentation]    Compare the times in UTC. An image without a usable time cannot be in a time series.
    [Setup]    Setup Generated Image Test
    # the header and the time in UTC. In 2020, UTC is 37 s behind TAI, 69.184 s behind TT and 18 s behind GPS. TCG and TCB run faster than TT and
    # TDB: 0.956 s and 21.262 s since 1977
    &{images}=    Evaluate    {"utc": ({"DATE-OBS": "'2020-06-15T12:00:00.25'"}, "2020-06-15T12:00:00.250"), "tai": ({"DATE-OBS": "'2020-06-15T12:00:00'", "TIMESYS": "'TAI'"}, "2020-06-15T11:59:23.000"), "tt": ({"DATE-OBS": "'2020-06-15T12:00:00'", "TIMESYS": "'TT'"}, "2020-06-15T11:58:50.816"), "tdb": ({"DATE-OBS": "'2020-06-15T12:00:00'", "TIMESYS": "'TDB'"}, "2020-06-15T11:58:50.816"), "tcg": ({"DATE-OBS": "'2020-06-15T12:00:00'", "TIMESYS": "'TCG'"}, "2020-06-15T11:58:49.860"), "tcb": ({"DATE-OBS": "'2020-06-15T12:00:00'", "TIMESYS": "'TCB'"}, "2020-06-15T11:58:29.554"), "gps": ({"DATE-OBS": "'2020-06-15T12:00:00'", "TIMESYS": "'GPS'"}, "2020-06-15T11:59:42.000"), "day": ({"DATE-OBS": "'2020-06-16'"}, "2020-06-16T00:00:00.000"), "old": ({"DATE-OBS": "'15/06/98'"}, "1998-06-15T00:00:00.000"), "mjd": ({"DATE-OBS": "'2020-06-15T12:00:00'", "MJD-OBS": 58000.25}, "2017-09-04T06:00:00.000"), "mjdtai": ({"MJD-OBS": 59000.5, "TIMESYS": "'TAI'"}, "2020-05-31T11:59:23.000"), "none": ({}, None), "unknown": ({"DATE-OBS": "'2020-06-15T12:00:00'", "TIMESYS": "'XYZ'"}, None), "broken": ({"DATE-OBS": "'summer'"}, None)}
    FOR    ${name}    ${image}    IN    &{images}
        Create FITS File    ${TEST_FOLDER}/time_${name}.fits    -32    x    20    20    &{HEADER}    &{image[0]}
    END
    Load Generated Images    time_    @{{[f'time_{name}.fits' for name in $images]}}
    # the active image needs a time
    Select Image In List    0
    Start Time Series
    Select Time Option    time-label-format    Relative
    Select Time Option    relative-reference    Time-series image
    # an option has the name, the time and the MJD
    ${options}=    Get List Items    data:testid:animator-relative-reference-image
    ${times}=    Evaluate    {option.split(' — ')[0]: option.split(' — ')[1] for option in $options}
    ${expected}=    Evaluate    {f'time_{name}.fits': image[1] for name, image in $images.items() if image[1]}
    Should Be Equal    ${{sorted($times)}}    ${{sorted($expected)}}
    FOR    ${name}    ${time}    IN    &{expected}
        Times Should Be Close    ${{[$times[$name].replace(' UTC', '')]}}    ${{[$time]}}    seconds=0.003
    END
    [Teardown]    Teardown Load Image Test


Reference Date That Does Not Exist
    [Documentation]    This test fails because of an issue of CARTA: the month 13 becomes 1858-11-17, and February 30 becomes March 2.
    ...                "Reference Of Relative Time" has the same check with other invalid texts.
    [Setup]    Setup Generated Image Test
    Load Time Series    @{TIMES}
    Select Time Option    time-label-format    Relative
    Select Time Option    relative-reference    Custom epoch
    FOR    ${text}    IN    2026-13-01T00:00:00    2026-02-30T00:00:00
        Type Reference Time    2026-03-29T12:00:00
        Element Attribute Value Should Be    ${REFERENCE_MJD}    value    61128.5
        Type Reference Time    ${text}
        Run Keyword And Continue On Failure    Page Should Contain    Enter a UTC date-time such as 2026-07-20T12:30:00.000000
        Run Keyword And Continue On Failure    Element Attribute Value Should Be    ${REFERENCE_MJD}    value    61128.5
    END
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Load Time Series
    [Documentation]    Create and load one image for each observation time in UTC, and open the settings of the time series.
    [Arguments]    @{times}
    ${is_open}=    Run Keyword And Return Status    Page Should Contain Element    data:testid:animator-0-floating-settings-0-header-close-button
    IF    ${is_open}    Click Element    data:testid:animator-0-floating-settings-0-header-close-button
    ${index}=    Evaluate    len(os.listdir($TEST_FOLDER))    modules=os
    @{names}=    Create List
    FOR    ${time}    IN    @{times}
        ${name}=    Set Variable    series_${index}_${{len($names)}}.fits
        Create FITS File    ${TEST_FOLDER}/${name}    -32    x    20    20    &{HEADER}    DATE-OBS='${time}'
        Append To List    ${names}    ${name}
    END
    Load Generated Images    series_${index}_    @{names}
    Start Time Series

Start Time Series
    [Documentation]    Form a time series of all images that have a time, and open its settings.
    # the button of the active image forms the time series with all images.
    Show Widget    layer-list-0
    ${button}=    Set Variable    css:[data-testid^="image-list-"][data-testid$="-matching-t"].outlined
    Click Element    ${button}
    Show Widget    animator-0
    Wait Until Page Contains Element    data:testid:animator-time-series-slider
    Click Element    data:testid:animator-0-header-settings-button
    Wait Until Page Contains Element    data:testid:animator-time-label-format

Select Time Option
    [Arguments]    ${setting}    ${label}
    Set Selenium Speed    0
    Select From List By Label    data:testid:animator-${setting}    ${label}
    Set Selenium Speed    ${DELAY}

Time Labels Should Be
    [Documentation]    Compare the labels of the slider. After the ticks there is the label of the handle.
    [Arguments]    @{expected}
    Wait Until Keyword Succeeds    5s    0.2s    Time Labels Should Be Now    ${expected}

Time Labels Should Be Now
    [Arguments]    ${expected}
    ${labels}=    Get Time Labels
    Lists Should Be Equal    ${labels}    ${expected}

Get Time Labels
    ${labels}=    Execute Javascript    return Array.from(document.querySelectorAll('[data-testid="animator-time-series-slider"] .bp6-slider-axis .bp6-slider-label')).map(label => label.textContent);
    RETURN    ${labels}

Labels Should Be In Time Zone
    [Documentation]    Compare the labels in seconds with the time zone database of Python.
    [Arguments]    ${zone}
    ${expected}=    Evaluate    [datetime.datetime.fromisoformat(time + '+00:00').astimezone(zoneinfo.ZoneInfo(name)).isoformat(timespec='seconds') for name in [$zone] for time in $TIMES]    modules=datetime,zoneinfo
    Time Labels Should Be    @{expected}

Type Time Zone
    [Arguments]    ${zone}
    Clear Input Field    data:testid:animator-iana-time-zone
    Press Keys    None    ${zone}    ESCAPE
    Element Attribute Value Should Be    data:testid:animator-iana-time-zone    value    ${zone}

Type Reference Time
    [Arguments]    ${text}
    Clear Input Field    ${REFERENCE_ISO}
    Press Keys    None    ${text}    RETURN
    Sleep    0.2

Relative Times Should Be
    [Documentation]    Compare the labels with three decimal places, such as "+1.000 h". The dates and the reference are MJD.
    [Arguments]    ${dates}    ${reference}    ${per_day}    ${symbol}
    Wait Until Keyword Succeeds    5s    0.2s    Relative Times Should Be Now    ${dates}    ${reference}    ${per_day}    ${symbol}

Relative Times Should Be Now
    [Arguments]    ${dates}    ${reference}    ${per_day}    ${symbol}
    ${labels}=    Get Time Labels
    ${groups}=    Evaluate    [re.fullmatch(r'([+-]?)(\\d+\\.\\d{3}) (\\w+)', label).groups() for label in $labels]    modules=re
    Should Be Equal    ${{[group[2] for group in $groups]}}    ${{[$symbol] * len($dates)}}
    # a time after the reference has a plus sign, but not "0.000"
    ${times}=    Evaluate    [round((date - $reference) * $per_day, 3) for date in $dates]
    Should Be Equal    ${{[group[0] for group in $groups]}}    ${{['+' if time > 0 else '-' if time < 0 else '' for time in $times]}}
    Values Should Match    ${{[float(group[0] + group[1]) for group in $groups]}}    ${{[(date - $reference) * $per_day for date in $dates]}}    0.0006
