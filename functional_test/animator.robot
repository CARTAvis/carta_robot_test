*** Settings ***
Documentation     Test animator functions
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py

*** Test Cases ***
Animation Playback With Channels
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Click Element    //*[contains(text(), "Animator")]
    # reduce target fps from 5 to 2
    Repeat Keyword    3    Click Element    ${ANIMATOR_SPINBOX_DOWN}
    # set step from 1 to 2
    Click Element    //*[contains(text(), "Frame rate")]
    Click Element    //*[contains(text(), "Step")]
    Click Element    ${ANIMATOR_SPINBOX_UP}

    # trigger playback forward
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_forward_${key}.png
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    data:testid:animator-slider-info    86.7504 GHz    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_forward_${key}.png
    PNG Images Should Be Different    initial_forward_${key}.png    final_forward_${key}.png
    Active Channel Should Have Its Values    M17_SWex.fits

    # trigger playback backward
    Click Element    data:testid:animator-playback-mode-button
    Click Element    //*[contains(text(), "Play backwards")]
    Capture Element Screenshot    ${VIEWER_DIV}    initial_backward_${key}.png
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    data:testid:animator-slider-info    86.7485 GHz    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_backward_${key}.png
    PNG Images Should Be Different    initial_backward_${key}.png    final_backward_${key}.png
    Active Channel Should Have Its Values    M17_SWex.fits

    # trigger playback bouncing
    Click Element    data:testid:animator-playback-mode-button
    Click Element    //*[contains(text(), "Bouncing")]
    Capture Element Screenshot    ${VIEWER_DIV}    initial_bouncing_${key}.png
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    data:testid:animator-slider-info    86.7470 GHz    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_bouncing_${key}.png
    PNG Images Should Be Different    initial_bouncing_${key}.png    final_bouncing_${key}.png
    Active Channel Should Have Its Values    M17_SWex.fits

    # trigger playback blink
    Click Element    data:testid:animator-playback-mode-button
    # for some reason the following won't work so a workaround is used
    #Click Element    //*[contains(text(), "Blink")]
    Click Element At Coordinates    ${ANIMATOR_PLAYBACK_MODE_BUTTON}    0    -50
    Capture Element Screenshot    ${VIEWER_DIV}    initial_blink_${key}.png
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    data:testid:animator-slider-info    86.7514 GHz    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_blink_${key}.png
    PNG Images Should Be Different    initial_blink_${key}.png    final_blink_${key}.png
    Active Channel Should Have Its Values    M17_SWex.fits

    Remove Files    initial_forward_${key}.png    final_forward_${key}.png    initial_backward_${key}.png    final_backward_${key}.png    initial_bouncing_${key}.png    final_bouncing_${key}.png    initial_blink_${key}.png    final_blink_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Channel Navigation
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Click Element    //*[contains(text(), "Animator")]
    Repeat Keyword    5    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Page Contains Element    ${ANIMATOR_SLIDER_HANDLE}
    Element Text Should Be    ${ANIMATOR_SLIDER_HANDLE}    5
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    Frequency (LSRK): 86.7502 GHz; Velocity: 14.2200 km/s
    Element Should Contain    ${ANIMATOR_SLIDER_INFO}    LSRK\n86.7502 GHz\n14.2200 km/s
    Repeat Keyword    4    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Wait Until Page Contains Element    ${ANIMATOR_SLIDER_HANDLE}
    Element Text Should Be    ${ANIMATOR_SLIDER_HANDLE}    1
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    Frequency (LSRK): 86.7512 GHz; Velocity: 10.8440 km/s
    Element Should Contain    ${ANIMATOR_SLIDER_INFO}    LSRK\n86.7512 GHz\n10.8440 km/s
    Click Element    ${ANIMATOR_LAST_BUTTON}
    Wait Until Page Contains Element    ${ANIMATOR_SLIDER_HANDLE}
    Element Text Should Be    ${ANIMATOR_SLIDER_HANDLE}    24
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    Frequency (LSRK): 86.7455 GHz; Velocity: 30.2560 km/s
    Element Should Contain    ${ANIMATOR_SLIDER_INFO}    LSRK\n86.7455 GHz\n30.2560 km/s
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    Wait Until Page Contains Element    ${ANIMATOR_SLIDER_HANDLE}
    Element Text Should Be    ${ANIMATOR_SLIDER_HANDLE}    0
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    Frequency (LSRK): 86.7514 GHz; Velocity: 10.0000 km/s
    Element Should Contain    ${ANIMATOR_SLIDER_INFO}    LSRK\n86.7514 GHz\n10.0000 km/s    
    Click Element    ${ANIMATOR_SLIDER}
    Wait Until Page Contains Element    ${ANIMATOR_SLIDER_HANDLE}
    Element Text Should Be    ${ANIMATOR_SLIDER_HANDLE}    12
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    Frequency (LSRK): 86.7485 GHz; Velocity: 20.1280 km/s
    Element Should Contain    ${ANIMATOR_SLIDER_INFO}    LSRK\n86.7485 GHz\n20.1280 km/s
    [Teardown]    Kill carta_backend And Close Browser


Animation Playback Channel Range
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    //*[contains(text(), "Animator")]
    Repeat Keyword    3    Click Element    ${ANIMATOR_SPINBOX_DOWN}
    Drag And Drop By Offset    ${ANIMATOR_RANGE_SLIDER_HANDLE_LEFT}    50    0
    Drag And Drop By Offset    ${ANIMATOR_RANGE_SLIDER_HANDLE_RIGHT}    -100    0
    ${range_from_index}=    Get Text    ${ANIMATOR_RANGE_SLIDER_HANDLE_LEFT}
    ${range_to_index}=    Get Text    ${ANIMATOR_RANGE_SLIDER_HANDLE_RIGHT}
    ${range_from_index_int}=    Convert To Integer    ${range_from_index}
    ${range_to_index_int}=    Convert To Integer    ${range_to_index}
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Sleep    5
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_${key}.png
    PNG Images Should Be Different    initial_${key}.png    final_${key}.png
    Wait Until Page Contains Element    ${ANIMATOR_SLIDER_HANDLE}
    ${ch_index}=    Get Text    ${ANIMATOR_SLIDER_HANDLE}    
    ${result}=    Convert To Integer    ${ch_index}
    Should Be True    ${result} >= ${range_from_index_int} and ${result} <= ${range_to_index_int}
    Remove Files    initial_${key}.png    final_${key}.png 
    [Teardown]    Kill carta_backend And Close Browser


Animation Playback Channel Step
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    //*[contains(text(), "Animator")]
    Click Element    //*[contains(text(), "Frame rate")]
    Click Element    //*[contains(text(), "Step")]
    Click Element    ${ANIMATOR_SPINBOX_UP}
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Sleep    2
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_${key}.png
    PNG Images Should Be Different    initial_${key}.png    final_${key}.png
    Wait Until Page Contains Element    ${ANIMATOR_SLIDER_HANDLE}
    ${ch_index}=    Get Text    ${ANIMATOR_SLIDER_HANDLE}    
    ${result}=    Convert To Integer    ${ch_index}
    Should Be True    ${result}%2 == 0
    Remove Files    initial_${key}.png    final_${key}.png 
    [Teardown]    Kill carta_backend And Close Browser


