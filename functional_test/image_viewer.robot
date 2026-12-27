*** Settings ***
Documentation     Test image viewer settings
...               The tests from "Pan And Zoom In Image Coordinates" on compare the positions and the coordinates with the ones that are
...               calculated from the size of the viewer and the header of the image.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/PixelLibrary.py


*** Variables ***
${IMAGE}    HD163296_CO_2_1_subimage.fits
${OTHER_IMAGE}    HD163296_13CO_2-1_subimage.fits
${PV_IMAGE}    CO_6_5_z20_cube_pv.fits
# the row of a setting in the open tab. Replace LABEL with the start of its label
${SETTING}    //*[contains(@class, "image-view-settings")]//*[@role="tabpanel" and not(@aria-hidden="true")]//*[contains(@class, "bp6-form-group")][label[starts-with(normalize-space(), "LABEL")]]
${GRID_SETTING}    data:testid:image-view-settings-multi-panel
${REST_FRAME}    data:testid:image-view-settings-rest-frame


*** Test Cases ***
Image Viewer Settings - Pan and Zoom
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    spire500_ext.fits
    Change Raster Colormap    tab10
    Append Image    pacs160_js.fits
    Change Raster Colormap    tab10
    # enable spatial matching
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    css:#image-panel-1-0 [data-testid="match-button"]
    Click Element    //*[contains(text(), "Spatial")]
    # enable viewer settings dialog
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    # set a custom field center
    Clear Input Field    //*[@id="numericInput-3"]
    Input Text    //*[@id="numericInput-3"]    7:08:59.6718741073    clear=True
    Clear Input Field    //*[@id="numericInput-4"]
    Input Text    //*[@id="numericInput-4"]    -11:12:39.5779647306    clear=True
    # set a custom fov in ra
    Clear Input Field    //*[@id="numericInput-5"]
    Input Text    //*[@id="numericInput-5"]    3.2'    clear=True
    Press Keys    //*[@id="numericInput-5"]    RETURN
    # verify the fov changes
    ${fov_x}=    Get Element Attribute    //*[@id="numericInput-5"]    value
    ${fov_y}=    Get Element Attribute    //*[@id="numericInput-6"]    value
    Should Be Equal As Strings    ${fov_x}    3.2019458956'
    Should Be Equal As Strings    ${fov_y}    4.6054338865'
    # close viewer settings dialog
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    # take screenshot for verification
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    test0_${key}.png
    PNG Pixel XY Should Match RGBA    test0_${key}.png    195,200,227,119,194,255
    PNG Pixel XY Should Match RGBA    test0_${key}.png    579,211,23,190,207,255
    # enable offset coordinates
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Pan and Zoom"]/div/div/div/div[6]/div/label
    # set new offset origin
    Clear Input Field    //*[@id="numericInput-57"]
    Input Text    //*[@id="numericInput-57"]    7:08:56.4326588482    clear=True
    Clear Input Field    //*[@id="numericInput-58"]
    Input Text    //*[@id="numericInput-58"]    -11:11:45.1705220787    clear=True
    Press Keys    //*[@id="numericInput-58"]    RETURN
    # enlarge tick values
    Click Element    //*[contains(text(), "Numbers")]
    Input Text    //*[@id="numericInput-44"]    24    clear=True
    # close viewer settings dialog
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    ${VIEWER_10_GRID_BUTTON}
    Mouse Out    ${VIEWER_DIV}
    # take screenshot for verification
    Capture Element Screenshot    ${VIEWER_DIV}    test1_${key}.png
    OCR Test    test1_${key}.png    627 420 668 445 "0.0"
    OCR Test    test1_${key}.png    403 105 429 145 "0.0" --rotation 90
    OCR Test    test1_${key}.png    465 444 683 469 "Offset coordinate (arcmin)"    # workaround due to OCR accuracy issue
    Remove Files    test0_${key}.png    test1_${key}.png

    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Image Viewer Settings - Spatial-Spectral Conversion
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    CO_6_5_z20_cube_pv.fits
    # enable settings dialog and go to the conversion tab
    Click Element    ${VIEWER_SETTINGS_DIALOG}    
    Click Element    //*[contains(text(), "Conversion")]
    # enable rest frame conversion
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Conversion"]/div/div/div/div[4]/div[1]/div/label
    # switch to redshift mode
    Click Element    data:testid:image-view-settings-rest-frame-shift-mode-dropdown
    Click Element    //*[contains(text(), "Redshift (z)")]
    # set z = 20
    Press Keys    data:testid:image-view-settings-rest-frame-redshift-input    DELETE
    Input Text    data:testid:image-view-settings-rest-frame-redshift-input    20    
    # close the dialog and take a screenshot of the viewer
    Click Element    data:testid:image-view-floating-settings-0-header-close-button
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_velocity_${key}.png
    # enable settings dialog and go to the conversion tab
    Click Element    ${VIEWER_SETTINGS_DIALOG}    
    Click Element    //*[contains(text(), "Conversion")]
    # change spectral convention to frequency
    Click Element    data:testid:spectral-profiler-coordinate-dropdown
    Click Element    //*[contains(text(), "Frequency (GHz)")]
    # close the dialog and take a screenshot of the viewer
    Click Element    data:testid:image-view-floating-settings-0-header-close-button
    Capture Element Screenshot    ${VIEWER_DIV}    check_frequency_${key}.png

    # check screenshots
    OCR Test    check_velocity_${key}.png    3 77 25 360 "[LSRK] Radio velocity (kmls) (rest frame)" --rotation 90
    OCR Test    check_velocity_${key}.png    24 268 38 296 "200" --rotation 90
    OCR Test    check_frequency_${key}.png    3 85 25 350 "[LSRK] Frequency (GHz) (rest frame)" --rotation 90
    OCR Test    check_frequency_${key}.png    23 198 40 239 "691.5" --rotation 90
    Remove Files    check_velocity_${key}.png    check_frequency_${key}.png

    Click Element At Coordinates    ${VIEWER_DIV}    0    100
    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Zooming PV Image Independently
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    carta_pv.fits
    Change Raster Colormap    tab10

    # enable contour rendering
    Click Element    data:testid:contour-dialog-button
    Input Text    css:[data-testid="contour-config-level-input-form"] input    0.3
    Click Element    //*[contains(text(), "Styling")]
    Input Text    data:testid:contour-thickness-input    5
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}    

    # enable vector overlay rendering
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_THRESHOLD_TOGGLE}
    Press Keys    ${VECTOR_FIELD_RENDERING_THRESHOLD_INPUT}    0.3
    Click Element    ${VECTOR_FIELD_RENDERING_STYLING_TAB}
    Input Text    ${VECTOR_FIELD_RENDERING_LINE_THICKNESS_INPUT}    5
    Input Text    ${VECTOR_FIELD_RENDERING_LINE_LENGTH_MAX_INPUT}    50
    Press Keys    data:testid:vector-field-rotation-offset-input    ARROW_LEFT+4
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}

    # add a text annotation to the pv image
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-text
    Click Element    ${VIEWER_DIV}

    # add a region to the pv image
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="Width"]    DELETE
    Input Text    //input[@placeholder="Width"]    25
    Press Keys    //input[@placeholder="Height"]    DELETE
    Input Text    //input[@placeholder="Height"]    25
    Click Element    //*[contains(text(), "Styling")]
    Press Keys    data:testid:region-dialog-line-width-input    DELETE
    Input Text    data:testid:region-dialog-line-width-input    3
    Click Element    data:testid:region-dialog-header-close-button

    # changing zoom level of the pv image
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:pv-zoom-axis-button
    Click Element    //*[contains(text(), "X Axis")]
    Repeat Keyword    2    Click Element    data:testid:zoom-in-button
    Click Element    data:testid:pv-zoom-axis-button
    Click Element    //*[contains(text(), "Y Axis")]
    Click Element    data:testid:zoom-in-button

    # capture screenshot of the image viewer
    Mouse Out    ${VIEWER_DIV}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    
    # check screenshot
    # raster
    PNG Pixel XY Should Match RGBA    check_${key}.png    500,315,227,119,194,255
    # contour
    PNG Pixel XY Should Match RGBA    check_${key}.png    528,326,35,133,81,255
    # vector
    PNG Pixel XY Should Match RGBA    check_${key}.png    320,313,35,133,81,255
    # region control point
    PNG Pixel XY Should Match RGBA    check_${key}.png    204,210,255,255,255,255
    # region border
    PNG Pixel XY Should Match RGBA    check_${key}.png    210,209,46,230,214,255
    # text annotation
    PNG Pixel XY Should Match RGBA    check_${key}.png    465,253,255,186,1,255
    
    Remove Files    check_${key}.png

    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Image Viewer Settings - Customization for Publication
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Change Raster Colormap    tab10
    Append Image    HD163296_CO_2_1.mom1.fits
    # Match images
    Click Element    data:testid:image-list-0-matching-xy
    # enable settings dialog
    Click Element    data:testid:image-view-header-settings-button

    ## configure title
    Click Element    //*[normalize-space(text())='Title']
    # enable title
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Title"]/div/div/div/div[1]/div/label
    # enable custom text
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Title"]/div/div/div/div[3]/div/label
    Input Text    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Title"]/div/div/div/div[4]/div/div/div/div/input    HD163296 CO 2-1 Moment1
    # enable custom color
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Title"]/div/div/div/div[5]/div/label
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Title"]/div/div/div/div[6]/div/div/div/div/button
    Click Element    //*[@id="listbox-10"]/li[4]/a

    ## configure ticks
    Click Element    //*[normalize-space(text())='Ticks']
    # disable draw on all edges
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Ticks"]/div/div/div/div[1]/div/label
    # enable custom density
    Click Element   //*[@id="bp6-tab-panel_imageViewSettingsTabs_Ticks"]/div/div/div/div[2]/div/label
    Input Text    //*[@id="numericInput-30"]    5
    Input Text    //*[@id="numericInput-31"]    5
    # enable custom color
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Ticks"]/div/div/div/div[4]/div/label
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Ticks"]/div/div/div/div[5]/div/div/div/div/button
    Click Element    //*[@id="listbox-11"]/li[4]/a
    # set custom width
    Input Text    //*[@id="numericInput-11"]    5
    # set minor and major lengths
    Input Text    //*[@id="numericInput-12"]    4
    Input Text    //*[@id="numericInput-13"]    8
    
    ## configure grids
    Click Element    //*[normalize-space(text())='Grids']
    # enable WCS grid
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Grids"]/div/div/div/div[1]/div/label
    # enable custom color
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Grids"]/div/div/div/div[2]/div/label
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Grids"]/div/div/div/div[3]/div/div/div/div/button
    Click Element    //*[@id="listbox-12"]/li[3]/a
    # set custom width
    Input Text    //*[@id="numericInput-14"]    5
    # skip custom gap and pixel grid tests

    ## configure border
    Click Element    //*[normalize-space(text())='Border']
    # set custom color
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Border"]/div/div/div/div[2]/div/label
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Border"]/div/div/div/div[3]/div/div/div/div/button
    Click Element    //*[@id="listbox-13"]/li[5]/a
    # set custom width
    Input Text    //*[@id="numericInput-15"]    5

    ## configure numbers
    Click Element    //*[normalize-space(text())='Numbers']
    # set custom size
    Input Text    //*[@id="numericInput-17"]    18
    # set custom color
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Numbers"]/div/div/div/div[3]/div/label
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Numbers"]/div/div/div/div[4]/div/div/div/div/button
    Click Element    //*[@id="listbox-14"]/li[4]/a
    # set custom format - change RA to degrees, keep Dec as dms
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Numbers"]/div/div/div/div[5]/div/label
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Numbers"]/div/div/div/div[6]/div/div[1]/div/div
    Click Element    //*[normalize-space(text())='Degrees']
    # set custom precision
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Numbers"]/div/div/div/div[7]/div/label
    Scroll Element Into View    //*[normalize-space(text())='Precision']
    Input Text    //*[@id="numericInput-32"]    4

    ## configure labels
    Click Element    //*[normalize-space(text())='Labels']
    # set custom font size
    Input Text    //*[@id="numericInput-18"]    18
    # skip show/hide ra/dec reference toggle test
    # set custom text
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Labels"]/div/div/div/div[4]/div/label
    Input Text    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Labels"]/div/div/div/div[5]/div/div[1]/div/div/input    ABCDE
    Input Text    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Labels"]/div/div/div/div[5]/div/div[2]/div/div/input    XYZ
    # set custom color
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Labels"]/div/div/div/div[6]/div/label
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Labels"]/div/div/div/div[7]/div/div/div/div/button
    Click Element    //*[@id="listbox-15"]/li[4]/a

    ## configure colorbar
    Click Element    //*[normalize-space(text())='Colorbar']
    # set position to top
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[3]/div/div
    Click Element    //*[normalize-space(text())='Top']
    # set width
    Input Text    //*[@id="numericInput-19"]    20
    # set offset
    Input Text    //*[@id="numericInput-20"]    10
    # set tick density
    Input Text    //*[@id="numericInput-21"]    2
    # set custom color
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[7]/div/label
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[8]/div/div/div/div/button
    Click Element    //*[@id="listbox-16"]/li[4]/a
    # set custom label
    Scroll Element Into View    //*[normalize-space(text())='Label font']
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[9]/div/label
    Input Text    //*[@id="numericInput-22"]    18
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[12]/div/label
    Input Text    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[13]/div/div/div/div/input    Velocity
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[14]/div/label
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[15]/div/div/div/div/button
    Click Element    //*[@id="listbox-17"]/li[2]/a

    ## configure colorbar numbers
    Scroll Element Into View    //*[normalize-space(text())='Numbers custom precision']
    # set size
    Input Text    //*[@id="numericInput-23"]    18
    # set custom precision
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[19]/div/label
    Input Text    //*[@id="numericInput-33"]    1
    # set custom color
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[21]/div/label
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[22]/div/div/div/div/button
    Click Element    //*[@id="listbox-18"]/li[3]/a

    ## configure colorbar ticks
    Scroll Element Into View    //*[normalize-space(text())='Ticks custom color']
    # set length
    Input Text    //*[@id="numericInput-24"]    10
    # set width
    Input Text    //*[@id="numericInput-25"]    5
    # set color
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[26]/div/label
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[27]/div/div/div/div/button
    Click Element    //*[@id="listbox-19"]/li[8]/a

    ## configure colorbar border
    Scroll Element Into View    //*[normalize-space(text())='Border custom color']
    # set width
    Input Text    //*[@id="numericInput-26"]    5
    # set color
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[30]/div/label
    Scroll Element Into View    //*[normalize-space(text())='Border color']
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Colorbar"]/div/div/div/div[31]/div/div/div/div/button
    Click Element    //*[@id="listbox-20"]/li[8]/a


    ## configure beam
    Click Element    //*[normalize-space(text())='Beam']
    # set color
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Beam"]/div/div/div/div[4]/div/div/button
    Click Element    //*[@id="listbox-9"]/li[4]/a
    # set beam type
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Beam"]/div/div/div/div[5]/div/div
    Click Element    //*[normalize-space(text())='Solid']
    # set width
    Input Text    //*[@id="numericInput-27"]    3
    # set position x y
    Input Text    //*[@id="numericInput-28"]    10
    Input Text    //*[@id="numericInput-29"]    10

    # close settings dialog
    Click Element    data:testid:image-view-floating-settings-0-header-close-button

    # take screenshot
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png

    # verify screenshot context
    Set Selenium Speed    0
    # title in red
    OCR Test    check_${key}.png    465 2 720 25 "HD163296 CO 2-1 Moment1"
    PNG Pixel XY Should Match RGBA    check_${key}.png    482,13,172,47,51,255
    # ticks major in red
    PNG Pixel XY Should Match RGBA    check_${key}.png    357,396,172,47,51,255
    # ticks minor in red
    PNG Pixel XY Should Match RGBA    check_${key}.png    360,408,172,47,51,255
    # hidden ticks at top
    PNG Pixel XY Should Match RGBA    check_${key}.png    360,113,31,119,180,255
    # grids in green
    PNG Pixel XY Should Match RGBA    check_${key}.png    94,374,28,110,66,255
    # border in purple
    PNG Pixel XY Should Match RGBA    check_${key}.png    51,109,124,50,124,255
    # numbers in red
    OCR Test    check_${key}.png    398 424 480 443 "269.0910"
    OCR Test    check_${key}.png    407 269 426 400 --rotation 90 -- '-21.57.26.0000'    # special treatment due to the negative sign in -21
    PNG Pixel XY Should Match RGBA    check_${key}.png    435,438,172,47,51,255
    # labels in red
    OCR Test    check_${key}.png    178 446 247 466 "ABCDE"
    OCR Test    check_${key}.png    384 242 403 286 --rotation 90 -- 'XYZ'
    PNG Pixel XY Should Match RGBA    check_${key}.png    221,456,172,47,51,255
    # colorbar
    OCR Test    check_${key}.png    558 33 626 55 "Velocity"
    OCR Test    check_${key}.png    539 56 571 75 "5.0"
    PNG Pixel XY Should Match RGBA    check_${key}.png    555,71,28,110,66,255    # number in green
    PNG Pixel XY Should Match RGBA    check_${key}.png    347,80,115,128,145,255    # border in grey
    PNG Pixel XY Should Match RGBA    check_${key}.png    347,88,115,128,145,255    # ticks in grey
    # beam
    PNG Pixel XY Should Match RGBA    check_${key}.png    457,394,255,255,255,255    # cross in white
    PNG Pixel XY Should Match RGBA    check_${key}.png    462,391,172,47,51,255    # solid beam in red

    Remove Files    check_${key}.png

    Mouse Over    ${VIEWER_10_CANVAS}
    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser

Pan And Zoom In Image Coordinates
    [Setup]    Setup Image Viewer Test
    Load Initial Image    ${IMAGE}
    Open Cursor Info
    ${zoom}=    Get Zoom To Fit
    View Should Be    ${zoom}    ${zoom}    161.5    136
    Open Settings Beside Image    Pan and Zoom
    Use Image Coordinates
    Settings Should Be    Center (X)=161.5    Center (Y)=136    Size (Y)=273
    Fill Setting    Center (X)    100
    Fill Setting    Center (Y)    50.5
    View Should Be    ${zoom}    ${zoom}    100    50.5
    # the other size follows, since the pixels are square
    ${width}    ${height}=    Get Element Size    ${STAGE}
    Fill Setting    Size (X)    80
    View Should Be    ${{${width} / 80}}    ${{${width} / 80}}    100    50.5
    Settings Should Be    Size (X)=80    Size (Y)=${{80 * ${height} / ${width}}}
    Fill Setting    Size (Y)    40
    View Should Be    ${{${height} / 40}}    ${{${height} / 40}}    100    50.5
    Settings Should Be    Size (X)=${{40 * ${width} / ${height}}}    Size (Y)=40
    # an invalid value is replaced by the previous one
    FOR    ${label}    ${value}    IN    Size (X)    -5    Size (Y)    0    Size (Y)    abc    Center (X)    abc
        Fill Setting    ${label}    ${value}
        Settings Should Be    Center (X)=100    Center (Y)=50.5    Size (X)=${{40 * ${width} / ${height}}}    Size (Y)=40
    END
    View Should Be    ${{${height} / 40}}    ${{${height} / 40}}    100    50.5
    [Teardown]    Teardown Image Viewer Test

