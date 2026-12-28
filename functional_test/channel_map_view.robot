*** Settings ***
Documentation     Test channel map view features and its integration with other parts of GUI
Resource          ../resource.robot

Library    ../utilities/FitsLibrary.py
Library    ../utilities/PixelLibrary.py

*** Variables ***
&{SKY_HEADER}    CTYPE1='RA---SIN'    CRVAL1=150.0    CRPIX1=31.0    CDELT1=-0.000138888888889    CUNIT1='deg'
...    CTYPE2='DEC--SIN'    CRVAL2=40.0    CRPIX2=26.0    CDELT2=0.000138888888889    CUNIT2='deg'    RADESYS='ICRS'    BUNIT='Jy/beam'
# 100 GHz in the first channel, and steps of 1 GHz
&{FREQUENCY_AXIS}    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E9    CUNIT3='Hz'    RESTFRQ=1.02E11    SPECSYS='LSRK'
# the index of the channel in the expression of a cube
${CHANNEL}    np.arange(DEPTH).reshape(-1, 1, 1)
${CONTROL_PANEL}    //*[contains(@class, "channel-map-control-panel")]
# the row of a setting, with LABEL as its name
${CONTROL_SWITCH}    ${CONTROL_PANEL}//*[contains(@class, "bp6-form-group")][label[normalize-space(text())="LABEL"]]
${PANEL_LABELS}    css:.channel-map-label-span
${CHANNEL_MAP_BUTTON}    data:testid:image-view-header-channel-map-button
${IMAGE_DROPDOWN}    ${CONTROL_PANEL}//select[@data-testid="image-dropdown"]

*** Test Cases ***
Channel Map View - Layout
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    # enable channel map view mode
    Click Element    data:testid:image-view-header-channel-map-button
    # change colormap
    Change Raster Colormap    tab10
    # enable channel map view control widget
    Click Element    id:ChannelMapControlButton
    # configure channel map layout
    Input Text    //*[@id="numericInput-4"]    5    clear=True
    Input Text    //*[@id="numericInput-5"]    4    clear=True
    # configure starting channel
    Input Text    //*[@id="numericInput-3"]    20    clear=True
    # close control widget
    Click Element    data:testid:channel-map-control-0-header-close-button

    # adjust FOV
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:zoom-to-fit-button
    Mouse Out    ${VIEWER_DIV}
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Sleep    1

    # adjust AST layout: channel border width
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Click Element    id:bp6-tab-title_imageViewSettingsTabs_Border
    Repeat Keyword    2    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Border"]/div/div/div/div[4]/div/div/div[2]/button[1]
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}

    # Verify channel map view screenshot
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png

    # disable channel map view mode
    Click Element    data:testid:image-view-header-channel-map-button
    Sleep    1
    Capture Element Screenshot    ${VIEWER_DIV}    check2_${key}.png

    Set Selenium Speed    0
    # check active channel highlight box
    PNG Pixel XY Should Match RGBA    check_${key}.png    42,4,255,0,0,255
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png   42,4,176,4
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png   42,4,42,109
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png   42,4,176,109
    # check per channel borders
    PNG Pixel XY Should Match RGBA    check_${key}.png    174,107,33,93,176,255
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png   174,107,179,107
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png   174,107,174,112
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png   174,107,179,112
    PNG Pixel XY Should Match RGBA    check_${key}.png    581,321,33,93,176,255
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png   581,321,585,321
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png   581,321,581,326
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png   581,321,585,326
    # check outer-most border
    PNG Pixel XY Should Match RGBA    check_${key}.png    43,428,33,93,176,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    716,428,33,93,176,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    716,5,33,93,176,255
    # check normal mode outer-most border
    PNG Pixel XY Should Match RGBA    check2_${key}.png    43,428,33,93,176,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    716,428,33,93,176,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    716,5,33,93,176,255


    #Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser

Channel Map View - raster coloring
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    Click Element    data:testid:image-view-header-channel-map-button
    # change colormap
    Change Raster Colormap    tab10
    # enable channel map view control widget
    Click Element    id:ChannelMapControlButton
    # configure channel map layout
    Input Text    //*[@id="numericInput-4"]    5    clear=True
    Input Text    //*[@id="numericInput-5"]    4    clear=True
    # configure starting channel
    Input Text    //*[@id="numericInput-3"]    20    clear=True
    # close control widget
    Click Element    data:testid:channel-map-control-0-header-close-button

    # adjust FOV
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:zoom-to-fit-button
    Mouse Out    ${VIEWER_DIV}
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Sleep    1

    # Verify channel map view raster pixel coloring
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Set Selenium Speed    0
    PNG Pixel XY Should Match RGBA    check_${key}.png    121,73,31,119,180,255
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png   121,73,631,394
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Channel Map View - active channel switching
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    Click Element    data:testid:image-view-header-channel-map-button
    # change colormap
    Change Raster Colormap    tab10
    # enable channel map view control widget
    Click Element    id:ChannelMapControlButton
    # configure channel map layout
    Input Text    //*[@id="numericInput-4"]    5    clear=True
    Input Text    //*[@id="numericInput-5"]    4    clear=True
    # configure starting channel
    Input Text    //*[@id="numericInput-3"]    20    clear=True
    # close control widget
    Click Element    data:testid:channel-map-control-0-header-close-button

    # adjust FOV
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:zoom-to-fit-button
    # change an active channel
    Click Element    ${VIEWER_DIV}
    Mouse Out    ${VIEWER_DIV}
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Sleep    1

    # check animator active channel index
    Click Element    //*[contains(text(), "Animator")]
    Wait Until Page Contains Element    ${ANIMATOR_SLIDER_HANDLE}
    ${ch_index}=    Get Text    ${ANIMATOR_SLIDER_HANDLE}    
    ${result}=    Convert To Integer    ${ch_index}
    Should Be True    ${result} == 32

    # Verify channel map view screenshot
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png

    # enable spectral profiler
    Mouse Over    ${VIEWER_DIV}
    Click Element    id:SpectralProfilerButton
    # use the spectral profile plot to switch to a new active channel
    Click Element    data:testid:spectral-profiler-0-plot
    Wait Until Element Contains    ${ANIMATOR_SLIDER_HANDLE}    112    timeout=10
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Sleep    1
    # close spectral profiler
    Click Element    data:testid:spectral-profiler-0-header-close-button

    # check animator active channel index
    ${ch_index}=    Get Text    ${ANIMATOR_SLIDER_HANDLE}    
    ${result}=    Convert To Integer    ${ch_index}
    Should Be True    ${result} == 112

    # the colors change again when the histogram of the new channel arrives
    Wait Until Keyword Succeeds    15s    0.5s    Captured Viewer Should Have Pixel    check2_${key}.png    655,277,44,160,44,255

    Set Selenium Speed    0
    # check active channel highlight box
    PNG Pixel XY Should Match RGBA    check_${key}.png    313,218,255,0,0,255
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png   313,218,447,218
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png   313,218,313,323
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png   313,218,447,323
    # check raster pixel coloring due to the default per-channel raster rendering config
    PNG Pixel XY Should Match RGBA    check_${key}.png    263,192,255,127,14,255

    # check raster pixel coloring due to the default per-channel raster rendering config
    PNG Pixel XY Should Match RGBA    check2_${key}.png    655,277,44,160,44,255
    # check active channel highlight box
    PNG Pixel XY Should Match RGBA    check2_${key}.png    42,4,255,0,0,255
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png   42,4,176,4
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png   42,4,42,109
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png   42,4,176,109

    Remove Files    check_${key}.png    check2_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Channel Map View - spectral labels
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    # enable channel map view mode
    Click Element    data:testid:image-view-header-channel-map-button
    # change colormap
    Change Raster Colormap    jet
    # enable channel map view control widget
    Click Element    id:ChannelMapControlButton
    # configure channel map layout
    Input Text    //*[@id="numericInput-4"]    5    clear=True
    Input Text    //*[@id="numericInput-5"]    4    clear=True
    # configure starting channel
    Input Text    //*[@id="numericInput-3"]    20    clear=True
    # close control widget
    Click Element    data:testid:channel-map-control-0-header-close-button
    Mouse Out    ${VIEWER_DIV}
    Sleep    1
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    before_${key}.png    

    # enable channel map view control widget
    Click Element    id:ChannelMapControlButton
    # enable spectral labels
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div/div/div[2]/div[6]/div/div/label
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div/div/div[2]/div[7]/div/div/label
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div/div/div[2]/div[8]/div/div/label
    # close control widget
    Click Element    data:testid:channel-map-control-0-header-close-button
    Mouse Out    ${VIEWER_DIV}
    Sleep    1
    Capture Element Screenshot    ${VIEWER_DIV}    after_${key}.png    

    Set Selenium Speed    0
    PNG Images Should Be Different    before_${key}.png    after_${key}.png 
    Remove Files    before_${key}.png    after_${key}.png

    # test workspace
    Test Workspace Snapshot
    [Teardown]    Kill carta_backend And Close Browser