Polarization Slider And Computed Components
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.fits
    # zoom in
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Change Raster Colormap    tab10
    # use animator and the polarization slider to switch to different components
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_Stokes_I_${key}.png
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes Q 
    Capture Element Screenshot    ${VIEWER_DIV}    check_Stokes_Q_${key}.png
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes U 
    Capture Element Screenshot    ${VIEWER_DIV}    check_Stokes_U_${key}.png
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes V 
    Capture Element Screenshot    ${VIEWER_DIV}    check_Stokes_V_${key}.png
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Ptotal 
    Capture Element Screenshot    ${VIEWER_DIV}    check_Ptotal_${key}.png
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Plinear
    Capture Element Screenshot    ${VIEWER_DIV}    check_Plinear_${key}.png
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    PFtotal 
    Capture Element Screenshot    ${VIEWER_DIV}    check_PFtotal_${key}.png
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    PFlinear 
    Capture Element Screenshot    ${VIEWER_DIV}    check_PFlinear_${key}.png
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Pangle 
    Capture Element Screenshot    ${VIEWER_DIV}    check_Pangle_${key}.png

    Set Selenium Speed    0
    # Stokes I
    PNG Two Pixels Should Have Matched RGBA    check_Stokes_I_${key}.png     390,216,394,219
    PNG Two Pixels Should Have Matched RGBA    check_Stokes_I_${key}.png     390,192,391,245
    PNG Two Pixels Should Not Have Matched RGBA    check_Stokes_I_${key}.png     390,216,390,192
    # Stokes Q
    PNG Two Pixels Should Have Matched RGBA    check_Stokes_Q_${key}.png     390,218,313,205
    PNG Two Pixels Should Have Matched RGBA    check_Stokes_Q_${key}.png     370,174,350,256
    PNG Two Pixels Should Not Have Matched RGBA    check_Stokes_Q_${key}.png     390,218,370,174   
    # Stokes U
    PNG Two Pixels Should Have Matched RGBA    check_Stokes_U_${key}.png     383,219,393,214
    PNG Two Pixels Should Have Matched RGBA    check_Stokes_U_${key}.png     381,187,364,210
    PNG Two Pixels Should Not Have Matched RGBA    check_Stokes_U_${key}.png     383,219,381,187      
    # Stokes V
    PNG Two Pixels Should Have Matched RGBA    check_Stokes_V_${key}.png     373,208,351,158
    PNG Two Pixels Should Have Matched RGBA    check_Stokes_V_${key}.png     362,194,351,236
    PNG Two Pixels Should Not Have Matched RGBA    check_Stokes_V_${key}.png     373,208,362,194          
    # Ptotal
    PNG Two Pixels Should Have Matched RGBA    check_Ptotal_${key}.png    383,210,393,219
    PNG Two Pixels Should Have Matched RGBA    check_Ptotal_${key}.png    389,175,448,266
    PNG Two Pixels Should Not Have Matched RGBA    check_Ptotal_${key}.png    383,210,389,175
    # Plinear
    PNG Two Pixels Should Have Matched RGBA    check_Plinear_${key}.png    394,213,394,222
    PNG Two Pixels Should Have Matched RGBA    check_Plinear_${key}.png    379,173,415,224
    PNG Two Pixels Should Not Have Matched RGBA    check_Plinear_${key}.png    394,213,379,173          
    # PFtotal (skipped for now)
    # PFlinar (skipped for now)
    # Pangle
    PNG Two Pixels Should Have Matched RGBA    check_Pangle_${key}.png    384,220,397,211
    PNG Two Pixels Should Have Matched RGBA    check_Pangle_${key}.png    374,172,515,248
    PNG Two Pixels Should Not Have Matched RGBA    check_Pangle_${key}.png    384,220,374,172    

    Remove Files    check_Stokes_I_${key}.png    check_Stokes_Q_${key}.png    check_Stokes_U_${key}.png    check_Stokes_V_${key}.png    check_Ptotal_${key}.png    check_Plinear_${key}.png    check_PFtotal_${key}.png    check_PFlinear_${key}.png    check_Pangle_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Animation Playback With Image Set
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Click Element    ${FILE_BROWSER_FILTER_MODE_BUTTON}
    Click Element    //*[normalize-space(text())='Fuzzy search']
    Input Text    ${FILE_FILTER}    m16_f
    Wait Until Element Contains    ${FILE_LIST}   m16_f0090w.fits
    Click Element    //*[contains(text(), "m16_f0090w.fits")]
    Wait Until Element Contains    ${FILE_INFO_TEXT}    Name
    Wait Until Element Is Enabled    ${LOAD_BUTTON}    timeout=2
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    Click Element    //*[contains(text(), "m16_f0187n.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "m16_f0200w.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "m16_f0335m.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "m16_f0444w.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "m16_f0770w.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "m16_f1130w.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "m16_f1500w.fits")]    modifier=COMMAND
    ELSE
    Click Element    //*[contains(text(), "m16_f0187n.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "m16_f0200w.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "m16_f0335m.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "m16_f0444w.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "m16_f0770w.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "m16_f1130w.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "m16_f1500w.fits")]    modifier=CTRL
    END
    # click the "load as hypercube" button
    Click Element    //a[contains(., "Load selected")]
    Click Element    //*[contains(text(), "Animator")]
    # reduce target fps from 5 to 2
    Repeat Keyword    3    Click Element    ${ANIMATOR_SPINBOX_DOWN}
    # set step from 1 to 2
    Click Element    //*[contains(text(), "Frame rate")]
    Click Element    //*[contains(text(), "Step")]
    Click Element    ${ANIMATOR_SPINBOX_UP}
    
    # switch to single-panel mode
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:zoom-to-fit-button
    Sleep    0.1

    # trigger playback forward
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_forward_${key}.png
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div/div[2]    m16_f1500w.fits    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_forward_${key}.png
    PNG Images Should Be Different    initial_forward_${key}.png    final_forward_${key}.png
    Active Image Should Have Its Values

    # trigger playback backward
    Click Element    data:testid:animator-playback-mode-button
    Click Element    //*[contains(text(), "Play backwards")]
    Capture Element Screenshot    ${VIEWER_DIV}    initial_backward_${key}.png
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div/div[2]    m16_f0187n.fits    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_backward_${key}.png
    PNG Images Should Be Different    initial_backward_${key}.png    final_backward_${key}.png
    Active Image Should Have Its Values

    # trigger playback bouncing
    Click Element    data:testid:animator-playback-mode-button
    Click Element    //*[contains(text(), "Bouncing")]
    Capture Element Screenshot    ${VIEWER_DIV}    initial_bouncing_${key}.png
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div/div[2]    m16_f0770w.fits    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_bouncing_${key}.png
    PNG Images Should Be Different    initial_bouncing_${key}.png    final_bouncing_${key}.png
    Active Image Should Have Its Values

    # trigger playback blink
    Click Element    data:testid:animator-playback-mode-button
    # for some reason the following won't work so a workaround is used
    #Click Element    //*[contains(text(), "Blink")]
    Click Element At Coordinates    ${ANIMATOR_PLAYBACK_MODE_BUTTON}    0    -50
    Capture Element Screenshot    ${VIEWER_DIV}    initial_blink_${key}.png
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div/div[2]    m16_f0090w.fits    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_blink_${key}.png
    PNG Images Should Be Different    initial_blink_${key}.png    final_blink_${key}.png
    Active Image Should Have Its Values

    Remove Files    initial_forward_${key}.png    final_forward_${key}.png    initial_backward_${key}.png    final_backward_${key}.png    initial_bouncing_${key}.png    final_bouncing_${key}.png    initial_blink_${key}.png    final_blink_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Animation Playback With Polarization Set
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.fits
    
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}    

    # reduce target fps from 5 to 2
    Repeat Keyword    3    Click Element    ${ANIMATOR_SPINBOX_DOWN}
    # set step from 1 to 2
    Click Element    //*[contains(text(), "Frame rate")]
    Click Element    //*[contains(text(), "Step")]
    Click Element    ${ANIMATOR_SPINBOX_UP}

    # switch to single-panel mode
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:zoom-to-fit-button
    Sleep    0.1

    # trigger playback forward
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_forward_${key}.png
    Set Selenium Speed    0    
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[3]/div[1]/div/span    PFtotal    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_forward_${key}.png
    PNG Images Should Be Different    initial_forward_${key}.png    final_forward_${key}.png
    Active Polarization Should Have Its Values    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.fits

    # trigger playback backward
    Click Element    data:testid:animator-playback-mode-button
    Click Element    //*[contains(text(), "Play backwards")]
    Capture Element Screenshot    ${VIEWER_DIV}    initial_backward_${key}.png
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[3]/div[1]/div/span    Stokes U    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_backward_${key}.png
    PNG Images Should Be Different    initial_backward_${key}.png    final_backward_${key}.png
    Active Polarization Should Have Its Values    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.fits

    # tigger playback bouncing
    Click Element    data:testid:animator-playback-mode-button
    Click Element    //*[contains(text(), "Bouncing")]
    Capture Element Screenshot    ${VIEWER_DIV}    initial_bouncing_${key}.png
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[3]/div[1]/div/span    Ptotal    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_bouncing_${key}.png
    PNG Images Should Be Different    initial_bouncing_${key}.png    final_bouncing_${key}.png    
    Active Polarization Should Have Its Values    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.fits

    # trigger playback blink
    Click Element    data:testid:animator-playback-mode-button
    # for some reason the following won't work so a workaround is used
    #Click Element    //*[contains(text(), "Blink")]
    Click Element At Coordinates    ${ANIMATOR_PLAYBACK_MODE_BUTTON}    0    -50
    Capture Element Screenshot    ${VIEWER_DIV}    initial_blink_${key}.png
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[3]/div[1]/div/span    Pangle    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_blink_${key}.png
    PNG Images Should Be Different    initial_blink_${key}.png    final_blink_${key}.png    
    Active Polarization Should Have Its Values    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.fits

    Remove Files    initial_forward_${key}.png    final_forward_${key}.png    initial_backward_${key}.png    final_backward_${key}.png    initial_bouncing_${key}.png    final_bouncing_${key}.png    initial_blink_${key}.png    final_blink_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Animation Playback With Time Series
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Input Text    ${FILE_FILTER}    variable
    Wait Until Element Contains    ${FILE_LIST}   variable_source_03.fits
    Sleep    0.5
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    Click Element    //*[normalize-space(text())='variable_source_03.fits']    
    Click Element    //*[contains(text(), "variable_source_07.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "variable_source_01.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "variable_source_02.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "variable_source_05.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "variable_source_06.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "variable_source_09.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "variable_source_04.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "variable_source_10.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "variable_source_08.fits")]    modifier=COMMAND
    ELSE
    Click Element    //*[normalize-space(text())='variable_source_03.fits']    
    Click Element    //*[contains(text(), "variable_source_07.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "variable_source_01.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "variable_source_02.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "variable_source_05.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "variable_source_06.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "variable_source_09.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "variable_source_04.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "variable_source_10.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "variable_source_08.fits")]    modifier=CTRL
    END
    Sleep    0.5
    Click Element    //a[contains(., "Load as time series")]
    Wait Until Page Contains Element    //*[normalize-space(text())='Time series']

    # reduce target fps from 5 to 2
    Repeat Keyword    3    Click Element    ${ANIMATOR_SPINBOX_DOWN}
    # set step from 1 to 2
    Click Element    //*[contains(text(), "Frame rate")]
    Click Element    //*[contains(text(), "Step")]
    Click Element    ${ANIMATOR_SPINBOX_UP}
    
    # switch to single-panel mode
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:zoom-to-fit-button
    Sleep    0.1

    # trigger playback forward
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_forward_${key}.png
    Set Selenium Speed    0    
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[1]/div[2]    variable_source_07.fits    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_forward_${key}.png
    PNG Images Should Be Different    initial_forward_${key}.png    final_forward_${key}.png
    Active Image Should Have Its Values

    # trigger playback backward
    Click Element    data:testid:animator-playback-mode-button
    Click Element    //*[contains(text(), "Play backwards")]
    Capture Element Screenshot    ${VIEWER_DIV}    initial_backward_${key}.png
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[1]/div[2]    variable_source_03.fits    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_backward_${key}.png
    PNG Images Should Be Different    initial_backward_${key}.png    final_backward_${key}.png
    Active Image Should Have Its Values

    # tigger playback bouncing
    Click Element    data:testid:animator-playback-mode-button
    Click Element    //*[contains(text(), "Bouncing")]
    Capture Element Screenshot    ${VIEWER_DIV}    initial_bouncing_${key}.png
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[1]/div[2]    variable_source_05.fits    timeout=10
    Sleep    0.1
    Wait Until Element Contains    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[1]/div[2]    variable_source_05.fits    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_bouncing_${key}.png
    PNG Images Should Be Different    initial_bouncing_${key}.png    final_bouncing_${key}.png
    Active Image Should Have Its Values


    # trigger playback blink
    Click Element    data:testid:animator-playback-mode-button
    # for some reason the following won't work so a workaround is used
    #Click Element    //*[contains(text(), "Blink")]
    Click Element At Coordinates    ${ANIMATOR_PLAYBACK_MODE_BUTTON}    0    -50
    Capture Element Screenshot    ${VIEWER_DIV}    initial_blink_${key}.png
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[1]/div[2]    variable_source_10.fits    timeout=10
    Sleep    2
    Wait Until Element Contains    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[1]/div[2]    variable_source_10.fits    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Capture Element Screenshot    ${VIEWER_DIV}    final_blink_${key}.png
    PNG Images Should Be Different    initial_blink_${key}.png    final_blink_${key}.png
    Active Image Should Have Its Values

    Remove Files    initial_forward_${key}.png    final_forward_${key}.png    initial_backward_${key}.png    final_backward_${key}.png    initial_bouncing_${key}.png    final_bouncing_${key}.png    initial_blink_${key}.png    final_blink_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Navigation Wraparound
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Click Element    //*[contains(text(), "Animator")]
    # channel: previous of the first channel is the last one, and next of the last channel is the first one
    Wait Until Element Contains    ${ANIMATOR_SLIDER_INFO}    86.7514 GHz    timeout=10
    Element Text Should Be    ${ANIMATOR_SLIDER_HANDLE}    0
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Frequency (LSRK): 86.7455 GHz; Velocity: 30.2560 km/s    timeout=10
    Element Text Should Be    ${ANIMATOR_SLIDER_HANDLE}    24
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Frequency (LSRK): 86.7514 GHz; Velocity: 10.0000 km/s    timeout=10
    Element Text Should Be    ${ANIMATOR_SLIDER_HANDLE}    0

    # polarization: the computed components are part of the cycle, so Pangle is the last one
    Load Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes I    timeout=10
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Pangle    timeout=10
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes I    timeout=10
    # the channel is not affected by the polarization navigation
    Element Text Should Be    ${ANIMATOR_SLIDER_HANDLE}    0
    [Teardown]    Kill carta_backend And Close Browser


