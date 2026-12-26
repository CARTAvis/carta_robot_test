*** Settings ***
Documentation     Check the features in the Stokes analysis widget
Resource          ../resource.robot


*** Variables ***
${STOKES_QU_PLOT}    css:[data-testid="stokes-0-content"] .profile-plot-qu [data-testid="profiler-plot"]
${STOKES_SCATTER_PLOT}    css:[data-testid="stokes-0-content"] .profile-plot-qvsu
${STOKES_INFO}    css:[data-testid="stokes-0-content"] .profiler-info
${STOKES_TITLE}    data:testid:stokes-0-header-title
${STOKES_REGION_DROPDOWN}    css:[data-testid="stokes-0-content"] [data-testid="region-dropdown"]
${STOKES_IMAGE_DROPDOWN}    css:[data-testid="stokes-0-content"] [data-testid="image-dropdown"]
${STOKES_FRACTIONAL_POL_CHECKBOX}    //*[@data-testid="stokes-0-content"]//*[contains(@class, "stokes-analysis-toolbar")]//input[@type="checkbox"]
${STOKES_FRACTIONAL_POL_SWITCH}    ${STOKES_FRACTIONAL_POL_CHECKBOX}/following-sibling::span
${STOKES_SMOOTHING_BUTTON}    css:[data-testid="stokes-0-content"] .stokes-analysis-toolbar .profile-buttons a
${STOKES_SETTINGS_BUTTON}    data:testid:stokes-0-header-settings-button
${STOKES_SETTINGS_TITLE}    data:testid:stokes-0-floating-settings-0-header-title
${STOKES_SETTINGS_CLOSE_BUTTON}    data:testid:stokes-0-floating-settings-0-header-close-button
${STOKES_COORDINATE_DROPDOWN}    data:testid:spectral-profiler-coordinate-dropdown
${STOKES_SYSTEM_DROPDOWN}    data:testid:spectral-profiler-system-dropdown
${STOKES_SMOOTHING_DROPDOWN}    data:testid:smoothing-settings-method-dropdown

# match rate in percent and color tolerance for match_png.py. The tolerance ignores the anti-aliasing of the plots
${STOKES_IDENTICAL_MATCH_RATE}    99.9 60
${STOKES_DIFFERENT_MATCH_RATE}    99.7 60

# Set in the test cases with Set Test Variable. The defaults are None instead of empty, so that a teardown after
# a failed setup does not match and remove files that were there before the test
${EXISTING_EXPORTS}    ${None}
${KEY}    ${None}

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
    Create Rectangle Region At Image Center
    Wait Until Element Contains    ${STOKES_TITLE}    Stokes Analysis : Region #1 (Active)
    Stokes Info Should Be    Data: (115.27 GHz, Q: 4.15e-3, U: 1.25e-2, PI: 1.32e-2, PA: 35.83)
    # fractional polarization uses the mean I of the region
    Click Element    ${STOKES_FRACTIONAL_POL_SWITCH}
    Stokes Info Should Be    Data: (115.27 GHz, Q/I: 1.02e+0, U/I: 3.08e+0, PI/I: 3.24e+0, PA: 35.83)
    Click Element    ${STOKES_FRACTIONAL_POL_SWITCH}
    Stokes Info Should Be    Data: (115.27 GHz, Q: 4.15e-3, U: 1.25e-2, PI: 1.32e-2, PA: 35.83)

    # a point region uses the values of its pixel
    Create Point Region    7    6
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



