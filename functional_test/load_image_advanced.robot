*** Settings ***
Documentation     Load an image and check if the image is loaded properly
...               The tests from "Pixel Values Of Stokes Hypercube" on compare the pixels with the values in the image files.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/PixelLibrary.py
Library           ../utilities/HipsLibrary.py


*** Variables ***
# replace ? with the polarization
${STOKES_FILE}    IRCp10216_sci.spw0.cube.?.manual.pbcor.fits
${DROPDEG_FILE}    IRCp10216_sci.spw0.cube.?.dropdeg.manual.pbcor.fits
${HIPS_PANEL}    //*[contains(@class, "hips-query-panel")]
# replace LABEL with the placeholder or the label of an input field
${HIPS_FIELD}    ${HIPS_PANEL}//input[@placeholder="LABEL" or ancestor::*[contains(@class, "bp6-form-group")][label[starts-with(normalize-space(), "LABEL")]]]


*** Test Cases ***
Load Images As A Stokes Hypercube
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Input Text    ${FILE_FILTER}    IRCp10216
    Wait Until Element Contains    ${FILE_LIST}   IRCp10216_sci.spw0.cube.I.manual.pbcor.fits
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.I.manual.pbcor.fits")]
    Wait Until Element Contains    ${FILE_INFO_TEXT}    Name
    Wait Until Element Is Enabled    ${LOAD_BUTTON}    timeout=2
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.Q.manual.pbcor.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.U.manual.pbcor.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.V.manual.pbcor.fits")]    modifier=COMMAND
    ELSE
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.Q.manual.pbcor.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.U.manual.pbcor.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.V.manual.pbcor.fits")]    modifier=CTRL
    END
    # click the "load as hypercube" button
    Click Element    //a[contains(., "Load as hypercube")]
    # check the popup title 
    Wait Until Page Contains Element    //*[contains(text(), "Merging polarization hypercube")]
    Set Selenium Speed    0.02
    # verify the context in the popup window
    Element Should Contain    data:testid:stokes-table-filename-0    IRCp10216_sci.spw0.cube.I.manual.pbcor.fits
    Element Should Contain    data:testid:stokes-table-dropdown-0    Stokes I
    Element Should Contain    data:testid:stokes-table-filename-1    IRCp10216_sci.spw0.cube.Q.manual.pbcor.fits
    Element Should Contain    data:testid:stokes-table-dropdown-1    Stokes Q
    Element Should Contain    data:testid:stokes-table-filename-2    IRCp10216_sci.spw0.cube.U.manual.pbcor.fits
    Element Should Contain    data:testid:stokes-table-dropdown-2    Stokes U
    Element Should Contain    data:testid:stokes-table-filename-3    IRCp10216_sci.spw0.cube.V.manual.pbcor.fits
    Element Should Contain    data:testid:stokes-table-dropdown-3    Stokes V
    Set Selenium Speed    ${DELAY}
    # click the load button
    Click Element    data:testid:load-hypercube-button
    Wait Until Page Does Not Contain    File Browser    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Element Should Contain    ${VIEWER_TAB_TITLE}    IRCp10216_sci.spw0.cube.hypercube_IQUV.manual.pbcor.fits
    Click Element    //*[contains(text(), "Animator")]
    Set Selenium Speed    0.02
    # check the labels in the polarization slider to ensure native and computed polarization components are there
    Element Should Contain    data:testid:animator-polarization-slider    Stokes I
    Element Should Contain    data:testid:animator-polarization-slider    Stokes Q
    Element Should Contain    data:testid:animator-polarization-slider    Stokes U
    Element Should Contain    data:testid:animator-polarization-slider    Stokes V
    Element Should Contain    data:testid:animator-polarization-slider    Ptotal
    Element Should Contain    data:testid:animator-polarization-slider    Plinear
    Element Should Contain    data:testid:animator-polarization-slider    PFtotal
    Element Should Contain    data:testid:animator-polarization-slider    PFlinear
    Element Should Contain    data:testid:animator-polarization-slider    Pangle
    Set Selenium Speed    ${DELAY}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png

    # test workspace snapshot
    Mouse Over    ${VIEWER_DIV}
    Test Workspace Snapshot
    [Teardown]    Kill carta_backend And Close Browser


Load Multiple Images In One Shot
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Input Text    ${FILE_FILTER}    IRCp10216
    Wait Until Element Contains    ${FILE_LIST}   IRCp10216_sci.spw0.cube.I.manual.pbcor.fits
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.I.manual.pbcor.fits")]
    Wait Until Element Contains    ${FILE_INFO_TEXT}    Name
    Wait Until Element Is Enabled    ${LOAD_BUTTON}    timeout=2
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.Q.manual.pbcor.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.U.manual.pbcor.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.V.manual.pbcor.fits")]    modifier=COMMAND
    ELSE
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.Q.manual.pbcor.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.U.manual.pbcor.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "IRCp10216_sci.spw0.cube.V.manual.pbcor.fits")]    modifier=CTRL
    END
    Click Element    //a[contains(., "Load selected")]
    Wait Until Page Does Not Contain    File Browser    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Element Should Contain    ${VIEWER_TAB_TITLE}    IRCp10216_sci.spw0.cube.V.manual.pbcor.fits
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png  
    [Teardown]    Kill carta_backend And Close Browser


Load Images With LEL
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # switch to the image arithmetic mode from the default file filtering mode
    Click Element    //button[contains(., "Filter")]
    Click Element    //*[contains(text(), "Image arithmetic")]
    # fill in the LEL expression
    Input text    //input[@placeholder="Enter an image arithmetic expression"]    "dice_one.fits"+"dice_four.fits"
    Click Element    //*[contains(text(), "Load expression")]
    Wait Until Page Does Not Contain    File Browser    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Element Should Contain    ${VIEWER_TAB_TITLE}    "dice_one.fits"+"dice_four.fits"
    Change Raster Colormap    tab10
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    380,217,274,110
    Remove Files    check_${key}.png

    # test workspace snapshot
    Mouse Over    ${VIEWER_DIV}
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser

Load Three Images As A Three-color-blended Image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # ubuntu CI workaround, otherwise files cannot be selected correctly for an unknown reason
    Set Selenium Speed    0.5
    Input Text    ${FILE_FILTER}    m16_f
    Wait Until Element Contains    ${FILE_LIST}    m16_f
    # select three images and load as a RGB-blended image
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    Click Element    //*[normalize-space(text())='m16_f1130w.fits']
    Click Element    //*[normalize-space(text())='m16_f1500w.fits']    modifier=COMMAND
    Click Element    //*[normalize-space(text())='m16_f0770w.fits']    modifier=COMMAND
    ELSE
    Click Element    //*[normalize-space(text())='m16_f1130w.fits']
    Click Element    //*[normalize-space(text())='m16_f1500w.fits']    modifier=CTRL
    Click Element    //*[normalize-space(text())='m16_f0770w.fits']    modifier=CTRL
    END
    Set Selenium Speed    0.2
    Click Element    //*[normalize-space(text())='Load with RGB blending']
    Wait Until Page Does Not Contain Element    ${PROGRESS_CLOUD} 
    # control FOV for testing
    Mouse Over    ${VIEWER_00_CANVAS}
    Click Element    ${VIEWER_00_ZOOM_TO_FIT_BUTTON}
    Click Element    ${VIEWER_11_CANVAS}
    # apply different color sets
    ${key}=    Generate Random String    8
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    RGB_${key}.png
    Click Element    //*[normalize-space(text())='Apply color set']
    Click Element    //*[normalize-space(text())='CMY']
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    CMY_${key}.png
    Click Element    //*[normalize-space(text())='Apply color set']
    Click Element    //*[normalize-space(text())='Rainbow']    
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    rainbow_${key}.png

    Set Selenium Speed    0.02
    PNG Pixel XY Should Match RGBA    RGB_${key}.png    274,148,255,0,0,255
    PNG Pixel XY Should Match RGBA    RGB_${key}.png    653,154,0,255,0,255
    PNG Pixel XY Should Match RGBA    RGB_${key}.png    271,393,0,0,255,255
    PNG Pixel XY Should Match RGBA    RGB_${key}.png    590,326,226,176,235,255

    PNG Pixel XY Should Match RGBA    CMY_${key}.png    274,148,255,0,255,255
    PNG Pixel XY Should Match RGBA    CMY_${key}.png    653,154,255,255,0,255
    PNG Pixel XY Should Match RGBA    CMY_${key}.png    271,393,0,255,255,255
    PNG Pixel XY Should Match RGBA    CMY_${key}.png    556,372,185,169,180,255

    PNG Pixel XY Should Match RGBA    rainbow_${key}.png    274,148,255,0,0,255
    PNG Pixel XY Should Match RGBA    rainbow_${key}.png    653,154,128,254,179,255
    PNG Pixel XY Should Match RGBA    rainbow_${key}.png    271,393,127,0,255,255
    PNG Pixel XY Should Match RGBA    rainbow_${key}.png    596,350,228,142,178,255

    Remove Files    RGB_${key}.png    CMY_${key}.png    rainbow_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load Multiple Images As A Multi-color-blended Image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # ubuntu CI workaround, otherwise files cannot be selected correctly for an unknown reason
    Set Selenium Speed    0.5
    Input Text    ${FILE_FILTER}    m16_f
    Wait Until Element Contains    ${FILE_LIST}    m16_f
    # select seven images and load as a multi-color-blended image
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    Click Element    //*[normalize-space(text())='m16_f1500w.fits']
    Click Element    //*[normalize-space(text())='m16_f1130w.fits']    modifier=COMMAND
    Click Element    //*[normalize-space(text())='m16_f0770w.fits']    modifier=COMMAND
    Click Element    //*[normalize-space(text())='m16_f0444w.fits']    modifier=COMMAND
    Click Element    //*[normalize-space(text())='m16_f0335m.fits']    modifier=COMMAND
    Click Element    //*[normalize-space(text())='m16_f0200w.fits']    modifier=COMMAND
    Click Element    //*[normalize-space(text())='m16_f0090w.fits']    modifier=COMMAND
    ELSE
    Click Element    //*[normalize-space(text())='m16_f1500w.fits']
    Click Element    //*[normalize-space(text())='m16_f1130w.fits']    modifier=CTRL
    Click Element    //*[normalize-space(text())='m16_f0770w.fits']    modifier=CTRL
    Click Element    //*[normalize-space(text())='m16_f0444w.fits']    modifier=CTRL
    Click Element    //*[normalize-space(text())='m16_f0335m.fits']    modifier=CTRL
    Click Element    //*[normalize-space(text())='m16_f0200w.fits']    modifier=CTRL
    Click Element    //*[normalize-space(text())='m16_f0090w.fits']    modifier=CTRL
    END
    Set Selenium Speed    0.2
    Click Element    //*[normalize-space(text())='Load with multi-color blending']
    Wait Until Page Does Not Contain Element    ${PROGRESS_CLOUD} 
    ${key}=    Generate Random String    8
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    multicolor_${key}.png
    Set Selenium Speed    0
    PNG Pixel XY Should Match RGBA    multicolor_${key}.png    588,347,191,59,174,255
    PNG Pixel XY Should Match RGBA    multicolor_${key}.png    520,397,55,23,17,255
    PNG Pixel XY Should Match RGBA    multicolor_${key}.png    513,252,120,144,142,255
    Remove Files    multicolor_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load Image Via HiPS2FITS Service
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Skip    The HiPS2FITS service is not available for now.

    Load Initial Image    m51_151_MHz.fits
    Change Raster Colormap    tab10
    # launch online data query dialog and switch to hips2fits service
    Click Element    data:testid:online-data-query-dialog-button
    Click Element    id:bp6-tab-title_onlineQueryDialogTabs_1
    # set observation to herschel pacs70
    Click Element    //*[@id="bp6-tab-panel_onlineQueryDialogTabs_1"]/div/div[1]/div/div/div[1]/div/div/input
    Input Text    //*[@id="bp6-tab-panel_onlineQueryDialogTabs_1"]/div/div[1]/div/div/div[1]/div/div/input    PACS70
    Click Element    //*[normalize-space(text())='ESAVO/P/HERSCHEL/PACS70']
    # search by source name
    Input Text    //*[@id="bp6-tab-panel_onlineQueryDialogTabs_1"]/div/div[1]/div/div/div[3]/div/div/input    M51
    # set output image properties
    Input Text    //*[@id="numericInput-7"]    500
    Input Text    //*[@id="numericInput-8"]    500
    Input Text    //*[@id="numericInput-9"]    0.2
    # apply query
    Click Element    //*[@id="bp6-tab-panel_onlineQueryDialogTabs_1"]/div/div[2]/a[2]/span
    Wait Until Page Does Not Contain    Online Data Query    timeout=60
    Change Raster Colormap    tab10
    # try another query
    # launch online data query dialog and switch to hips2fits service
    Click Element    data:testid:online-data-query-dialog-button
    Click Element    id:bp6-tab-title_onlineQueryDialogTabs_1
    # query by center coordinate in ICRS reference frame
    Click Element    //*[normalize-space(text())='Query by center']
    Input Text    //*[@id="numericInput-19"]    202.4977
    Input Text    //*[@id="numericInput-20"]    47.2667
    # set output image in galactic coordinate
    Click Element    //*[normalize-space(text())='Galactic']
    # set output image projection as SIN
    Click Element    //*[@id="bp6-tab-panel_onlineQueryDialogTabs_1"]/div/div[1]/div/div/div[7]/div/div
    Click Element    //*[normalize-space(text())='SIN - orthographic/synthesis']
    Click Element    //*[normalize-space(text())='Projection']
    # set output image to have a rotation of 45 deg
    Input Text    //*[@id="numericInput-18"]    45    clear=True
    # apply query
    Click Element    //*[@id="bp6-tab-panel_onlineQueryDialogTabs_1"]/div/div[2]/a[2]/span
    Wait Until Page Does Not Contain    Online Data Query    timeout=60
    Change Raster Colormap    tab10
    # enable spatial matching
    Click Element    ${IMAGE_LIST_SECOND_MATCHING_XY}
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${IMAGE_LIST_THIRD_MATCHING_XY}
    Mouse Over    ${VIEWER_01_CANVAS}
    Click Element    ${VIEWER_01_ZOOM_TO_FIT_BUTTON}
    # get screenshot and check
    Mouse Out    ${VIEWER_DIV}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_hips2fits_${key}.png
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_hips2fits_${key}.png    190,99,569,100
    PNG Two Pixels Should Have Matched RGBA    check_hips2fits_${key}.png    190,99,191,334
    Remove File    check_hips2fits_${key}.png

    # test workspace snapshot
    Mouse Over    ${VIEWER_DIV}
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Load Images as a Time-Series Dataset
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
    
    # check time series slider labels in the animator widget
    Set Selenium Speed    0
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    01-01 00:00
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[2]    01-01 05:20
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[3]    01-01 10:40
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[4]    01-01 16:00
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[5]    01-01 21:20
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[6]    01-02 02:40
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[7]    01-02 08:00
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[8]    01-02 13:20
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[9]    01-02 18:40
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[10]    01-03 00:00
    Set Selenium Speed    ${DELAY}

    # check the image order in the image list widget
    Click Element    //*[normalize-space(text())='Image List']
    Set Selenium Speed    0
    Element Should Contain    data:testid:image-list-0-image-name    variable_source_03.fits
    Element Should Contain    data:testid:image-list-1-image-name    variable_source_07.fits
    Element Should Contain    data:testid:image-list-2-image-name    variable_source_01.fits
    Element Should Contain    data:testid:image-list-3-image-name    variable_source_02.fits
    Element Should Contain    data:testid:image-list-4-image-name    variable_source_05.fits
    Element Should Contain    data:testid:image-list-5-image-name    variable_source_06.fits
    Element Should Contain    data:testid:image-list-6-image-name    variable_source_09.fits
    Element Should Contain    data:testid:image-list-7-image-name    variable_source_04.fits
    Element Should Contain    data:testid:image-list-8-image-name    variable_source_10.fits
    Element Should Contain    data:testid:image-list-9-image-name    variable_source_08.fits
    Set Selenium Speed    ${DELAY}

    # take a screenshot of the image list widget to verify the matching state
    ${key}=    Generate Random String    8
    Capture Element Screenshot    data:testid:layer-list-0-content    check_timeseries_${key}.png
    Set Selenium Speed    0
    IF    '${platform}' == 'darwin'
    # XY reference box
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    274,40,28,33,39,255
    # XY from image id 0 to 7, 8 and 9 are not in the view due to long list
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,45,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,65,189,218,203,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,85,189,218,203,255    
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,105,189,218,203,255    
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,125,189,218,203,255    
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,145,189,218,203,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,165,189,218,203,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,185,189,218,203,255
    # T reference box
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    334,80,28,33,39,255    
    # T from image id 0 to 7, 8 and 9 are not in the view due to long list
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,45,189,218,203,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,65,189,218,203,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,85,189,218,203,255    
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,105,189,218,203,255    
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,125,189,218,203,255    
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,145,189,218,203,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,165,189,218,203,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,185,189,218,203,255    
    ELSE
    # XY reference box
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    274,40,28,33,39,255
    # XY from image id 0 to 7, 8 and 9 are not in the view due to long list
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,45,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,65,189,218,203,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,85,189,218,203,255    
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,105,189,218,203,255    
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,125,189,218,203,255    
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,145,189,218,203,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,165,189,218,203,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    278,185,189,218,203,255
    # T reference box
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    334,80,28,33,39,255    
    # T from image id 0 to 7, 8 and 9 are not in the view due to long list
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,45,189,218,203,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,65,189,218,203,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,85,189,218,203,255    
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,105,189,218,203,255    
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,125,189,218,203,255    
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,145,189,218,203,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,165,189,218,203,255
    PNG Pixel XY Should Match RGBA    check_timeseries_${key}.png    338,185,189,218,203,255    
    END
    Remove Files    check_timeseries_${key}.png

    # test workspace snapshot
    Mouse Over    ${VIEWER_10_CANVAS}
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Pixel Values Of Stokes Hypercube
    [Documentation]    The polarizations are changed in the dialog, so that the file I is used as Stokes Q and the other way round.
    [Setup]    Setup Load Image Test
    Select Files    IRCp10216    ${STOKES_FILE.replace('?', 'I')}    ${STOKES_FILE.replace('?', 'Q')}
    Click Element    //a[normalize-space()="Load as hypercube"]
    Polarizations In Dialog Should Be    Stokes I    Stokes Q
    Select Polarization In Dialog    0    Stokes Q
    # each polarization can only be used once
    Polarizations In Dialog Should Be    Stokes Q    None    button=off
    Select Polarization In Dialog    1    Stokes I
    Polarizations In Dialog Should Be    Stokes Q    Stokes I
    Click Element    data:testid:load-hypercube-button
    Wait Until File Browser Is Closed
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes I
    Cursor Values Should Be    a[0]    a=${STOKES_FILE.replace('?', 'Q')}
    Go To Next Polarization    1
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes Q
    Cursor Values Should Be    a[0]    a=${STOKES_FILE.replace('?', 'I')}
    # append another hypercube. Its files have no polarization axis
    Open File Browser    Append Image
    Select Files    dropdeg    ${DROPDEG_FILE.replace('?', 'I')}    ${DROPDEG_FILE.replace('?', 'V')}
    Click Element    //a[normalize-space()="Load as hypercube"]
    Polarizations In Dialog Should Be    Stokes I    Stokes V
    Click Element    data:testid:load-hypercube-button
    Wait Until File Browser Is Closed
    Images Should Be    ${STOKES_FILE.replace('.?.', '.hypercube_IQ.')}    ${DROPDEG_FILE.replace('.?.', '.hypercube_IV.')}    active=${DROPDEG_FILE.replace('.?.', '.hypercube_IV.')}
    Cursor Values Should Be    a[0]    a=${DROPDEG_FILE.replace('?', 'I')}
    Show Widget    animator-0
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes V
    Cursor Values Should Be    a[0]    a=${DROPDEG_FILE.replace('?', 'V')}
    [Teardown]    Teardown Load Image Test