Pan And Zoom In World Coordinates
    [Documentation]    The size of a pixel is 0.05 arcsec.
    [Setup]    Setup Image Viewer Test
    Load Initial Image    ${IMAGE}
    Open Cursor Info
    Open Settings Beside Image    Pan and Zoom
    ${width}    ${height}=    Get Element Size    ${STAGE}
    # a number without a unit is in arcsec
    FOR    ${label}    ${value}    ${zoom}    IN
    ...    Size (X)    2    ${{${width} / 40}}
    ...    Size (X)    0.05'    ${{${width} / 60}}
    ...    Size (Y)    0.001deg    ${{${height} / 72}}
    ...    Size (Y)    2.5"    ${{${height} / 50}}
        Fill Setting    ${label}    ${value}
        View Should Be    ${zoom}    ${zoom}    161.5    136
    END
    Fill Setting    Center (X)    17:56:21.30
    Fill Setting    Center (Y)    -21:57:22.00
    ${x}    ${y}=    Get Position At Coordinates    ${INITIAL_IMAGE_FOLDER}/${IMAGE}    17:56:21.30    -21:57:22.00
    View Should Be    ${{${height} / 50}}    ${{${height} / 50}}    ${x}    ${y}
    # invalid values, and degrees instead of hours and minutes
    FOR    ${label}    ${value}    IN    Size (X)    -2"    Size (Y)    xx    Center (X)    269.0886    Center (Y)    1:2:3:4
        ${previous}=    Get Setting    ${label}
        Fill Setting    ${label}    ${value}
        Wait Until Keyword Succeeds    2s    0.2s    Setting Should Be Text    ${label}    ${previous}
    END
    View Should Be    ${{${height} / 50}}    ${{${height} / 50}}    ${x}    ${y}
    [Teardown]    Teardown Image Viewer Test

