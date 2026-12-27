*** Settings ***
Documentation     Test pv generator features
...               The tests from "Values And Axes Of PV Image" on compare the PV images with the pixels in the image files.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Suite Setup       Use Private Download Folder
Suite Teardown    Remove Private Download Folder


*** Variables ***
${CO_CUBE}    CO_6_5_z20_cube.fits
${CO_CUBE_2}    CO_5_4_z20_cube.fits
${IQUV_CUBE}    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits
# CO_6_5_z20_cube.fits has 51 x 51 pixels and 31 channels. This is the frequency of its first channel and the channel width in GHz
${CO_FREQUENCY}    32.85432229524
${CO_CHANNEL_WIDTH}    0.005
# the PV image of the line from (10, 25) to (40, 25). The first pixel is the end of the line
${CO_PV}    image[:, 25, 40:9:-1]

${PV_WIDGET}    //*[@data-testid="pv-generator-0-content"]
${PV_PREVIEW}    //*[@data-testid="pv-generator-0-pv-preview-0-content"]

*** Test Cases ***
Narrow-field PV Image Generation
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    # create a line region at the view center via the shortcut button
    Click Element    ${LINE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    # enable region config dialog and set up the line region
    Double Click Element    ${VIEWER_DIV}
    Click Element    //*[contains(text(), "Image")]
    Press Keys    (//input[@placeholder="X Coordinate"])[3]    DELETE
    Input Text    (//input[@placeholder="X Coordinate"])[3]    54
    Press Keys    (//input[@placeholder="Y Coordinate"])[3]    DELETE
    Input Text    (//input[@placeholder="Y Coordinate"])[3]    33
    Press Keys    //input[@placeholder="Length"]    DELETE
    Input Text    //input[@placeholder="Length"]    62
    Press Keys    //input[@placeholder="P.A."]    DELETE
    Input Text    //input[@placeholder="P.A."]    315
    Click Element    //*[contains(text(), "Image")]
    Click Element    data:testid:region-dialog-header-close-button
    Click Element    id:PVGeneratorButton
    # select the line region as the pv cut
    Click Element    ${PV_GENERATOR_PV_CUT_REGION_DROPDOWN}
    Click Element    //*[@data-testid="pv-generator-pv-cut-region-dropdown"]/option[contains(text(), "Region 1")]
    # select axes order
    Click Element    //option[contains(text(), "X-axis: Spatial, Y-axis: Spectral")]
    Click Element    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Does Not Contain    Generating PV    timeout=5
    Click Element    ${PV_GENERATOR_CLOSE_BUTTON}
    Change Raster Colormap    tab10
    Element Should Contain    ${VIEWER_TAB_TITLE}    S255_CH3CN_subcube_pv.fits
    Click Element    ${FILE_HEADER_DIALOG_BUTTON}
    # go to the file info tab and check context
    Click Element    data:testid:file-information-tab-title
    Element Should Contain     ${FILE_INFO_TEXT}    S255_CH3CN_subcube_pv.fits
    Element Should Contain     ${FILE_INFO_TEXT}    [63, 251, 1]
    Click Element    ${FILE_HEADER_DIALOG_CLOSE_BUTTON}
    #Sleep    0.5
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    # generate a point region
    Click Element    ${POINT_REGION_SHORTCUT_BUTTON}
    Click Element At Coordinates    ${VIEWER_DIV}    200    0
    Element Should Contain    ${SPATIAL_PROFILER_CURSOR_INFO}    Data: (WCS: 0.02507143, Image: 33 px, 6.28957e-2)
    Element Should Contain    ${SPATIAL_PROFILER_CURSOR_INFO_Y}    Data: (WCS: -288.7972, Image: 115 px, 6.28957e-2)
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    604,71,729,25
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    604,155,729,25
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    604,180,729,25
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    604,248,729,25
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    573,69,729,25
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Wide-field PV Image Generation
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    Gaussian_array_wide.fits
    # create a line region at the view center via the shortcut button
    Click Element    ${LINE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    # enable region config dialog and set up the line region
    Double Click Element    ${VIEWER_DIV}
    Click Element    //*[contains(text(), "Image")]
    Press Keys    (//input[@placeholder="X Coordinate"])[3]    DELETE
    Input Text    (//input[@placeholder="X Coordinate"])[3]    268
    Press Keys    (//input[@placeholder="Y Coordinate"])[3]    DELETE
    Input Text    (//input[@placeholder="Y Coordinate"])[3]    192
    Press Keys    //input[@placeholder="Length"]    DELETE
    Input Text    //input[@placeholder="Length"]    400
    Press Keys    //input[@placeholder="P.A."]    DELETE
    Input Text    //input[@placeholder="P.A."]    90
    Click Element    //*[contains(text(), "Image")]
    Click Element    data:testid:region-dialog-header-close-button
    Click Element    id:PVGeneratorButton
    # select the line region as the pv cut
    Click Element    ${PV_GENERATOR_PV_CUT_REGION_DROPDOWN}
    Click Element    //*[@data-testid="pv-generator-pv-cut-region-dropdown"]/option[contains(text(), "Region 1")]
    # select axes order
    Click Element    //option[contains(text(), "X-axis: Spatial, Y-axis: Spectral")]
    Click Element    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Does Not Contain    Generating PV    timeout=30
    Click Element    ${PV_GENERATOR_CLOSE_BUTTON}
    Change Raster Colormap    tab10
    #Sleep    0.5
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Click Element    ${POINT_REGION_SHORTCUT_BUTTON}
    Click Element At Coordinates    ${VIEWER_DIV}    200    0
    Element Should Contain    ${SPATIAL_PROFILER_CURSOR_INFO}    Data: (WCS: 0.9831633, Image: 332 px, -2.63311e-4)
    Element Should Contain    ${SPATIAL_PROFILER_CURSOR_INFO_Y}    Data: (WCS: 123.5346, Image: 58 px, -2.63311e-4)
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    475,215,729,25
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    546,215,729,25
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    617,215,729,25
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    687,215,729,25
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    463,215,729,25
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


PV Image Generation Cancellation And Rerequest
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    Gaussian_array_wide.fits
    # create a line region at the view center via the shortcut button
    Click Element    ${LINE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    # enable region config dialog and set up the line region
    Double Click Element    ${VIEWER_DIV}
    Click Element    //*[contains(text(), "Image")]
    Press Keys    (//input[@placeholder="X Coordinate"])[3]    DELETE
    Input Text    (//input[@placeholder="X Coordinate"])[3]    268
    Press Keys    (//input[@placeholder="Y Coordinate"])[3]    DELETE
    Input Text    (//input[@placeholder="Y Coordinate"])[3]    192
    Press Keys    //input[@placeholder="Length"]    DELETE
    Input Text    //input[@placeholder="Length"]    400
    Press Keys    //input[@placeholder="P.A."]    DELETE
    Input Text    //input[@placeholder="P.A."]    90
    Click Element    //*[contains(text(), "Image")]
    Click Element    data:testid:region-dialog-header-close-button
    Click Element    id:PVGeneratorButton
    # select the line region as the pv cut
    Click Element    ${PV_GENERATOR_PV_CUT_REGION_DROPDOWN}
    Click Element    //*[@data-testid="pv-generator-pv-cut-region-dropdown"]/option[contains(text(), "Region 1")]
    # select axes order
    Click Element    //option[contains(text(), "X-axis: Spatial, Y-axis: Spectral")]
    Click Element    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Contains    Generating PV    timeout=5
    Sleep    2.5
    Click Element    //*[contains(text(), "Cancel")]
    #Sleep    1
    Click Element    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Does Not Contain    Generating PV    timeout=30
    Click Element    ${PV_GENERATOR_CLOSE_BUTTON}
    Change Raster Colormap    tab10
    #Sleep    0.5
    Click Element    ${POINT_REGION_SHORTCUT_BUTTON}
    Click Element At Coordinates    ${VIEWER_DIV}    200    0
    Element Should Contain    ${SPATIAL_PROFILER_CURSOR_INFO}    Data: (WCS: 0.9831633, Image: 332 px, -2.63311e-4)
    Element Should Contain    ${SPATIAL_PROFILER_CURSOR_INFO_Y}    Data: (WCS: 123.5346, Image: 58 px, -2.63311e-4)
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    475,215,729,25
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    546,215,729,25
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    617,215,729,25
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    687,215,729,25
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    463,215,729,25    
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


PV Image Generation Repeat
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    Click Element    ${LINE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    Click Element    //*[contains(text(), "Image")]
    Press Keys    (//input[@placeholder="X Coordinate"])[3]    DELETE
    Input Text    (//input[@placeholder="X Coordinate"])[3]    54
    Press Keys    (//input[@placeholder="Y Coordinate"])[3]    DELETE
    Input Text    (//input[@placeholder="Y Coordinate"])[3]    33
    Press Keys    //input[@placeholder="Length"]    DELETE
    Input Text    //input[@placeholder="Length"]    62
    Press Keys    //input[@placeholder="P.A."]    DELETE
    Input Text    //input[@placeholder="P.A."]    315
    Click Element    //*[contains(text(), "Image")]
    Click Element    data:testid:region-dialog-header-close-button
    Click Element    id:PVGeneratorButton
    # select the line region as the pv cut
    Click Element    ${PV_GENERATOR_PV_CUT_REGION_DROPDOWN}
    Click Element    //*[@data-testid="pv-generator-pv-cut-region-dropdown"]/option[contains(text(), "Region 1")]
    # select axes order
    Click Element    //option[contains(text(), "X-axis: Spatial, Y-axis: Spectral")]
    Click Element    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Does Not Contain    Generating PV    timeout=5
    Click Element    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Does Not Contain    Generating PV    timeout=5
    Click Element    ${PV_GENERATOR_CLOSE_BUTTON}
    Sleep    1
    Change Raster Colormap    tab10
    ${key}=    Generate Random String    8
    # this sleep is required to let the viewer size popup in the viewer go away
    Sleep    0.8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    604,71,729,25
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    604,155,729,25
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    604,180,729,25
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    604,248,729,25
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    573,69,729,25
    Set Selenium Speed    ${DELAY}
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Capture Element Screenshot    ${VIEWER_DIV}    check2_${key}.png
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Capture Element Screenshot    ${VIEWER_DIV}    check3_${key}.png
    PNG Images Should Be Different    check_${key}.png    check2_${key}.png
    PNG Images Should Be Identical    check_${key}.png    check3_${key}.png
    Remove Files    check_${key}.png    check2_${key}.png    check3_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



PV Image Generation With Matched Cubes
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Click Element    ${LINE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    Click Element    //*[contains(text(), "Image")]
    Press Keys    (//input[@placeholder="X Coordinate"])[3]    DELETE
    Input Text    (//input[@placeholder="X Coordinate"])[3]    245
    Press Keys    (//input[@placeholder="Y Coordinate"])[3]    DELETE
    Input Text    (//input[@placeholder="Y Coordinate"])[3]    506
    Press Keys    //input[@placeholder="Length"]    DELETE
    Input Text    //input[@placeholder="Length"]    141
    Press Keys    //input[@placeholder="P.A."]    DELETE
    Input Text    //input[@placeholder="P.A."]    124
    Click Element    //*[contains(text(), "Image")]
    Click Element    data:testid:region-dialog-header-close-button
    Append Image    M17_SWex.hdf5
    Mouse Over    ${VIEWER_10_CANVAS}
    # match M17_SWex.hdf5 to M17_SWex.fits via the matching button in the viewer
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Click Element    //*[contains(text(), "Spectral (VRAD) and spatial")]
    Mouse Out    ${VIEWER_DIV}
    Click Element    id:PVGeneratorButton
    # select the line region as the pv cut
    Click Element    ${PV_GENERATOR_PV_CUT_REGION_DROPDOWN}
    Click Element    //*[@data-testid="pv-generator-pv-cut-region-dropdown"]/option[contains(text(), "Region 1")]
    # select axes order
    Click Element    //option[contains(text(), "X-axis: Spatial, Y-axis: Spectral")]
    Click Element    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Does Not Contain    Generating PV    timeout=5
    Click Element    ${PV_GENERATOR_CLOSE_BUTTON}
    # mouse over the generated pv image panel and click the zoom-to-fit button
    Mouse Over    css:#image-panel-0-1 .region-stage
    Click Element    css:#image-panel-0-1 [data-testid="zoom-to-fit-button"]
    Click Element    id:PVGeneratorButton
    # use the image dropdown to select M17_SWex.fits
    Click Element    data:testid:pv-generator-image-dropdown
    Click Element    //*[@data-testid="pv-generator-image-dropdown"]/option[contains(text(), "0: M17_SWex.fits")]
    # use the region dropdown to select Region 1
    Click Element    ${PV_GENERATOR_PV_CUT_REGION_DROPDOWN}
    Click Element    //*[@data-testid="pv-generator-pv-cut-region-dropdown"]/option[contains(text(), "Region 1")]
    # select axes order
    Click Element    //option[contains(text(), "X-axis: Spatial, Y-axis: Spectral")]
    Click Element    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Does Not Contain    Generating PV    timeout=5
    Click Element    ${PV_GENERATOR_CLOSE_BUTTON}
    Mouse Out    ${VIEWER_DIV}
    #Sleep    0.5
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    194,335,573,335
    Click Element    //*[contains(text(), "Animator")]
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex_pv.fits
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.hdf5
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex_pv.hdf5
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex_pv.fits
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser
    

PV Image Generation With Matched Wide-field Cubes
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    Gaussian_array_wide.fits
    Click Element    ${LINE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    Click Element    //*[contains(text(), "Image")]
    Press Keys    (//input[@placeholder="X Coordinate"])[3]    DELETE
    Input Text    (//input[@placeholder="X Coordinate"])[3]    813
    Press Keys    (//input[@placeholder="Y Coordinate"])[3]    DELETE
    Input Text    (//input[@placeholder="Y Coordinate"])[3]    192
    Press Keys    //input[@placeholder="Length"]    DELETE
    Input Text    //input[@placeholder="Length"]    888
    Press Keys    //input[@placeholder="P.A."]    DELETE
    Input Text    //input[@placeholder="P.A."]    90
    Click Element    //*[contains(text(), "Image")]
    Click Element    data:testid:region-dialog-header-close-button
    Append Image    Gaussian_array_wide2.fits
    #Sleep    1
    # match Gaussian_array_wide2.fits to Gaussian_array_wide.fits via the matching button in the viewer
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Click Element    //*[contains(text(), "Spectral (VRAD) and spatial")]
    Mouse Out    ${VIEWER_DIV}
    Click Element    id:PVGeneratorButton
    # select the line region as the pv cut
    Click Element    ${PV_GENERATOR_PV_CUT_REGION_DROPDOWN}
    Click Element    //*[@data-testid="pv-generator-pv-cut-region-dropdown"]/option[contains(text(), "Region 1")]
    # select axes order
    Click Element    //option[contains(text(), "X-axis: Spatial, Y-axis: Spectral")]
    Click Element    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Does Not Contain    Generating PV    timeout=30
    Click Element    ${PV_GENERATOR_CLOSE_BUTTON}
    # mouse over the generated pv image panel and click the zoom-to-fit button
    Mouse Over    css:#image-panel-0-1 .region-stage
    Click Element    css:#image-panel-0-1 [data-testid="zoom-to-fit-button"]
    Change Raster Colormap    tab10
    Click Element    id:PVGeneratorButton
    # use the image dropdown to select Gaussian_array_wide.fits
    Click Element    data:testid:pv-generator-image-dropdown
    Click Element    //*[@data-testid="pv-generator-image-dropdown"]/option[contains(text(), "0: Gaussian_array_wide.fits")]
    # use the region dropdown to select Region 1
    Click Element    ${PV_GENERATOR_PV_CUT_REGION_DROPDOWN}
    Click Element    //*[@data-testid="pv-generator-pv-cut-region-dropdown"]/option[contains(text(), "Region 1")]
    # select axes order
    Click Element    //option[contains(text(), "X-axis: Spatial, Y-axis: Spectral")]
    Click Element    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Does Not Contain    Generating PV    timeout=60
    Click Element    ${PV_GENERATOR_CLOSE_BUTTON}
    Sleep    1
    Change Raster Colormap    tab10
    Mouse Out    ${VIEWER_DIV}
    #Sleep    0.5
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    96,400,475,400
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    143,400,522,400
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    189,400,568,400
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    235,400,614,400
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    281,400,660,400
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    327,400,706,400
    Remove Files    check_${key}.png

    # test workspace snapshot
    Mouse Over    ${VIEWER_11_CANVAS}
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Interactive PV Preview
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    Click Element    ${LINE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="Length"]    DELETE
    Input Text    //input[@placeholder="Length"]    60
    Click Element    //*[contains(text(), "Image")]
    Click Element    data:testid:region-dialog-header-close-button
    Drag And Drop    id:PVGeneratorButton   data:testid:spatial-profiler-0-plot
    # remove unused widgets
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${IMAGE_LIST_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    # define pv cut
    Click Element    ${PV_GENERATOR_PV_CUT_REGION_DROPDOWN}
    Click Element    //*[@data-testid="pv-generator-pv-cut-region-dropdown"]/option[contains(text(), "Region 1")]
    # select axes order
    Click Element    //option[contains(text(), "X-axis: Spatial, Y-axis: Spectral")]
    # enable preview
    Click Element    //a[contains(., "Start preview")]
    # relocate preview widget
    Drag And Drop    data:testid:pv-generator-0-pv-preview-0-header-dock-button    ${X_SPATIAL_PROFILER_TAB}
    # change colormap
    Change Raster Colormap    tab10
    Click Element    ${VIEWER_DIV}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    data:testid:pv-generator-0-pv-preview-0-content    before_${key}.png
    # moving pv cut
    Drag And Drop By Offset    ${VIEWER_DIV}    20    50
    Capture Element Screenshot    data:testid:pv-generator-0-pv-preview-0-content    after_${key}.png
    # checking rendered images
    Set Selenium Speed    0
    PNG Images Should Be Different    before_${key}.png    after_${key}.png
    PNG Two Pixels Should Have Matched RGBA    before_${key}.png    262,620,470,482
    PNG Two Pixels Should Have Matched RGBA    after_${key}.png    277,569,470,72
    Remove Files    before_${key}.png    after_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Interactive PV Preview With Customization
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1_subimage.fits
    Click Element    ${LINE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="Length"]    DELETE
    Input Text    //input[@placeholder="Length"]    200
    Click Element    //*[contains(text(), "Image")]
    Click Element    data:testid:region-dialog-header-close-button
    Drag And Drop    id:PVGeneratorButton   data:testid:spatial-profiler-0-plot
    # remove unused widgets
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${IMAGE_LIST_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    # define pv cut
    Click Element    ${PV_GENERATOR_PV_CUT_REGION_DROPDOWN}
    Click Element    //*[@data-testid="pv-generator-pv-cut-region-dropdown"]/option[contains(text(), "Region 1")]
    # switch to radio velocity definition
    Click Element    data:testid:spectral-profiler-coordinate-dropdown
    Click Element    //option[contains(text(), "Radio velocity (km/s)")]
    # define a velocity range
    Input Text    data:testid:pv-generator-spectral-range-from-input    -5
    Input Text    data:testid:pv-generator-spectral-range-to-input    18
    # swap axes
    Click Element    //option[contains(text(), "X-axis: Spectral, Y-axis: Spatial")]
    # downsample cube
    Click Element    data:testid:pv-generator-preview-rebin-xy-input-increment-button
    Click Element    data:testid:pv-generator-preview-rebin-z-input-increment-button
    # enable preview
    Click Element    //a[contains(., "Start preview")]
    # relocate preview widget
    Sleep    0.1
    Drag And Drop    data:testid:pv-generator-0-pv-preview-0-header-dock-button    ${X_SPATIAL_PROFILER_TAB}
    # change colormap
    Change Raster Colormap    tab10
    Click Element    ${VIEWER_DIV}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    data:testid:pv-generator-0-pv-preview-0-content    before_${key}.png
    # zoom the pv preview image
    Mouse Over    data:testid:pv-generator-0-pv-preview-0-content
    Click Element    data:testid:pv-zoom-axis-button
    Click Element    //*[contains(text(), "X Axis")]
    # this is a workaround for zooming in due to testid conflict between the main viewer and the pv preview viewer
    Click Element At Coordinates    data:testid:pv-zoom-axis-button    16    0
    # moving pv cut
    Drag And Drop By Offset    ${VIEWER_DIV}    -20    20
    Capture Element Screenshot    data:testid:pv-generator-0-pv-preview-0-content    after_${key}.png
    # generate full resolution PV
    Click Element    data:testid:pv-generator-0-header-title
    Click Element    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Does Not Contain    Generating PV    timeout=30
    # change colormap
    Change Raster Colormap    tab10
    # make pv preview widget active
    Click Element    data:testid:pv-generator-0-pv-preview-0-header-title
    Capture Page Screenshot    final_${key}.png
    # checking rendered images
    Set Selenium Speed    0
    PNG Images Should Be Different    before_${key}.png    after_${key}.png
    PNG Two Pixels Should Have Matched RGBA    before_${key}.png   246,356,470,212
    PNG Two Pixels Should Have Matched RGBA    after_${key}.png    185,155,475,582
    PNG Two Pixels Should Have Matched RGBA    final_${key}.png    624,257,1091,365
    PNG Two Pixels Should Have Matched RGBA    final_${key}.png    542,286,970,409
    Remove Files    before_${key}.png    after_${key}.png    final_${key}.png

    # test workspace snapshot
    Mouse Over    ${VIEWER_10_CANVAS}
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Values And Axes Of PV Image
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${CO_CUBE}
    Create Line Region    10    25    40    25
    Select PV Cut    Region 1
    Set Average Width    1
    Generate PV Image    CO_6_5_z20_cube_pv.fits
    PV Image Should Be    ${CO_CUBE}    ${CO_PV}    14    15
    PV Header Should Be    NAXIS1=31    NAXIS2=31    BUNIT=Jy/beam
    ...    CTYPE1=OFFSET    CUNIT1=arcsec    CRPIX1=16    CRVAL1=0    CDELT1=0.15
    ...    CTYPE2=FREQ    CUNIT2=Hz    CRPIX2=1    CRVAL2=${{${CO_FREQUENCY} * 1e9}}    CDELT2=${{${CO_CHANNEL_WIDTH} * 1e9}}
    Select Axes Order    X-axis: Spectral, Y-axis: Spatial
    Generate PV Image    CO_6_5_z20_cube_pv.fits
    PV Image Should Be    ${CO_CUBE}    ${CO_PV}.T    15    14
    PV Header Should Be    NAXIS1=31    NAXIS2=31
    ...    CTYPE1=FREQ    CRPIX1=1    CRVAL1=${{${CO_FREQUENCY} * 1e9}}    CDELT1=${{${CO_CHANNEL_WIDTH} * 1e9}}
    ...    CTYPE2=OFFSET    CRPIX2=16    CRVAL2=0    CDELT2=0.15
    [Teardown]    Teardown PV Test


Spectral Range Of PV Image
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${CO_CUBE}
    Create Line Region    10    25    40    25
    Select PV Cut    Region 1
    Set Average Width    1
    # the channels 5 to 12
    ${from}=    Get Frequency Of Channel    5
    ${to}=    Get Frequency Of Channel    12
    Set Spectral Range    ${from}    ${to}
    PV Image Should Have Channels 5 To 12
    # the order does not matter
    Set Spectral Range    ${to}    ${from}
    PV Image Should Have Channels 5 To 12
    # the same channels in radio velocity
    Select From List By Label    ${PV_WIDGET}//*[@data-testid="spectral-profiler-coordinate-dropdown"]    Radio velocity (km/s)
    ${from}=    Get Velocity    ${from}
    ${to}=    Get Velocity    ${to}
    Set Spectral Range    ${from}    ${to}
    PV Image Should Have Channels 5 To 12
    # a range needs at least two channels
    Set Spectral Range    ${from}    ${from}
    PV Buttons Should Be    generate=${False}    preview=${False}
    Set Spectral Range    ${from}    ${to}
    PV Buttons Should Be    generate=${True}    preview=${True}
    [Teardown]    Teardown PV Test


PV Image Of Polyline
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${CO_CUBE}
    Create Polyline Region With Points    10    10    40    10    40    40
    Select PV Cut    Region 1
    Set Average Width    1
    # only a line can have a preview
    PV Buttons Should Be    generate=${True}    preview=${False}
    Generate PV Image    CO_6_5_z20_cube_pv.fits
    # a polyline starts with its first point, and the corner is not repeated
    PV Image Should Be    ${CO_CUBE}    np.concatenate([image[:, 10, 10:41], image[:, 11:41, 40]], axis=1)    45    15
    PV Header Should Be    NAXIS1=61    NAXIS2=31    CTYPE1=DISTANCE    CUNIT1=arcsec    CRPIX1=1    CRVAL1=0    CDELT1=0.15
    [Teardown]    Teardown PV Test


Blank Pixels In PV Image
    [Setup]    Setup PV Test
    # 11 of the 20 pixels in the row are NaN in each channel
    Open Image With PV Generator    small_perplanebeam.fits
    Create Line Region    1    8    17    8
    Select PV Cut    Region 1
    Set Average Width    1
    Generate PV Image    small_perplanebeam_pv.fits
    PV Image Should Be    small_perplanebeam.fits    image[:, 8, 17:0:-1]    8    5

    # a line which starts outside the image. The first pixel outside is not checked, since CARTA repeats the pixel at the border
    Load Image    ${CO_CUBE}
    Create Line Region    -10    25    20    25
    Select Image Of PV Cut    0: ${CO_CUBE}
    Select PV Cut    Region 1
    Set Average Width    1
    Generate PV Image    CO_6_5_z20_cube_pv.fits
    Create Point Region    5    15
    ${row}=    Get PV Profile    X
    Length Should Be    ${row}    31
    ${expected}=    Get Expected Values    ${CO_CUBE}    image[15, 25, 20::-1]
    Values Should Match    ${row}[:21]    ${expected}    1e-5
    Values Should Match    ${row}[22:]    ${{[float('nan')] * 9}}    0
    [Teardown]    Teardown PV Test


PV Image Of Polarizations
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${IQUV_CUBE}
    Create Line Region    3    11    19    11
    # the number of clicks to get to the next polarization. The order is I, Q, U, V, Ptotal, Plinear
    FOR    ${clicks}    ${expression}    IN
    ...    0    image[0]
    ...    1    image[1]
    ...    2    image[3]
    ...    2    np.hypot(image[1], image[2])
        Go To Next Polarization    ${clicks}
        Select PV Cut    Region 1
        Set Average Width    1
        Generate PV Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage_pv.fits
        PV Image Should Be    ${IQUV_CUBE}    ${expression}\[:, 11, 19:2:-1]    8    6    tolerance=1e-7
    END
    [Teardown]    Teardown PV Test


Keep Previous PV Images
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${CO_CUBE}
    Create Line Region    10    25    40    25
    Select PV Cut    Region 1
    Set Average Width    1
    Generate PV Image    CO_6_5_z20_cube_pv.fits
    # the image is replaced
    Generate PV Image    CO_6_5_z20_cube_pv.fits
    Images Should Be    ${CO_CUBE}    CO_6_5_z20_cube_pv.fits
    Toggle Keep Previous PV Images
    Set Average Width    3
    Generate PV Image    CO_6_5_z20_cube_pv1.fits
    Generate PV Image    CO_6_5_z20_cube_pv2.fits
    Images Should Be    ${CO_CUBE}    CO_6_5_z20_cube_pv.fits    CO_6_5_z20_cube_pv1.fits    CO_6_5_z20_cube_pv2.fits
    # all of them are closed
    Toggle Keep Previous PV Images
    Set Average Width    1
    Generate PV Image    CO_6_5_z20_cube_pv.fits
    Images Should Be    ${CO_CUBE}    CO_6_5_z20_cube_pv.fits
    PV Image Should Be    ${CO_CUBE}    ${CO_PV}    14    15
    [Teardown]    Teardown PV Test


PV Image Of Matched Cube With Another Grid
    [Documentation]    The first cube is a part of the second one: its pixel (x, y) is the pixel (x + 72, y + 97).
    [Setup]    Setup PV Test
    Open Image With PV Generator    HD163296_CO_2_1_subimage.fits
    Create Line Region    120    120    160    120
    Append Image    HD163296_CO_2_1.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    css:#image-panel-0-0 [data-testid="match-button"]
    Click Element    //*[contains(text(), "Spectral (VRAD) and spatial")]
    # the line belongs to both cubes
    Select Image Of PV Cut    1: HD163296_CO_2_1.fits
    Select PV Cut    Region 1
    Set Average Width    1
    Generate PV Image    HD163296_CO_2_1_pv.fits
    PV Image Should Be    HD163296_CO_2_1.fits    image[0, :, 217, 232:191:-1]    20    125
    PV Header Should Be    NAXIS1=41    NAXIS2=250    CRPIX1=21    CDELT1=0.05
    [Teardown]    Teardown PV Test


Conditions To Generate PV Image
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${CO_CUBE}
    PV Buttons Should Be    generate=${False}    preview=${False}
    Create Line Region    10    25    40    25
    # a rectangle cannot be the cut
    Create Rectangle Region    25    25    21    21
    Options In PV Generator Should Be    ${PV_WIDGET}//*[@data-testid="pv-generator-pv-cut-region-dropdown"]    None    Region 1
    PV Buttons Should Be    generate=${False}    preview=${False}
    Select PV Cut    Region 1
    PV Buttons Should Be    generate=${True}    preview=${True}

    # the line is outside the image, or in one pixel
    Move Line Region    -20    10    -10    25
    PV Buttons Should Be    generate=${False}    preview=${False}
    Move Line Region    20    20    20.2    20.2
    PV Buttons Should Be    generate=${False}    preview=${False}
    Mouse Over    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Contains    Line/Polyline region is not in one pixel.
    # a part of the line is enough
    Move Line Region    -10    25    20    25
    PV Buttons Should Be    generate=${True}    preview=${True}

    # not while the animation is playing
    Show Widget    animator-0
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    PV Buttons Should Be    generate=${False}    preview=${False}
    Show Widget    animator-0
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    PV Buttons Should Be    generate=${True}    preview=${True}

    # the wavelength is not linear
    Load Image    manga-7443-12703-LOGCUBE.fits
    Create Line Region    10    25    40    25
    Select PV Cut    Region 1
    PV Buttons Should Be    generate=${False}    preview=${False}
    Mouse Over    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Contains    Not available for nonlinear spectral axes
    [Teardown]    Teardown PV Test


Values Of PV Preview
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${CO_CUBE}
    Create Line Region    10    25    40    25
    Select PV Cut    Region 1
    Set Average Width    1
    Start PV Preview
    PV Preview Should Be    ${CO_CUBE}    ${CO_PV}
    # the preview follows the line
    Move Line Region    10    20    40    20
    PV Preview Should Be    ${CO_CUBE}    image[:, 20, 40:9:-1]
    # the other settings need another click
    Select Axes Order    X-axis: Spectral, Y-axis: Spatial
    Start PV Preview    is_new=${False}
    PV Preview Should Be    ${CO_CUBE}    image[:, 20, 40:9:-1].T
    [Teardown]    Teardown PV Test


Rebin And Region Of PV Preview
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${CO_CUBE}
    # the line and the channels fit to blocks of 3 x 3 pixels and 2 channels
    Create Line Region    9    24    45    24
    Create Rectangle Region    25    25    21    21
    Select PV Cut    Region 1
    Set Average Width    1
    ${from}=    Get Frequency Of Channel    0
    ${to}=    Get Frequency Of Channel    29
    Set Spectral Range    ${from}    ${to}
    Fill PV Input    ${PV_WIDGET}//*[@data-testid="pv-generator-preview-rebin-z-input"]    2
    Start PV Preview
    PV Preview Should Be    ${CO_CUBE}    image[:30, 24, 45:8:-1].reshape(15, 2, 37).mean(axis=1)
    Fill PV Input    ${PV_WIDGET}//*[@data-testid="pv-generator-preview-rebin-xy-input"]    3
    Start PV Preview    is_new=${False}
    PV Preview Should Be    ${CO_CUBE}    image[:30].reshape(15, 2, 17, 3, 17, 3).mean(axis=(1, 3, 5))[:, 8, 15:2:-1]

    # only the pixels in the rectangle have values. "Blank Pixels In PV Preview" checks the other ones
    Fill PV Input    ${PV_WIDGET}//*[@data-testid="pv-generator-preview-rebin-z-input"]    1
    Fill PV Input    ${PV_WIDGET}//*[@data-testid="pv-generator-preview-rebin-xy-input"]    1
    Select From List By Label    ${PV_WIDGET}//label[starts-with(normalize-space(), "Preview region")]/following-sibling::div//select    Region 2
    Start PV Preview    is_new=${False}
    PV Preview Should Be    ${CO_CUBE}    image[:30, 24, 45:8:-1]    x_offsets=${{[-60, -30, 0, 30, 60]}}
    [Teardown]    Teardown PV Test


Size And Limit Of PV Preview Cube
    [Documentation]    The size is the number of bytes in the cube of 2220 x 384 pixels and 128 channels.
    [Setup]    Setup PV Test
    Open Image With PV Generator    Gaussian_array_wide.fits
    Create Line Region    600    192    1000    192
    Create Rectangle Region    800    192    1110    192
    Select PV Cut    Region 1
    ${size}=    Evaluate    2220 * 384 * 128 * 4 / 1e9
    PV Preview Cube Size Should Be    ${size}
    PV Buttons Should Be    generate=${True}    preview=${True}

    # the default limit is 1 GB
    Set PV Preview Cube Size Limit    0.2
    PV Buttons Should Be    generate=${True}    preview=${False}
    Mouse Over    //a[contains(., "Start preview")]
    Wait Until Page Contains    Preview cube size is less than the threshold (0.2 GB)

    Fill PV Input    ${PV_WIDGET}//*[@data-testid="pv-generator-preview-rebin-xy-input"]    2
    PV Preview Cube Size Should Be    ${{$size / 4}}
    PV Buttons Should Be    generate=${True}    preview=${True}
    Fill PV Input    ${PV_WIDGET}//*[@data-testid="pv-generator-preview-rebin-xy-input"]    1
    Fill PV Input    ${PV_WIDGET}//*[@data-testid="pv-generator-preview-rebin-z-input"]    3
    PV Preview Cube Size Should Be    ${{$size / 3}}
    Fill PV Input    ${PV_WIDGET}//*[@data-testid="pv-generator-preview-rebin-z-input"]    1
    PV Buttons Should Be    generate=${True}    preview=${False}
    Select From List By Label    ${PV_WIDGET}//label[starts-with(normalize-space(), "Preview region")]/following-sibling::div//select    Region 2
    PV Preview Cube Size Should Be    ${{$size / 4}}
    PV Buttons Should Be    generate=${True}    preview=${True}
    [Teardown]    Teardown PV Test


PV Generators Restored From Workspace
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${CO_CUBE}
    Create Line Region    10    25    40    25
    Create Line Region    25    10    25    40
    Create Rectangle Region    25    25    21    21
    # the first widget has a preview and a PV image
    Select PV Cut    Region 1
    Set Average Width    1
    ${from}=    Get Frequency Of Channel    5
    ${to}=    Get Frequency Of Channel    12
    Set Spectral Range    ${from}    ${to}
    Select Axes Order    X-axis: Spectral, Y-axis: Spatial
    Toggle Keep Previous PV Images
    Fill PV Input    ${PV_WIDGET}//*[@data-testid="pv-generator-preview-rebin-xy-input"]    1
    Start PV Preview
    Generate PV Image    CO_6_5_z20_cube_pv.fits
    # the second widget has other settings
    Drag And Drop    id:PVGeneratorButton    data:testid:region-list-0-header-title
    Select Image Of PV Cut    0: ${CO_CUBE}    widget=1
    Select PV Cut    Region 2    widget=1
    Set Average Width    5    widget=1
    Fill PV Input    //*[@data-testid="pv-generator-1-content"]//*[@data-testid="pv-generator-preview-rebin-xy-input"]    3
    Fill PV Input    //*[@data-testid="pv-generator-1-content"]//*[@data-testid="pv-generator-preview-rebin-z-input"]    2
    Two PV Generators Should Have Their Own Settings    ${from}    ${to}

    # the home folder of this test is private, so the workspace is removed with it
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Save Workspace']
    Input Text    //input[@placeholder="Enter workspace name"]    tmp_pv_generators
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Save']
    Dismiss Toast    Workspace saved
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Load Initial Image    ${CO_CUBE}
    Page Should Not Contain Element    data:testid:pv-generator-0-content
    Load Workspace    pv_generators
    Two PV Generators Should Have Their Own Settings    ${from}    ${to}
    [Teardown]    Teardown PV Test


Averaging Across PV Cut
    [Documentation]    The average width should average the pixels across the line. CARTA averages the pixels along the line instead.
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${CO_CUBE}
    Create Line Region    10    25    40    25
    Select PV Cut    Region 1
    # the default width is 3
    Generate PV Image    CO_6_5_z20_cube_pv.fits
    Run Keyword And Continue On Failure    PV Image Should Be    ${CO_CUBE}    image[:, 24:27, 40:9:-1].mean(axis=1)    14    15
    Set Average Width    5
    Generate PV Image    CO_6_5_z20_cube_pv.fits
    Run Keyword And Continue On Failure    PV Image Should Be    ${CO_CUBE}    image[:, 23:28, 40:9:-1].mean(axis=1)    14    15
    [Teardown]    Teardown PV Test


Polarization In PV Header
    [Documentation]    The header should have the polarization of the PV image. CARTA writes another value instead.
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${IQUV_CUBE}
    Create Line Region    3    11    19    11
    # the FITS standard has 1 to 4 for I, Q, U and V
    FOR    ${clicks}    ${value}    IN    0    1    1    2    2    4
        Go To Next Polarization    ${clicks}
        Select PV Cut    Region 1
        Generate PV Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage_pv.fits
        Run Keyword And Continue On Failure    PV Header Should Be    CTYPE3=STOKES    CRVAL3=${value}
    END
    [Teardown]    Teardown PV Test


Unit Of PV Image Of Polarization Angle
    [Documentation]    The unit should be degree. CARTA uses the unit of the cube instead.
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${IQUV_CUBE}
    Create Line Region    3    11    19    11
    # the last polarization
    Show Widget    animator-0
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_LAST_BUTTON}
    Select PV Cut    Region 1
    Set Average Width    1
    Generate PV Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage_pv.fits
    PV Image Should Be    ${IQUV_CUBE}    np.degrees(np.arctan2(image[2], image[1]) / 2)[:, 11, 19:2:-1]    8    6    tolerance=1e-4
    ${header}=    Get PV Header
    Should Match Regexp    ${header}[BUNIT]    ^deg
    [Teardown]    Teardown PV Test


PV Cut Along Polyline With Short Or Outside First Segment
    [Documentation]    The other segment crosses the image, so a PV image can be made. CARTA only checks the first segment, and
    ...                disables the button.
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${CO_CUBE}
    Create Polyline Region With Points    -20    10    -10    25    40    25
    Select PV Cut    Region 1
    Run Keyword And Continue On Failure    PV Buttons Should Be    generate=${True}    preview=${False}
    Set Polyline Points    10    10    10.2    10.2    40    40
    Run Keyword And Continue On Failure    PV Buttons Should Be    generate=${True}    preview=${False}
    [Teardown]    Teardown PV Test


Invalid Spectral Range And Another Image
    [Documentation]    The range is reset when the image changes, so the buttons should be enabled. CARTA keeps them disabled.
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${CO_CUBE}
    Create Line Region    10    25    40    25
    Append Image    ${CO_CUBE_2}
    Create Line Region    10    25    40    25
    Select Image Of PV Cut    0: ${CO_CUBE}
    Select PV Cut    Region 1
    ${from}=    Get Frequency Of Channel    5
    Set Spectral Range    ${from}    ${from}
    PV Buttons Should Be    generate=${False}    preview=${False}
    Select Image Of PV Cut    1: ${CO_CUBE_2}
    Select PV Cut    Region 2
    # the range is the one of the second cube
    ${value}=    Get Value    ${PV_WIDGET}//input[@data-testid="pv-generator-spectral-range-from-input"]
    Should Be Equal As Numbers    ${value}    27.20432229524    precision=6
    PV Buttons Should Be    generate=${True}    preview=${True}
    [Teardown]    Teardown PV Test


PV Generator With Image Without Spectral Axis
    [Documentation]    The buttons should be disabled. CARTA enables them, and nothing happens after a click.
    [Setup]    Setup PV Test
    Open Image With PV Generator    qa_xyProfiler.fits
    Create Line Region    10    25    40    25
    Select PV Cut    Region 1
    PV Buttons Should Be    generate=${False}    preview=${False}
    [Teardown]    Teardown PV Test


Blank Pixels In PV Preview
    [Documentation]    The value of the pixels outside the preview region should be NaN. CARTA shows -3.40282e+38 instead.
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${CO_CUBE}
    Create Line Region    10    25    40    25
    Create Rectangle Region    25    25    11    21
    Select PV Cut    Region 1
    Set Average Width    1
    Select From List By Label    ${PV_WIDGET}//label[starts-with(normalize-space(), "Preview region")]/following-sibling::div//select    Region 2
    Start PV Preview
    PV Preview Should Be    ${CO_CUBE}    np.where(np.abs(np.arange(40, 9, -1) - 25) <= 5, ${CO_PV}, np.nan)    x_offsets=${{[-250, -170, 0, 170, 250]}}
    [Teardown]    Teardown PV Test


Limits Of Average Width
    [Documentation]    The width is an integer from 1 to 20, and the field should show the width that is used. CARTA uses 2 when the
    ...                field shows 25, and it accepts 2.5.
    [Setup]    Setup PV Test
    Open Image With PV Generator    ${CO_CUBE}
    Create Line Region    10    25    40    25
    Select PV Cut    Region 1
    FOR    ${width}    IN    25    0    2.5
        Fill PV Input    ${PV_WIDGET}//label[starts-with(normalize-space(), "Average width")]/following-sibling::div//input    ${width}
        ${value}=    Get Value    ${PV_WIDGET}//label[starts-with(normalize-space(), "Average width")]/following-sibling::div//input
        Run Keyword And Continue On Failure    Should Be True    float($value) in range(1, 21)    msg=The width is ${value} after the input ${width}.
    END
    [Teardown]    Teardown PV Test


Size Of PV Preview Cube In Velocity
    [Documentation]    The whole cube should have the same size in all coordinates. In velocity, the first channel has the largest
    ...                value, and CARTA leaves out two channels.
    [Setup]    Setup PV Test
    Open Image With PV Generator    Gaussian_array_wide.fits
    Create Line Region    600    192    1000    192
    Select PV Cut    Region 1
    ${size}=    Evaluate    2220 * 384 * 128 * 4 / 1e9
    PV Preview Cube Size Should Be    ${size}
    Select From List By Label    ${PV_WIDGET}//*[@data-testid="spectral-profiler-coordinate-dropdown"]    Radio velocity (km/s)
    PV Preview Cube Size Should Be    ${size}
    [Teardown]    Teardown PV Test


Cancel PV Preview
    [Documentation]    There should be no preview after a click on Cancel. CARTA ignores the click in the first PV generator. The
    ...                cube has 7 GB, so that there is time to click.
    [Setup]    Setup PV Test
    Open Image With PV Generator    S255_IR_sci.spw25.cube.I.pbcor.fits
    Create Line Region    900    960    1000    960
    Select PV Cut    Region 1
    Fill PV Input    ${PV_WIDGET}//*[@data-testid="pv-generator-preview-rebin-xy-input"]    3
    Set Selenium Speed    0
    Click Element    //a[contains(., "Start preview")]
    Wait Until Element Is Visible    //*[contains(@class, "task-progress-dialog")]//a[normalize-space()="Cancel"]
    Click Element    //*[contains(@class, "task-progress-dialog")]//a[normalize-space()="Cancel"]
    Wait Until Page Does Not Contain    Generating PV    timeout=60
    Sleep    1
    Page Should Not Contain Element    ${PV_PREVIEW}
    [Teardown]    Teardown PV Test


*** Keywords ***
Setup PV Test
    [Documentation]    CARTA saves the axes order as a preference, so the tests use their own home folder for CARTA.
    Use Private Preferences
    Setup carta_backend And Open Browser To CARTA

Teardown PV Test
    Kill carta_backend And Close Browser
    Remove Private Preferences

Open Image With PV Generator
    [Documentation]    Load an image and show one image at a time. Dock the widget next to the region list, so that it does not
    ...                cover the image and the profiles.
    [Arguments]    ${image}
    Load Initial Image    ${image}
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Drag And Drop    id:PVGeneratorButton    data:testid:region-list-0-header-title
    Wait Until Page Contains Element    ${PV_WIDGET}

Show Widget
    [Arguments]    ${id}
    Click Element    data:testid:${id}-header-title

Fill PV Input
    [Arguments]    ${input}    ${value}
    Scroll Element Into View    ${input}
    Clear Input Field    ${input}
    Press Keys    None    ${value}    TAB

Select Image Of PV Cut
    [Arguments]    ${label}    ${widget}=0
    Show Widget    pv-generator-${widget}
    Select From List By Label    //*[@data-testid="pv-generator-${widget}-content"]//*[@data-testid="pv-generator-image-dropdown"]    ${label}

Select PV Cut
    [Arguments]    ${label}    ${widget}=0
    Show Widget    pv-generator-${widget}
    Select From List By Label    //*[@data-testid="pv-generator-${widget}-content"]//*[@data-testid="pv-generator-pv-cut-region-dropdown"]    ${label}

Set Average Width
    [Arguments]    ${width}    ${widget}=0
    ${input}=    Set Variable    //*[@data-testid="pv-generator-${widget}-content"]//label[starts-with(normalize-space(), "Average width")]/following-sibling::div//input
    Fill PV Input    ${input}    ${width}
    Textfield Value Should Be    ${input}    ${width}

Set Spectral Range
    [Arguments]    ${from}    ${to}
    Fill PV Input    ${PV_WIDGET}//input[@data-testid="pv-generator-spectral-range-from-input"]    ${from}
    Fill PV Input    ${PV_WIDGET}//input[@data-testid="pv-generator-spectral-range-to-input"]    ${to}

Select Axes Order
    [Arguments]    ${label}
    Select From List By Label    ${PV_WIDGET}//select[option[starts-with(., "X-axis")]]    ${label}

Toggle Keep Previous PV Images
    Click Element    ${PV_WIDGET}//label[starts-with(normalize-space(), "Keep previous PV image(s)")]/following-sibling::div//*[contains(@class, "control-indicator")]

Get Frequency Of Channel
    [Documentation]    Return the frequency in GHz in CO_6_5_z20_cube.fits.
    [Arguments]    ${channel}
    ${frequency}=    Evaluate    round(${CO_FREQUENCY} + ${CO_CHANNEL_WIDTH} * ${channel}, 6)
    RETURN    ${frequency}

Get Velocity
    [Documentation]    Return the radio velocity in km/s. The rest frequency is the one of CO 6-5.
    [Arguments]    ${frequency}
    ${velocity}=    Evaluate    round(299792.458 * (1 - ${frequency} / 691.4730763), 3)
    RETURN    ${velocity}

Create Rectangle Region
    [Arguments]    ${x}    ${y}    ${width}    ${height}
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    # away from the lines, which would be selected instead
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, -150, -160).click_and_hold().move_by_offset(30, 20).move_by_offset(30, 20).release()
    Double Click Element At Offset    ${VIEWER_DIV}    -120    -140
    Fill Region Fields    X Coordinate=${x}    Y Coordinate=${y}    Width=${width}    Height=${height}

Fill Region Fields
    [Arguments]    @{fields}
    Set Region Properties In Image Coordinate    @{fields}
    Move Mouse Off The Plots

Create Polyline Region With Points
    [Documentation]    Create the first region as a polyline with three points in pixels of the image.
    [Arguments]    @{coordinates}
    Create Polyline Region    -100    -100    0    -60    100    -100
    Set Polyline Points    @{coordinates}

Set Polyline Points
    [Arguments]    @{coordinates}
    # the first row is the cursor
    Open Region Dialog From Region List    2
    ${dialog}=    Set Variable    //*[@data-testid="region-dialog"]
    Click Element    ${dialog}//*[contains(text(), "Image")]
    FOR    ${index}    ${value}    IN ENUMERATE    @{coordinates}
        Fill PV Input    (${dialog}//input[contains(@placeholder, "Coordinate")])[${index + 1}]    ${value}
    END
    Click Element    data:testid:region-dialog-header-close-button
    Show Widget    pv-generator-0

Move Line Region
    [Documentation]    Change the start and the end of the first region.
    [Arguments]    @{coordinates}
    Select First Image
    # the first row is the cursor
    Open Region Dialog From Region List    2
    Set Line Coordinates    @{coordinates}
    Show Widget    pv-generator-0

Generate PV Image
    [Arguments]    ${expected_name}
    Show Widget    pv-generator-0
    Click Element    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Does Not Contain    Generating PV    timeout=30
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    ${expected_name}    timeout=10

Select First Image
    [Documentation]    Make the first image active. The preview is the active image after it is shown.
    Show Widget    layer-list-0
    Click Element    ${IMAGE_LIST_FIRST_IMAGE_NAME}

Go To Next Polarization
    [Documentation]    Make the cube active, and click the next button of the animator.
    [Arguments]    ${clicks}
    Select First Image
    Show Widget    animator-0
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Repeat Keyword    ${clicks}    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10

PV Buttons Should Be
    [Arguments]    ${generate}    ${preview}
    Show Widget    pv-generator-0
    Wait Until Keyword Succeeds    3s    0.2s    PV Button Should Be Enabled    Generate    ${generate}
    Wait Until Keyword Succeeds    3s    0.2s    PV Button Should Be Enabled    Start preview    ${preview}

PV Button Should Be Enabled
    [Arguments]    ${name}    ${expected}
    ${is_disabled}=    Get Element Attribute    ${PV_WIDGET}//a[normalize-space()="${name}"]    aria-disabled
    Should Be Equal    ${{$is_disabled != 'true'}}    ${expected}    msg=The state of the button "${name}" is wrong

Options In PV Generator Should Be
    [Arguments]    ${dropdown}    @{expected}
    ${options}=    Get List Items    ${dropdown}
    Lists Should Be Equal    ${options}    ${expected}

Images Should Be
    [Arguments]    @{expected}
    Show Widget    pv-generator-0
    ${options}=    Evaluate    ['Active'] + [f'{i}: {name}' for i, name in enumerate($expected)]
    Options In PV Generator Should Be    ${PV_WIDGET}//*[@data-testid="pv-generator-image-dropdown"]    @{options}

Get Expected Values
    [Arguments]    ${file}    ${expression}
    ${values}=    Get Values In Image    ${INITIAL_IMAGE_FOLDER}/${file}    ${expression}
    RETURN    ${values}

Get PV Profile
    [Documentation]    Export the "X" or "Y" profile of the selected point region, and return the values.
    [Arguments]    ${axis}
    ${name}=    Get Text    ${VIEWER_TAB_TITLE}
    ${profiles}=    Export Spatial Profiles    widget=${{{'X': 0, 'Y': 1}[$axis]}}
    ${data}=    Get Exported Data    ${profiles}    ${name} ${axis} profile
    Should Be Equal    ${{[x for x, y in $data]}}    ${{[float(i) for i in range(len($data))]}}
    RETURN    ${{[y for x, y in $data]}}

PV Image Should Be
    [Documentation]    Compare one row and one column of the active PV image with the ones in "expression". It gives the expected PV
    ...                image from the pixels in the file.
    [Arguments]    ${file}    ${expression}    ${x}    ${y}    ${tolerance}=1e-5
    Create Point Region    ${x}    ${y}
    ${row}=    Get Expected Values    ${file}    (${expression})[${y}]
    ${column}=    Get Expected Values    ${file}    (${expression})[:, ${x}]
    Wait Until Keyword Succeeds    8s    0.5s    PV Profile Should Be    X    ${row}    ${tolerance}
    Wait Until Keyword Succeeds    8s    0.5s    PV Profile Should Be    Y    ${column}    ${tolerance}

PV Profile Should Be
    [Arguments]    ${axis}    ${expected}    ${tolerance}
    ${values}=    Get PV Profile    ${axis}
    Values Should Match    ${values}    ${expected}    ${tolerance}

PV Image Should Have Channels 5 To 12
    Generate PV Image    CO_6_5_z20_cube_pv.fits
    PV Image Should Be    ${CO_CUBE}    image[5:13, 25, 40:9:-1]    14    4
    PV Header Should Be    NAXIS1=31    NAXIS2=8    CRPIX2=1    CRVAL2=${{(${CO_FREQUENCY} + 5 * ${CO_CHANNEL_WIDTH}) * 1e9}}

Get PV Header
    [Documentation]    Return the header of the active image as a dictionary.
    Click Element    ${FILE_HEADER_DIALOG_BUTTON}
    Wait Until Element Contains    ${FILE_INFO_TEXT}    NAXIS1
    # only the visible part of the list is in the page
    ${list}=    Get WebElement    ${FILE_INFO_TEXT}
    &{header}=    Create Dictionary
    FOR    ${page}    IN RANGE    5
        Execute Javascript    arguments[0].scrollTop = ${page} * 0.8 * arguments[0].clientHeight    ARGUMENTS    ${list}
        Sleep    0.2
        ${text}=    Get Text    ${list}
        ${entries}=    Evaluate    {line.split(' = ')[0].strip(): line.split(' = ')[1].split(' / ')[0].strip() for line in $text.splitlines() if ' = ' in line}
        Set To Dictionary    ${header}    &{entries}
    END
    Click Element    ${FILE_HEADER_DIALOG_CLOSE_BUTTON}
    RETURN    ${header}

PV Header Should Be
    [Documentation]    Check the entries that are given as "name=value".
    [Arguments]    &{expected}
    ${header}=    Get PV Header
    FOR    ${name}    ${value}    IN    &{expected}
        Dictionary Should Contain Key    ${header}    ${name}
        ${is_number}=    Evaluate    str($value).lstrip('-')[:1].isdigit()
        IF    ${is_number}
            Should Be True    math.isclose(float($header[$name]), float($value), rel_tol=1e-6, abs_tol=1e-9)    msg=${name} is ${header}[${name}] instead of ${value}
        ELSE
            Should Be Equal    ${header}[${name}]    ${value}    msg=${name} is wrong
        END
    END

Start PV Preview
    [Documentation]    Start the preview, or update it. A new preview is moved to the render configuration.
    [Arguments]    ${is_new}=${True}
    Show Widget    pv-generator-0
    Click Element    ${PV_WIDGET}//a[normalize-space()="Start preview"]
    Wait Until Page Does Not Contain    Generating PV    timeout=30
    IF    ${is_new}
        Wait Until Page Contains Element    ${PV_PREVIEW}
        Drag And Drop    data:testid:pv-generator-0-pv-preview-0-header-dock-button    data:testid:render-config-0-header-title
    END

PV Preview Should Be
    [Documentation]    Compare the values below the cursor with "expression". It gives the expected image from the pixels in the file.
    [Arguments]    ${file}    ${expression}    ${x_offsets}=${{[-90, -30, 0, 40, 90]}}
    ${expected}=    Get Expected Values    ${file}    ${expression}
    # the info bar is shown for the active image only. The zoom is kept if the size of the preview changes
    Click Element    ${PV_PREVIEW}
    Click Element    ${PV_PREVIEW}//*[@data-testid="zoom-to-fit-button"]
    Wait Until Keyword Succeeds    10s    0.5s    PV Preview Should Match    ${expected}    ${x_offsets}

PV Preview Should Match
    [Documentation]    The data of the preview are compressed. The largest error is about 1.5% of the peak of 33 Jy/beam.
    [Arguments]    ${expected}    ${x_offsets}
    @{pixels}=    Create List
    FOR    ${x}    ${y}    IN ZIP    ${x_offsets}    ${{[10, -20, 0, 25, -10]}}
        ${image_x}    ${image_y}    ${value}=    Get Value In PV Preview    ${x}    ${y}
        Append To List    ${pixels}    ${{($image_x, $image_y)}}
        Values Should Match    ${{[$value]}}    ${{[$expected[$image_y][$image_x]]}}    0.7
    END
    # different pixels are checked
    Should Be True    len(set($pixels)) == 5    msg=The cursor was at ${pixels}

Get Value In PV Preview
    [Documentation]    Move the cursor to the offset from the center of the preview. Return the position and the value in the info bar.
    [Arguments]    ${x}    ${y}
    Perform Mouse Actions    ${PV_PREVIEW}    .move_to_element_with_offset($element, ${x}, ${y})
    ${info}=    Get Text    ${PV_PREVIEW}//*[@data-testid="viewer-cursor-info-bar"]
    Log    ${info}
    ${match}=    Evaluate    re.search(r'Image: \\((-?\\d+), (-?\\d+)\\);?\\s+(?:Value: )?(\\S+)', $info).groups()    modules=re
    RETURN    ${{int($match[0])}}    ${{int($match[1])}}    ${{float('nan') if 'NaN' in $match[2] else float($match[2])}}

PV Preview Cube Size Should Be
    [Documentation]    The size is shown in GB with two decimals.
    [Arguments]    ${size}
    Wait Until Keyword Succeeds    3s    0.2s    Element Text Should Be    ${PV_WIDGET}//label[@class="cube-size"]    ${{f'{$size:.2f}'}}

Set PV Preview Cube Size Limit
    [Arguments]    ${size}
    Click Element    data:testid:preference-dialog-button
    Click Element    //*[@data-testid="preference-dialog"]//*[@role="tab" and normalize-space()="Performance"]
    Fill PV Input    //*[@data-testid="preference-dialog"]//input[@placeholder="PV preview cube size limit"]    ${size}
    Click Element    data:testid:preference-dialog-header-close-button

Two PV Generators Should Have Their Own Settings
    [Arguments]    ${from}    ${to}
    PV Generator Should Have Settings    0    ${{['0: ${CO_CUBE}', 'Region 1', '1', $from, $to, 'X-axis: Spectral, Y-axis: Spatial', True, '1', '1']}}
    # the range is the one of the whole cube
    ${first}=    Get Frequency Of Channel    0
    ${last}=    Get Frequency Of Channel    30
    PV Generator Should Have Settings    1    ${{['0: ${CO_CUBE}', 'Region 2', '5', $first, $last, 'X-axis: Spectral, Y-axis: Spatial', False, '3', '2']}}
    Images Should Be    ${CO_CUBE}    CO_6_5_z20_cube_pv.fits
    PV Preview Should Be    ${CO_CUBE}    image[5:13, 25, 40:9:-1].T

PV Generator Should Have Settings
    [Arguments]    ${widget}    ${expected}
    Show Widget    pv-generator-${widget}
    ${root}=    Set Variable    //*[@data-testid="pv-generator-${widget}-content"]
    ${image}=    Get Selected List Label    ${root}//*[@data-testid="pv-generator-image-dropdown"]
    ${region}=    Get Selected List Label    ${root}//*[@data-testid="pv-generator-pv-cut-region-dropdown"]
    ${width}=    Get Value    ${root}//label[starts-with(normalize-space(), "Average width")]/following-sibling::div//input
    ${from}=    Get Value    ${root}//input[@data-testid="pv-generator-spectral-range-from-input"]
    ${to}=    Get Value    ${root}//input[@data-testid="pv-generator-spectral-range-to-input"]
    ${axes}=    Get Selected List Label    ${root}//select[option[starts-with(., "X-axis")]]
    ${keep}=    Get Property    ${root}//label[starts-with(normalize-space(), "Keep previous PV image(s)")]/following-sibling::div//input    checked
    ${rebin_xy}=    Get Value    ${root}//input[@data-testid="pv-generator-preview-rebin-xy-input"]
    ${rebin_z}=    Get Value    ${root}//input[@data-testid="pv-generator-preview-rebin-z-input"]
    ${settings}=    Evaluate    [$image, $region, $width, round(float($from), 6), round(float($to), 6), $axes, $keep, $rebin_xy, $rebin_z]
    Should Be Equal    ${settings}    ${expected}
