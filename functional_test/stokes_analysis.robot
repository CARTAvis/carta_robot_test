*** Settings ***
Documentation     Check the features in the Stokes analysis widget
Resource          ../resource.robot


*** Variables ***
${STOKES_QU_PLOT}    css:[data-testid="stokes-0-content"] .profile-plot-qu [data-testid="profiler-plot"]
${STOKES_SCATTER_PLOT}    css:[data-testid="stokes-0-content"] .profile-plot-qvsu
${STOKES_INFO}    css:[data-testid="stokes-0-content"] .profiler-info
${STOKES_TITLE}    data:testid:stokes-0-header-title
${STOKES_REGION_DROPDOWN}    css:[data-testid="stokes-0-content"] [data-testid="region-dropdown"]
${STOKES_FRACTIONAL_POL_SWITCH}    //*[@data-testid="stokes-0-content"]//*[contains(@class, "stokes-analysis-toolbar")]//input[@type="checkbox"]/following-sibling::span
${STOKES_SMOOTHING_BUTTON}    css:[data-testid="stokes-0-content"] .stokes-analysis-toolbar .profile-buttons a

# Expected values are computed directly from the pixels of image_IQU.fits, with
# PI = sqrt(Q^2 + U^2), PA = 0.5 * atan2(U, Q) and fractional values = 100 * value / I.
# The first channel (115.27 GHz) and the last channel (115.13 GHz) at the central pixel (5, 5)
${CENTER_FIRST_CHANNEL}    (115.27 GHz, Q: 7.55e-1, U: 6.15e-1, PI: 9.74e-1, PA: 19.59)
${CENTER_SECOND_CHANNEL}    (115.27 GHz, Q: 7.29e-1, U: 6.14e-1, PI: 9.53e-1, PA: 20.05)
${CENTER_LAST_CHANNEL}    (115.13 GHz, Q: 6.47e-1, U: 7.82e-1, PI: 1.02e+0, PA: 25.21)
${CENTER_FIRST_CHANNEL_FRACTIONAL}    (115.27 GHz, Q/I: 7.52e+0, U/I: 6.13e+0, PI/I: 9.70e+0, PA: 19.59)
${CENTER_LAST_CHANNEL_FRACTIONAL}    (115.13 GHz, Q/I: 6.42e+0, U/I: 7.76e+0, PI/I: 1.01e+1, PA: 25.21)


*** Test Cases ***
QU Linked Visualization
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image   image_IQU.fits
    Mouse Over    ${VIEWER_DIV}
    # enable Stokes analysis widget
    Click Element    id:StokesAnalysisWidgetButton
    # make the line plot with thicker line
    Click Element    data:testid:stokes-0-header-settings-button
    Click Element    //*[contains(text(), "Line Plot Styling")]
    Repeat Keyword    4    Click Element    data:testid:profiler-settings-line-width-input-increment-button
    Click Element    data:testid:stokes-0-floating-settings-0-header-close-button


    # box-zoom the QU plot
    Drag And Drop By Offset    ${STOKES_QU_PLOT}    100    50

    # take a screenshot
    ${key}=    Generate Random String    8
    Capture Element Screenshot    data:testid:stokes-0-content    check_zoomQUprofile_${key}.png

    # reset profile plot range
    Double Click Element    ${STOKES_QU_PLOT}
    # box zoom the scatter plot
    Drag And Drop By Offset    ${STOKES_SCATTER_PLOT}    120    -120
    Capture Element Screenshot    data:testid:stokes-0-content    check_zoomQUscatter_${key}.png

    # reset scatter plot
    Double Click Element    ${STOKES_SCATTER_PLOT}
    Capture Element Screenshot    data:testid:stokes-0-content    check_default_${key}.png

    # check screenshots
    Set Selenium Speed    0
    # Q profile
    PNG Pixel XY Should Match RGBA    check_zoomQUprofile_${key}.png    372,136,33,93,176,255
    # U profile
    PNG Pixel XY Should Match RGBA    check_zoomQUprofile_${key}.png    372,115,147,86,16,255
    # PI profile
    PNG Pixel XY Should Match RGBA    check_zoomQUprofile_${key}.png    372,243,33,93,176,255
    # PA profile
    PNG Pixel XY Should Match RGBA    check_zoomQUprofile_${key}.png    447,275,33,93,176,255
    # scatter blue
    PNG Pixel XY Should Match RGBA    check_zoomQUprofile_${key}.png    206,496,0,28,255,255
    # scatter red
    PNG Pixel XY Should Match RGBA    check_zoomQUprofile_${key}.png    276,572,255,81,0,255

    # Q profile grey out
    PNG Pixel XY Should Match RGBA    check_zoomQUscatter_${key}.png    340,154,187,187,188,255
    # U profile grey out
    PNG Pixel XY Should Match RGBA    check_zoomQUscatter_${key}.png    195,142,187,187,188,255
    # PI profile grey out
    PNG Pixel XY Should Match RGBA    check_zoomQUscatter_${key}.png    204,190,187,187,188,255
    # PA profile grey out
    PNG Pixel XY Should Match RGBA    check_zoomQUscatter_${key}.png    341,280,187,187,188,255
    # scatter blue
    PNG Pixel XY Should Match RGBA    check_zoomQUscatter_${key}.png    89,402,0,76,255,255
    # scatter red
    PNG Pixel XY Should Match RGBA    check_zoomQUscatter_${key}.png    463,575,255,63,0,255

    # Q profile
    PNG Pixel XY Should Match RGBA    check_default_${key}.png    340,157,33,93,176,255
    # U profile
    PNG Pixel XY Should Match RGBA    check_default_${key}.png    322,130,147,86,16,255
    # PI profile
    PNG Pixel XY Should Match RGBA    check_default_${key}.png    204,185,33,93,176,255
    # PA profile
    PNG Pixel XY Should Match RGBA    check_default_${key}.png    341,280,33,93,176,255
    # scatter blue
    PNG Pixel XY Should Match RGBA    check_default_${key}.png    257,397,0,76,255,255
    # scatter red
    PNG Pixel XY Should Match RGBA    check_default_${key}.png    391,476,232,0,0,255

    Remove Files    check_zoomQUprofile_${key}.png    check_zoomQUscatter_${key}.png    check_default_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