Pan And Zoom With Mouse And Toolbar
    [Setup]    Setup Image Viewer Test
    Load Initial Image    ${IMAGE}
    Open Cursor Info
    ${zoom}=    Get Zoom To Fit
    Click Toolbar Button    zoom-in-button
    View Should Be    ${{2 * ${zoom}}}    ${{2 * ${zoom}}}    161.5    136
    Click Toolbar Button    zoom-out-button
    View Should Be    ${zoom}    ${zoom}    161.5    136
    Click Toolbar Button    zoom-to-1x-fit-button
    View Should Be    1    1    161.5    136
    # drag the image by 40 screen pixels to the right and 20 down. It moves from the place where the first step starts dragging
    Perform Mouse Actions    ${STAGE}    .move_to_element_with_offset($element, -20, 0).click_and_hold().move_by_offset(5, 0).move_by_offset(20, 10).move_by_offset(20, 10).release()
    View Should Be    1    1    121.5    156
    Click Toolbar Button    zoom-to-fit-button
    View Should Be    ${zoom}    ${zoom}    161.5    136
    # a click with the command key or the control key moves the position to the center
    ${position}=    Get Cursor Position    60    40
    ${key}=    Get Modifier Key
    Perform Mouse Actions    ${STAGE}    .key_down('${key}').move_to_element_with_offset($element, 60, 40).click().key_up('${key}')
    View Should Be    ${zoom}    ${zoom}    @{position}
    # the mouse wheel keeps the position under the mouse
    Wheel Should Zoom    -240    x_grows=${True}    y_grows=${True}
    Wheel Should Zoom    480    x_grows=${False}    y_grows=${False}
    # hide the toolbar, and show it again
    Click Toolbar Button    toggle-toolbar-button
    Hover Over Image    0    0
    Page Should Not Contain Element    data:testid:zoom-in-button
    Click Toolbar Button    toggle-toolbar-button
    Click Toolbar Button    zoom-to-fit-button
    View Should Be    ${zoom}    ${zoom}    161.5    136
    [Teardown]    Teardown Image Viewer Test

Zoom Of PV Image Per Axis
    [Documentation]    The image has 482 x 25 pixels, and fills the viewer.
    [Setup]    Setup Image Viewer Test
    Load Initial Image    M17_SWex_pv.fits
    Open Cursor Info
    ${width}    ${height}=    Get Element Size    ${STAGE}
    ${x_zoom}=    Set Variable    ${{${width} / 482}}
    ${y_zoom}=    Set Variable    ${{${height} / 25}}
    View Should Be    ${x_zoom}    ${y_zoom}    240.5    12
    Select Zoom Axis    y
    Click Toolbar Button    zoom-in-button
    View Should Be    ${x_zoom}    ${{2 * ${y_zoom}}}    240.5    12
    Select Zoom Axis    x
    Click Toolbar Button    zoom-in-button
    Click Toolbar Button    zoom-in-button
    View Should Be    ${{4 * ${x_zoom}}}    ${{2 * ${y_zoom}}}    240.5    12
    Click Toolbar Button    zoom-out-button
    View Should Be    ${{2 * ${x_zoom}}}    ${{2 * ${y_zoom}}}    240.5    12
    Click Toolbar Button    zoom-to-fit-button
    View Should Be    ${x_zoom}    ${y_zoom}    240.5    12
    # the mouse wheel zooms the selected axis, and the other one with the shift key
    Wheel Should Zoom    -240    x_grows=${True}    y_grows=${None}
    Wheel Should Zoom    -240    x_grows=${None}    y_grows=${True}    key=SHIFT
    Select Zoom Axis    y
    Wheel Should Zoom    240    x_grows=${None}    y_grows=${False}
    Click Toolbar Button    zoom-to-fit-button
    View Should Be    ${x_zoom}    ${y_zoom}    240.5    12
    # 1x keeps the ratio of the axes, so that a pixel in the y axis has the size of a screen pixel
    Click Toolbar Button    zoom-to-1x-fit-button
    View Should Be    ${{${x_zoom} / ${y_zoom}}}    1    240.5    12    x_offset=15    y_offset=10
    [Teardown]    Teardown Image Viewer Test

Origin Of Offset Coordinates
    [Setup]    Setup Image Viewer Test
    Load Initial Image    ${IMAGE}
    Change Raster Colormap    greys
    Open Settings Beside Image    Pan and Zoom
    # the origin is the center of the view when the offset coordinates are switched on
    Toggle Setting    Offset coordinates
    Origin Should Be    161.5    136
    Click Toolbar Button    grid-button
    Offset Grid Should Be At    161.5    136
    # the origin does not move with the view
    Fill Setting    Offset center (X)    17:56:21.30
    Fill Setting    Offset center (Y)    -21:57:22.00
    ${x}    ${y}=    Get Position At Coordinates    ${INITIAL_IMAGE_FOLDER}/${IMAGE}    17:56:21.30    -21:57:22.00
    Origin Should Be    ${x}    ${y}
    Offset Grid Should Be At    ${x}    ${y}
    Use Image Coordinates
    Fill Setting    Center (X)    150
    Fill Setting    Center (Y)    130
    Use World Coordinates
    Origin Should Be    ${x}    ${y}
    # move the origin to the center of the view with the button of the toolbar
    Click Toolbar Button    overlay-coordinate-button
    Click Element    css:.offset-recenter-button
    Origin Should Be    150    130
    Press Keys    None    ESCAPE
    Sleep    0.5
    # another coordinate system also moves it
    Use Image Coordinates
    Fill Setting    Center (X)    170
    Fill Setting    Center (Y)    120
    Use World Coordinates
    Origin Should Be    150    130
    Click Toolbar Button    overlay-coordinate-button
    Click Element    //*[contains(@class,"menu-item")]//*[normalize-space(text())="GAL"]
    Origin Should Be    170    120
    [Teardown]    Teardown Image Viewer Test