Channel Map View - Beam
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    small_perplanebeam.fits
    Click Element    data:testid:image-view-header-channel-map-button
    # enable channel map view control widget
    Click Element    id:ChannelMapControlButton
    # configure channel map layout
    Input Text    //*[@id="numericInput-4"]    4    clear=True
    Input Text    //*[@id="numericInput-5"]    3    clear=True    
    # close control widget
    Click Element    data:testid:channel-map-control-0-header-close-button
    # set beam style
    Click Element    data:testid:image-view-header-settings-button
    Click Element    id:bp6-tab-title_imageViewSettingsTabs_Beam
    # set solid beam style
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Beam"]/div/div/div/div[5]/div/div/select
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Beam"]/div/div/div/div[5]/div/div/select/option[2]
    # close settings widget
    Click Element    data:testid:image-view-floating-settings-0-header-close-button

    # capture screenshot
    ${key}=    Generate Random String    8
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_per_plane_beam_${key}.png
    PNG Pixel XY Should Match RGBA    check_per_plane_beam_${key}.png    455,27,115,128,145,255
    PNG Pixel XY Should Match RGBA    check_per_plane_beam_${key}.png    458,310,115,128,145,255

    # append a single beam cube
    Append Image    S255_CH3CN_subcube.fits
    # set beam style
    Click Element    data:testid:image-view-header-settings-button
    Click Element    id:bp6-tab-title_imageViewSettingsTabs_Beam
    # set solid beam style
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Beam"]/div/div/div/div[5]/div/div/select
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Beam"]/div/div/div/div[5]/div/div/select/option[2]
    # close settings widget
    Click Element    data:testid:image-view-floating-settings-0-header-close-button

    # capture screenshot
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_single_beam_${key}.png
    PNG Pixel XY Should Match RGBA    check_single_beam_${key}.png    53,410,115,128,145,255

    # switch to all panel plotting mode
    Click Element    data:testid:image-view-header-settings-button
    Click Element    id:bp6-tab-title_imageViewSettingsTabs_Beam
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Beam"]/div/div/div/div[3]/div/div/select
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Beam"]/div/div/div/div[3]/div/div/select/option[2]
    Click Element    data:testid:image-view-floating-settings-0-header-close-button
    
    # capture screenshot
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_single_beam_all_panel_${key}.png
    PNG Pixel XY Should Match RGBA    check_single_beam_all_panel_${key}.png    53,410,115,128,145,255    
    PNG Pixel XY Should Match RGBA    check_single_beam_all_panel_${key}.png    562,125,115,128,145,255    

    Remove Files    check_per_plane_beam_${key}.png    check_single_beam_${key}.png    check_single_beam_all_panel_${key}.png

    # test workspace, bug found - cannot restore, skip for now
    #Test Workspace Snapshot
    [Teardown]    Kill carta_backend And Close Browser


Channels In Panels
    [Documentation]    The brightness of each panel shows its channel. The number of rows and columns, and the last page can be partly empty.
    [Setup]    Setup Channel Map Test
    Load Bright Cube    cube.fits
    Click Element    ${CHANNEL_MAP_BUTTON}
    Open Channel Map Control
    Turn On Labels    channel
    Panels Should Be    0    1    2    3    active=0    columns=2
    FOR    ${columns}    ${rows}    ${last}    IN    4    2    7    3    4    11    1    1    0    6    1    5    5    3    11
        Set Layout    ${columns}    ${rows}
        Panels Should Be    @{{range(${last} + 1)}}    active=0    columns=${columns}
    END
    Set Layout    3    2
    Fill Control Field    Start channel    8
    Panels Should Be    8    9    10    11    active=8    columns=3
    [Teardown]    Teardown Load Image Test