Playback Range Boundaries In All Modes
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Click Element    //*[contains(text(), "Animator")]
    # reduce target fps from 5 to 2
    Repeat Keyword    3    Click Element    ${ANIMATOR_SPINBOX_DOWN}
    # set the playback range to channels 10 to 13
    Move Slider Handle By Keyboard    ${ANIMATOR_RANGE_SLIDER_HANDLE_LEFT}    ARROW_RIGHT    10
    Move Slider Handle By Keyboard    ${ANIMATOR_RANGE_SLIDER_HANDLE_RIGHT}    ARROW_LEFT    11
    Element Text Should Be    ${ANIMATOR_RANGE_SLIDER_HANDLE_LEFT}    10
    Element Text Should Be    ${ANIMATOR_RANGE_SLIDER_HANDLE_RIGHT}    13

    # each playback starts from channel 0, which is outside the range
    Playback From First Channel Should Show Channels    10    11    12    13    10    11

    Click Element    ${ANIMATOR_PLAYBACK_MODE_BUTTON}
    Click Element    //*[contains(text(), "Play backwards")]
    Playback From First Channel Should Show Channels    13    12    11    10    13    12

    Click Element    ${ANIMATOR_PLAYBACK_MODE_BUTTON}
    Click Element    //*[contains(text(), "Bouncing")]
    Playback From First Channel Should Show Channels    10    11    12    13    12    11    10    11

    Click Element    ${ANIMATOR_PLAYBACK_MODE_BUTTON}
    Click Element At Coordinates    ${ANIMATOR_PLAYBACK_MODE_BUTTON}    0    -50
    Playback From First Channel Should Show Channels    10    13    10    13    10
    [Teardown]    Kill carta_backend And Close Browser