Offset Coordinates Of Matched Images
    [Setup]    Setup Image Viewer Test
    Load Initial Image    ${IMAGE}
    Append Image    ${OTHER_IMAGE}
    Hover Over Image    0    0    stage=${VIEWER_10_CANVAS}
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Click Element    //*[contains(text(), "Spatial only")]
    Select Image In List    0
    Open Settings Beside Image    Pan and Zoom
    Toggle Setting    Offset coordinates
    Fill Setting    Offset center (X)    17:56:21.30
    Fill Setting    Offset center (Y)    -21:57:22.00
    FOR    ${index}    ${name}    IN ENUMERATE    ${IMAGE}    ${OTHER_IMAGE}
        Select Image In List    ${index}
        ${x}    ${y}=    Get Position At Coordinates    ${INITIAL_IMAGE_FOLDER}/${name}    17:56:21.30    -21:57:22.00
        Origin Should Be    ${x}    ${y}
    END
    # images without two sky coordinate axes do not have offset coordinates
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    FOR    ${name}    IN    M17_SWex_pv.fits    HH211_IQU-swap-fdsr.image
        Load Image    ${name}
        Hover Over Image    0    0
        Page Should Contain Element    css:[data-testid="overlay-coordinate-button"].bp6-disabled
        Open Settings Beside Image    Pan and Zoom
        Element Should Be Disabled    ${{$SETTING.replace('LABEL', 'Offset coordinates')}}//input
        Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    END
    [Teardown]    Teardown Image Viewer Test

Grid Of Image Panels
    [Setup]    Setup Image Viewer Test
    Load Initial Image    disk_0.fits
    Append Image    disk_1.fits
    Append Image    disk_2.fits
    ${viewer_width}    ${viewer_height}=    Get Element Size    data:testid:viewer-div
    # the default is a dynamic grid of up to 2 x 2 panels
    Panels Should Be    0-0    1-0    0-1    columns=2    rows=2
    Select Image In List    0
    Open Settings Beside Image    Global
    Fill Input Field    ${GRID_SETTING}-columns-input    3
    # a dynamic grid has no empty rows
    Panels Should Be    0-0    1-0    2-0    columns=3    rows=1
    Select From List By Label    ${GRID_SETTING}-mode-dropdown    Fixed grid size
    Panels Should Be    0-0    1-0    2-0    columns=3    rows=2
    Fill Input Field    ${GRID_SETTING}-columns-input    1
    Panels Should Be    0-0    0-1    columns=1    rows=2
    Fill Input Field    ${GRID_SETTING}-rows-input    4
    Panels Should Be    0-0    0-1    0-2    columns=1    rows=4
    # zero is not possible
    Fill Input Field    ${GRID_SETTING}-rows-input    0
    Panels Should Be    0-0    0-1    0-2    columns=1    rows=4
    Select From List By Label    ${GRID_SETTING}-mode-dropdown    Dynamic grid size
    Panels Should Be    0-0    0-1    0-2    columns=1    rows=3
    [Teardown]    Teardown Image Viewer Test

Pages Of Image Panels
    [Setup]    Setup Image Viewer Test
    @{names}=    Evaluate    [f'variable_source_0{number}.fits' for number in range(1, 8)]
    Select Files    variable_source_    @{names}
    Click File Browser Button    Load selected
    Wait Until Page Contains Element    data:testid:image-list-6-image-name
    # the page of the active image is shown
    Select Image In List    0
    Page Should Show    ${names}[0]    0-0    1-0    0-1    1-1
    Element Should Be Disabled    data:testid:image-view-header-previous-page-button
    Click Element    data:testid:image-view-header-next-page-button
    Page Should Show    ${names}[4]    0-0    1-0    0-1
    Element Should Be Disabled    data:testid:image-view-header-next-page-button
    # a click makes the image active
    Click Element    css:#image-panel-0-1 .region-stage
    Page Should Show    ${names}[6]    0-0    1-0    0-1
    Page Should Contain Element    css:#image-panel-0-1.active
    Click Element    data:testid:image-view-header-previous-page-button
    Page Should Show    ${names}[0]    0-0    1-0    0-1    1-1
    Select Image In List    5
    Page Should Show    ${names}[5]    0-0    1-0    0-1
    # a single panel has a page for each image
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Page Should Show    ${names}[5]    0-0
    Click Element    data:testid:image-view-header-previous-page-button
    Page Should Show    ${names}[4]    0-0
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Page Should Show    ${names}[4]    0-0    1-0    0-1
    # the grid is a preference
    Open Settings Beside Image    Global
    Fill Input Field    ${GRID_SETTING}-columns-input    3
    Fill Input Field    ${GRID_SETTING}-rows-input    1
    Sleep    1    reason=wait until the preferences are saved
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Select Files    variable_source_    @{names}
    Click File Browser Button    Load selected
    Wait Until Page Contains Element    data:testid:image-list-6-image-name
    Select Image In List    0
    Page Should Show    ${names}[0]    0-0    1-0    2-0
    [Teardown]    Teardown Image Viewer Test