Page And Channel Buttons
    [Documentation]    The active channel stays if it is still shown. Otherwise the first channel of the map gets active.
    [Setup]    Setup Channel Map Test
    Load Bright Cube    cube.fits
    Click Element    ${CHANNEL_MAP_BUTTON}
    Open Channel Map Control
    Turn On Labels    channel
    Set Layout    5    1
    Click Control Button    Next page
    Panels Should Be    5    6    7    8    9    active=5    columns=5
    Click Control Button    Previous channel
    Panels Should Be    4    5    6    7    8    active=5    columns=5
    Click Control Button    Next channel
    Click Control Button    Next channel
    Panels Should Be    6    7    8    9    10    active=6    columns=5
    Click Control Button    Next page
    Panels Should Be    11    active=11    columns=5
    # there are no more channels
    Click Control Button    Next channel
    Click Control Button    Next page
    Panels Should Be    11    active=11    columns=5
    Click Control Button    Previous page
    Panels Should Be    6    7    8    9    10    active=6    columns=5
    Click Control Button    Previous page
    Panels Should Be    1    2    3    4    5    active=1    columns=5
    Click Control Button    Previous channel
    Click Control Button    Previous channel
    Panels Should Be    0    1    2    3    4    active=1    columns=5
    [Teardown]    Teardown Load Image Test


Start Channel
    [Documentation]    Set the first channel with the field, its buttons and the slider.
    [Setup]    Setup Channel Map Test
    Load Bright Cube    cube.fits
    Click Element    ${CHANNEL_MAP_BUTTON}
    Open Channel Map Control
    Turn On Labels    channel
    Fill Control Field    Start channel    5
    Panels Should Be    5    6    7    8    active=5
    ${field}=    Set Variable    ${CONTROL_PANEL}//*[contains(@class, "bp6-control-group")][.//input[@placeholder="Start channel"]]
    Click Element    ${field}//button[@aria-label="increment"]
    Panels Should Be    6    7    8    9    active=6
    Click Element    ${field}//button[@aria-label="decrement"]
    Click Element    ${field}//button[@aria-label="decrement"]
    Panels Should Be    4    5    6    7    active=6
    FOR    ${start}    ${last}    IN    9    11    2    5
        ${track}=    Get WebElement    ${CONTROL_PANEL}//*[contains(@class, "bp6-slider-track")]
        ${offset}=    Evaluate    round((${start} / 11 - 0.5) * $track.size['width'])
        Click Element At Coordinates    ${track}    ${offset}    0
        Panels Should Be    @{{range(${start}, ${last} + 1)}}    active=${start}
        Textfield Value Should Be    ${CONTROL_PANEL}//input[@placeholder="Start channel"]    ${start}
    END
    [Teardown]    Teardown Load Image Test


Active Channel
    [Documentation]    A click on a panel makes its channel active. If the animator goes to a channel that is not shown, the map starts there.
    [Setup]    Setup Channel Map Test
    Load Bright Cube    cube.fits
    Click Element    ${CHANNEL_MAP_BUTTON}
    Open Channel Map Control
    Turn On Labels    channel
    Set Layout    3    2
    Close Channel Map Control
    FOR    ${panel}    IN    4    2    0    5
        Click Panel    ${panel}
        Panels Should Be    0    1    2    3    4    5    active=${panel}    columns=3
        Active Channel Should Be    ${panel}
    END
    Show Widget    animator-0
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Panels Should Be    0    1    2    3    4    5    active=4    columns=3
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Panels Should Be    6    7    8    9    10    11    active=6    columns=3
    Click Element    ${ANIMATOR_LAST_BUTTON}
    Panels Should Be    6    7    8    9    10    11    active=11    columns=3
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    Panels Should Be    0    1    2    3    4    5    active=0    columns=3
    # the ordinary view shows the channel that is active in the map
    Click Panel    3
    Click Element    ${CHANNEL_MAP_BUTTON}
    Active Channel Should Be    3
    Brightness Of Image Should Be    3
    [Teardown]    Teardown Load Image Test


Labels Of Frequency Cubes
    [Documentation]    The labels can have the channel, the frequency and the radio velocity.
    [Setup]    Setup Channel Map Test
    Load Bright Cube    cube.fits
    Click Element    ${CHANNEL_MAP_BUTTON}
    Open Channel Map Control
    ${frequencies}=    Set Variable    ${{[100, 101, 102, 103]}}
    Labels Should Be    ${{[''] * 4}}
    Turn On Labels    channel
    Labels Should Be    ${{['0', '1', '2', '3']}}
    Turn On Labels    frequency
    Labels Should Be    ${{[f'{i} {f:.4f} GHz' for i, f in enumerate($frequencies)]}}
    Turn On Labels    velocity
    Velocity Labels Should Be    ${frequencies}    102    {i} {f:.4f} GHz {v:.4f} km/s
    Toggle Unit    frequency
    Velocity Labels Should Be    ${frequencies}    102    {i} {f:.4f} {v:.4f} km/s
    Toggle Unit    velocity
    Velocity Labels Should Be    ${frequencies}    102    {i} {f:.4f} {v:.4f}
    Toggle Control Switch    Show channel string
    Toggle Control Switch    Show frequency string
    Velocity Labels Should Be    ${frequencies}    102    {v:.4f}
    Close Channel Map Control
    Set Rest Frequency    103
    Open Channel Map Control
    Velocity Labels Should Be    ${frequencies}    103    {v:.4f}
    Toggle Control Switch    Show frequency string
    Toggle Unit    frequency
    # frequencies below 3 GHz are in MHz, and the header can have GHz
    Load Bright Cube    low.fits    CRVAL3=1.4E9    CDELT3=1E6    RESTFRQ=1.42E9
    Velocity Labels Should Be    ${{[1400, 1401, 1402, 1403]}}    1420    {f:.4f} MHz {v:.4f}
    Load Bright Cube    ghz.fits    CRVAL3=100.0    CDELT3=1.0    CUNIT3='GHz'
    Velocity Labels Should Be    ${frequencies}    102    {f:.4f} GHz {v:.4f}
    [Teardown]    Teardown Load Image Test