Files Without Stokes Hypercube
    [Documentation]    The files cannot be combined. The image stays open.
    [Setup]    Setup Load Image Test
    Load Initial Image    disk_0.fits
    Open File Browser    Append Image
    # the polarization is not known
    Select Files    variable    variable_source_01.fits    variable_source_02.fits
    Click Element    //a[normalize-space()="Load as hypercube"]
    Polarizations In Dialog Should Be    None    None    button=off
    Select Polarization In Dialog    0    Stokes I
    Polarizations In Dialog Should Be    Stokes I    None    button=off
    Click Element    css:.stokes-dialog .bp6-dialog-close-button
    # both files have Stokes I
    Select Files    _2-1_subimage    HD163296_13CO_2-1_subimage.fits    HD163296_C18O_2-1_subimage.fits
    Click Element    //a[normalize-space()="Load as hypercube"]
    Polarizations In Dialog Should Be    Stokes I    Stokes I
    Click Element    data:testid:load-hypercube-button
    Alert Should Be    Error loading files: Duplicate Stokes type found!
    # the sizes are different
    Select Polarization In Dialog    1    Stokes Q
    Polarizations In Dialog Should Be    Stokes I    Stokes Q
    Click Element    data:testid:load-hypercube-button
    Alert Should Be    Error loading files: Image shapes or axes are not consistent!
    Click Element    css:.stokes-dialog .bp6-dialog-close-button
    Click Element    css:.file-browser-dialog .bp6-dialog-close-button
    Images Should Be    disk_0.fits    active=disk_0.fits
    [Teardown]    Teardown Load Image Test