Rest Frame Correction Of PV Image
    [Documentation]    The radio velocity of the y axis is calculated from the frequency in the header and the redshift.
    [Setup]    Setup Image Viewer Test
    Load Initial Image    ${PV_IMAGE}
    Open Cursor Info
    Velocity Should Be Corrected By    0
    Open Settings Beside Image    Conversion
    Toggle Rest Frame Correction
    Select From List By Label    ${REST_FRAME}-shift-mode-dropdown    Redshift (z)
    FOR    ${redshift}    IN    20    -0.4    0.05
        Fill Input Field    ${REST_FRAME}-redshift-input    ${redshift}
        Velocity Should Be Corrected By    ${redshift}
    END
    # the redshift from the velocity in km/s, and the speed of light
    Select From List By Label    ${REST_FRAME}-shift-mode-dropdown    Radial velocity (km/s)
    FOR    ${convention}    ${velocity}    ${formula}    IN
    ...    Radio    100000    b / (1 - b)
    ...    Radio    -300000    b / (1 - b)
    ...    Optical    100000    b
    ...    Optical    300000    b
    ...    Relativistic    100000    math.sqrt((1 + b) / (1 - b)) - 1
    ...    Relativistic    -200000    math.sqrt((1 + b) / (1 - b)) - 1
        Select From List By Label    ${REST_FRAME}-velocity-convention-dropdown    ${convention}
        Fill Input Field    ${REST_FRAME}-radial-velocity-input    ${velocity}
        ${redshift}=    Evaluate    (lambda b: ${formula})(${velocity} / 299792.458)    modules=math
        ${effective}=    Get Text    ${REST_FRAME}-effective-redshift
        Numbers Should Be Close    ${{[$effective]}}    ${{[$redshift]}}
        Velocity Should Be Corrected By    ${redshift}
    END
    Toggle Rest Frame Correction
    Velocity Should Be Corrected By    0
    [Teardown]    Teardown Image Viewer Test

Limits Of Rest Frame Correction
    [Documentation]    There is no correction with an invalid value.
    [Setup]    Setup Image Viewer Test
    Load Initial Image    ${PV_IMAGE}
    Open Cursor Info
    Open Settings Beside Image    Conversion
    Toggle Rest Frame Correction
    Select From List By Label    ${REST_FRAME}-shift-mode-dropdown    Redshift (z)
    FOR    ${redshift}    IN    -1    -2
        Fill Input Field    ${REST_FRAME}-redshift-input    2
        Page Should Not Contain    Correction is temporarily using
        Velocity Should Be Corrected By    2
        Fill Input Field    ${REST_FRAME}-redshift-input    ${redshift}
        Wait Until Page Contains    Redshift must be greater than -1. Correction is temporarily using z = 0.
        Velocity Should Be Corrected By    0
    END
    Select From List By Label    ${REST_FRAME}-shift-mode-dropdown    Radial velocity (km/s)
    FOR    ${convention}    ${velocity}    ${limit}    IN
    ...    Radio    299793    less than +299792.458 km/s
    ...    Optical    -299793    greater than -299792.458 km/s
    ...    Relativistic    299793    between -299792.458 and +299792.458 km/s
    ...    Relativistic    -299793    between -299792.458 and +299792.458 km/s
        Select From List By Label    ${REST_FRAME}-velocity-convention-dropdown    ${convention}
        Fill Input Field    ${REST_FRAME}-radial-velocity-input    1000
        Wait Until Page Does Not Contain    Correction is temporarily using
        Fill Input Field    ${REST_FRAME}-radial-velocity-input    ${velocity}
        Wait Until Page Contains    Velocity must be ${limit}. Correction is temporarily using z = 0.
        Element Text Should Be    ${REST_FRAME}-effective-redshift    0
        Velocity Should Be Corrected By    0
    END
    [Teardown]    Teardown Image Viewer Test

Custom Titles And Number Formats
    [Setup]    Setup Image Viewer Test
    Load Initial Image    disk_0.fits
    Append Image    disk_1.fits
    Open Settings Beside Image    Title
    Toggle Setting    Visible
    Toggle Setting    Custom text
    Setting Should Be Text    Text    disk_1.fits
    Fill Setting    Text    Second 100% "b"
    # each image has its own title
    Select Image In List    0
    Setting Should Be Text    Text    disk_0.fits
    Fill Setting    Text    First
    Select Image In List    1
    Setting Should Be Text    Text    Second 100% "b"
    Select Image In List    0
    Setting Should Be Text    Text    First
    # the formats of the coordinates in the center of the image
    ${longitude}    ${latitude}=    Get Coordinates At Position    ${INITIAL_IMAGE_FOLDER}/disk_0.fits    255.5    255.5
    Open Settings Tab    Numbers
    Toggle Setting    Custom format
    FOR    ${x_format}    ${y_format}    ${x_scale}    IN
    ...    H:M:S    D:M:S    15
    ...    Degrees    Degrees    1
    ...    D:M:S    Degrees    1
    ...    H:M:S    H:M:S    15
        Open Settings Tab    Numbers
        Select From List By Label    ${{$SETTING.replace('LABEL', 'Format (X)')}}//select    ${x_format}
        Select From List By Label    ${{$SETTING.replace('LABEL', 'Format (Y)')}}//select    ${y_format}
        Open Settings Tab    Pan and Zoom
        ${x}=    Get Setting    Center (X)
        ${y}=    Get Setting    Center (Y)
        Coordinate Should Be    ${x}    ${x_format}    ${{${longitude} / ${x_scale}}}
        Coordinate Should Be    ${y}    ${y_format}    ${{${latitude} / (15 if $y_format == 'H:M:S' else 1)}}
    END
    [Teardown]    Teardown Image Viewer Test

Limits Of Number Fields In Settings
    [Documentation]    After an invalid entry, the field must show a value that is possible.
    [Setup]    Setup Image Viewer Test
    Load Initial Image    disk_0.fits
    Open Settings Beside Image    Ticks
    # the arrow keys stop at the maximum
    Fill Setting    Width    29
    Press Keys    ${{$SETTING.replace('LABEL', 'Width')}}//input    ARROW_UP    ARROW_UP    ARROW_UP
    Setting Should Be Text    Width    30
    FOR    ${tab}    ${value}    ${maximum}    IN    Ticks    40    30    Border    45    30    Colorbar    500    100
        Open Settings Tab    ${tab}
        Fill Setting    Width    5
        Setting Should Be Text    Width    5
        Fill Setting    Width    ${value}
        # open the tab again
        Open Settings Tab    Beam
        Open Settings Tab    ${tab}
        ${actual}=    Get Setting    Width
        Run Keyword And Continue On Failure    Should Be True    1 <= float($actual) <= ${maximum}    msg=${tab}: the width field shows ${actual}, which is more than ${maximum}
    END
    [Teardown]    Teardown Image Viewer Test