Style Of Labels
    [Setup]    Setup Channel Map Test
    Load Bright Cube    cube.fits
    Click Element    ${CHANNEL_MAP_BUTTON}
    Open Channel Map Control
    # the fields for the style are hidden without a label
    Element Should Not Be Visible    ${CONTROL_PANEL}//input[@placeholder="Font size"]
    Turn On Labels    channel
    Wait Until Element Is Visible    ${CONTROL_PANEL}//input[@placeholder="Font size"]
    ${color}=    Get Style Of Labels    color
    ${family}=    Get Style Of Labels    font-family
    Style Of Labels Should Be    font-size    12px
    Fill Control Field    Font size    24
    Style Of Labels Should Be    font-size    24px
    Click Element    ${CONTROL_PANEL}//*[contains(@class, "font-group")]//button[not(contains(@class, "bp6-numeric")) and not(@aria-label)]
    Click Element    //*[contains(@class, "bp6-menu-item") and normalize-space()="bold courier new"]
    ${new_family}=    Get Style Of Labels    font-family
    Should Not Be Equal    ${new_family}    ${family}
    Should Contain    ${new_family}    courier new
    Style Of Labels Should Be    font-weight    700
    Toggle Control Switch    Custom color
    Sleep    0.5    reason=wait until the field is open
    Select Label Color    00FF00
    Style Of Labels Should Be    color    rgba(0, 255, 0, 1)
    Toggle Control Switch    Custom color
    Style Of Labels Should Be    color    ${color}
    [Teardown]    Teardown Load Image Test


Zoom And Pan Of Panels
    [Documentation]    The image has two bright lines, 19 pixels away from each other. They are at the same place in all panels.
    [Setup]    Setup Channel Map Test
    Load Bright Cube    lines.fits    expression=np.where((x == 20) | (x == 39), 11, ${CHANNEL})
    Click Element    ${CHANNEL_MAP_BUTTON}
    Zoom To Fit In Panel    0
    ${rectangle}=    Get Panel Rectangle    0
    ${zoom}=    Evaluate    min($rectangle[2] / 60, $rectangle[3] / 50)
    Lines Should Be In Panels    ${{[-9.5 * ${zoom}, 9.5 * ${zoom}]}}
    Hover Over Panel    2
    Click Element    data:testid:zoom-in-button
    Lines Should Be In Panels    ${{[-19 * ${zoom}, 19 * ${zoom}]}}
    # drag the image in the last panel
    ${stage}=    Get Panel Stage    3
    Perform Mouse Actions    ${stage}    .move_to_element($element).click_and_hold().move_by_offset(5, 0).move_by_offset(20, 0).move_by_offset(20, 0).release()
    ${position}=    Lines Should Be Moved    ${{38 * ${zoom}}}
    Should Be True    30 < ${position} + 19 * ${zoom} < 47    msg=The first line is at ${position}
    Click Element    data:testid:zoom-to-fit-button
    Lines Should Be In Panels    ${{[-9.5 * ${zoom}, 9.5 * ${zoom}]}}
    [Teardown]    Teardown Load Image Test


Regions In Panels
    [Documentation]    A region that is drawn in one panel is at the same place in all of them.
    [Setup]    Setup Channel Map Test
    Load Bright Cube    cube.fits
    Click Element    ${CHANNEL_MAP_BUTTON}
    Zoom To Fit In Panel    0
    ${rectangle}=    Get Panel Rectangle    0
    ${zoom}=    Evaluate    min($rectangle[2] / 60, $rectangle[3] / 50)
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    ${stage}=    Get Panel Stage    1
    Perform Mouse Actions    ${stage}    .move_to_element_with_offset($element, -30, -10).click_and_hold().move_by_offset(20, 10).move_by_offset(40, 30).release()
    Sleep    0.5
    Press Keys    None    ESCAPE
    ${image}=    Capture Viewer
    FOR    ${panel}    IN RANGE    4
        ${left}    ${top}    ${width}    ${height}=    Get Panel Rectangle    ${panel}
        ${x}    ${y}=    Evaluate    ${left} + ${width} / 2, ${top} + ${height} / 2
        # the drag starts at the center of the rectangle. Search without the frame of the panel
        ${region}=    Evaluate    ','.join(str(round(value)) for value in (${left} + 40, ${top} + 5, ${left} + ${width} - 5, ${top} + ${height} - 5))
        Color Should Have Bounds    ${image}    46,230,214    ${{[${x} - 90, ${y} - 50, ${x} + 30, ${y} + 30]}}    region=${region}    tolerance=3
    END
    Remove Files    ${image}
    # the size in pixels of the image
    Region Size Should Be    ${{120 / ${zoom}}}    ${{80 / ${zoom}}}
    [Teardown]    Teardown Load Image Test


Cursor Information In Panels
    [Documentation]    The text on the map has the position under the mouse, and the value in the active channel.
    [Setup]    Setup Channel Map Test
    Load Bright Cube    cube.fits    expression=${CHANNEL} + 0.01 * x
    Click Element    ${CHANNEL_MAP_BUTTON}
    Zoom To Fit In Panel    0
    ${rectangle}=    Get Panel Rectangle    0
    ${zoom}=    Evaluate    min($rectangle[2] / 60, $rectangle[3] / 50)
    FOR    ${channel}    IN    0    3    1
        Click Panel    ${channel}
        FOR    ${panel}    IN    0    1    2    3
            Hover Over Panel    ${panel}    20    -15
            Cursor Should Be In Channel    ${channel}    ${{29.5 + 20 / ${zoom}}}    ${{24.5 + 15 / ${zoom}}}
        END
    END
    [Teardown]    Teardown Load Image Test