QU Linked Visualization with Smoothing Applied
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image   image_IQU.fits
    Mouse Over    ${VIEWER_DIV}
    # enable Stokes analysis widget
    Click Element    id:StokesAnalysisWidgetButton
    # make the line plot with thicker line
    Click Element    data:testid:stokes-0-header-settings-button
    Click Element    //*[contains(text(), "Line Plot Styling")]
    Repeat Keyword    4    Click Element    data:testid:profiler-settings-line-width-input-increment-button
    # apply binning smoothing 
    Click Element    //*[contains(text(), "Smoothing")]
    Click Element    data:testid:smoothing-settings-method-dropdown
    Click Element    //*[contains(text(), "Binning")]
    Repeat Keyword    4    Click Element    data:testid:smoothing-settings-binning-width-input-increment-button
    Click Element    data:testid:stokes-0-floating-settings-0-header-close-button


    # box-zoom the QU plot
    Drag And Drop By Offset    ${STOKES_QU_PLOT}    100    50


    # take a screenshot
    ${key}=    Generate Random String    8
    Capture Element Screenshot    data:testid:stokes-0-content    check_zoomQUprofile_smoothed_${key}.png

    # reset profile plot range
    Double Click Element    ${STOKES_QU_PLOT}
    # box zoom the scatter plot
    Drag And Drop By Offset    ${STOKES_SCATTER_PLOT}    120    -120
    Capture Element Screenshot    data:testid:stokes-0-content    check_zoomQUscatter_smoothed_${key}.png

    # reset scatter plot
    Double Click Element    ${STOKES_SCATTER_PLOT}
    Capture Element Screenshot    data:testid:stokes-0-content    check_default_smoothed_${key}.png

    # check screenshots
    Set Selenium Speed    0
    # Q profile
    PNG Pixel XY Should Match RGBA    check_zoomQUprofile_smoothed_${key}.png    115,115,33,93,176,255
    # U profile
    PNG Pixel XY Should Match RGBA    check_zoomQUprofile_smoothed_${key}.png    387,120,147,86,16,255
    # PI profile
    PNG Pixel XY Should Match RGBA    check_zoomQUprofile_smoothed_${key}.png    296,216,33,93,176,255
    # PA profile
    PNG Pixel XY Should Match RGBA    check_zoomQUprofile_smoothed_${key}.png    296,317,33,93,176,255
    # scatter blue
    PNG Pixel XY Should Match RGBA    check_zoomQUprofile_smoothed_${key}.png    228,491,0,16,255,255
    # scatter red
    PNG Pixel XY Should Match RGBA    check_zoomQUprofile_smoothed_${key}.png    276,557,209,0,0,255

    # Q profile grey out
    PNG Pixel XY Should Match RGBA    check_zoomQUscatter_smoothed_${key}.png    340,154,187,187,188,255
    # U profile grey out
    PNG Pixel XY Should Match RGBA    check_zoomQUscatter_smoothed_${key}.png    274,151,187,187,188,255
    # PI profile grey out
    PNG Pixel XY Should Match RGBA    check_zoomQUscatter_smoothed_${key}.png    204,190,187,187,188,255
    # PA profile grey out
    PNG Pixel XY Should Match RGBA    check_zoomQUscatter_smoothed_${key}.png    341,280,187,187,188,255
    # scatter blue
    PNG Pixel XY Should Match RGBA    check_zoomQUscatter_smoothed_${key}.png    111,433,0,80,255,255
    # scatter red
    PNG Pixel XY Should Match RGBA    check_zoomQUscatter_smoothed_${key}.png    505,505,204,0,0,255

    # Q profile
    PNG Pixel XY Should Match RGBA    check_default_smoothed_${key}.png    433,130,33,93,176,255
    # U profile
    PNG Pixel XY Should Match RGBA    check_default_smoothed_${key}.png    355,120,147,86,16,255
    # PI profile
    PNG Pixel XY Should Match RGBA    check_default_smoothed_${key}.png    241,216,33,93,176,255
    # PA profile
    PNG Pixel XY Should Match RGBA    check_default_smoothed_${key}.png    355,280,33,93,176,255
    # scatter blue
    PNG Pixel XY Should Match RGBA    check_default_smoothed_${key}.png    289,410,0,8,255,255
    # scatter red
    PNG Pixel XY Should Match RGBA    check_default_smoothed_${key}.png    361,442,145,0,0,255

    Remove Files    check_zoomQUprofile_smoothed_${key}.png    check_zoomQUscatter_smoothed_${key}.png    check_default_smoothed_${key}.png

    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser



Polarization Values At Cursor
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Open Stokes Analysis Widget With IQU Cube
    Element Should Contain    ${STOKES_TITLE}    Stokes Analysis : Cursor (Active)
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL}
    # the values follow the channel of the image
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Stokes Info Should Be    Data: ${CENTER_SECOND_CHANNEL}
    Click Element    ${ANIMATOR_LAST_BUTTON}
    Stokes Info Should Be    Data: ${CENTER_LAST_CHANNEL}
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL}

    # the values follow the cursor position in the image
    Move Stokes Analysis Widget Off The Image
    Click Element At Coordinates    ${VIEWER_DIV}    -76    38
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Image: (3, 4)
    Stokes Info Should Be    Data: (115.27 GHz, Q: -5.37e-2, U: -2.07e-1, PI: 2.14e-1, PA: -52.26)
    Click Element At Coordinates    ${VIEWER_DIV}    0    0
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Image: (5, 5)
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL}
    [Teardown]    Kill carta_backend And Close Browser



Fractional Polarization
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Open Stokes Analysis Widget With IQU Cube
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL}
    # Q, U and PI become percentages of I, and PA does not change
    Click Element    ${STOKES_FRACTIONAL_POL_SWITCH}
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL_FRACTIONAL}
    Click Element    ${ANIMATOR_LAST_BUTTON}
    Stokes Info Should Be    Data: ${CENTER_LAST_CHANNEL_FRACTIONAL}
    # switching it off restores the original values
    Click Element    ${STOKES_FRACTIONAL_POL_SWITCH}
    Stokes Info Should Be    Data: ${CENTER_LAST_CHANNEL}
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL}
    [Teardown]    Kill carta_backend And Close Browser