Controls Locked During Playback
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # two images, with the IQUV cube active, make the image, channel and polarization sliders available
    Load Initial Image    M17_SWex.fits
    Append Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits
    Click Element    //*[contains(text(), "Animator")]
    Animator Controls Should Be Unlocked

    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Page Contains Element    ${ANIMATOR_STOP_ICON}    timeout=10
    Animator Controls Should Be Locked
    # still playing after checking the controls
    Page Should Contain Element    ${ANIMATOR_STOP_ICON}

    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Page Contains Element    ${ANIMATOR_PLAY_ICON}    timeout=10
    Animator Controls Should Be Unlocked
    [Teardown]    Kill carta_backend And Close Browser


Animator Settings Restored From Workspace
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits
    Click Element    //*[contains(text(), "Animator")]
    # non-default settings: fps 3, step 4, bouncing, polarization slider, channel range 2 to 10 (out of 0 to 13)
    Repeat Keyword    2    Click Element    ${ANIMATOR_SPINBOX_DOWN}
    Select From List By Label    ${ANIMATOR_NUMERIC_TYPE_DROPDOWN}    Step
    Repeat Keyword    3    Click Element    ${ANIMATOR_SPINBOX_UP}
    Click Element    ${ANIMATOR_PLAYBACK_MODE_BUTTON}
    Click Element    //*[contains(text(), "Bouncing")]
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Move Slider Handle By Keyboard    ${ANIMATOR_RANGE_SLIDER_HANDLE_LEFT}    ARROW_RIGHT    2
    Move Slider Handle By Keyboard    ${ANIMATOR_RANGE_SLIDER_HANDLE_RIGHT}    ARROW_LEFT    3
    Animator Settings Should Be    fps=3    step=4    mode_icon=swap-horizontal    slider=Polarization    range_from=2    range_to=10

    # save the workspace with a unique name
    ${key}=    Generate Random String    8
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Save Workspace']
    Input Text    //input[@placeholder="Enter workspace name"]    tmp_${key}
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Save']
    Dismiss Toast    Workspace saved

    # reload CARTA, so that the animator is back to its defaults
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Load Initial Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits
    Click Element    //*[contains(text(), "Animator")]
    Animator Settings Should Be    fps=5    step=1    mode_icon=arrow-right    slider=Channel    range_from=0    range_to=13

    Load Workspace    ${key}
    Click Element    //*[contains(text(), "Animator")]
    # the saved setting beside the playback buttons is the step
    List Selection Should Be    ${ANIMATOR_NUMERIC_TYPE_DROPDOWN}    Step
    Animator Settings Should Be    fps=3    step=4    mode_icon=swap-horizontal    slider=Polarization    range_from=2    range_to=10
    [Teardown]    Run Keywords    Kill carta_backend And Close Browser    AND    Remove Saved Workspace    ${key}