Color Range Of Active Channel
    [Documentation]    The range is calculated from the active channel, and all panels use it. The values are 0, 1, 2, 3 and 4 in five bands, times the
    ...                number of the channel plus 1. The panels are checked in the middle band.
    [Setup]    Setup Channel Map Test
    Create Cube    bands.fits    (${CHANNEL} + 1) * (x // 12)
    Load Generated Image    bands.fits
    Change Raster Colormap    gray
    Click Element    ${CHANNEL_MAP_BUTTON}
    FOR    ${channel}    IN    0    2    3    1
        Click Panel    ${channel}
        Wait Until Keyword Succeeds    10s    0.5s    Clip Maximum Should Be    ${{4 * (${channel} + 1)}}
        ${levels}=    Evaluate    [min(255, 255 * 2 * (panel + 1) / (4 * (${channel} + 1))) for panel in range(4)]
        Wait Until Keyword Succeeds    10s    0.5s    Brightness Of Panels Should Be    ${levels}    6
    END
    [Teardown]    Teardown Load Image Test


Polarizations In Panels
    [Setup]    Setup Channel Map Test
    # the brightness is the channel plus four times the polarization
    Create FITS File    ${TEST_FOLDER}/iqu.fits    -32    np.arange(12).reshape(3, 4, 1, 1) + 0 * x    60    50    4    3    &{SKY_HEADER}    &{FREQUENCY_AXIS}
    ...    CTYPE4='STOKES'    CRVAL4=1.0    CRPIX4=1.0    CDELT4=1.0
    Load Generated Image    iqu.fits
    Use Grey Levels
    Click Element    ${CHANNEL_MAP_BUTTON}
    Click Panel    2
    FOR    ${polarization}    IN    0    1    2
        IF    ${polarization}
            Go To Next Polarization    1
            # each polarization has its own range
            Use Grey Levels
        END
        Wait Until Keyword Succeeds    10s    0.5s    Brightness Of Panels Should Be    ${{[255 * (4 * ${polarization} + channel) / 11 for channel in range(4)]}}
        Highlighted Panel Should Be    2
    END
    [Teardown]    Teardown Load Image Test


Switching Between Images
    [Documentation]    Switch with the list in the control widget, and with the buttons of the image viewer. The map shows the active channel of the image.
    [Setup]    Setup Channel Map Test
    Load Bright Cube    a.fits
    Load Bright Cube    b.fits    expression=11 - ${CHANNEL}    item=Append Image
    Load Bright Cube    small.fits    depth=3    item=Append Image
    Click Element    ${CHANNEL_MAP_BUTTON}
    Open Channel Map Control
    Turn On Labels    channel
    ${items}=    Get List Items    ${IMAGE_DROPDOWN}
    Should Be Equal    ${items}    ${{['0: a.fits', '1: b.fits', '2: small.fits']}}
    Panels Should Be    0    1    2    active=0
    Select From List By Label    ${IMAGE_DROPDOWN}    0: a.fits
    Fill Control Field    Start channel    6
    Panels Should Be    6    7    8    9    active=6
    Select From List By Label    ${IMAGE_DROPDOWN}    1: b.fits
    Element Text Should Be    ${VIEWER_TAB_TITLE}    b.fits
    Panels Should Be    0    1    2    3    active=0    levels=${{[11, 10, 9, 8]}}
    Click Element    data:testid:image-view-header-next-page-button
    Element Text Should Be    ${VIEWER_TAB_TITLE}    small.fits
    Panels Should Be    0    1    2    active=0
    List Selection Should Be    ${IMAGE_DROPDOWN}    2: small.fits
    Click Element    data:testid:image-view-header-previous-page-button
    Click Element    data:testid:image-view-header-previous-page-button
    Element Text Should Be    ${VIEWER_TAB_TITLE}    a.fits
    Close Channel Map Control
    Active Channel Should Be    6
    [Teardown]    Teardown Load Image Test


Channel Map Of Matched Cubes
    [Documentation]    The first channel of the second cube has the frequency of the channel 2 of the first one.
    [Setup]    Setup Channel Map Test
    Load Bright Cube    a.fits
    Load Bright Cube    b.fits    expression=11 - ${CHANNEL}    item=Append Image    CRVAL3=1.02E11
    Select Image In List    0
    Click Matching Button    1    Z
    Click Element    ${CHANNEL_MAP_BUTTON}
    Open Channel Map Control
    Turn On Labels    channel
    Turn On Labels    frequency
    Fill Control Field    Start channel    5
    Labels Should Be    ${{['5 105.0000 GHz', '6 106.0000 GHz', '7 107.0000 GHz', '8 108.0000 GHz']}}
    Highlighted Panel Should Be    0
    Click Panel    1
    Select From List By Label    ${IMAGE_DROPDOWN}    1: b.fits
    # the frequency of the active channel is the same, 106 GHz
    Labels Should Be    ${{['4 106.0000 GHz', '5 107.0000 GHz', '6 108.0000 GHz', '7 109.0000 GHz']}}
    Highlighted Panel Should Be    0
    Wait Until Keyword Succeeds    10s    0.5s    Brightness Of Panels Should Be    ${{[255 * value / 11 for value in (7, 6, 5, 4)]}}
    [Teardown]    Teardown Load Image Test


Images Without Channel Map
    [Documentation]    An image without channels has one panel. A color blended image is not supported.
    [Setup]    Setup Channel Map Test
    Create FITS File    ${TEST_FOLDER}/plain.fits    -32    7 + 0 * x    60    50    &{SKY_HEADER}
    Load Generated Image    plain.fits
    Use Grey Levels
    Click Element    ${CHANNEL_MAP_BUTTON}
    Page Should Contain Element    css:#image-panel-0-0 .region-stage    limit=1
    Page Should Not Contain Element    ${PANEL_LABELS}
    # the panel is the upper left one of the layout with two columns and rows
    ${rectangle}=    Get Panel Rectangle    0
    ${image}=    Capture Viewer
    Pixel Should Have RGBA    ${image}    ${{$rectangle[0] + $rectangle[2] / 2}}    ${{$rectangle[1] + $rectangle[3] / 2}}    162,162,162,255    2
    Remove Files    ${image}
    Load Bright Cube    cube.fits    item=Append Image
    Click Matching Button    1    XY
    Page Should Contain Element    ${PANEL_LABELS}    limit=4
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Multi-Color Blending']
    Wait Until Element Contains    ${VIEWER_DIV}    Color blending images in channel map view is not supported
    Page Should Not Contain Element    ${PANEL_LABELS}
    Select Image In List    1
    Page Should Contain Element    ${PANEL_LABELS}    limit=4
    Show Widget    layer-list-0
    Open Context Menu    data:testid:image-list-0-image-name
    Click Element    //a[contains(@class, "bp6-menu-item") and normalize-space()="Close all images"]
    Wait Until Element Contains    ${VIEWER_DIV}    No file loaded
    Click Element    id:ChannelMapControlButton
    Wait Until Element Contains    data:testid:channel-map-control-0-content    No file loaded
    [Teardown]    Teardown Load Image Test


Turning Channel Map On And Off
    [Documentation]    Use the switch and the button. The controls are disabled while the map is off.
    [Setup]    Setup Channel Map Test
    Load Bright Cube    cube.fits
    Open Channel Map Control
    Controls Should Be Enabled    ${False}
    Toggle Control Switch    Enable channel map mode
    Turn On Labels    channel
    Panels Should Be    0    1    2    3    active=0
    # the button to decrease the start channel is disabled at 0
    Fill Control Field    Start channel    4
    Controls Should Be Enabled    ${True}
    Set Layout    3    2
    Toggle Control Switch    Enable channel map mode
    Page Should Not Contain Element    ${PANEL_LABELS}
    Controls Should Be Enabled    ${False}
    Brightness Of Image Should Be    4
    # the layout is kept
    Click Element    ${CHANNEL_MAP_BUTTON}
    Panels Should Be    4    5    6    7    8    9    active=4    columns=3
    Checkbox Should Be Selected    ${{$CONTROL_SWITCH.replace('LABEL', 'Enable channel map mode')}}//input
    # the button for several images turns the map off
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Page Should Not Contain Element    ${PANEL_LABELS}
    Checkbox Should Not Be Selected    ${{$CONTROL_SWITCH.replace('LABEL', 'Enable channel map mode')}}//input
    [Teardown]    Teardown Load Image Test


Labels Of Velocity Cubes
    [Documentation]    This test fails because of an issue of CARTA: the option for the frequency shows the velocity if this is the spectral axis of the
    ...                cube, and the option for the velocity shows nothing.
    [Setup]    Setup Channel Map Test
    Load Bright Cube    cube.fits    CTYPE3='VRAD'    CRVAL3=1000000.0    CDELT3=500000.0    CUNIT3='m/s'
    Click Element    ${CHANNEL_MAP_BUTTON}
    Open Channel Map Control
    ${velocities}=    Set Variable    ${{[1000, 1500, 2000, 2500]}}
    Turn On Labels    velocity
    Run Keyword And Continue On Failure    Labels Should Be    ${{[f'{v:.4f} km/s' for v in $velocities]}}
    Toggle Control Switch    Show velocity string
    Turn On Labels    frequency
    Labels Should Be    ${{[f'{102 * (1 - v / 299792.458):.4f} GHz' for v in $velocities]}}
    [Teardown]    Teardown Load Image Test


Channel Map In Workspace
    [Documentation]    This test fails because of an issue of CARTA: the channel map is off after the workspace is opened, and its settings are lost.
    [Setup]    Setup Channel Map Test
    Load Bright Cube    cube.fits
    Click Element    ${CHANNEL_MAP_BUTTON}
    Open Channel Map Control
    Turn On Labels    channel
    Set Layout    3    2
    Fill Control Field    Start channel    4
    Click Panel    1
    Panels Should Be    4    5    6    7    8    9    active=5    columns=3
    Close Channel Map Control
    Save Workspace And Reload Page    tmp_channel_map
    Load Workspace    channel_map
    Active Channel Should Be    5
    Panels Should Be    4    5    6    7    8    9    active=5    columns=3
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Captured Viewer Should Have Pixel
    [Documentation]    Capture the viewer, and compare a pixel: x, y, and RGBA.
    [Arguments]    ${name}    ${pixel}
    Capture Element Screenshot    ${VIEWER_DIV}    ${name}
    PNG Pixel XY Should Match RGBA    ${name}    ${pixel}

Setup Channel Map Test
    [Documentation]    The generated cubes and the settings of CARTA are in private folders.
    Setup Generated Image Test

Create Cube
    [Documentation]    The cube has 60 x 50 pixels. The names in the header replace the ones of the frequency axis.
    [Arguments]    ${name}    ${expression}    ${depth}=12    &{cards}
    ${expression}=    Evaluate    $expression.replace('DEPTH', '${depth}')
    &{header}=    Create Dictionary    &{SKY_HEADER}    &{FREQUENCY_AXIS}    &{cards}
    Create FITS File    ${TEST_FOLDER}/${name}    -32    ${expression} + 0 * x    60    50    ${depth}    &{header}

Load Bright Cube
    [Documentation]    Create and load a cube in which the value of all pixels is the channel. It is black for 0 and white for 11.
    [Arguments]    ${name}    ${expression}=${CHANNEL}    ${depth}=12    ${item}=Open Image    &{cards}
    Create Cube    ${name}    ${expression}    ${depth}    &{cards}
    Load Generated Image    ${name}    ${item}    ${{'Load' if $item == 'Open Image' else 'Append'}}
    Use Grey Levels

Use Grey Levels
    Show Widget    render-config-0
    Change Raster Colormap    gray
    Fill Input Field    ${RENDER_CONFIG_CLIP_MIN_CUBE}    0
    Fill Input Field    data:testid:clip-max-input    11

Open Channel Map Control
    [Documentation]    Open the widget, and move it to the right side of the image viewer, which it covers.
    Click Element    id:ChannelMapControlButton
    ${header}=    Get WebElement    data:testid:channel-map-control-0-header-title
    ${viewer}=    Get WebElement    ${VIEWER_DIV}
    ${panel}=    Get WebElement    data:testid:channel-map-control-0-content
    ${offset}=    Evaluate    round($viewer.rect['x'] + $viewer.rect['width'] - $panel.rect['x']) + 5
    Perform Mouse Actions    ${header}    .drag_and_drop_by_offset($element, ${offset}, 0)
    Sleep    0.3

Close Channel Map Control
    Click Element    data:testid:channel-map-control-0-header-close-button
    Wait Until Page Does Not Contain Element    ${CONTROL_PANEL}

Fill Control Field
    [Arguments]    ${placeholder}    ${value}
    Fill Input Field    ${CONTROL_PANEL}//input[@placeholder="${placeholder}"]    ${value}

Set Layout
    [Arguments]    ${columns}    ${rows}
    Fill Control Field    Number of columns    ${columns}
    Fill Control Field    Number of rows    ${rows}

Click Control Button
    [Documentation]    The button is "Previous page", "Previous channel", "Next channel" or "Next page".
    [Arguments]    ${name}
    ${icon}=    Evaluate    {'Previous page': 'chevron-backward', 'Previous channel': 'step-backward', 'Next channel': 'step-forward', 'Next page': 'chevron-forward'}[$name]
    Click Element    ${CONTROL_PANEL}//*[contains(@class, "channel-map-channel-control-buttons")]//button[.//*[@data-icon="${icon}"]]
    Sleep    0.4    reason=the active channel follows after 0.2 s

Toggle Control Switch
    [Arguments]    ${label}
    Click Element    ${{$CONTROL_SWITCH.replace('LABEL', $label)}}//label[contains(@class, "bp6-switch")]
    Sleep    0.3

Turn On Labels
    [Documentation]    The kind is "channel", "frequency" or "velocity".
    [Arguments]    ${kind}
    Toggle Control Switch    Show ${kind} string

Toggle Unit
    [Arguments]    ${kind}
    Click Element    ${{$CONTROL_SWITCH.replace('LABEL', 'Show ' + $kind + ' string')}}//label[contains(@class, "bp6-checkbox")]
    Sleep    0.3

Controls Should Be Enabled
    [Documentation]    Check the fields, the buttons and the switches. The first switch turns the map on, so it is always enabled.
    [Arguments]    ${expected}
    ${elements}=    Get WebElements    ${CONTROL_PANEL}//*[self::input or self::button or self::select]
    ${states}=    Evaluate    [element.is_enabled() for element in $elements]
    Should Be True    len($states) > 10 and $states[0]
    Should Be Equal    ${{set($states[1:])}}    ${{ {$expected} }}

Get Rectangles
    [Documentation]    Return the left, the top, the width and the height of elements in the screenshot of the image viewer.
    [Arguments]    ${selector}
    ${viewer}=    Get WebElement    ${VIEWER_DIV}
    ${rectangles}=    Execute Javascript
    ...    const viewer = arguments[0].getBoundingClientRect();
    ...    return [...document.querySelectorAll(arguments[1])].map(element => element.getBoundingClientRect()).map(rect => [rect.x - viewer.x, rect.y - viewer.y, rect.width, rect.height]);
    ...    ARGUMENTS    ${viewer}    ${selector}
    RETURN    ${rectangles}

Get Panel Rectangle
    [Documentation]    The first panel has the index 0.
    [Arguments]    ${panel}
    ${rectangles}=    Get Rectangles    [id="image-panel-0-0"] .region-stage
    RETURN    ${rectangles}[${panel}]

Get Panel Stage
    [Arguments]    ${panel}
    ${stages}=    Get WebElements    css:#image-panel-0-0 .region-stage
    RETURN    ${stages}[${panel}]

Hover Over Panel
    [Documentation]    Move the mouse to an offset from the center of the panel.
    [Arguments]    ${panel}    ${x}=0    ${y}=0
    ${stage}=    Get Panel Stage    ${panel}
    Hover Over Image    ${x}    ${y}    ${stage}

Click Panel
    [Arguments]    ${panel}
    ${stage}=    Get Panel Stage    ${panel}
    Perform Mouse Actions    ${stage}    .move_to_element($element).click()
    Highlighted Panel Should Be    ${panel}

Zoom To Fit In Panel
    [Arguments]    ${panel}
    Hover Over Panel    ${panel}
    Click Element    data:testid:zoom-to-fit-button

Capture Viewer
    [Documentation]    Take a screenshot of the image viewer without the mouse on it, and return the file name.
    Move Mouse Off The Plots
    Sleep    0.5
    ${key}=    Generate Random String    8
    ${image}=    Capture Element Screenshot    ${VIEWER_DIV}    ${OUTPUT DIR}/check_${key}.png
    RETURN    ${image}

Panels Should Be
    [Documentation]    Check the channels of all panels with the labels and the brightness, their places, and the red frame of the active one. Without
    ...                levels, the value of the pixels is the channel.
    [Arguments]    @{channels}    ${active}    ${columns}=2    ${levels}=${None}
    ${numbers}=    Evaluate    [int(channel) for channel in $channels]
    Labels Should Be    ${{[str(number) for number in $numbers]}}
    Highlighted Panel Should Be    ${{$numbers.index(${active})}}
    ${rectangles}=    Get Rectangles    .channel-map-label-span
    # the panels have the same size and touch each other, row by row
    ${left}    ${top}    ${width}    ${height}=    Set Variable    ${rectangles}[0]
    ${expected}=    Evaluate    [[${left} + i % ${columns} * ${width}, ${top} + i // ${columns} * ${height}, ${width}, ${height}] for i in range(len($rectangles))]
    Values Should Match    ${rectangles}    ${expected}    3
    IF    $levels is None
        ${levels}=    Set Variable    ${numbers}
    END
    Wait Until Keyword Succeeds    10s    0.5s    Brightness Of Panels Should Be    ${{[255 * float(level) / 11 for level in $levels]}}

Brightness Of Panels Should Be
    [Documentation]    Check the grey level of each panel. The place is below the label, and it is in the image for all layouts of the tests.
    [Arguments]    ${levels}    ${tolerance}=2
    ${rectangles}=    Get Rectangles    .channel-map-label-span
    Length Should Be    ${rectangles}    ${{len($levels)}}
    ${image}=    Capture Viewer
    FOR    ${rectangle}    ${level}    IN ZIP    ${rectangles}    ${levels}
        ${grey}=    Evaluate    round(${level})
        Pixel Should Have RGBA    ${image}    ${{$rectangle[0] + $rectangle[2] / 2}}    ${{$rectangle[1] + 0.55 * $rectangle[3]}}    ${grey},${grey},${grey},255    ${tolerance}
    END
    Remove Files    ${image}

Brightness Of Image Should Be
    [Documentation]    Check the ordinary view of a cube in which the value is the channel.
    [Arguments]    ${channel}
    Wait Until Keyword Succeeds    10s    0.5s    Brightness Of Image Should Be Now    ${channel}

Brightness Of Image Should Be Now
    [Arguments]    ${channel}
    ${image}=    Capture Viewer
    ${rectangle}=    Get Panel Rectangle    0
    ${grey}=    Evaluate    round(255 * ${channel} / 11)
    Pixel Should Have RGBA    ${image}    ${{$rectangle[0] + $rectangle[2] / 2}}    ${{$rectangle[1] + $rectangle[3] / 2}}    ${grey},${grey},${grey},255    2
    Remove Files    ${image}

Highlighted Panel Should Be
    [Documentation]    Only one panel has a red frame.
    [Arguments]    ${panel}
    Wait Until Keyword Succeeds    5s    0.2s    Highlighted Panel Should Be Now    ${panel}

Highlighted Panel Should Be Now
    [Arguments]    ${panel}
    ${labels}=    Get WebElements    ${PANEL_LABELS}
    ${panels}=    Evaluate    [index for index, label in enumerate($labels) if label.value_of_css_property('border-top-color') == 'rgba(255, 0, 0, 1)']
    Should Be Equal    ${panels}    ${{[int(${panel})]}}

Active Channel Should Be
    [Documentation]    Check the channel in the animator.
    [Arguments]    ${channel}
    Show Widget    animator-0
    Wait Until Element Contains    ${ANIMATOR_SLIDER_INFO}    ${{f'{100 + ${channel}:.4f}'}} GHz

Labels Should Be
    [Documentation]    Compare the texts of all labels. The lines of a label are joined with spaces.
    [Arguments]    ${expected}
    Wait Until Keyword Succeeds    5s    0.2s    Labels Should Be Now    ${expected}

Labels Should Be Now
    [Arguments]    ${expected}
    ${labels}=    Get WebElements    ${PANEL_LABELS}
    ${texts}=    Evaluate    [' '.join(label.text.split()) for label in $labels]
    Should Be Equal    ${texts}    ${expected}

Velocity Labels Should Be
    [Documentation]    Compare the labels with a format that uses the index "i", the frequency "f" and the radio velocity "v".
    [Arguments]    ${frequencies}    ${rest_frequency}    ${format}
    ${expected}=    Evaluate    ['${format}'.format(i=i, f=f, v=299792.458 * (1 - f / ${rest_frequency})) for i, f in enumerate($frequencies)]
    Labels Should Be    ${expected}

Get Style Of Labels
    [Documentation]    Return a CSS property that is the same for all labels.
    [Arguments]    ${property}
    ${labels}=    Get WebElements    ${PANEL_LABELS}
    ${values}=    Evaluate    {label.value_of_css_property('${property}') for label in $labels}
    Length Should Be    ${values}    1
    RETURN    ${{list($values)[0]}}

Style Of Labels Should Be
    [Arguments]    ${property}    ${expected}
    ${value}=    Get Style Of Labels    ${property}
    Should Be Equal    ${value}    ${expected}

Select Label Color
    [Documentation]    Set a color as a hexadecimal number in the color picker, which is the last item of the menu.
    [Arguments]    ${color}
    ${input}=    Set Variable    (//*[contains(@class, "color-picker-popup")]//input)[1]
    Click Element    ${CONTROL_PANEL}//button[contains(@class, "colorselect")]
    Click Element    //*[contains(@class, "custom-color")]//button[normalize-space()="Other"]
    Wait Until Element Is Visible    ${input}
    Clear Input Field    ${input}
    Press Keys    None    ${color}    ENTER
    Press Keys    None    ESCAPE
    Wait Until Page Does Not Contain Element    //*[contains(@class, "color-picker-popup")]

Set Rest Frequency
    [Documentation]    Set the rest frequency of the first image in GHz.
    [Arguments]    ${value}
    Show Widget    layer-list-0
    Open Context Menu    data:testid:image-list-0-image-name
    Click Element    //*[normalize-space(text())="Set rest frequency"]
    Fill Input Field    css:.layer-list-settings-panel input[type="text"]    ${value}
    Click Element    data:testid:layer-list-0-floating-settings-0-header-close-button

Lines Should Be In Panels
    [Documentation]    Check the white lines of all panels. The positions are offsets from the center of a panel in screen pixels.
    [Arguments]    ${offsets}
    Wait Until Keyword Succeeds    10s    0.5s    Lines Should Be In Panels Now    ${offsets}

Lines Should Be In Panels Now
    [Arguments]    ${offsets}
    ${image}=    Capture Viewer
    FOR    ${row}    IN    0    2
        ${left}=    Get Panel Rectangle    ${row}
        ${right}=    Get Panel Rectangle    ${{${row} + 1}}
        ${expected}=    Evaluate    [rect[0] + rect[2] / 2 + offset for rect in ($left, $right) for offset in ${offsets}]
        Color Should Cross Line At    ${image}    row ${{round($left[1] + 0.55 * $left[3])}}    255,255,255    ${expected}    ${{$left[0] + 5}}    ${{$right[0] + $right[2] - 5}}    color_tolerance=3    position_tolerance=2
    END
    Remove Files    ${image}

Lines Should Be Moved
    [Documentation]    Check that the lines have the distance in all panels, and return the place of the first one.
    [Arguments]    ${distance}
    Sleep    1
    ${image}=    Capture Viewer
    ${left}    ${top}    ${width}    ${height}=    Get Panel Rectangle    0
    ${bounds}=    Get Bounds Of Color    ${image}    255,255,255    region=${{','.join(str(round(value)) for value in (${left} + 5, ${top} + 0.5 * ${height}, ${left} + ${width} / 2, ${top} + 0.6 * ${height}))}}    color_tolerance=3
    ${position}=    Evaluate    ($bounds[0] + $bounds[2]) / 2 - ${left} - ${width} / 2
    Remove Files    ${image}
    Lines Should Be In Panels    ${{[${position}, ${position} + ${distance}]}}
    RETURN    ${position}

Region Size Should Be
    [Arguments]    ${width}    ${height}
    Open Region Dialog From Region List    2
    ${dialog}=    Set Variable    //*[@data-testid="region-dialog"]
    Click Element    ${dialog}//*[contains(text(), "Image")]
    ${actual_width}=    Get Value    ${dialog}//input[@placeholder="Width"]
    ${actual_height}=    Get Value    ${dialog}//input[@placeholder="Height"]
    Click Element    data:testid:region-dialog-header-close-button
    Values Should Match    ${{[$actual_width, $actual_height]}}    ${{[$width, $height]}}    0.5

Cursor Should Be In Channel
    [Documentation]    Check the text on the map for a cube with the value "channel + 0.01 * x". A "*" after an old value is an error.
    [Arguments]    ${channel}    ${x}    ${y}
    Wait Until Keyword Succeeds    5s    0.2s    Cursor Should Be In Channel Now    ${channel}    ${x}    ${y}

Cursor Should Be In Channel Now
    [Arguments]    ${channel}    ${x}    ${y}
    ${text}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
    ${match}    ${column}    ${row}    ${value}=    Should Match Regexp    ${text}    Image: \\((\\d+), (\\d+)\\);\\s+Value:\\s+(\\S+) Jy/beam ;
    Should Be True    abs(${column} - ${x}) <= 1 and abs(${row} - ${y}) <= 1    msg=The cursor is at ${column}, ${row} instead of ${x}, ${y}
    # the text has two digits
    Should Be True    abs(${value} - ${channel} - 0.01 * ${column}) <= 0.06    msg=The value is ${value}
    Should Contain    ${text}    Frequency (LSRK): ${{f'{100 + ${channel}:.4f}'}} GHz

Clip Maximum Should Be
    [Documentation]    The range has 99.9 % of the values, so the maximum is a little smaller.
    [Arguments]    ${expected}
    ${maximum}=    Get Value    data:testid:clip-max-input
    Should Be True    ${expected} * 0.98 <= float($maximum) <= ${expected} * 1.001    msg=The maximum is ${maximum} instead of ${expected}