Region Polarization Profiles
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Open Stokes Analysis Widget With IQU Cube
    Move Stokes Analysis Widget Off The Image

    # a rectangle region that covers 5 x 5 pixels: PI and PA come from the mean Q and the mean U
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Drag And Drop By Offset    ${VIEWER_DIV}    60    60
    Double Click Element    ${VIEWER_DIV}
    Set Region Properties In Image Coordinate    X Coordinate=5    Y Coordinate=5    Width=5    Height=5
    Wait Until Element Contains    ${STOKES_TITLE}    Stokes Analysis : Region #1 (Active)
    Stokes Info Should Be    Data: (115.27 GHz, Q: 4.15e-3, U: 1.25e-2, PI: 1.32e-2, PA: 35.83)
    # fractional polarization uses the mean I of the region
    Click Element    ${STOKES_FRACTIONAL_POL_SWITCH}
    Stokes Info Should Be    Data: (115.27 GHz, Q/I: 1.02e+0, U/I: 3.08e+0, PI/I: 3.24e+0, PA: 35.83)
    Click Element    ${STOKES_FRACTIONAL_POL_SWITCH}
    Stokes Info Should Be    Data: (115.27 GHz, Q: 4.15e-3, U: 1.25e-2, PI: 1.32e-2, PA: 35.83)

    # a point region uses the values of its pixel
    Click Element    ${POINT_REGION_SHORTCUT_BUTTON}
    Click Element At Coordinates    ${VIEWER_DIV}    -150    -60
    Double Click Element At Offset    ${VIEWER_DIV}    -150    -60
    Set Region Properties In Image Coordinate    X Coordinate=7    Y Coordinate=6
    Wait Until Element Contains    ${STOKES_TITLE}    Stokes Analysis : Region #2 (Active)
    Stokes Info Should Be    Data: (115.27 GHz, Q: -1.32e-2, U: -1.26e-1, PI: 1.27e-1, PA: -47.99)

    # select a region that is not the active one with the region dropdown menu
    Select From List By Label    ${STOKES_REGION_DROPDOWN}    Region 1
    Wait Until Element Contains    ${STOKES_TITLE}    Stokes Analysis : Region #1
    Element Should Not Contain    ${STOKES_TITLE}    (Active)
    Stokes Info Should Be    Data: (115.27 GHz, Q: 4.15e-3, U: 1.25e-2, PI: 1.32e-2, PA: 35.83)
    Select From List By Label    ${STOKES_REGION_DROPDOWN}    Active
    Wait Until Element Contains    ${STOKES_TITLE}    Stokes Analysis : Region #2 (Active)
    Stokes Info Should Be    Data: (115.27 GHz, Q: -1.32e-2, U: -1.26e-1, PI: 1.27e-1, PA: -47.99)
    [Teardown]    Kill carta_backend And Close Browser



Channel Linking With Image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Open Stokes Analysis Widget With IQU Cube
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL}
    # click each plot at a different position to change the channel of the image
    Click Stokes Plot And Check Image Channel    qu    0    0
    Click Stokes Plot And Check Image Channel    pi    -80    0
    Click Stokes Plot And Check Image Channel    pa    80    0
    Click Stokes Plot And Check Image Channel    qvsu    60    -60
    # change the channel with the animator to update the widget
    Click Element    ${ANIMATOR_LAST_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Velocity: 359.0000 km/s
    Stokes Info Should Be    Data: ${CENTER_LAST_CHANNEL}
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Velocity: 0.0000 km/s
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL}
    [Teardown]    Kill carta_backend And Close Browser