Playback With Spectrally Matched Cubes
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # the frequency axes of the two cubes run in opposite directions with different channel widths
    Load Initial Image    HD163296_CO_2_1_subimage.fits
    Append Image    HD163296_C18O_2-1_subimage.fits
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Click Element    //*[contains(text(), "Spectral (VRAD) and spatial")]
    Click Element    //*[contains(text(), "Animator")]
    # activate the CO cube and go to its middle channel, where the two cubes overlap in velocity
    Click Element    ${ANIMATOR_IMAGE_RADIO_BUTTON}
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    Click Element    ${ANIMATOR_SLIDER}
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Mouse Out    ${VIEWER_DIV}
    Sleep    1
    ${start}=    Get Text    ${ANIMATOR_SLIDER_HANDLE}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_00_CANVAS}    co_initial_${key}.png
    Capture Element Screenshot    ${VIEWER_10_CANVAS}    c18o_initial_${key}.png

    ${channels}=    Play And Record Channels    8
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Sleep    1
    Capture Element Screenshot    ${VIEWER_00_CANVAS}    co_final_${key}.png
    Capture Element Screenshot    ${VIEWER_10_CANVAS}    c18o_final_${key}.png
    # both cubes have been updated
    PNG Images Should Be Different    co_initial_${key}.png    co_final_${key}.png
    PNG Images Should Be Different    c18o_initial_${key}.png    c18o_final_${key}.png

    # the C18O cube stops at the channel closest in velocity: half of its channel width is 0.17 km/s
    ${co_velocity}=    Get Active Channel Velocity
    ${co_channel}=    Get Text    ${ANIMATOR_SLIDER_HANDLE}
    Should Be True    int($co_channel) >= int($start) + 5
    Click Element    ${ANIMATOR_IMAGE_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    css:.animator-sliders    HD163296_C18O_2-1_subimage.fits    timeout=10
    ${c18o_velocity}=    Get Active Channel Velocity
    Should Be True    abs(${co_velocity} - ${c18o_velocity}) <= 0.17
    Remove Files    co_initial_${key}.png    c18o_initial_${key}.png    co_final_${key}.png    c18o_final_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Appending Image Stops Playback
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Click Element    //*[contains(text(), "Animator")]
    # reduce target fps from 5 to 2
    Repeat Keyword    3    Click Element    ${ANIMATOR_SPINBOX_DOWN}
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    ${ANIMATOR_SLIDER_HANDLE}    2    timeout=10
    Page Should Contain Element    ${ANIMATOR_STOP_ICON}

    Append Image    dice_one.fits
    Wait Until Page Contains Element    ${ANIMATOR_PLAY_ICON}    timeout=10
    # the appended image is loaded and active
    Wait Until Element Contains    css:.animator-sliders    dice_one.fits    timeout=10

    # the channel of the first cube stays the same
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Wait Until Element Contains    css:.animator-sliders    M17_SWex.fits    timeout=10
    ${channel}=    Get Text    ${ANIMATOR_SLIDER_HANDLE}
    ${info}=    Get Text    ${ANIMATOR_SLIDER_INFO}
    Sleep    2
    Element Text Should Be    ${ANIMATOR_SLIDER_HANDLE}    ${channel}
    Element Text Should Be    ${ANIMATOR_SLIDER_INFO}    ${info}
    Page Should Contain Element    ${ANIMATOR_PLAY_ICON}
    [Teardown]    Kill carta_backend And Close Browser


Navigation Buttons Disabled During Playback
    [Documentation]    Fails because of a known frontend issue: the First, Prev, Next and Last buttons should be disabled
    ...                during playback, but the frontend keeps them enabled (AnimatorComponent.tsx).
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Click Element    //*[contains(text(), "Animator")]
    Navigation Buttons Should Be Enabled

    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Page Contains Element    ${ANIMATOR_STOP_ICON}    timeout=10
    Element Should Be Disabled    ${ANIMATOR_FIRST_BUTTON}
    Element Should Be Disabled    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Be Disabled    ${ANIMATOR_NEXT_BUTTON}
    Element Should Be Disabled    ${ANIMATOR_LAST_BUTTON}
    # still playing after checking the buttons
    Page Should Contain Element    ${ANIMATOR_STOP_ICON}

    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Page Contains Element    ${ANIMATOR_PLAY_ICON}    timeout=10
    Navigation Buttons Should Be Enabled
    [Teardown]    Kill carta_backend And Close Browser


Default Slider Selection By Image Type
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # a cube
    Load Initial Image    M17_SWex.fits
    Click Element    //*[contains(text(), "Animator")]
    Available Sliders Should Be    Channel
    Selected Slider Should Be    Channel
    # an image with several polarizations and a single channel
    Load Image    HL_tau_Stokes_hypercube_IQU.pbcor.fits
    Available Sliders Should Be    Polarization
    Selected Slider Should Be    Polarization
    # a 2D image next to it
    Append Image    dice_one.fits
    Available Sliders Should Be    Image
    Selected Slider Should Be    Image
    # the polarization slider is available again with the first image, but the selection stays
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Wait Until Element Contains    ${ANIMATOR_IMAGE_SLIDER_INFO}    HL_tau_Stokes_hypercube_IQU.pbcor.fits    timeout=10
    Available Sliders Should Be    Image    Polarization
    Selected Slider Should Be    Image
    [Teardown]    Kill carta_backend And Close Browser


Controls Disabled For Single 2D Image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    dice_one.fits
    Click Element    //*[contains(text(), "Animator")]
    Wait Until Element Is Visible    ${ANIMATOR_PLAY_STOP_BUTTON}
    Available Sliders Should Be
    Element Should Be Disabled    ${ANIMATOR_FIRST_BUTTON}
    Element Should Be Disabled    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Be Disabled    ${ANIMATOR_NEXT_BUTTON}
    Element Should Be Disabled    ${ANIMATOR_LAST_BUTTON}
    Playback Controls Should Be Disabled
    [Teardown]    Kill carta_backend And Close Browser


Image Navigation And Slider
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Append Image    HD163296_CO_2_1.mom0.fits
    Append Image    dice_one.fits
    Click Element    //*[contains(text(), "Animator")]
    Selected Slider Should Be    Image
    # the last appended image is active
    Active Image Should Be    2    dice_one.fits
    # wrap around at both ends
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Active Image Should Be    0    M17_SWex.fits
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Active Image Should Be    2    dice_one.fits
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Active Image Should Be    1    HD163296_CO_2_1.mom0.fits
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    Active Image Should Be    0    M17_SWex.fits
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Active Image Should Be    1    HD163296_CO_2_1.mom0.fits
    Click Element    ${ANIMATOR_LAST_BUTTON}
    Active Image Should Be    2    dice_one.fits
    # slider
    Move Slider Handle By Keyboard    ${ANIMATOR_IMAGE_SLIDER_HANDLE}    ARROW_LEFT    2
    Active Image Should Be    0    M17_SWex.fits
    # the middle of the slider is the second image
    Click Element    ${ANIMATOR_IMAGE_SLIDER}
    Active Image Should Be    1    HD163296_CO_2_1.mom0.fits
    [Teardown]    Kill carta_backend And Close Browser


Time Series Navigation Order
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # the order of loading is not the order of observation, which is 04, 08, 09, 10
    Load Initial Image    variable_source_09.fits
    Append Image    variable_source_04.fits
    Append Image    variable_source_10.fits
    Append Image    variable_source_08.fits
    # the button of the active image forms the time series with all images
    Click Element    data:testid:image-list-3-matching-t
    Click Element    //*[contains(text(), "Animator")]
    Available Sliders Should Be    Image    Time series
    Click Element    ${ANIMATOR_TIME_SERIES_RADIO_BUTTON}
    Selected Slider Should Be    Time series
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    Active Image Should Be    1    variable_source_04.fits
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Active Image Should Be    3    variable_source_08.fits
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Active Image Should Be    0    variable_source_09.fits
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Active Image Should Be    2    variable_source_10.fits
    # wrap around at both ends
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Active Image Should Be    1    variable_source_04.fits
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Active Image Should Be    2    variable_source_10.fits
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Active Image Should Be    0    variable_source_09.fits
    Click Element    ${ANIMATOR_LAST_BUTTON}
    Active Image Should Be    2    variable_source_10.fits
    [Teardown]    Kill carta_backend And Close Browser


Time Series Slider Fallback
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    variable_source_09.fits
    Append Image    variable_source_04.fits
    Append Image    variable_source_10.fits
    Click Element    data:testid:image-list-2-matching-t
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_TIME_SERIES_RADIO_BUTTON}
    Selected Slider Should Be    Time series
    # two members left: still a time series
    Click Element    //*[contains(text(), "Image List")]
    Click Element    data:testid:image-list-0-matching-t
    Click Element    //*[contains(text(), "Animator")]
    Available Sliders Should Be    Image    Time series
    Selected Slider Should Be    Time series
    # one member left: no time series anymore, so the image slider is selected
    Click Element    //*[contains(text(), "Image List")]
    Click Element    data:testid:image-list-1-matching-t
    Click Element    //*[contains(text(), "Animator")]
    Available Sliders Should Be    Image
    Selected Slider Should Be    Image
    Element Should Be Enabled    ${ANIMATOR_PLAY_STOP_BUTTON}
    [Teardown]    Kill carta_backend And Close Browser