Spectral Conversion
    [Setup]    Setup carta_backend And Open Browser To CARTA
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=image_IQU.fits-*.tsv
    Set Test Variable    @{EXISTING_EXPORTS}    @{files}
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Open Stokes Analysis Widget With IQU Cube
    Click Element    ${ANIMATOR_LAST_BUTTON}
    Click Element    ${STOKES_SETTINGS_BUTTON}
    Move Stokes Settings Off The Widget
    # the last channel in each spectral coordinate. Only the spectral value changes
    ${values}=    Set Variable    Q: 6.47e-1, U: 7.82e-1, PI: 1.02e+0, PA: 25.21)
    Convert Spectral Coordinate And Check    Radio velocity (km/s)    Data: (359.00 km/s, ${values}
    Convert Spectral Coordinate And Check    Optical velocity (km/s)    Data: (359.43 km/s, ${values}
    Convert Spectral Coordinate And Check    Frequency (MHz)    Data: (115133.16 MHz, ${values}
    Convert Spectral Coordinate And Check    Vacuum wavelength (um)    Data: (2603.88 um, ${values}
    Convert Spectral Coordinate And Check    Air wavelength (um)    Data: (2603.13 um, ${values}
    Convert Spectral Coordinate And Check    Channel    Data: (Channel 359, ${values}
    # the spectral system
    Convert Spectral Coordinate And Check    Radio velocity (km/s)    Data: (359.00 km/s, ${values}
    Select From List By Label    ${STOKES_SYSTEM_DROPDOWN}    LSRD
    Stokes Info Should Be    Data: (357.10 km/s, ${values}
    Select From List By Label    ${STOKES_SYSTEM_DROPDOWN}    LSRK
    Stokes Info Should Be    Data: (359.00 km/s, ${values}

    # a conversion resets the zoom range of the line plots
    Capture Stokes Plots    original
    Drag And Drop By Offset    ${STOKES_QU_PLOT}    100    0
    Capture Stokes Plots    zoomed
    Stokes Plots Should Be Different    qup    original    zoomed
    Convert Spectral Coordinate And Check    Frequency (GHz)    Data: ${CENTER_LAST_CHANNEL}
    Convert Spectral Coordinate And Check    Radio velocity (km/s)    Data: (359.00 km/s, ${values}
    Capture Stokes Plots    reset
    Stokes Plots Should Be Identical    qup    original    reset
    Stokes Plots Should Be Identical    qvsu    original    reset

    # the axis label and the exported data use the selected coordinate
    Export Data Of Stokes Plot    pa
    Exported Stokes TSV Should Match    PA-profile    PA profile    PA (Degrees)    360    0\t1.9588909774e+1    359.0000000000678\t2.5211070171e+1    x_label=[LSRK] Radio velocity (km/s)
    [Teardown]    Run Keywords    Remove New Stokes TSV Files    AND    Remove Files    stokes_*_${KEY}.png    AND    Kill carta_backend And Close Browser



Smoothing Methods
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Open Stokes Analysis Widget With IQU Cube
    # use a channel that is not at the edge of the profile
    Repeat Keyword    10    Click Element    ${ANIMATOR_NEXT_BUTTON}
    ${original}=    Set Variable    Data: (115.27 GHz, Q: 4.89e-1, U: 9.95e-1, PI: 1.11e+0, PA: 31.91)
    Stokes Info Should Be    ${original}
    Click Element    ${STOKES_SMOOTHING_BUTTON}
    Move Stokes Settings Off The Widget
    # decimation is not available in this widget
    @{methods}=    Get List Items    ${STOKES_SMOOTHING_DROPDOWN}
    @{expected_methods}=    Create List    None    Boxcar    Gaussian    Hanning    Binning    Savitzky-Golay
    Lists Should Be Equal    ${methods}    ${expected_methods}
    Capture Stokes Plots    original

    # Q and U are smoothed first, and then PI and PA are computed from the smoothed Q and U
    Smooth Profiles And Check    Boxcar    Data: (115.27 GHz, Q: 5.25e-1, U: 9.93e-1, PI: 1.12e+0, PA: 31.06)
    Smooth Profiles And Check    Gaussian    Data: (115.27 GHz, Q: 5.44e-1, U: 8.85e-1, PI: 1.04e+0, PA: 29.22)
    Smooth Profiles And Check    Hanning    Data: (115.27 GHz, Q: 5.39e-1, U: 8.95e-1, PI: 1.04e+0, PA: 29.47)
    Smooth Profiles And Check    Savitzky-Golay    Data: (115.27 GHz, Q: 5.09e-1, U: 8.35e-1, PI: 9.77e-1, PA: 29.31)
    Smooth Profiles And Check    Binning    Data: (115.27 GHz, Q: 5.25e-1, U: 9.93e-1, PI: 1.12e+0, PA: 31.06)
    # change the bin width to 4 channels
    Repeat Keyword    2    Click Element    data:testid:smoothing-settings-binning-width-input-increment-button
    Stokes Info Should Be    Data: (115.27 GHz, Q: 5.28e-1, U: 8.71e-1, PI: 1.02e+0, PA: 29.40)

    # the overlay shows the original line profiles together with the smoothed ones
    Capture Stokes Plots    smoothed
    Stokes Plots Should Be Different    qup    original    smoothed
    Stokes Plots Should Be Different    qvsu    original    smoothed
    Click Element    css:[data-testid="smoothing-settings-overlay-toggle"] + span
    Capture Stokes Plots    overlay
    Stokes Plots Should Be Different    qup    smoothed    overlay
    Stokes Plots Should Be Different    qup    original    overlay
    Stokes Plots Should Be Identical    qvsu    smoothed    overlay

    # no smoothing restores the original profiles
    Smooth Profiles And Check    None    ${original}
    Capture Stokes Plots    restored
    Stokes Plots Should Be Identical    qup    original    restored
    Stokes Plots Should Be Identical    qvsu    original    restored
    [Teardown]    Run Keywords    Remove Files    stokes_*_${KEY}.png    AND    Kill carta_backend And Close Browser



Line And Scatter Plot Styling
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Open Stokes Analysis Widget With IQU Cube
    Click Element    ${STOKES_SETTINGS_BUTTON}
    Move Stokes Settings Off The Widget
    Capture Stokes Plots    original

    # line plots: a change should not affect the scatter plot
    Click Element    //*[contains(text(), "Line Plot Styling")]
    ${line_width}=    Set Variable    //*[@placeholder="Line width"]
    ${point_size}=    Set Variable    //*[@placeholder="Point size"]
    Element Should Be Enabled    ${line_width}
    Element Should Be Disabled    ${point_size}
    Repeat Keyword    4    Click Element    data:testid:profiler-settings-line-width-input-increment-button
    Capture Stokes Plots    line_width
    Stokes Plots Should Be Different    qup    original    line_width
    Stokes Plots Should Be Identical    qvsu    original    line_width
    Repeat Keyword    4    Click Element    data:testid:profiler-settings-line-width-input-decrement-button
    # line style
    Click Element    css:.line-settings-panel [class*="icon-timeline-line-chart"]
    Capture Stokes Plots    lines
    Stokes Plots Should Be Different    qup    original    lines
    Click Element    css:.line-settings-panel [class*="icon-scatter-plot"]
    Element Should Be Disabled    ${line_width}
    Element Should Be Enabled    ${point_size}
    Capture Stokes Plots    points
    Stokes Plots Should Be Different    qup    lines    points
    Click Element    css:.line-settings-panel [class*="icon-step-chart"]
    Capture Stokes Plots    line_restored
    Stokes Plots Should Be Identical    qup    original    line_restored
    # the primary color is for Q, PI and PA, and the secondary color is for U
    # red, the fourth color in the menu
    Select Line Color    Primary    4
    Capture Stokes Plots    primary
    Stokes Plots Should Be Different    qup    original    primary
    # green, the third color in the menu
    Select Line Color    Secondary    3
    Capture Stokes Plots    secondary
    Stokes Plots Should Be Different    qup    primary    secondary
    Stokes Plots Should Be Identical    qvsu    original    secondary

    # scatter plot: a change should not affect the line plots
    Click Element    //*[contains(text(), "Scatter Plot Styling")]
    ${invert}=    Set Variable    css:[data-testid="scatter-plot-invert-colormap-toggle"] + span
    ${equal_axes}=    Set Variable    //*[@class="scatter-settings-panel"]//*[contains(@class, "form-group")][contains(., "Equal axes")]//input/following-sibling::span
    ${reference_axes}=    Set Variable    //*[@class="scatter-settings-panel"]//*[contains(@class, "form-group")][contains(., "Reference axes")]//input/following-sibling::span
    FOR    ${name}    ${switch}    IN
    ...    invert    ${invert}
    ...    equal_axes    ${equal_axes}
    ...    reference_axes    ${reference_axes}
        Click Element    ${switch}
        Capture Stokes Plots    ${name}
        Stokes Plots Should Be Different    qvsu    original    ${name}
        Stokes Plots Should Be Identical    qup    secondary    ${name}
        Click Element    ${switch}
        Capture Stokes Plots    ${name}_restored
        Stokes Plots Should Be Identical    qvsu    original    ${name}_restored
    END
    FOR    ${name}    ${change}    ${restore}    IN
    ...    Symbol size    increment    decrement
    ...    Transparency    decrement    increment
        ${group}=    Set Variable    //*[@class="scatter-settings-panel"]//*[contains(@class, "form-group")][contains(., "${name}")]
        Repeat Keyword    3    Click Element    ${group}//button[@aria-label="${change}"]
        Capture Stokes Plots    ${name}
        Stokes Plots Should Be Different    qvsu    original    ${name}
        Repeat Keyword    3    Click Element    ${group}//button[@aria-label="${restore}"]
        Capture Stokes Plots    ${name}_restored
        Stokes Plots Should Be Identical    qvsu    original    ${name}_restored
    END
    Click Element    css:.scatter-settings-panel [data-testid="colormap-dropdown"]
    Click Element    //a[@role="menuitem" and @label="viridis"]
    Capture Stokes Plots    colormap
    Stokes Plots Should Be Different    qvsu    original    colormap
    Stokes Plots Should Be Identical    qup    secondary    colormap
    [Teardown]    Run Keywords    Remove Files    stokes_*_${KEY}.png    AND    Kill carta_backend And Close Browser



Stokes Analysis Settings Restored From Workspace
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Open Stokes Analysis Widget With IQU Cube
    Move Stokes Analysis Widget Off The Image
    # non-default settings: a region, fractional polarization, binning, inverted colormap, line width and zoom ranges
    Create Rectangle Region At Image Center
    Click Element    ${STOKES_FRACTIONAL_POL_SWITCH}
    Click Element    ${STOKES_SMOOTHING_BUTTON}
    Select From List By Label    ${STOKES_SMOOTHING_DROPDOWN}    Binning
    Repeat Keyword    2    Click Element    data:testid:smoothing-settings-binning-width-input-increment-button
    Click Element    //*[contains(text(), "Scatter Plot Styling")]
    Click Element    css:[data-testid="scatter-plot-invert-colormap-toggle"] + span
    Click Element    //*[contains(text(), "Line Plot Styling")]
    Repeat Keyword    4    Click Element    data:testid:profiler-settings-line-width-input-increment-button
    Click Element    ${STOKES_SETTINGS_CLOSE_BUTTON}
    ${info}=    Set Variable    Data: (115.27 GHz, Q/I: 6.08e+0, U/I: 8.75e+0, PI/I: 1.07e+1, PA: 27.60)
    Stokes Info Should Be    ${info}
    Capture Stokes Plots    not_zoomed
    Drag And Drop By Offset    ${STOKES_QU_PLOT}    100    0
    Capture Stokes Plots    saved
    Stokes Plots Should Be Different    qup    not_zoomed    saved
    ${saved_info}=    Get Text    ${STOKES_INFO}
    ${saved_title}=    Get Text    ${STOKES_TITLE}

    # save the workspace with a unique name
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Save Workspace']
    Input Text    //input[@placeholder="Enter workspace name"]    tmp_${KEY}
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Save']
    Dismiss Toast    Workspace saved

    # reload CARTA, so that there is no Stokes analysis widget
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Load Initial Image    image_IQU.fits
    Page Should Not Contain Element    ${STOKES_INFO}
    Load Workspace    ${KEY}
    Wait Until Page Contains Element    ${STOKES_INFO}    timeout=10
    Stokes Info Should Be    ${saved_info}
    Element Text Should Be    ${STOKES_TITLE}    ${saved_title}
    Checkbox Should Be Selected    ${STOKES_FRACTIONAL_POL_CHECKBOX}
    Capture Stokes Plots    loaded
    Stokes Plots Should Be Identical    qup    saved    loaded
    Stokes Plots Should Be Identical    qvsu    saved    loaded
    # reset the zoom range to check the values
    Double Click Element    ${STOKES_QU_PLOT}
    Mouse Over    ${STOKES_TITLE}
    Stokes Info Should Be    ${info}
    Click Element    ${STOKES_SMOOTHING_BUTTON}
    List Selection Should Be    ${STOKES_SMOOTHING_DROPDOWN}    Binning
    Textfield Value Should Be    data:testid:smoothing-settings-binning-width-input    4
    [Teardown]    Run Keywords    Remove Files    stokes_*_${KEY}.png    AND    Kill carta_backend And Close Browser    AND    Remove File    %{HOME}/.carta/config/workspaces/tmp_${KEY}*



Images Without Polarization Profiles
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Open Stokes Analysis Widget With IQU Cube
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL}
    Click Element    ${STOKES_FRACTIONAL_POL_SWITCH}
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL_FRACTIONAL}
    Click Element    ${STOKES_FRACTIONAL_POL_SWITCH}
    Move Stokes Analysis Widget Off The Image

    # a cube with only Stokes I has no polarization data, and the data of the previous image is cleared
    Load Image    M17_SWex.fits
    Mouse Over    ${VIEWER_DIV}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Jy/beam
    Stokes Info Should Be    ${EMPTY}
    Element Should Be Disabled    ${STOKES_FRACTIONAL_POL_CHECKBOX}
    Click Element    ${STOKES_SETTINGS_BUTTON}
    Element Should Be Disabled    ${STOKES_COORDINATE_DROPDOWN}
    Element Should Be Disabled    ${STOKES_SYSTEM_DROPDOWN}
    Click Element    ${STOKES_SETTINGS_CLOSE_BUTTON}

    # an image with Stokes IQUV and only one channel
    Load Image    HL_Tau_StokesIQUV_clean.pbcor.fits
    Mouse Over    ${VIEWER_DIV}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Jy/beam
    # there is no profile for a single channel
    Stokes Info Should Be    ${EMPTY}
    Element Should Be Enabled    ${STOKES_FRACTIONAL_POL_CHECKBOX}

    # the widget works again with a cube with Stokes IQU
    Load Image    image_IQU.fits
    Mouse Over    ${VIEWER_DIV}
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL}
    Element Should Be Enabled    ${STOKES_FRACTIONAL_POL_CHECKBOX}
    [Teardown]    Kill carta_backend And Close Browser



Polarization Profiles Of Multiple Images
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Open Stokes Analysis Widget With IQU Cube
    Move Stokes Analysis Widget Off The Image
    Append Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits
    # the widget follows the active image. Use a region in each image, since the cursor is only in one image
    Create Point Region    11    11    viewer=${VIEWER_10_CANVAS}    x_offset=-60
    Wait Until Element Contains    ${STOKES_TITLE}    Stokes Analysis : Region #1 (Active)
    ${second_image}=    Set Variable    Data: (345.34 GHz, Q: 5.72e-3, U: 3.19e-3, PI: 6.55e-3, PA: 14.58)
    Stokes Info Should Be    ${second_image}
    # select the image that is not active. The first image shows the values at its cursor
    @{images}=    Get List Items    ${STOKES_IMAGE_DROPDOWN}
    @{expected_images}=    Create List    Active    0: image_IQU.fits    1: IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits
    Lists Should Be Equal    ${images}    ${expected_images}
    Select From List By Label    ${STOKES_IMAGE_DROPDOWN}    0: image_IQU.fits
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL}
    Select From List By Label    ${STOKES_IMAGE_DROPDOWN}    1: IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits
    Stokes Info Should Be    ${second_image}
    Select From List By Label    ${STOKES_IMAGE_DROPDOWN}    0: image_IQU.fits
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL}
    Select From List By Label    ${STOKES_IMAGE_DROPDOWN}    Active
    Stokes Info Should Be    ${second_image}
    [Teardown]    Kill carta_backend And Close Browser



Polarization Hypercubes From Separate Files
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # Stokes Q and U only: there is no total intensity for fractional polarization
    Load Stokes Hypercube    Q    U
    Click Element    id:StokesAnalysisWidgetButton
    Move Stokes Analysis Widget Off The Image
    Create Point Region    128    128
    Stokes Info Should Be    Data: (344.09 GHz, Q: 3.30e-3, U: 6.11e-3, PI: 6.94e-3, PA: 30.83)
    Element Should Be Disabled    ${STOKES_FRACTIONAL_POL_CHECKBOX}

    # Stokes I, Q and U
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Open Image")]
    Load Stokes Hypercube    I    Q    U
    Create Point Region    128    128
    Stokes Info Should Be    Data: (344.09 GHz, Q: 3.30e-3, U: 6.11e-3, PI: 6.94e-3, PA: 30.83)
    Element Should Be Enabled    ${STOKES_FRACTIONAL_POL_CHECKBOX}
    Click Element    ${STOKES_FRACTIONAL_POL_SWITCH}
    Stokes Info Should Be    Data: (344.09 GHz, Q/I: 8.07e-1, U/I: 1.50e+0, PI/I: 1.70e+0, PA: 30.83)
    [Teardown]    Kill carta_backend And Close Browser



Plot Zoom And Widget Layout
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Open Stokes Analysis Widget With IQU Cube
    Capture Stokes Plots    original
    # zoom the PI plot and the PA plot. The line plots share the spectral range, and the scatter plot
    # greys out the points that are out of the range
    FOR    ${plot}    IN    pi    pa
        Drag And Drop By Offset    css:[data-testid="stokes-0-content"] .profile-plot-${plot} .annotation-stage    100    0
        Capture Stokes Plots    ${plot}
        Stokes Plots Should Be Different    qup    original    ${plot}
        Stokes Plots Should Be Different    qvsu    original    ${plot}
        Double Click Element    css:[data-testid="stokes-0-content"] .profile-plot-${plot} .annotation-stage
        Capture Stokes Plots    ${plot}_reset
        Stokes Plots Should Be Identical    qup    original    ${plot}_reset
        Stokes Plots Should Be Identical    qvsu    original    ${plot}_reset
    END
    Stokes Plots Should Be Identical    qup    pi    pa
    Stokes Plots Should Be Identical    qvsu    pi    pa
    # zoom with the mouse wheel
    FOR    ${plot}    IN    qu    qvsu
        Scroll On Stokes Plot    ${plot}
        Capture Stokes Plots    scroll_${plot}
        Stokes Plots Should Be Different    qup    original    scroll_${plot}
        Stokes Plots Should Be Different    qvsu    original    scroll_${plot}
        Double Click Element    css:[data-testid="stokes-0-content"] .profile-plot-${plot} .annotation-stage
        Capture Stokes Plots    scroll_${plot}_reset
        Stokes Plots Should Be Identical    qup    original    scroll_${plot}_reset
        Stokes Plots Should Be Identical    qvsu    original    scroll_${plot}_reset
    END

    # narrow widget: the scatter plot is below the line plots
    Page Should Contain Element    css:[data-testid="stokes-0-content"] .profile-container-vertical
    ${line_plot_y}=    Get Vertical Position    ${STOKES_QU_PLOT}
    ${scatter_plot_y}=    Get Vertical Position    ${STOKES_SCATTER_PLOT}
    Should Be True    ${scatter_plot_y} > ${line_plot_y} + 200
    # wide widget: the scatter plot is on the right of the line plots
    ${corner}=    Set Variable    //*[@data-testid="stokes-0-content"]/following-sibling::div/div[contains(@style, "se-resize")]
    Drag And Drop By Offset    ${corner}    400    0
    Wait Until Page Contains Element    css:[data-testid="stokes-0-content"] .profile-container-horizontal
    ${line_plot_x}=    Get Horizontal Position    ${STOKES_QU_PLOT}
    ${scatter_plot_x}=    Get Horizontal Position    ${STOKES_SCATTER_PLOT}
    Should Be True    ${scatter_plot_x} > ${line_plot_x} + 200
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL}
    Drag And Drop By Offset    ${corner}    -400    0
    Wait Until Page Contains Element    css:[data-testid="stokes-0-content"] .profile-container-vertical
    Stokes Info Should Be    Data: ${CENTER_FIRST_CHANNEL}
    [Teardown]    Run Keywords    Remove Files    stokes_*_${KEY}.png    AND    Kill carta_backend And Close Browser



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
    # take a screenshot only after the last retry
    TRY
        Wait Until Keyword Succeeds    10s    0.2s    Stokes Info Text Should Equal    ${expected}
    EXCEPT    AS    ${error}
        Capture Page Screenshot
        Fail    ${error}
    END

Stokes Info Text Should Equal
    [Arguments]    ${expected}
    ${info}=    Get Text    ${STOKES_INFO}
    Should Be Equal    ${info}    ${expected}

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

Create Rectangle Region At Image Center
    [Documentation]    Create a rectangle region that covers the central 5 x 5 pixels of image_IQU.fits.
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Drag And Drop By Offset    ${VIEWER_DIV}    60    60
    Double Click Element    ${VIEWER_DIV}
    Set Region Properties In Image Coordinate    X Coordinate=5    Y Coordinate=5    Width=5    Height=5

Create Point Region
    [Arguments]    ${x}    ${y}    ${viewer}=${VIEWER_DIV}    ${x_offset}=-150    ${y_offset}=-60
    Click Element    ${POINT_REGION_SHORTCUT_BUTTON}
    Click Element At Coordinates    ${viewer}    ${x_offset}    ${y_offset}
    Double Click Element At Offset    ${viewer}    ${x_offset}    ${y_offset}
    Set Region Properties In Image Coordinate    X Coordinate=${x}    Y Coordinate=${y}

Move Stokes Settings Off The Widget
    Drag And Drop By Offset    ${STOKES_SETTINGS_TITLE}    525    0

Convert Spectral Coordinate And Check
    [Arguments]    ${coordinate}    ${expected_info}
    Select From List By Label    ${STOKES_COORDINATE_DROPDOWN}    ${coordinate}
    Stokes Info Should Be    ${expected_info}

Smooth Profiles And Check
    [Arguments]    ${method}    ${expected_info}
    Select From List By Label    ${STOKES_SMOOTHING_DROPDOWN}    ${method}
    Stokes Info Should Be    ${expected_info}

Select Line Color
    [Arguments]    ${line}    ${color_index}
    Click Element    //*[@class="line-settings-panel"]//*[contains(@class, "form-group")][.//*[@title="${line}"]]//button
    Click Element    //ul[.//*[contains(@class, "custom-color")]]/li[${color_index}]/a

Capture Stokes Plots
    [Documentation]    Take a screenshot of the line plots (qup) and another of the scatter plot (qvsu).
    [Arguments]    ${label}
    # no cursor on the plots
    Mouse Over    ${STOKES_TITLE}
    Sleep    0.5
    FOR    ${area}    IN    qup    qvsu
        Capture Element Screenshot    css:[data-testid="stokes-0-content"] .profile-plot-${area}    stokes_${area}_${{$label.replace(" ", "_")}}_${KEY}.png
    END

Stokes Plots Should Be Different
    [Arguments]    ${area}    ${label_1}    ${label_2}
    PNG Images Should Be Different    stokes_${area}_${{$label_1.replace(" ", "_")}}_${KEY}.png    stokes_${area}_${{$label_2.replace(" ", "_")}}_${KEY}.png    ${STOKES_DIFFERENT_MATCH_RATE}

Stokes Plots Should Be Identical
    [Arguments]    ${area}    ${label_1}    ${label_2}
    PNG Images Should Be Identical    stokes_${area}_${{$label_1.replace(" ", "_")}}_${KEY}.png    stokes_${area}_${{$label_2.replace(" ", "_")}}_${KEY}.png    ${STOKES_IDENTICAL_MATCH_RATE}

Scroll On Stokes Plot
    [Arguments]    ${plot}
    ${element}=    Get WebElement    css:[data-testid="stokes-0-content"] .profile-plot-${plot} .annotation-stage
    ${driver}=    Evaluate    $element.parent
    ${origin}=    Evaluate    selenium.webdriver.common.actions.wheel_input.ScrollOrigin.from_element($element)    modules=selenium.webdriver.common.actions.wheel_input
    Evaluate    selenium.webdriver.ActionChains($driver).move_to_element($element).scroll_from_origin($origin, 0, -300).perform()    modules=selenium.webdriver

Load Stokes Hypercube
    [Documentation]    Merge IRCp10216 cubes, one file per Stokes parameter, in the open file browser.
    [Arguments]    @{stokes}
    ${platform}=    Evaluate    sys.platform    sys
    ${modifier}=    Set Variable If    '${platform}' == 'darwin'    COMMAND    CTRL
    Input Text    ${FILE_FILTER}    IRCp10216
    Wait Until Element Contains    ${FILE_LIST}    IRCp10216_sci.spw0.cube.${stokes}[0].manual.pbcor.fits
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.${stokes}[0].manual.pbcor.fits")]
    Wait Until Element Is Enabled    ${LOAD_BUTTON}    timeout=2
    FOR    ${parameter}    IN    @{stokes}[1:]
        Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.${parameter}.manual.pbcor.fits")]    modifier=${modifier}
    END
    Click Element    //a[contains(., "Load as hypercube")]
    Wait Until Page Contains Element    //*[contains(text(), "Merging polarization hypercube")]
    Click Element    data:testid:load-hypercube-button
    Wait Until Page Does Not Contain    File Browser    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