Export Polarization Profiles As TSV
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # remember the files that are already in the download folder so that only new files are checked and removed
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=image_IQU.fits-*.tsv
    Set Test Variable    @{EXISTING_EXPORTS}    @{files}
    Open Stokes Analysis Widget With IQU Cube
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL}

    # one file per profile. The lines of a file are the channels in the order of the image
    Export Data Of Stokes Plot    qu
    Exported Stokes TSV Should Match    Q-profile    Q profile    Value (Jy/pixel)    360    115.27120000000001\t7.5465911627e-1    115.13316330262583\t6.4677184820e-1
    Exported Stokes TSV Should Match    U-profile    U profile    Value (Jy/pixel)    360    115.27120000000001\t6.1499863863e-1    115.13316330262583\t7.8242826462e-1
    Export Data Of Stokes Plot    pi
    Exported Stokes TSV Should Match    PI-profile    PI profile    PI (Jy/pixel)    360    115.27120000000001\t9.7351615666e-1    115.13316330262583\t1.0151393071e+0
    Export Data Of Stokes Plot    pa
    Exported Stokes TSV Should Match    PA-profile    PA profile    PA (Degrees)    360    115.27120000000001\t1.9588909774e+1    115.13316330262583\t2.5211070171e+1
    Export Data Of Stokes Plot    qvsu
    Exported Stokes TSV Should Match    QU-scatter    Q vs U scatter    Stokes U (Jy/pixel)    360    7.5465911627e-1\t6.1499863863e-1    6.4677184820e-1\t7.8242826462e-1    x_label=Stokes Q (Jy/pixel)

    # fractional polarization with binning: the original and the smoothed profiles are in separate files
    Click Element    ${STOKES_FRACTIONAL_POL_SWITCH}
    Click Element    ${STOKES_SMOOTHING_BUTTON}
    Click Element    data:testid:smoothing-settings-method-dropdown
    Click Element    //*[contains(text(), "Binning")]
    Click Element    data:testid:stokes-0-floating-settings-0-header-close-button
    # the widget shows the values of the first bin, which is the mean of the first two channels
    Stokes Info Should Be    Data: (115.27 GHz, Q/I: 7.39e+0, U/I: 6.12e+0, PI/I: 9.59e+0, PA: 19.82)
    Export Data Of Stokes Plot    qu
    Exported Stokes TSV Should Match    fractional-Q-profile    Q/I profile    Value (%)    360    115.27120000000001\t7.5229828336e+0    115.13316330262583\t6.4169526522e+0
    Exported Stokes TSV Should Match    fractional-Q-profile-smoothed    Q/I profile (smoothed)    Value (%)    180    115.27100774833235\t7.3871221343e+0    115.13335555429349\t6.5978890872e+0
    Exported Stokes TSV Should Match    fractional-U-profile    U/I profile    Value (%)    360    115.27120000000001\t6.1307471166e+0    115.13316330262583\t7.7628689959e+0
    Exported Stokes TSV Should Match    fractional-U-profile-smoothed    U/I profile (smoothed)    Value (%)    180    115.27100774833235\t6.1192575246e+0    115.13335555429349\t7.8318114082e+0
    Export Data Of Stokes Plot    pi
    Exported Stokes TSV Should Match    fractional-PI-profile    PI/I profile    PI/I (%)    360    115.27120000000001\t9.7047066376e+0    115.13316330262583\t1.0071713677e+1
    Exported Stokes TSV Should Match    fractional-PI-profile-smoothed    PI/I profile (smoothed)    PI/I (%)    180    115.27100774833235\t9.5924390058e+0    115.13335555429349\t1.0240576660e+1
    Export Data Of Stokes Plot    pa
    Exported Stokes TSV Should Match    fractional-PA-profile    PA profile    PA (Degrees)    360    115.27120000000001\t1.9588909774e+1    115.13316330262583\t2.5211070171e+1
    Exported Stokes TSV Should Match    fractional-PA-profile-smoothed    PA profile (smoothed)    PA (Degrees)    180    115.27100774833235\t1.9818636091e+1    115.13335555429349\t2.4943812595e+1
    # the scatter plot has only the smoothed data, and its file describes the smoothing
    Export Data Of Stokes Plot    qvsu
    Exported Stokes TSV Should Match    fractional-QU-scatter    Q/I vs U/I scatter    U/I (%)    180    7.3871221343e+0\t6.1192575246e+0    6.5978890872e+0\t7.8318114082e+0
    ...    Q/I (%)    \# smooth: Binning    \# bin width: 2
    [Teardown]    Run Keywords    Remove New Stokes TSV Files    AND    Kill carta_backend And Close Browser



*** Keywords ***
Open Stokes Analysis Widget With IQU Cube
    [Documentation]    Load image_IQU.fits, put the cursor on the central pixel, show the animator and
    ...                open the Stokes analysis widget. The widget covers the image, but not the animator.
    Load Initial Image    image_IQU.fits
    Mouse Over    ${VIEWER_DIV}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Image: (5, 5)
    Click Element    //*[contains(text(), "Animator")]
    Click Element    id:StokesAnalysisWidgetButton
    Wait Until Page Contains Element    ${STOKES_INFO}

Move Stokes Analysis Widget Off The Image
    [Documentation]    Uncover the image. The widget covers the animator after this.
    Drag And Drop By Offset    ${STOKES_TITLE}    500    0

Stokes Info Should Be
    [Arguments]    ${expected}
    Wait Until Keyword Succeeds    10s    0.2s    Element Text Should Be    ${STOKES_INFO}    ${expected}

Double Click Element At Offset
    [Arguments]    ${locator}    ${x_offset}    ${y_offset}
    ${element}=    Get WebElement    ${locator}
    ${driver}=    Evaluate    $element.parent
    Evaluate    selenium.webdriver.ActionChains($driver).move_to_element_with_offset($element, int($x_offset), int($y_offset)).double_click().perform()    modules=selenium.webdriver