Keyboard Navigation
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Append Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits
    Click Element    //*[contains(text(), "Animator")]
    Image Channel Polarization Should Be    1    0    Stokes I
    # channel
    Repeat Keyword    3    Press Keys    None    ALT+ARROW_UP
    Image Channel Polarization Should Be    1    3    Stokes I
    Press Keys    None    ALT+ARROW_DOWN
    Image Channel Polarization Should Be    1    2    Stokes I
    # polarization
    Repeat Keyword    2    Press Keys    None    ALT+SHIFT+ARROW_UP
    Image Channel Polarization Should Be    1    2    Stokes U
    Press Keys    None    ALT+SHIFT+ARROW_DOWN
    Image Channel Polarization Should Be    1    2    Stokes Q
    # image
    Press Keys    None    ALT+[
    Active Image Should Be    0    M17_SWex.fits
    Element Text Should Be    ${ANIMATOR_SLIDER_HANDLE}    0
    Press Keys    None    ALT+]
    Image Channel Polarization Should Be    1    2    Stokes Q

    # with a selected region, the channel shortcut moves the region instead
    Click Element    data:testid:rectangle-region-shortcut-button
    Drag And Drop By Offset    ${VIEWER_10_CANVAS}    40    40
    Click Element    //*[contains(text(), "Region List")]
    ${center}=    Get Text    ${REGION_LIST_REGION_CENTER}
    Should Not Be Empty    ${center}
    Press Keys    None    ALT+ARROW_UP
    Wait Until Keyword Succeeds    5s    0.2s    Element Text Should Not Be    ${REGION_LIST_REGION_CENTER}    ${center}
    Click Element    //*[contains(text(), "Animator")]
    Image Channel Polarization Should Be    1    2    Stokes Q
    [Teardown]    Kill carta_backend And Close Browser


Frame Rate And Step Limits
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Click Element    //*[contains(text(), "Animator")]
    Applied Numeric Setting Should Be    Frame rate    5
    Applied Numeric Setting Should Be    Step    1
    # keep the two settings different: when they are equal, the frontend does not refresh the input
    # after switching between them, so a rejected value stays on display
    Set Numeric Setting    Step    20
    # frame rate: 1 to 15
    Set Numeric Setting    Frame rate    14
    Repeat Keyword    3    Click Element    ${ANIMATOR_SPINBOX_UP}
    Applied Numeric Setting Should Be    Frame rate    15
    Set Numeric Setting    Frame rate    2
    Repeat Keyword    3    Click Element    ${ANIMATOR_SPINBOX_DOWN}
    Applied Numeric Setting Should Be    Frame rate    1
    Set Numeric Setting    Frame rate    0
    Applied Numeric Setting Should Be    Frame rate    1
    Set Numeric Setting    Frame rate    16
    Applied Numeric Setting Should Be Within    Frame rate    1    15
    # step: 1 to 50
    Applied Numeric Setting Should Be    Step    20
    Set Numeric Setting    Frame rate    7
    Set Numeric Setting    Step    49
    Repeat Keyword    3    Click Element    ${ANIMATOR_SPINBOX_UP}
    Applied Numeric Setting Should Be    Step    50
    Set Numeric Setting    Step    2
    Repeat Keyword    3    Click Element    ${ANIMATOR_SPINBOX_DOWN}
    Applied Numeric Setting Should Be    Step    1
    Set Numeric Setting    Step    0
    Applied Numeric Setting Should Be    Step    1
    Set Numeric Setting    Step    51
    Applied Numeric Setting Should Be Within    Step    1    50
    # the two settings are independent of each other
    Set Numeric Setting    Step    30
    Applied Numeric Setting Should Be    Frame rate    7
    Applied Numeric Setting Should Be    Step    30
    [Teardown]    Kill carta_backend And Close Browser


Narrow Widget Layout
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Click Element    //*[contains(text(), "Animator")]
    # the width of the widget follows the window: wide enough for the button labels
    Set Window Size    2000    ${WINDOW_SIZE_Y}
    Wait Until Element Contains    ${ANIMATOR_FIRST_BUTTON}    First    timeout=10
    Element Text Should Be    ${ANIMATOR_PLAY_STOP_BUTTON}    Play
    Page Should Contain Element    ${ANIMATOR_SLIDER}
    # icons only, still with sliders
    Set Window Size    1280    ${WINDOW_SIZE_Y}
    Wait Until Element Does Not Contain    ${ANIMATOR_FIRST_BUTTON}    First    timeout=10
    Element Text Should Be    ${ANIMATOR_PLAY_STOP_BUTTON}    ${EMPTY}
    Page Should Contain Element    ${ANIMATOR_SLIDER}
    Page Should Not Contain Element    ${ANIMATOR_CHANNEL_INPUT}
    # number inputs instead of sliders
    Set Window Size    900    ${WINDOW_SIZE_Y}
    Wait Until Page Contains Element    ${ANIMATOR_CHANNEL_INPUT}    timeout=10
    Page Should Not Contain Element    ${ANIMATOR_SLIDER}
    Clear Input Field    ${ANIMATOR_CHANNEL_INPUT}
    Press Keys    None    12
    # the channel has changed
    Set Window Size    1280    ${WINDOW_SIZE_Y}
    Wait Until Element Contains    ${ANIMATOR_SLIDER_INFO}    20.1280 km/s    timeout=10
    Element Text Should Be    ${ANIMATOR_SLIDER_HANDLE}    12
    [Teardown]    Kill carta_backend And Close Browser