Select Several Files
    [Setup]    Setup Load Image Test
    # the images are loaded in the order of the selection
    Select Files    disk_    disk_2.fits    disk_0.fits    disk_1.fits
    Click File Browser Button    Load selected
    Images Should Be    disk_2.fits    disk_0.fits    disk_1.fits    active=disk_1.fits
    # select a file again to remove it
    Open File Browser    Open Image
    Select Files    disk_    disk_2.fits    disk_0.fits    disk_1.fits    disk_0.fits
    Click File Browser Button    Load selected
    Images Should Be    disk_2.fits    disk_1.fits    active=disk_1.fits
    # select a range
    Open File Browser    Append Image
    Click Element    xpath:(//*[contains(@class, "file-browser-dialog")]//*[contains(@class, "sort-label") and normalize-space()="Filename"])[last()]
    Select Files    variable    variable_source_02.fits    variable_source_05.fits    key=SHIFT
    File Browser Buttons Should Be    Append selected    Load as hypercube
    Click File Browser Button    Append selected
    Images Should Be    disk_2.fits    disk_1.fits    variable_source_02.fits    variable_source_03.fits    variable_source_04.fits    variable_source_05.fits    active=variable_source_05.fits
    # one of the files is damaged
    FOR    ${name}    IN    first    damaged    last
        Create FITS File    ${TEST_FOLDER}/${name}.fits    -32    x + y    60    400
    END
    Evaluate    open($TEST_FOLDER + '/damaged.fits', 'r+b').truncate(5760)
    Open File Browser    Open Image
    Go To Folder In File Browser    ${TEST_FOLDER}
    Select Files    fits    first.fits    damaged.fits    last.fits
    Click Element    //*[contains(@class, "file-browser-dialog")]//a[normalize-space()="Load selected"]
    Alert Should Be    Error loading file: Cannot load image data. Check log.
    Wait Until File Browser Is Closed
    Images Should Be    first.fits    last.fits    active=last.fits
    [Teardown]    Teardown Load Image Test


Pixel Values Of Image Arithmetic
    [Setup]    Setup Load Image Test
    @{names}=    Create List
    FOR    ${expression}    ${expected}    ${file}    IN
    ...    "dice_one.fits"+"dice_four.fits"    a + b    dice_one.fits
    ...    ("dice_one.fits"-1)/"dice_four.fits"    (a - 1) / b    dice_one.fits
    ...    SQRT("dice_four.fits")    np.sqrt(b)    dice_one.fits
    ...    IIF("dice_one.fits">0.5,1,"dice_four.fits")    np.where(a > 0.5, 1, b)    dice_one.fits
    ...    "M17_SWex.image"*2-"M17_SWex.fits"    a[0]    M17_SWex.fits
        ${count}=    Get Length    ${names}
        IF    ${count}    Open File Browser    Append Image
        Switch To Image Arithmetic
        File Browser Buttons Should Be    ${{'Append' if $count else 'Load'}} expression (off)
        Input Text    ${ARITHMETIC_INPUT}    ${expression}
        File Browser Buttons Should Be    ${{'Append' if $count else 'Load'}} expression
        # use the button or the enter key
        IF    ${count} % 2
            Press Keys    ${ARITHMETIC_INPUT}    RETURN
            Wait Until File Browser Is Closed
        ELSE
            Click File Browser Button    ${{'Append' if $count else 'Load'}} expression
        END
        Append To List    ${names}    ${expression}
        Images Should Be    @{names}    active=${expression}
        Cursor Values Should Be    ${expected}    a=${file}    b=dice_four.fits
    END
    # the file browser starts with the file list
    Open File Browser    Append Image
    File Browser Buttons Should Be    Append (off)
    Page Should Not Contain Element    ${ARITHMETIC_INPUT}
    [Teardown]    Teardown Load Image Test


Invalid Image Arithmetic
    [Documentation]    The alert shows the reason. The expression can be corrected, and the image stays open.
    [Setup]    Setup Load Image Test
    Load Initial Image    disk_0.fits
    Open File Browser    Append Image
    Switch To Image Arithmetic
    FOR    ${expression}    ${message}    IN
    ...    "dice_one.fits"+    Parse error
    ...    "missing.fits"*2    'missing.fits' is an unknown lattice or image
    ...    "dice_one.fits"+"M17_SWex.fits"    lengths of old axis mismatch
        Clear Input Field    ${ARITHMETIC_INPUT}
        Input Text    ${ARITHMETIC_INPUT}    ${expression}
        Click Element    //a[normalize-space()="Append expression"]
        Alert Should Be    ${message}
        ${text}=    Get Element Attribute    ${ARITHMETIC_INPUT}    value
        Should Be Equal    ${text}    ${expression}
    END
    Element Text Should Be    ${VIEWER_TAB_TITLE}    disk_0.fits
    Clear Input Field    ${ARITHMETIC_INPUT}
    Input Text    ${ARITHMETIC_INPUT}    "dice_one.fits"+"dice_four.fits"
    Click File Browser Button    Append expression
    Images Should Be    disk_0.fits    "dice_one.fits"+"dice_four.fits"    active="dice_one.fits"+"dice_four.fits"
    [Teardown]    Teardown Load Image Test


Blend Two Images
    [Documentation]    The first image is red and the second one is blue. The blended image has the red of the first and the blue of the second.
    [Setup]    Setup Load Image Test
    Select Files    m16_f    m16_f0770w.fits    m16_f1500w.fits
    File Browser Buttons Should Be    Load selected    Load as hypercube    Load as time series    Load with RGB blending
    Click File Browser Button    Load with RGB blending
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    Color Blending 1
    ${first}=    Get Colors Of Image Panel    0-0
    ${second}=    Get Colors Of Image Panel    1-0
    ${blended}=    Get Colors Of Image Panel    0-1
    Should Be True    $first[..., 0].std() > 10 and $first[..., 1:].max() == 0
    Should Be True    $second[..., 2].std() > 10 and $second[..., :2].max() == 0
    Should Be True    $blended[..., 1].max() == 0
    # the panels can differ by a part of a screen pixel
    Should Be True    abs($blended[..., 0] - $first[..., 0]).mean() < 3
    Should Be True    abs($blended[..., 2] - $second[..., 2]).mean() < 3
    Matching Should Be    XY=reference,matched    R=reference,-
    # each image has its own clip levels: 0.1% of its pixels are lower, and 0.1% are higher
    FOR    ${index}    ${name}    IN    0    m16_f0770w.fits    1    m16_f1500w.fits
        Select Image In List    ${index}
        Element Should Contain    ${VIEWER_TAB_TITLE}    ${name}
        ${minimum}=    Get Element Attribute    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value
        ${maximum}=    Get Element Attribute    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value
        # they are calculated from a histogram
        ${expected}    ${bin}=    Get Clip Levels Of Image    ${INITIAL_IMAGE_FOLDER}/${name}    0.1    99.9
        Values Should Match    ${{[$minimum, $maximum]}}    ${expected}    ${bin}
    END
    [Teardown]    Teardown Load Image Test


Load Time Series With And Without Observation Times
    [Setup]    Setup Load Image Test
    Select Files    variable    variable_source_03.fits    variable_source_01.fits    variable_source_02.fits
    Click File Browser Button    Load as time series
    # the images are sorted by time in the animator, but not in the image list. The first one is active
    Images Should Be    variable_source_03.fits    variable_source_01.fits    variable_source_02.fits    active=variable_source_01.fits
    Matching Should Be    XY=reference,matched,matched    T=matched,matched,matched
    Show Widget    animator-0
    FOR    ${name}    IN    variable_source_02.fits    variable_source_03.fits    variable_source_01.fits
        Click Element    ${ANIMATOR_NEXT_BUTTON}
        Wait Until Element Contains    ${VIEWER_TAB_TITLE}    ${name}
    END
    # these images have no observation time. They are loaded, but they are no time series
    Open File Browser    Open Image
    Select Files    dice_    dice_one.fits    dice_four.fits
    Click File Browser Button    Load as time series
    Dismiss Toast    A time series requires at least two spatially matched images with valid observation times.
    Images Should Be    dice_one.fits    dice_four.fits    active=dice_four.fits
    Matching Should Be    T=disabled,disabled
    Show Widget    animator-0
    Page Should Not Contain    Time series
    [Teardown]    Teardown Load Image Test


Pixel Values Of HiPS Image
    [Documentation]    Compare the image with the one that the online service returns for the same parameters.
    [Setup]    Setup Load Image Test
    ${available}=    Download HiPS Image    ${TEST_FOLDER}/direct.fits    hips=CDS/P/DSS2/red    width=300    height=200    fov=0.2    ra=202.47    dec=47.2    projection=TAN    coordsys=icrs    rotation_angle=0.0
    Skip If    not ${available}    The HiPS service does not answer.
    Load Initial Image    disk_0.fits
    Click Element    data:testid:online-data-query-dialog-button
    Click Element    //*[@role="tab" and normalize-space()="HiPS Survey"]
    Input Text    css:.hips-query-panel .survey-input input    CDS/P/DSS2/red
    Click Element    //*[normalize-space(text())='Query by center']
    FOR    ${placeholder}    ${value}    IN    X WCS coordinate    202.47    Y WCS coordinate    47.2    Width    300    Height    200
        Fill Input Field    //*[contains(@class, "hips-query-panel")]//input[@placeholder="${placeholder}"]    ${value}
    END
    Fill Input Field    //*[contains(@class, "hips-query-panel")]//*[contains(@class, "bp6-form-group") and contains(., "Field of view")]//input    0.2
    Click Element    //*[contains(@class, "hips-query-panel")]//a[normalize-space()="Query"]
    Wait Until Page Does Not Contain    Online Data Query    timeout=60
    Images Should Be    disk_0.fits    remote_file.fits    active=remote_file.fits
    Cursor Values Should Be    a    folder=${TEST_FOLDER}    a=direct.fits
    [Teardown]    Teardown Load Image Test


HiPS Query With Simulated Server
    [Documentation]    A server on this computer answers in place of the online service. Check the limits of the form, the parameters that the server gets, the
    ...                image, and the messages if there is no image.
    [Setup]    Setup HiPS Test
    Create FITS File    ${TEST_FOLDER}/reply.fits    -32    x + 100 * y    40    30    &{SKY_IMAGE_HEADER}
    Create File    ${TEST_FOLDER}/text.txt    no image
    Create FITS File    ${TEST_FOLDER}/first.fits    -32    x    40    30    &{SKY_IMAGE_HEADER}
    Load Generated Image    first.fits
    Open HiPS Query
    HiPS Query Should Be Possible    ${False}
    Fill HiPS Survey    CDS/P/DSS2/red
    Click Element    ${HIPS_PANEL}//label[normalize-space()="Query by center"]
    Fill HiPS Form    X WCS coordinate=202.47    Y WCS coordinate=47.2    Width=40    Height=30    Field of view=0.2
    # 0.2 degrees in 40 pixels
    Element Should Contain    ${HIPS_PANEL}    Pixel size: ~ 18.000
    HiPS Query Should Be Possible    ${True}
    # the limits are 5 pixels, 50 million pixels, and 360 degrees
    FOR    ${values}    ${is_possible}    IN
    ...    Width=4    ${False}
    ...    Width=5    ${True}
    ...    Height=4    ${False}
    ...    Height=10000001    ${False}
    ...    Height=10000000    ${True}
    ...    Field of view=0    ${False}
    ...    Field of view=361    ${False}
    ...    Field of view=360    ${True}
    ...    Rotation angle=361    ${False}
    ...    Rotation angle=-1    ${False}
    ...    Rotation angle=360    ${True}
        Fill HiPS Form    ${values}
        HiPS Query Should Be Possible    ${is_possible}
    END
    Fill HiPS Form    Width=40    Height=30    Field of view=0.2    Rotation angle=30
    Click Element    ${HIPS_PANEL}//label[normalize-space()="Galactic"]
    Select From List By Value    ${HIPS_PANEL}//select    SIN
    Set HiPS Reply    200    ${TEST_FOLDER}/reply.fits
    Send HiPS Query
    HiPS Request Should Be    hips=CDS/P/DSS2/red    format=fits    width=40    height=30    ra=202.47    dec=47.2    fov=0.2    coordsys=galactic    projection=SIN
    ...    rotation_angle=30
    Images Should Be    first.fits    remote_file.fits    active=remote_file.fits
    Cursor Values Should Be    a    folder=${TEST_FOLDER}    a=reply.fits
    # the form keeps the values. The name of an object replaces the coordinates
    Open HiPS Query
    HiPS Query Should Be Possible    ${False}
    Fill Input Field    ${{$HIPS_FIELD.replace('LABEL', 'Object')}}    M 51
    Send HiPS Query
    HiPS Request Should Be    hips=CDS/P/DSS2/red    format=fits    width=40    height=30    object=M 51    fov=0.2    coordsys=galactic    projection=SIN
    ...    rotation_angle=30
    Images Should Be    first.fits    remote_file.fits    remote_file1.fits    active=remote_file1.fits
    # an error of the server, and an answer that is not an image. The size changes, because the backend keeps the images of earlier requests
    FOR    ${status}    ${file}    ${width}    IN    400    ${None}    41    200    ${TEST_FOLDER}/text.txt    42
        Set HiPS Reply    ${status}    ${file}
        Open HiPS Query
        Fill HiPS Form    Width=${width}
        Fill Input Field    ${{$HIPS_FIELD.replace('LABEL', 'Object')}}    M 51
        Click Element    ${HIPS_PANEL}//a[normalize-space()="Query"]
        Alert Should Be    HiPS data query failed: Error opening FITS file
        # the form stays open, so that the values can be changed
        HiPS Query Should Be Possible    ${True}
        Click Element    data:testid:online-data-query-dialog-header-close-button
        Images Should Be    first.fits    remote_file.fits    remote_file1.fits    active=remote_file1.fits
    END
    [Teardown]    Run Keywords    Teardown Load Image Test    AND    Stop HiPS Server


Spectral Index From Image Arithmetic
    [Documentation]    The spectral index of a source is the ratio of the Taylor terms of a continuum image, or comes from the images of two sub-bands.
    ...                Pixels below a limit of the brightness must be blank. The sub-bands are averages of channels of an ASKAP cube.
    [Setup]    Setup Generated Image Test
    # the index goes from -0.9 on the left to -0.5 on the right
    ${source}=    Set Variable    np.exp(-((x - 50) ** 2 + (y - 40) ** 2) / 800)
    Create FITS File    ${TEST_FOLDER}/tt0.fits    -32    ${source}    100    80    &{SKY_IMAGE_HEADER}
    Create FITS File    ${TEST_FOLDER}/tt1.fits    -32    (-0.9 + 0.004 * x) * ${source}    100    80    &{SKY_IMAGE_HEADER}
    ${low}=    Create Sub Band Image    ${TEST_FOLDER}/low.fits    ${ASKAP_FOLDER}/POSSUM_hypercube_IQU_crop.fits    0    47
    # the channel 124 is blank
    ${high}=    Create Sub Band Image    ${TEST_FOLDER}/high.fits    ${ASKAP_FOLDER}/POSSUM_hypercube_IQU_crop.fits    96    143
    Load Expression    ("tt1.fits"/"tt0.fits")["tt0.fits">0.4]
    ${index}=    Set Variable    np.where(a > 0.4, b / a, np.nan)
    Cursor Values Should Be    ${index}    folder=${TEST_FOLDER}    a=tt0.fits    b=tt1.fits
    Click Element    id:StatisticsWidgetButton
    ${expected}=    Get Statistics Of Pixels    ${index}    ${EMPTY}    a=${TEST_FOLDER}/tt0.fits    b=${TEST_FOLDER}/tt1.fits
    Run Keyword And Continue On Failure    Statistics Should Have Numbers    @{expected}
    Load Expression    SPECTRALINDEX("low.fits","high.fits")["low.fits">0.005]
    ${expected}=    Get Statistics Of Pixels    np.where(a > 0.005, np.log(a / b) / np.log(${low} / ${high}), np.nan)    ${EMPTY}
    ...    a=${TEST_FOLDER}/low.fits    b=${TEST_FOLDER}/high.fits
    Statistics Should Have Numbers    @{expected}
    [Teardown]    Teardown Load Image Test


Polarization From Image Arithmetic
    [Documentation]    The functions AMP and PA give the polarized intensity and the polarization angle from the images of Stokes Q and U. They must be the same
    ...                as the polarizations that CARTA calculates from a cube with Stokes I, Q and U. Some pixels are blank.
    [Setup]    Setup Generated Image Test
    Create Polarization Images    1    3    CTYPE3='FREQ'    CRVAL3=1E9    CRPIX3=1.0    CDELT3=1E6    CUNIT3='Hz'    CTYPE4='STOKES'    CRVAL4=1.0    CRPIX4=1.0    CDELT4=1.0
    FOR    ${arithmetic}    ${polarization}    ${expression}    IN
    ...    AMP("pol_Q.fits","pol_U.fits")    Plinear    np.hypot(q, u)
    ...    PA("pol_U.fits","pol_Q.fits")    Pangle    np.degrees(np.arctan2(u, q)) / 2
        Load Expression    ${arithmetic}
        Cursor Values Should Be    ${expression}    folder=${TEST_FOLDER}    q=pol_Q.fits    u=pol_U.fits
        ${expected}=    Get Statistics Of Pixels    ${expression}    ${EMPTY}    q=${TEST_FOLDER}/pol_Q.fits    u=${TEST_FOLDER}/pol_U.fits
        Click Element    id:StatisticsWidgetButton
        Statistics Should Have Numbers    @{expected}
        Load Generated Image    cube.fits
        Select In Statistics Widget    polarization    ${polarization}
        Statistics Should Have Numbers    @{expected}
        Click Element    data:testid:stats-0-header-close-button
    END
    [Teardown]    Teardown Load Image Test


Computed Polarization Without Spectral Axis
    [Documentation]    A continuum image can have the polarization as its third axis, and no spectral axis. CARTA shows the computed polarizations in the menus.
    ...                This test fails because of an issue of CARTA: the backend only calculates them for images with four axes.
    [Setup]    Setup Generated Image Test
    Create Polarization Images    3    CTYPE3='STOKES'    CRVAL3=1.0    CRPIX3=1.0    CDELT3=1.0
    Load Generated Image    cube.fits
    Click Element    id:StatisticsWidgetButton
    FOR    ${polarization}    ${expression}    IN    Stokes Q    q    Plinear    np.hypot(q, u)    Pangle    np.degrees(np.arctan2(u, q)) / 2
        ${expected}=    Get Statistics Of Pixels    ${expression}    ${EMPTY}    q=${TEST_FOLDER}/pol_Q.fits    u=${TEST_FOLDER}/pol_U.fits
        Select In Statistics Widget    polarization    ${polarization}
        Run Keyword And Continue On Failure    Statistics Should Have Numbers    @{expected}
    END
    Click Element    data:testid:stats-0-header-close-button
    # after Stokes I, Q and U
    Go To Next Polarization    3
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Plinear
    Cursor Values Should Be    np.hypot(q, u)    folder=${TEST_FOLDER}    q=pol_Q.fits    u=pol_U.fits
    [Teardown]    Teardown Load Image Test


Survey Cube With Planes Of Intensity And Spectral Index
    [Documentation]    Surveys with MeerKAT have cubes in which the first plane is the intensity, the second one is the spectral index, and the others are the
    ...                sub-bands. The third axis has the type SPECLNMF, and the file is compressed. The intensity is shown as a contour on the spectral index.
    [Setup]    Setup Generated Image Test
    Create File    ${PRIVATE_HOME}/${CONFIG}/preferences.json
    ...    {"version": 2, "telemetryConsentShown": true, "telemetryMode": "none", "colormap": "greys", "contourThickness": 3}
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    # a source with the radii 20 and 12 pixels at a half of the maximum. The index goes from -0.9 to -0.5, and is blank where the source is faint
    ${intensity}=    Set Variable    0.01 * np.exp(-np.log(2) * (((x - 50) / 20) ** 2 + ((y - 40) / 12) ** 2))
    ${index}=    Set Variable    (-0.9 + 0.004 * x)
    ${planes}=    Set Variable    [${intensity}, np.where(${intensity} > 0.0005, ${index}, np.nan), *[${intensity} * f ** ${index} for f in (0.7, 0.83, 1, 1.24)]]
    Create FITS File    ${TEST_FOLDER}/survey.fits    -32    np.array([plane[0, 0] for plane in ${planes}])    100    80    6    1    &{SKY_IMAGE_HEADER}
    ...    BMAJ=0.004    BMIN=0.004    BPA=0.0    CTYPE3='SPECLNMF'    CRVAL3=1.29505E9    CRPIX3=1.0    CDELT3=1E7    CTYPE4='STOKES'    CRVAL4=1.0    CRPIX4=1.0    CDELT4=1.0
    ...    NTERM=2    NSPEC=4    RESTFREQ=0.0    FREQ0001=9.065E8    FREQ0002=1.0749E9    FREQ0003=1.29505E9    FREQ0004=1.6059E9
    Evaluate    pathlib.Path($TEST_FOLDER, 'survey.fits.gz').write_bytes(gzip.compress(pathlib.Path($TEST_FOLDER, 'survey.fits').read_bytes()))    modules=gzip,pathlib
    Load Generated Image    survey.fits.gz
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Cursor Values Should Be    a[0]    folder=${TEST_FOLDER}    a=survey.fits
    # the values of a pixel in all planes
    Create Point Region    60    44
    Click Element    id:SpectralProfilerButton
    ${values}=    Get Values In Image    ${TEST_FOLDER}/survey.fits    image[0, :, 44, 60]
    Spectral Profile Should Be    y=${values}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    Show Widget    region-list-0
    Delete All Regions
    Show Contours    0.005    color=0000FF
    # the same file again, with the plane of the spectral index
    Load Generated Image    survey.fits.gz    Append Image    Append
    Click Matching Button    1    XY
    Matching Should Be    XY=reference,matched
    Go To Channel    1
    Cursor Values Should Be    a[1]    folder=${TEST_FOLDER}    a=survey.fits
    Click Element    id:StatisticsWidgetButton
    ${expected}=    Get Statistics Of Pixels    a[1]    ${EMPTY}    a=${TEST_FOLDER}/survey.fits
    Statistics Should Have Numbers    @{expected}
    Click Element    data:testid:stats-0-header-close-button
    Zoom Image To Fit
    Mouse Over    data:testid:image-view-header-title
    Sleep    1
    Capture Element Screenshot    ${STAGE}    ${TEST_FOLDER}/index.png
    ${center}    ${zoom}=    Get Screen Positions    ${{[(50, 40)]}}
    ${ellipse}=    Get Ellipse Path    @{center}[0]    ${{20 * $zoom}}    ${{12 * $zoom}}
    Color Should Follow Paths    ${TEST_FOLDER}/index.png    0,0,255    ${{[$ellipse]}}    tolerance=3
    [Teardown]    Teardown Load Image Test


Cube With Blank First Channels
    [Documentation]    Channels with interference are blank in many cubes, often the first ones. The channel that is shown first has no values then. The other ones
    ...                must have the right clip values, statistics and colors after that, and the profile the right channels.
    [Setup]    Setup Generated Image Test
    # the channels 0 to 3 and 7 are blank
    ${channel}=    Set Variable    np.indices(x.shape)[0]
    ${source}=    Set Variable    (1 + 0.1 * ${channel}) * np.exp(-((x - 40) ** 2 + (y - 30) ** 2) / 300)
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    np.where(np.isin(${channel}, [0, 1, 2, 3, 7]), np.nan, ${source})    100    80    12    &{SKY_IMAGE_HEADER}
    ...    &{FREQUENCY_AXIS}
    Create FITS File    ${TEST_FOLDER}/channel_5.fits    -32    1.5 * np.exp(-((x - 40) ** 2 + (y - 30) ** 2) / 300)    100    80    &{SKY_IMAGE_HEADER}
    # the picture of the channel as an image
    Load Generated Image    channel_5.fits
    Capture Channel    reference
    ${levels}=    Get Clip Values
    Load Generated Image    cube.fits
    Hover Over Image    0    0
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    NaN
    Click Element    id:StatisticsWidgetButton
    ${statistics}=    Get Statistics
    Should Not Contain    ${{str($statistics.get('Max', 'NaN'))}}    Jy
    Go To Channel    5
    @{expected}=    Get Statistics Of Pixels    a    Jy/beam    a=${TEST_FOLDER}/channel_5.fits
    Statistics Should Be    @{expected}    tolerance=1e-6
    Click Element    data:testid:stats-0-header-close-button
    Cursor Values Should Be    a[5]    folder=${TEST_FOLDER}    a=cube.fits
    ${values}=    Get Clip Values
    Numbers Should Be Close    ${values}    ${levels}    1e-5
    Capture Channel    channel
    Images Should Show The Same    ${TEST_FOLDER}/channel.png    ${TEST_FOLDER}/reference.png
    # another blank channel, and the next one
    Go To Channel    2
    Hover Over Image    0    0
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    NaN
    Go To Channel    1
    Cursor Values Should Be    a[8]    folder=${TEST_FOLDER}    a=cube.fits
    # the profile only has the channels with values
    Create Point Region    40    30
    Click Element    id:SpectralProfilerButton
    ${x}    ${y}    ${labels}=    Wait Until Keyword Succeeds    5s    0.3s    Export Spectral Profile
    ${valid}=    Evaluate    [(a, b) for a, b in zip($x, $y) if b == b]
    Numbers Should Be Close    ${{[a for a, b in $valid]}}    ${{[100 + 0.001 * i for i in (4, 5, 6, 8, 9, 10, 11)]}}    1e-9
    Numbers Should Be Close    ${{[b for a, b in $valid]}}    ${{[1 + 0.1 * i for i in (4, 5, 6, 8, 9, 10, 11)]}}    1e-6
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Create Polarization Images
    [Documentation]    Create images of Stokes Q and U, and a cube with the same pixels and Stokes I. The arguments are the sizes of the axes of the cube after
    ...                the first two, and their cards in the header.
    [Arguments]    @{sizes}    &{axes}
    ${blank}=    Set Variable    (x - 70) ** 2 + (y - 50) ** 2 < 100
    ${noise}=    Set Variable    np.random.default_rng(SEED).normal(0, 1, (80, 100))
    FOR    ${stokes}    ${seed}    IN    Q    1    U    2
        Create FITS File    ${TEST_FOLDER}/pol_${stokes}.fits    -32    np.where(${blank}, np.nan, ${noise.replace('SEED', '${seed}')})    100    80    &{SKY_IMAGE_HEADER}
    END
    ${planes}=    Set Variable    np.stack([np.full((80, 100), 5.0), ${noise.replace('SEED', '1')}, ${noise.replace('SEED', '2')}]).reshape(x.shape)
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    np.where(${blank}, np.nan, ${planes})    100    80    @{sizes}    &{SKY_IMAGE_HEADER}    &{axes}

Setup HiPS Test
    [Documentation]    Start the server, and set it as the proxy of the backend. The environment of this robot process stays as it is.
    ${address}=    Start HiPS Server
    Set Test Variable    ${CARTA_PROCESS}    https_proxy=${address} no_proxy= NO_PROXY= ${CARTA_PROCESS}
    Setup Generated Image Test

Open HiPS Query
    Click Element    data:testid:online-data-query-dialog-button
    Click Element    //*[@role="tab" and normalize-space()="HiPS Survey"]
    Wait Until Element Is Visible    ${HIPS_PANEL}

Fill HiPS Survey
    [Arguments]    ${survey}
    Input Text    css:.hips-query-panel .survey-input input    ${survey}
    Press Keys    None    TAB

Fill HiPS Form
    [Documentation]    The arguments are the placeholder or the label of an input field and the value, such as "Width=40".
    [Arguments]    @{values}
    FOR    ${item}    IN    @{values}
        ${label}    ${value}=    Split String    ${item}    =
        Fill Input Field    ${{$HIPS_FIELD.replace('LABEL', $label)}}    ${value}
    END

HiPS Query Should Be Possible
    [Arguments]    ${expected}
    ${class}=    Get Element Attribute    ${HIPS_PANEL}//a[normalize-space()="Query"]    class
    Should Be Equal    ${{'bp6-disabled' not in $class}}    ${expected}    msg=The button "Query" is wrong

Send HiPS Query
    HiPS Query Should Be Possible    ${True}
    Click Element    ${HIPS_PANEL}//a[normalize-space()="Query"]
    Wait Until Page Does Not Contain Element    ${HIPS_PANEL}    timeout=20

HiPS Request Should Be
    [Arguments]    &{expected}
    ${requests}=    Get HiPS Requests
    Length Should Be    ${requests}    1
    # the service does not use the coordinates if there is an object
    IF    'object' in $expected    Remove From Dictionary    ${requests}[0]    ra    dec
    Dictionaries Should Be Equal    ${requests}[0]    ${expected}

Polarizations In Dialog Should Be
    [Documentation]    Check the polarizations of the files in the dialog, and whether they can be loaded.
    [Arguments]    @{expected}    ${button}=on
    Wait Until Keyword Succeeds    10s    0.2s    Polarizations In Dialog Should Be Now    ${expected}    ${button}

Polarizations In Dialog Should Be Now
    [Arguments]    ${expected}    ${button}
    ${elements}=    Get WebElements    css:[data-testid^="stokes-table-dropdown-"]
    ${actual}=    Evaluate    [element.text for element in $elements]
    Should Be Equal    ${actual}    ${expected}
    ${class}=    Get Element Attribute    data:testid:load-hypercube-button    class
    Should Be Equal    ${{'off' if 'bp6-disabled' in $class else 'on'}}    ${button}

Select Polarization In Dialog
    [Arguments]    ${row}    ${polarization}
    Click Element    data:testid:stokes-table-dropdown-${row}
    Click Element    //*[contains(@class, "catalog-select")]//*[normalize-space(text())="${polarization}"]

Get Colors Of Image Panel
    [Documentation]    Return red, green and blue of the pixels in the middle of the panel as an array.
    [Arguments]    ${panel}
    ${key}=    Generate Random String    8
    ${file}=    Set Variable    ${OUTPUT_DIR}/panel_${key}.png
    Mouse Over    data:testid:image-view-header-title
    Sleep    0.7
    Capture Element Screenshot    css:#image-panel-${panel} .region-stage    ${file}
    ${colors}=    Evaluate    numpy.asarray(PIL.Image.open($file).convert('RGB')).astype(int)[60:-40, 60:-60]    modules=numpy,PIL.Image
    Remove File    ${file}
    RETURN    ${colors}

Get Clip Values
    [Documentation]    Return the clip values of the active image.
    Sleep    0.5
    ${minimum}=    Get Element Attribute    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value
    ${maximum}=    Get Element Attribute    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value
    RETURN    ${{[float($minimum), float($maximum)]}}

Capture Channel
    [Documentation]    Take a screenshot of the image without the text on it.
    [Arguments]    ${name}
    Mouse Over    data:testid:image-view-header-title
    Sleep    0.7
    Execute Javascript    document.querySelectorAll('[data-testid="viewer-cursor-info-bar"]').forEach(bar => bar.style.visibility = 'hidden');
    Capture Element Screenshot    ${STAGE}    ${TEST_FOLDER}/${name}.png
    Execute Javascript    document.querySelectorAll('[data-testid="viewer-cursor-info-bar"]').forEach(bar => bar.style.visibility = '');