Set Region Properties In Image Coordinate
    [Documentation]    Fill in the open region dialog and close it. Pass each property as "placeholder=value".
    [Arguments]    @{properties}
    Click Element    //*[contains(text(), "Image")]
    FOR    ${property}    IN    @{properties}
        ${name}    ${value}=    Split String    ${property}    =
        Press Keys    //input[@placeholder="${name}"]    DELETE
        Input Text    //input[@placeholder="${name}"]    ${value}
    END
    # click the radio button again to apply the last change
    Click Element    //*[contains(text(), "Image")]
    Click Element    data:testid:region-dialog-header-close-button

Click Stokes Plot And Check Image Channel
    [Documentation]    Click a plot. The image should move to the channel that the widget showed for the cursor.
    [Arguments]    ${plot}    ${x_offset}    ${y_offset}
    ${stage}=    Set Variable    css:[data-testid="stokes-0-content"] .profile-plot-${plot} .annotation-stage
    ${image_info_before}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
    Click Element At Coordinates    ${stage}    ${x_offset}    ${y_offset}
    Wait Until Element Does Not Contain    ${VIEWER_CURSOR_INFO_BAR}    ${image_info_before}
    Wait Until Element Contains    ${STOKES_INFO}    Cursor: (
    ${cursor_info}=    Get Text    ${STOKES_INFO}
    # without the mouse on a plot, the widget shows the values of the image channel
    Mouse Over    ${STOKES_TITLE}
    ${channel_info}=    Replace String    ${cursor_info}    Cursor:    Data:
    Stokes Info Should Be    ${channel_info}
    # the image shows the same frequency as the widget
    ${image_info}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
    ${frequency}=    Evaluate    '%.2f' % float(re.search(r'Frequency \\(LSRK\\): ([0-9.]+) GHz', $image_info).group(1))    modules=re
    Should Contain    ${channel_info}    (${frequency} GHz,

Export Data Of Stokes Plot
    [Arguments]    ${plot}
    # the toolbar of a plot shows up when the mouse is on the plot
    Mouse Over    css:[data-testid="stokes-0-content"] .profile-plot-${plot} .annotation-stage
    Click Element    css:[data-testid="stokes-0-content"] .profile-plot-${plot} .profiler-toolbar [data-icon="th"]

Get New Stokes TSV Files
    [Arguments]    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${pattern}
    ${new_files}=    Evaluate    [f for f in $files if f not in $EXISTING_EXPORTS]
    RETURN    ${new_files}

There Should Be One New Stokes TSV File
    [Arguments]    ${pattern}
    ${new_files}=    Get New Stokes TSV Files    ${pattern}
    Length Should Be    ${new_files}    1
    RETURN    ${new_files}[0]

Exported Stokes TSV Should Match
    [Documentation]    Check the header, the number of data lines, and the first and the last data line.
    [Arguments]    ${plot_name}    ${title}    ${y_label}    ${n_data}    ${first_line}    ${last_line}    ${x_label}=[LSRK] Frequency (GHz)    @{extra_comments}
    # the file name ends with the plot name and the time, such as image_IQU.fits-Q-profile-2026-12-26-22-42-58.tsv
    ${file}=    Wait Until Keyword Succeeds    10s    0.2s    There Should Be One New Stokes TSV File    image_IQU.fits-${plot_name}-20??-??-??-??-??-??.tsv
    ${content}=    Get File    ${DOWNLOAD_FOLDER}/${file}
    @{lines}=    Split To Lines    ${content}
    @{header}=    Create List
    ...    \# image_IQU.fits ${title}
    ...    \# xLabel: ${x_label}
    ...    \# yLabel: ${y_label}
    ...    \# Point (pixel) [5.000000pix, 5.000000pix]
    ...    \# Point (wcs:FK5) [0:00:00.0, 30:00:00]
    ...    @{extra_comments}
    ...    \# x\ty
    ${n_header}=    Get Length    ${header}
    Lists Should Be Equal    ${lines}[:${n_header}]    ${header}
    Length Should Be    ${lines}[${n_header}:]    ${n_data}
    Should Be Equal    ${lines}[${n_header}]    ${first_line}
    Should Be Equal    ${lines}[-1]    ${last_line}

Remove New Stokes TSV Files
    ${new_files}=    Get New Stokes TSV Files    image_IQU.fits-*.tsv
    FOR    ${file}    IN    @{new_files}
        Remove File    ${DOWNLOAD_FOLDER}/${file}
    END