Playback Disabled In Channel Map View
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Click Element    //*[contains(text(), "Animator")]
    Playback Controls Should Be Enabled
    Click Element    data:testid:image-view-header-channel-map-button
    Playback Controls Should Be Disabled
    # the channel navigation still works
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${ANIMATOR_SLIDER_INFO}    10.8440 km/s    timeout=10
    Element Text Should Be    ${ANIMATOR_SLIDER_HANDLE}    1
    Click Element    ${ANIMATOR_LAST_BUTTON}
    Wait Until Element Contains    ${ANIMATOR_SLIDER_INFO}    30.2560 km/s    timeout=10
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    Wait Until Element Contains    ${ANIMATOR_SLIDER_INFO}    10.0000 km/s    timeout=10
    # turn the channel map view off: the playback works again
    Click Element    data:testid:image-view-header-channel-map-button
    Playback Controls Should Be Enabled
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    ${channels}=    Play And Record Channels    3
    ${shown}=    Get Slice From List    ${channels}    0    4
    ${expected}=    Create List    0    1    2    3
    Lists Should Be Equal    ${shown}    ${expected}
    [Teardown]    Kill carta_backend And Close Browser


*** Variables ***
# the text of the button is hidden when the widget is narrow, so check its icon instead
${ANIMATOR_PLAY_ICON}    css:[data-testid="animator-play-stop-button"] [data-icon="play"]
${ANIMATOR_STOP_ICON}    css:[data-testid="animator-play-stop-button"] [data-icon="stop"]
${ANIMATOR_NUMERIC_TYPE_DROPDOWN}    css:.playback-numeric-control select
${ANIMATOR_NUMERIC_INPUT}    css:.playback-numeric-control input
# the image slider is always the first one
${ANIMATOR_IMAGE_SLIDER}    css:.animator-sliders .animator-slider:first-child [class*="-slider-track"]
${ANIMATOR_IMAGE_SLIDER_HANDLE}    css:.animator-sliders .animator-slider:first-child [class*="-slider-handle"]
${ANIMATOR_IMAGE_SLIDER_INFO}    css:.animator-sliders .animator-slider:first-child .slider-info
${ANIMATOR_TIME_SERIES_RADIO_BUTTON}    //*[@data-testid="animator-time-series-slider"]//*[contains(text(), "Time series")]
${ANIMATOR_CHANNEL_INPUT}    css:[data-testid="animator-slider"] input[type="text"]
${REGION_LIST_REGION_CENTER}    css:[data-testid="region-list-table-row-2"] .cell:nth-child(7)
${SAVE_WORKSPACE_MENU_ITEM}    //a[.//*[normalize-space(text())="Save Workspace"]]


*** Keywords ***
Move Slider Handle By Keyboard
    [Documentation]    Move a slider handle by single steps, which is exact unlike dragging it by pixels.
    [Arguments]    ${handle}    ${arrow_key}    ${steps}
    ${element}=    Get WebElement    ${handle}
    Execute Javascript    arguments[0].focus();    ARGUMENTS    ${element}
    Repeat Keyword    ${steps}    Press Keys    None    ${arrow_key}


Play And Record Channels
    [Documentation]    Play until the channel has changed the given number of times, then stop.
    ...                Returns every channel shown by the slider in order, starting with the one before the playback.
    [Arguments]    ${number_of_changes}
    Execute Javascript
    ...    const label = () => document.querySelector('[data-testid="animator-slider"] div span').textContent;
    ...    window.recordedChannels = [label()];
    ...    window.channelRecorder = setInterval(() => {
    ...    const channels = window.recordedChannels;
    ...    if (channels[channels.length - 1] !== label()) { channels.push(label()); }
    ...    }, 20);
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait For Condition    return window.recordedChannels.length > ${number_of_changes}    timeout=30
    ${channels}=    Execute Javascript    clearInterval(window.channelRecorder); return window.recordedChannels;
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Page Contains Element    ${ANIMATOR_PLAY_ICON}    timeout=10
    RETURN    ${channels}


Playback From First Channel Should Show Channels
    [Documentation]    Go to channel 0, play, and compare the channels shown with the expected ones in order.
    [Arguments]    @{expected_channels}
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    Wait Until Element Contains    ${ANIMATOR_SLIDER_INFO}    86.7514 GHz    timeout=10
    ${number_of_channels}=    Get Length    ${expected_channels}
    ${channels}=    Play And Record Channels    ${number_of_channels}
    ${expected}=    Create List    0    @{expected_channels}
    ${shown}=    Get Slice From List    ${channels}    0    ${number_of_channels + 1}
    Lists Should Be Equal    ${shown}    ${expected}


Animator Controls Should Be Locked
    Page Should Contain Element    css:.animator-sliders input[type="radio"]:disabled    limit=3
    Page Should Not Contain Element    css:.animator-sliders input[type="radio"]:enabled
    # image, channel, channel range and polarization sliders
    Page Should Contain Element    css:.animator-sliders [class*="-slider"][class*="-disabled"]    limit=4
    Element Should Be Disabled    ${ANIMATOR_NUMERIC_TYPE_DROPDOWN}
    Element Should Be Disabled    ${ANIMATOR_NUMERIC_INPUT}
    ${class}=    Get Element Attribute    ${ANIMATOR_PLAYBACK_MODE_BUTTON}    class
    Should Contain    ${class}    -disabled
    ${class}=    Get Save Workspace Menu Item Class
    Should Contain    ${class}    -disabled


Animator Controls Should Be Unlocked
    Page Should Contain Element    css:.animator-sliders input[type="radio"]:enabled    limit=3
    Page Should Not Contain Element    css:.animator-sliders input[type="radio"]:disabled
    Page Should Not Contain Element    css:.animator-sliders [class*="-slider"][class*="-disabled"]
    Element Should Be Enabled    ${ANIMATOR_NUMERIC_TYPE_DROPDOWN}
    Element Should Be Enabled    ${ANIMATOR_NUMERIC_INPUT}
    ${class}=    Get Element Attribute    ${ANIMATOR_PLAYBACK_MODE_BUTTON}    class
    Should Not Contain    ${class}    -disabled
    ${class}=    Get Save Workspace Menu Item Class
    Should Not Contain    ${class}    -disabled


Get Save Workspace Menu Item Class
    Click Element    //*[normalize-space(text())='File']
    Wait Until Page Contains Element    ${SAVE_WORKSPACE_MENU_ITEM}
    ${class}=    Get Element Attribute    ${SAVE_WORKSPACE_MENU_ITEM}    class
    # close the menu
    Click Element    //*[normalize-space(text())='File']
    Wait Until Page Does Not Contain Element    ${SAVE_WORKSPACE_MENU_ITEM}
    RETURN    ${class}


Navigation Buttons Should Be Enabled
    Element Should Be Enabled    ${ANIMATOR_FIRST_BUTTON}
    Element Should Be Enabled    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Be Enabled    ${ANIMATOR_NEXT_BUTTON}
    Element Should Be Enabled    ${ANIMATOR_LAST_BUTTON}


Animator Settings Should Be
    [Arguments]    ${fps}    ${step}    ${mode_icon}    ${slider}    ${range_from}    ${range_to}
    Select From List By Label    ${ANIMATOR_NUMERIC_TYPE_DROPDOWN}    Frame rate
    Element Attribute Value Should Be    ${ANIMATOR_NUMERIC_INPUT}    value    ${fps}
    Select From List By Label    ${ANIMATOR_NUMERIC_TYPE_DROPDOWN}    Step
    Element Attribute Value Should Be    ${ANIMATOR_NUMERIC_INPUT}    value    ${step}
    Page Should Contain Element    css:[data-testid="animator-playback-mode-button"] [data-icon="${mode_icon}"]
    ${selected}=    Execute Javascript    return document.querySelector('.animator-sliders input[type="radio"]:checked').closest('label').textContent;
    Should Be Equal    ${selected}    ${slider}
    Element Text Should Be    ${ANIMATOR_RANGE_SLIDER_HANDLE_LEFT}    ${range_from}
    Element Text Should Be    ${ANIMATOR_RANGE_SLIDER_HANDLE_RIGHT}    ${range_to}