Settings Dialog And Workspace
    [Setup]    Setup Image Viewer Test
    Load Initial Image    ${PV_IMAGE}
    Tab Should Be    Conversion    disabled=${False}
    Load Image    ${IMAGE}
    # a double click on the button with the hand opens the settings
    Hover Over Image    0    0
    Double Click Element    data:testid:toolbar-region-moving-button
    Wait Until Page Contains Element    //*[@role="tab" and normalize-space()="Pan and Zoom" and @aria-selected="true"]
    Tab Should Be    Conversion    disabled=${True}
    Append Image    ${OTHER_IMAGE}
    Place Settings Beside Image
    Toggle Setting    Offset coordinates
    Fill Setting    Offset center (X)    17:56:21.30
    Fill Setting    Offset center (Y)    -21:57:22.00
    Open Settings Tab    Title
    Toggle Setting    Visible
    Toggle Setting    Custom text
    Fill Setting    Text    My title
    Open Settings Tab    Global
    Fill Input Field    ${GRID_SETTING}-columns-input    1
    Panels Should Be    0-0    0-1    columns=1    rows=2
    Open Settings Tab    Ticks
    Fill Setting    Width    4
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Save Workspace']
    Input Text    //input[@placeholder="Enter workspace name"]    tmp_image_viewer
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Save']
    Dismiss Toast    Workspace saved
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Load Initial Image    disk_0.fits
    Load Workspace    image_viewer
    # the dialog is open with the same tab
    Page Should Show    ${OTHER_IMAGE}    0-0    0-1
    Wait Until Page Contains Element    //*[@role="tab" and normalize-space()="Ticks" and @aria-selected="true"]
    Setting Should Be Text    Width    4
    Open Settings Tab    Title
    Setting Should Be Text    Text    My title
    Open Settings Tab    Pan and Zoom
    ${x}    ${y}=    Get Position At Coordinates    ${INITIAL_IMAGE_FOLDER}/${OTHER_IMAGE}    17:56:21.30    -21:57:22.00
    Origin Should Be    ${x}    ${y}
    [Teardown]    Teardown Image Viewer Test


*** Keywords ***
Setup Image Viewer Test
    [Documentation]    The grid of the panels and the rest frame settings are preferences, and the workspaces are saved in the home folder.
    ...                So the tests use their own one for CARTA.
    Use Private Preferences
    Setup carta_backend And Open Browser To CARTA

Teardown Image Viewer Test
    Kill carta_backend And Close Browser
    Remove Private Preferences

Open Settings Tab
    [Arguments]    ${tab}
    Click Element    //*[@role="tab" and normalize-space()="${tab}"]
    Sleep    0.3

Place Settings Beside Image
    [Documentation]    Move the dialog to the right side of the window, since it covers the image.
    Perform Mouse Actions    //*[normalize-space(text())="Image View Settings"]    .drag_and_drop_by_offset($element, 640, -30)
    Sleep    0.3

Open Settings Beside Image
    [Arguments]    ${tab}
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Wait Until Page Contains Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Sleep    0.5
    Place Settings Beside Image
    Open Settings Tab    ${tab}

Toggle Rest Frame Correction
    Click Element    css:.rest-frame-panel .bp6-switch
    Sleep    0.3

Get Setting
    [Arguments]    ${label}
    ${value}=    Get Value    ${{$SETTING.replace('LABEL', $label)}}//input
    RETURN    ${value}

Fill Setting
    [Documentation]    Enter a value in the field with the label in the open tab.
    [Arguments]    ${label}    ${value}
    Fill Input Field    ${{$SETTING.replace('LABEL', $label)}}//input    ${value}
    Sleep    0.3

Toggle Setting
    [Arguments]    ${label}
    Click Element    ${{$SETTING.replace('LABEL', $label)}}//label[contains(@class, "bp6-switch")]
    Sleep    0.3

Setting Should Be Text
    [Arguments]    ${label}    ${expected}
    ${value}=    Get Setting    ${label}
    Should Be Equal As Strings    ${value}    ${expected}

Settings Should Be
    [Documentation]    Compare the numbers in the fields with the labels.
    [Arguments]    &{expected}
    Sleep    0.3
    FOR    ${label}    ${number}    IN    &{expected}
        ${value}=    Get Setting    ${label}
        Values Should Match    ${{[$value]}}    ${{[$number]}}    0.001
    END

Use Image Coordinates
    Click Element    ${{$SETTING.replace('LABEL', 'Coordinate')}}//*[normalize-space(text())="Image"]
    Sleep    0.3

Use World Coordinates
    Click Element    ${{$SETTING.replace('LABEL', 'Coordinate')}}//*[normalize-space(text())="World"]
    Sleep    0.3

Get Zoom To Fit
    [Documentation]    Return the zoom that shows the whole ${IMAGE}.
    ${width}    ${height}=    Get Element Size    ${STAGE}
    RETURN    ${{min(${width} / 324, ${height} / 273)}}

Get Cursor Position
    [Documentation]    Return the position in the image from the cursor information widget. The offset is from the center in screen pixels.
    [Arguments]    ${x}    ${y}
    Hover Over Image    ${x}    ${y}
    ${text}=    Get Text    data:testid:simple-table-0-4
    RETURN    ${{[float(value) for value in $text.split()]}}

Get View
    [Documentation]    Return the zoom of the x and the y axis, and the position in the center. They are calculated from two positions.
    [Arguments]    ${x_offset}=100    ${y_offset}=60
    ${start}=    Get Cursor Position    -${x_offset}    -${y_offset}
    ${end}=    Get Cursor Position    ${x_offset}    ${y_offset}
    RETURN    ${{[2 * ${x_offset} / ($end[0] - $start[0]), 2 * ${y_offset} / ($start[1] - $end[1]), ($start[0] + $end[0]) / 2, ($start[1] + $end[1]) / 2]}}

View Should Be
    [Arguments]    ${x_zoom}    ${y_zoom}    ${x}    ${y}    ${x_offset}=100    ${y_offset}=60
    ${view}=    Get View    ${x_offset}    ${y_offset}
    Numbers Should Be Close    ${view}[:2]    ${{[$x_zoom, $y_zoom]}}    0.003
    # the center can be at a half of a screen pixel
    Values Should Match    ${view}[2:3]    ${{[$x]}}    ${{0.51 / float($x_zoom) + 0.01}}
    Values Should Match    ${view}[3:]    ${{[$y]}}    ${{0.51 / float($y_zoom) + 0.01}}

Wheel Should Zoom
    [Documentation]    Turn the mouse wheel. The position under the mouse stays the same. The zoom of an axis does not change with None.
    [Arguments]    ${distance}    ${x_grows}    ${y_grows}    ${key}=${None}
    ${view}=    Get View
    ${position}=    Get Cursor Position    60    40
    ${press}=    Set Variable    ${{f".key_down(selenium.webdriver.Keys.{$key})" if $key else ''}}
    ${release}=    Set Variable    ${{f".key_up(selenium.webdriver.Keys.{$key})" if $key else ''}}
    Perform Mouse Actions    ${STAGE}    ${press}.scroll_from_origin(selenium.webdriver.common.actions.wheel_input.ScrollOrigin.from_element($element, 60, 40), 0, ${distance})${release}
    Sleep    0.5
    ${new_position}=    Get Cursor Position    60    40
    Values Should Match    ${new_position}    ${position}    ${{0.51 / min($view[:2]) + 0.01}}
    ${new_view}=    Get View
    FOR    ${axis}    ${grows}    IN    0    ${x_grows}    1    ${y_grows}
        ${ratio}=    Set Variable    ${{$new_view[${axis}] / $view[${axis}]}}
        Should Be True    abs($ratio - 1) < 0.005 if $grows is None else $ratio > 1.1 if $grows else $ratio < 0.9    msg=The zoom of the axis ${axis} changes by a factor of ${ratio}
    END