Get Active Channel Velocity
    ${info}=    Get Text    ${ANIMATOR_SLIDER_INFO}
    ${match}    ${velocity}=    Should Match Regexp    ${info}    (-?[\\d.]+) km/s
    RETURN    ${velocity}


Available Sliders Should Be
    [Documentation]    Check the labels of all sliders in order. No label means no slider.
    [Arguments]    @{expected_labels}
    Wait Until Keyword Succeeds    5s    0.2s    Slider Labels Should Match    input[type="radio"]    ${expected_labels}


Selected Slider Should Be
    [Arguments]    ${expected_label}
    ${expected_labels}=    Create List    ${expected_label}
    Wait Until Keyword Succeeds    5s    0.2s    Slider Labels Should Match    input[type="radio"]:checked    ${expected_labels}


Slider Labels Should Match
    [Arguments]    ${radio_selector}    ${expected_labels}
    ${labels}=    Execute Javascript    return Array.from(document.querySelectorAll('.animator-sliders ${radio_selector}')).map(radio => radio.closest('label').textContent);
    Lists Should Be Equal    ${labels}    ${expected_labels}


Active Channel Should Have Its Values
    [Documentation]    Compare the values at the cursor with the ones of the channel in the file. It is the channel on the handle of the slider.
    [Arguments]    ${file}
    ${channel}=    Get Text    ${ANIMATOR_SLIDER_HANDLE}
    Cursor Values Should Be    a[${channel}]    a=${file}


Active Image Should Have Its Values
    [Documentation]    Compare the values at the cursor with the ones of the file. Its name is in the title of the image viewer.
    ${file}=    Get Text    ${VIEWER_TAB_TITLE}
    # the image can be smaller than the viewer
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Cursor Values Should Be    a    a=${file}


Active Polarization Should Have Its Values
    [Documentation]    Compare the values at the cursor with the ones of the first channel in a cube with Stokes I, Q, U and V.
    [Arguments]    ${file}
    Mouse Over    ${VIEWER_DIV}
    ${info}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
    ${match}    ${polarization}=    Should Match Regexp    ${info}    Polarization: (\\S.*\\S)
    &{expressions}=    Create Dictionary
    ...    Stokes I=a[0, 0]
    ...    Stokes Q=a[1, 0]
    ...    Stokes U=a[2, 0]
    ...    Stokes V=a[3, 0]
    ...    Ptotal=np.sqrt(a[1, 0] ** 2 + a[2, 0] ** 2 + a[3, 0] ** 2)
    ...    Plinear=np.hypot(a[1, 0], a[2, 0])
    ...    PFtotal=100 * np.sqrt(a[1, 0] ** 2 + a[2, 0] ** 2 + a[3, 0] ** 2) / a[0, 0]
    ...    PFlinear=100 * np.hypot(a[1, 0], a[2, 0]) / a[0, 0]
    ...    Pangle=np.degrees(np.arctan2(a[2, 0], a[1, 0])) / 2
    # the angle and the fractional polarizations are shown with three digits
    ${tolerance}=    Set Variable If    $polarization.startswith('Stokes') or $polarization in ('Ptotal', 'Plinear')    1e-5    1e-2
    Cursor Values Should Be    ${expressions}[${polarization}]    tolerance=${tolerance}    a=${file}


Active Image Should Be
    [Documentation]    Check the index and the filename in the animator, and the filename in the title of the image viewer.
    [Arguments]    ${index}    ${filename}
    Wait Until Element Contains    ${ANIMATOR_IMAGE_SLIDER_INFO}    ${filename}    timeout=10
    Element Text Should Be    ${ANIMATOR_IMAGE_SLIDER_HANDLE}    ${index}
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    ${filename}    timeout=10


Image Channel Polarization Should Be
    [Arguments]    ${image_index}    ${channel}    ${polarization}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    ${polarization}    timeout=10
    Wait Until Keyword Succeeds    5s    0.2s    Element Text Should Be    ${ANIMATOR_SLIDER_HANDLE}    ${channel}
    Element Text Should Be    ${ANIMATOR_IMAGE_SLIDER_HANDLE}    ${image_index}


Playback Controls Should Be Disabled
    Wait Until Page Contains Element    css:[data-testid="animator-play-stop-button"]:disabled    timeout=10
    Element Should Be Disabled    ${ANIMATOR_NUMERIC_TYPE_DROPDOWN}
    Element Should Be Disabled    ${ANIMATOR_NUMERIC_INPUT}
    ${class}=    Get Element Attribute    ${ANIMATOR_PLAYBACK_MODE_BUTTON}    class
    Should Contain    ${class}    -disabled


Playback Controls Should Be Enabled
    Wait Until Page Contains Element    css:[data-testid="animator-play-stop-button"]:enabled    timeout=10
    Element Should Be Enabled    ${ANIMATOR_NUMERIC_TYPE_DROPDOWN}
    Element Should Be Enabled    ${ANIMATOR_NUMERIC_INPUT}
    ${class}=    Get Element Attribute    ${ANIMATOR_PLAYBACK_MODE_BUTTON}    class
    Should Not Contain    ${class}    -disabled


Set Numeric Setting
    [Documentation]    Type a value for "Frame rate" or "Step".
    [Arguments]    ${type}    ${value}
    Select From List By Label    ${ANIMATOR_NUMERIC_TYPE_DROPDOWN}    ${type}
    Clear Input Field    ${ANIMATOR_NUMERIC_INPUT}
    Press Keys    None    ${value}


Get Applied Numeric Setting
    [Documentation]    The input keeps showing a typed value that is out of the limits, although it is not applied.
    ...                Switch to the other setting and back to get the value in effect.
    [Arguments]    ${type}
    ${other}=    Set Variable If    '${type}' == 'Step'    Frame rate    Step
    Select From List By Label    ${ANIMATOR_NUMERIC_TYPE_DROPDOWN}    ${other}
    Select From List By Label    ${ANIMATOR_NUMERIC_TYPE_DROPDOWN}    ${type}
    ${value}=    Get Value    ${ANIMATOR_NUMERIC_INPUT}
    RETURN    ${value}


Applied Numeric Setting Should Be
    [Arguments]    ${type}    ${expected}
    ${value}=    Get Applied Numeric Setting    ${type}
    Should Be Equal    ${value}    ${expected}


Applied Numeric Setting Should Be Within
    [Arguments]    ${type}    ${min}    ${max}
    ${value}=    Get Applied Numeric Setting    ${type}
    Should Be True    ${min} <= ${value} <= ${max}