Select Zoom Axis
    [Arguments]    ${axis}
    Click Toolbar Button    pv-zoom-axis-button
    Click Element    data:testid:pv-zoom-axis-${axis}
    Sleep    0.5

Origin Should Be
    [Documentation]    Check the origin of the offset coordinates in pixels. The fields must be in world coordinates.
    [Arguments]    ${x}    ${y}
    Sleep    0.3
    ${x_text}=    Get Text    ${{$SETTING.replace('LABEL', 'Offset center (X)')}}//*[contains(@class, "info-string")]
    ${y_text}=    Get Text    ${{$SETTING.replace('LABEL', 'Offset center (Y)')}}//*[contains(@class, "info-string")]
    ${origin}=    Evaluate    [re.search(r'Image: (\\S+) px', text).group(1) for text in ($x_text, $y_text)]    modules=re
    Values Should Match    ${origin}    ${{[$x, $y]}}    0.01

Offset Grid Should Be At
    [Documentation]    The lines of the grid are at each 2 arcsec from the origin, which are 40 pixels of ${IMAGE}. The view is the one
    ...                of the whole image.
    [Arguments]    ${x}    ${y}
    ${zoom}=    Get Zoom To Fit
    ${width}    ${height}=    Get Element Size    ${STAGE}
    ${stage}=    Get WebElement    ${STAGE}
    ${viewer}=    Get WebElement    ${VIEWER_DIV}
    ${left}=    Evaluate    $stage.rect['x'] - $viewer.rect['x']
    ${top}=    Evaluate    $stage.rect['y'] - $viewer.rect['y']
    # the lines in the part of the viewer that the settings do not cover
    ${columns}=    Evaluate    [value for step in range(-9, 10) if 10 < (value := (${x} + 40 * step - 161.5) * ${zoom} + ${width} / 2) < 540]
    ${rows}=    Evaluate    [value for step in range(-9, 10) if 50 < (value := (136 - ${y} + 40 * step) * ${zoom} + ${height} / 2) < ${height} - 10]
    Mouse Over    data:testid:image-view-header-title
    Sleep    1
    ${image}=    Set Variable    ${OUTPUT_DIR}/offset_grid.png
    Capture Element Screenshot    ${VIEWER_DIV}    ${image}
    # a grey color of the image is not within the tolerance
    FOR    ${row}    IN    120    200    330
        Color Should Cross Line At    ${image}    row ${row}    33,93,176    ${{[$left + value for value in $columns]}}    ${{$left + 5}}    ${{$left + 540}}    color_tolerance=60
    END
    FOR    ${column}    IN    130    300    500
        Color Should Cross Line At    ${image}    column ${column}    33,93,176    ${{[$top + value for value in $rows]}}    ${{$top + 45}}    ${{$top + $height - 5}}    color_tolerance=60
    END
    Remove Files    ${image}

Panels Should Be
    [Documentation]    Check which panels have an image, and the size of each of them in a grid with this number of columns and rows.
    [Arguments]    @{panels}    ${columns}    ${rows}
    Wait Until Keyword Succeeds    5s    0.3s    Panels Should Be Now    ${panels}    ${columns}    ${rows}

Panels Should Be Now
    [Arguments]    ${panels}    ${columns}    ${rows}
    ${elements}=    Get WebElements    css:.image-panel-div
    ${ids}=    Evaluate    [element.get_attribute('id') for element in $elements]
    Should Be Equal    ${ids}    ${{[f'image-panel-{panel}' for panel in $panels]}}
    ${width}    ${height}=    Get Element Size    css:.image-view-div
    FOR    ${element}    IN    @{elements}
        ${panel_width}    ${panel_height}=    Get Element Size    ${element}
        Values Should Match    ${{[$panel_width, $panel_height]}}    ${{[$width / ${columns}, $height / ${rows}]}}    3
    END

Page Should Show
    [Documentation]    Check the name of the active image and the panels.
    [Arguments]    ${name}    @{panels}
    Wait Until Keyword Succeeds    5s    0.2s    Element Text Should Be    ${VIEWER_TAB_TITLE}    ${name}
    ${elements}=    Get WebElements    css:.image-panel-div
    ${ids}=    Evaluate    [element.get_attribute('id') for element in $elements]
    Should Be Equal    ${ids}    ${{[f'image-panel-{panel}' for panel in $panels]}}

Velocity Should Be Corrected By
    [Documentation]    Compare the velocity under the mouse with the one from the frequency in the header of ${PV_IMAGE}.
    [Arguments]    ${redshift}
    ${position}=    Get Cursor Position    47    33
    ${text}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
    ${velocity}=    Evaluate    re.search(r'WCS: \\(\\S+, (\\S+)\\)', $text).group(1)    modules=re
    ${frequency}=    Evaluate    32854322295.24 + 5e6 * $position[1]
    ${expected}=    Evaluate    299792.458 * (1 - ${frequency} * (1 + ${redshift}) / 691473076300)
    # the position has three digits
    Values Should Match    ${{[$velocity]}}    ${{[$expected]}}    ${{0.1 + 0.005 * abs(1 + ${redshift})}}

Coordinate Should Be
    [Documentation]    Compare a coordinate as text with the number of degrees or hours.
    [Arguments]    ${text}    ${format}    ${expected}
    Should Match Regexp    ${text}    ${{'^-?[0-9.]+$' if $format == 'Degrees' else '^-?[0-9]+:[0-9][0-9]:[0-9][0-9][.][0-9]+$'}}
    ${value}=    Evaluate    (-1 if $text.startswith('-') else 1) * sum(float(part) / 60 ** index for index, part in enumerate($text.lstrip('-').split(':')))
    Values Should Match    ${{[$value]}}    ${{[$expected]}}    1e-7

Tab Should Be
    [Documentation]    Check if the tab of the settings is disabled.
    [Arguments]    ${tab}    ${disabled}
    ${is_open}=    Run Keyword And Return Status    Page Should Contain Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    IF    not ${is_open}    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Wait Until Page Contains Element    //*[@role="tab" and normalize-space()="${tab}" and @aria-disabled="${{str(${disabled}).lower()}}"]
    IF    not ${is_open}    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
