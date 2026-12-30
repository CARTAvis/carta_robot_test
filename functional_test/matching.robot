*** Settings ***
Documentation     Load multiple images and match them
...               The tests from "Channels Of Spectrally Matched Cubes" on compare the matched channels and positions with the ones that are
...               calculated from the headers of the image files.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/PixelLibrary.py


*** Variables ***
${CO_IMAGE}    HD163296_CO_2_1_subimage.fits
${13CO_IMAGE}    HD163296_13CO_2-1_subimage.fits
${C18O_IMAGE}    HD163296_C18O_2-1_subimage.fits
${ALERT}    //*[contains(@class, "bp6-alert")]


*** Test Cases ***
Match Images Spatially And Spectrally
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Mouse Over    ${VIEWER_DIV}
    #Sleep    1
    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Append Image    M17_SWex.image
    Mouse Over    ${VIEWER_DIV}
    #Sleep    1
    # match M17_SWex.image to M17_SWex.fits
    Click Element    css:#image-panel-0-0 [data-testid="match-button"]
    Click Element    //*[contains(text(), "Spectral (VRAD) and spatial")]
    Click Element    //*[contains(text(), "Animator")]
    Repeat Keyword    5    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    14.2200 km/s
    Sleep    0.2
    Mouse Over    ${VIEWER_DIV}
    #Sleep    0.5
    Mouse Out    ${VIEWER_DIV}
    Sleep    1.0
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    casa_zoomed_matched_${key}.png
    Cursor Values Should Be    a[5]    a=M17_SWex.fits
    #Sleep    0.5
    Click Element    ${ANIMATOR_IMAGE_RADIO_BUTTON}
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Mouse Over    ${VIEWER_DIV}
    #Sleep    0.5
    Mouse Out    ${VIEWER_DIV}
    #Sleep    1.0
    Capture Element Screenshot    ${VIEWER_DIV}    fits_zoomed_matched_${key}.png
    Cursor Values Should Be    a[5]    a=M17_SWex.fits
    #Sleep    0.5
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    #Sleep    0.5
    Set Selenium Speed    0
    PNG Images Should Be Identical    fits_zoomed_matched_${key}.png    casa_zoomed_matched_${key}.png
    Remove Files    fits_zoomed_matched_${key}.png    casa_zoomed_matched_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Match Wide-Field Images Spatially
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    Gaussian2.fits
    # create a point region at the view center via the region shortcut button
    Create Point Region At Coordinates    ${VIEWER_DIV}    0    0
    # edit the position of the point region in image coordinate in the region config dialog
    Double Click Element    ${VIEWER_DIV}
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="X Coordinate"]    DELETE
    Input Text    //input[@placeholder="X Coordinate"]    465.5
    Press Keys    //input[@placeholder="Y Coordinate"]    DELETE
    Input Text    //input[@placeholder="Y Coordinate"]    483
    Click Element    data:testid:region-dialog-header-close-button
    # center the point region in the view by clicking the center button in the region list widget
    Click Element    //*[contains(text(), "Region List")]
    Click Element    data:testid:region-list-table-row-2-center-cell
    Append Image    Gaussian_SE2.fits
    Mouse Over    ${VIEWER_DIV}
    #Sleep    1
    # match Gaussian_SE2.fits to Gaussian2.fits
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    #Sleep    0.5
    Mouse Out    ${VIEWER_10_MATCH_BUTTON}
    #Sleep    0.5
    Click Element    //*[contains(text(), "Spatial only")]
    # zoom in the image with the zoom-in button
    Repeat Keyword    3    Click Element    ${VIEWER_10_ZOOM_IN_BUTTON}
    # select the point region in the region list and delete it
    Press Keys    data:testid:region-list-table-row-2    DELETE
    #Sleep    0.5
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    matched_multipanel_${key}.png
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    #Sleep    1
    Capture Element Screenshot    ${VIEWER_DIV}    matched_2nd_image_${key}.png
    ${other_positions}    ${values}=    Get Cursor Values
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    #Sleep    0.5
    Capture Element Screenshot    ${VIEWER_DIV}    matched_1st_image_${key}.png
    ${positions}    ${values}=    Get Cursor Values
    # The same places of the viewer show the same coordinates. The positions are rounded to pixels, and CARTA only moves, scales and
    # rotates the second image, so that it is not exactly at the same place far away from the center
    FOR    ${position}    ${other_position}    IN ZIP    ${positions}    ${other_positions}
        ${expected}=    Get Matched Position    ${INITIAL_IMAGE_FOLDER}/Gaussian2.fits    ${INITIAL_IMAGE_FOLDER}/Gaussian_SE2.fits    @{position}
        Values Should Match    ${other_position}    ${{$expected[:2]}}    1.5
    END
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    #Sleep    0.5
    Set Selenium Speed    0
    PNG Pixel XY Should Match RGBA    matched_1st_image_${key}.png    379,217,252,254,164,255
    PNG Pixel XY Should Match RGBA    matched_2nd_image_${key}.png    379,217,252,254,164,255
    PNG Two Pixels Should Have Matched RGBA    matched_multipanel_${key}.png    190,217,570,217
    Remove Files    matched_multipanel_${key}.png    matched_2nd_image_${key}.png    matched_1st_image_${key}.png
    [Teardown]    Kill carta_backend And Close Browser    


Matched Region Canvas Rendering Multiple Panel View
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    pixel_shader_test.fits
    # create a rectangle region at view center via the shortcut button
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    # enable region config dialog and set a new size and a new styling
    Double Click Element    ${VIEWER_DIV}
    Click Element    //*[contains(text(), "Image")]
    Press Keys    (//input[@placeholder="X Coordinate"])[1]    DELETE
    Input Text    (//input[@placeholder="X Coordinate"])[1]    5
    Press Keys    (//input[@placeholder="Y Coordinate"])[1]    DELETE
    Input Text    (//input[@placeholder="Y Coordinate"])[1]    1
    Press Keys    //input[@placeholder="Width"]    DELETE
    Input Text    //input[@placeholder="Width"]    1
    Press Keys    //input[@placeholder="Height"]    DELETE
    Input Text    //input[@placeholder="Height"]    1
    Click Element    data:testid:region-dialog-styling-tab-title
    Press Keys    data:testid:region-dialog-line-width-input    DELETE
    Input Text    data:testid:region-dialog-line-width-input    3
    Click Element    data:testid:region-dialog-header-close-button
    Append Image    pixel_shader_test.fits
    # match the 2nd pixel_shader_test.fits to the 1st pixel_shader_test.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Mouse Out    ${VIEWER_10_MATCH_BUTTON}
    #Sleep    0.5
    Click Element    //*[contains(text(), "Spatial only")]
    Mouse Out    ${VIEWER_DIV}
    #Sleep    0.5
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Set Selenium Speed    0
    # control points left region
    PNG Pixel XY Should Match RGBA    check_${key}.png    159,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    159,217,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    159,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    189,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    220,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    220,217,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    220,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    189,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    189,171,255,255,255,255
    # rectangle sides left region
    PNG Pixel XY Should Match RGBA    check_${key}.png    159,201,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    159,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    174,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    205,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    220,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    220,201,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    205,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    174,186,46,230,214,255
    # control points right region
    PNG Pixel XY Should Match RGBA    check_${key}.png    538,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    538,217,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    538,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    568,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    599,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    599,217,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    599,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    568,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    568,171,255,255,255,255
    # rectangle sides right region
    PNG Pixel XY Should Match RGBA    check_${key}.png    538,201,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    538,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    553,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    584,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    599,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    599,201,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    584,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    553,186,46,230,214,255
    Set Selenium Speed    ${DELAY}
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    #Sleep    0.5
    Capture Element Screenshot    ${VIEWER_DIV}    check2_${key}.png
    Set Selenium Speed    0
    # control points left region
    PNG Pixel XY Should Match RGBA    check2_${key}.png    159,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    159,217,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    159,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    189,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    220,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    220,217,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    220,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    189,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    189,171,255,255,255,255
    # rectangle sides left region
    PNG Pixel XY Should Match RGBA    check2_${key}.png    159,201,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    159,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    174,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    205,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    220,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    220,201,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    205,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    174,186,46,230,214,255
    # control points right region
    PNG Pixel XY Should Match RGBA    check2_${key}.png    538,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    538,217,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    538,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    568,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    599,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    599,217,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    599,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    568,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    568,171,255,255,255,255
    # rectangle sides right region
    PNG Pixel XY Should Match RGBA    check2_${key}.png    538,201,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    538,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    553,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    584,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    599,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    599,201,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    584,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    553,186,46,230,214,255
    Set Selenium Speed    ${DELAY}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    #Sleep    0.5
    Capture Element Screenshot    ${VIEWER_DIV}    check3_${key}.png
    PNG Images Should Be Identical    check_${key}.png    check3_${key}.png
    # de-select the region
    Press Keys    ${VIEWER_DIV}    ESCAPE
    Mouse Out    ${VIEWER_DIV}
    #Sleep    0.5
    Capture Element Screenshot    ${VIEWER_DIV}    check4_${key}.png
    Set Selenium Speed    0
    # control points left region
    PNG Pixel XY Should Match RGBA    check4_${key}.png    159,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    159,217,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    159,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    189,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    220,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    220,217,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    220,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    189,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    189,171,207,68,70,255
    # rectangle sides left region
    PNG Pixel XY Should Match RGBA    check4_${key}.png    159,201,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    159,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    174,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    205,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    220,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    220,201,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    205,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    174,186,46,230,214,255
    # control points right region
    PNG Pixel XY Should Match RGBA    check4_${key}.png    538,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    538,217,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    538,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    568,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    599,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    599,217,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    599,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    568,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    568,171,207,68,70,255
    # rectangle sides right region
    PNG Pixel XY Should Match RGBA    check4_${key}.png    538,201,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    538,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    553,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    584,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    599,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    599,201,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    584,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check4_${key}.png    553,186,46,230,214,255
    Remove Files    check_${key}.png    check2_${key}.png    check3_${key}.png    check4_${key}.png
    [Teardown]    Kill carta_backend And Close Browser




Matched Region Canvas Rendering Single Panel View
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    pixel_shader_test.fits
    # create a rectangle region at view center via the shortcut button
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    # enable region config dialog and set a new size and a new styling
    Double Click Element    ${VIEWER_DIV}
    Click Element    //*[contains(text(), "Image")]
    Press Keys    (//input[@placeholder="X Coordinate"])[1]    DELETE
    Input Text    (//input[@placeholder="X Coordinate"])[1]    5
    Press Keys    (//input[@placeholder="Y Coordinate"])[1]    DELETE
    Input Text    (//input[@placeholder="Y Coordinate"])[1]    1
    Press Keys    //input[@placeholder="Width"]    DELETE
    Input Text    //input[@placeholder="Width"]    1
    Press Keys    //input[@placeholder="Height"]    DELETE
    Input Text    //input[@placeholder="Height"]    1
    Click Element    data:testid:region-dialog-styling-tab-title
    Press Keys    data:testid:region-dialog-line-width-input    DELETE
    Input Text    data:testid:region-dialog-line-width-input    3
    Click Element    data:testid:region-dialog-header-close-button
    Append Image    pixel_shader_test.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Mouse Out    ${VIEWER_10_MATCH_BUTTON}
    #Sleep    0.5
    Click Element    //*[contains(text(), "Spatial only")]
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Mouse Out    ${VIEWER_DIV}
    # this sleep is necessary for an unknown reason to make the test work... [TODO: investigate this] 
    Sleep    0.5
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    # test region canvas rendering
    Set Selenium Speed    0
    # control points
    PNG Pixel XY Should Match RGBA    check_${key}.png    348,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    348,217,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    348,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    380,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    410,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    410,217,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    410,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    380,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    379,172,255,255,255,255
    # rectangle sides
    PNG Pixel XY Should Match RGBA    check_${key}.png    348,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    348,202,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    364,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    395,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    410,202,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    410,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    395,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    364,248,46,230,214,255
    Set Selenium Speed    ${DELAY}
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    #Sleep    0.5
    Capture Element Screenshot    ${VIEWER_DIV}    check2_${key}.png
    # test region canvas rendering
    Set Selenium Speed    0
    # control points
    PNG Pixel XY Should Match RGBA    check2_${key}.png    348,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    348,217,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    348,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    380,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    410,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    410,217,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    410,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    380,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    379,172,255,255,255,255
    # rectangle sides
    PNG Pixel XY Should Match RGBA    check2_${key}.png    348,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    348,202,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    364,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    395,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    410,202,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    410,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    395,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    364,248,46,230,214,255
    Set Selenium Speed    ${DELAY}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    #Sleep    0.5
    Capture Element Screenshot    ${VIEWER_DIV}    check3_${key}.png
    # test region canvas rendering
    Set Selenium Speed    0
    # control points
    PNG Pixel XY Should Match RGBA    check3_${key}.png    348,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    348,217,255,255,255,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    348,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    380,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    410,186,255,255,255,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    410,217,255,255,255,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    410,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    380,248,255,255,255,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    379,172,255,255,255,255
    # rectangle sides
    PNG Pixel XY Should Match RGBA    check3_${key}.png    348,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    348,202,46,230,214,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    364,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    395,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    410,202,46,230,214,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    410,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    395,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check3_${key}.png    364,248,46,230,214,255
    Set Selenium Speed    ${DELAY}
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Remove Files    check_${key}.png    check2_${key}.png    check3_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Match Contours Spatially
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    small_gaussian.fits
    Append Image    Gaussian2.fits
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    # set a contour level of 0.5
    Input Text    css:[data-testid="contour-config-level-input-form"] input    0.5
    # go to the styling tab and set the thickness to 5
    Click Element    data:testid:contour-dailog-styling-tab-title
    Input Text    data:testid:contour-thickness-input    5
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    #Sleep    1
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    # use the match button in the Gaussian2.fits panel to match to small_gaussian.fits
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Mouse Over    //*[contains(text(), "Spatial only")]
    Click Element    //*[contains(text(), "Spatial only")]
    Mouse Out    ${VIEWER_DIV}
    #Sleep    1
    Capture Element Screenshot    ${VIEWER_DIV}    check2_${key}.png
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    # set a contour level of 0.5
    Input Text    css:[data-testid="contour-config-level-input-form"] input    0.5
    # go to the styling tab and set the thickness to 5
    Click Element    data:testid:contour-dailog-styling-tab-title
    Input Text    data:testid:contour-thickness-input    5
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    #Sleep    1
    Capture Element Screenshot    ${VIEWER_DIV}    check3_${key}.png
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    ${VIEWER_10_ZOOM_TO_FIT_BUTTON}
    Mouse Out    ${VIEWER_DIV}
    #Sleep    1
    Capture Element Screenshot    ${VIEWER_DIV}    check4_${key}.png
    Set Selenium Speed    0
    PNG Images Should Be Different    check_${key}.png    check2_${key}.png
    PNG Images Should Be Different    check_${key}.png    check3_${key}.png
    PNG Images Should Be Different    check_${key}.png    check4_${key}.png
    PNG Images Should Be Different    check2_${key}.png    check4_${key}.png
    PNG Images Should Be Different    check3_${key}.png    check4_${key}.png
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    190,184,569,184
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    166,195,545,195
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    156,218,535,218
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    166,240,545,240
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    190,252,569,252
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    213,240,592,240
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    224,218,603,218
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    213,195,592,195
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    190,177,569,177
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    162,188,541,188
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    149,218,528,218
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    162,247,541,247
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    190,258,569,258
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    218,247,597,247
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    230,218,609,218
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    218,188,597,188
    PNG Two Pixels Should Have Matched RGBA    check4_${key}.png    108,148,489,148
    PNG Two Pixels Should Have Matched RGBA    check4_${key}.png    108,148,248,298
    PNG Two Pixels Should Have Matched RGBA    check4_${key}.png    248,298,630,293
    Remove Files    check_${key}.png    check2_${key}.png    check3_${key}.png    check4_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Match Catalog Image Overlay Spatially
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    model.fits
    Load Catalog File  model_fits_fk4.xml
    # click the RA dropdown and select RA_d column
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_X_DROPDOWN}
    Click Element    //a[contains(., "RA_d")]
    # click the DEC dropdown and select DEC_d column
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_Y_DROPDOWN}
    Click Element    //a[contains(., "DEC_d")]
    # render catalog overlay by clicking the Plot button
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    Click Element    data:testid:catalog-size-button
    # change mark shape to filled circle
    Click Element    data:testid:catalog-settings-shape-dropdown
    Click Element    data:testid:catalog-settings-shape-circle-filled
    # change marker size to 5
    Input Text    data:testid:catalog-settings-size-input    5
    # close the catalog settings dialog
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    # close the catalog widget
    Click Element    data:testid:catalog-overlay-component-0-header-close-button
    Append Image    model_imregrid_galactic.fits
    Mouse Over    ${VIEWER_10_CANVAS}
    # match model_imregrid_galactic.fits to model_fits_fk4.xml
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Mouse Over    //*[contains(text(), "Spatial only")]
    Click Element    //*[contains(text(), "Spatial only")]
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    ${VIEWER_10_ZOOM_TO_FIT_BUTTON}
    Mouse Out    ${VIEWER_DIV}
    #Sleep    1
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Set Selenium Speed    0
    # matched catalog points
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    100,200,479,200
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    92,216,471,216
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    85,232,464,232
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    274,198,653,198
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    286,211,665,211
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    298,224,677,224
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Match Vector Field Overlay Spatially
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HL_Tau_StokesIQUV_clean.pbcor.fits
    Mouse Over    ${VIEWER_DIV}
    Repeat Keyword    2    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_THRESHOLD_TOGGLE}
    Click Element    ${VECTOR_FIELD_RENDERING_THRESHOLD_OPTION_DROPDOWN}
    Click Element    //*[@id="bp6-tab-panel_undefined_0"]/div/div[5]/div/div/select/option[2]
    Press Keys    ${VECTOR_FIELD_RENDERING_THRESHOLD_INPUT}    0.01
    Click Element    ${VECTOR_FIELD_RENDERING_STYLING_TAB}
    Input Text    ${VECTOR_FIELD_RENDERING_LINE_THICKNESS_INPUT}    2
    Click Element    ${VECTOR_FIELD_RENDERING_CONFIGURATION_TAB}
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Append Image    HL_tau_Stokes_hypercube_IQU.pbcor.fits
    # match HL_tau_Stokes_hypercube_IQU.pbcor.fits to the referene image HL_Tau_StokesIQUV_clean.pbcor.fits
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Click Element     //*[contains(text(), "Spatial only")]
    # rendering a vector field from the 2nd image
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_THRESHOLD_TOGGLE}
    Click Element    ${VECTOR_FIELD_RENDERING_THRESHOLD_OPTION_DROPDOWN}
    Click Element    //*[@id="bp6-tab-panel_undefined_0"]/div/div[5]/div/div/select/option[2]
    Press Keys    ${VECTOR_FIELD_RENDERING_THRESHOLD_INPUT}    0.001
    Click Element    ${VECTOR_FIELD_RENDERING_STYLING_TAB}
    Input Text    ${VECTOR_FIELD_RENDERING_LINE_THICKNESS_INPUT}    2
    Input Text    ${VECTOR_FIELD_RENDERING_LINE_LENGTH_MAX_INPUT}    40
    # apply color-mapped rendering
    Click Element    ${VECTOR_FIELD_RENDERING_COLOR_MODE_DROPDOWN}
    Click Element    ${VECTOR_FIELD_RENDERING_COLOR_MODE_DROPDOWN_COLORMAPPED}
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    # verify screenshot
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    230,220,609,220
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    222,216,601,216
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    230,220,601,216

    Remove files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Matching Vector And Contour From Secondary To Reference
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HL_Tau.POLI.fits
    Append Image    HL_Tau.POLA.fits
    # matching POLA to POLI
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Mouse Over    //*[contains(text(), "Spatial only")]
    Click Element    //*[contains(text(), "Spatial only")]
    # zoom in
    Repeat Keyword    3    Click Element    ${VIEWER_10_ZOOM_IN_BUTTON}
    # trigger vector rendering using POLA (2nd image)
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN}
    Click Element    ${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN_NONE}
    Click Element    ${VECTOR_FIELD_RENDERING_STYLING_TAB}
    Input Text    ${VECTOR_FIELD_RENDERING_LINE_THICKNESS_INPUT}    2
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    # trigger contour rendering using POLA (2nd image)
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Input Text    css:[data-testid="contour-config-level-input-form"] input    60
    Click Element    data:testid:contour-dailog-styling-tab-title
    Input Text    data:testid:contour-thickness-input    2
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Set Selenium Speed    0
    # check vector rendering
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    274,252,653,252
    # check contour rendering
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    292,258,671,258
    Remove File    check_${key}.png

    # test workspace snapshot
    Mouse Over    ${VIEWER_10_CANVAS}
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser



Quick Matching All With XYZR Buttons
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Append Image    HD163296_CO_2_1_subimage.fits
    Append Image    S255_CH3CN_subcube.fits
    # Trigger spatial matching
    Click Element    data:testid:image-list-0-matching-xy
    Page Should Contain    Could not enable spatial matching of S255_CH3CN_subcube.fits to reference image HD163296_CO_2_1.mom0.fits. No valid transform was found.
    # Reset zoom for the spatial reference image
    Click Element    ${VIEWER_00_ZOOM_TO_FIT_BUTTON}
    Mouse Out    ${VIEWER_DIV}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_after_XY_${key}.png
    # Trigger raster matching
    Click Element    data:testid:image-list-0-matching-r
    # set 99.9% clip to the 1st image
    Click Element    data:testid:clip-button-99.9
    # set to log scale
    Click Element    //*[contains(text(), "Linear")]
    Click Element    //*[contains(text(), "Log")]
    Capture Element Screenshot    ${VIEWER_DIV}    check_after_XYR_${key}.png
    # Apply a new rest frequency to the 3nd image
    Click Element   data:testid:layer-list-0-header-settings-button
    Click Element   id:bp6-tab-title_layerListSettingsTabs_1
    Clear Input Field  id:numericInput-5
    Input Text    id:numericInput-5    349.4268499    Clear=True
    Click Element    id:numericInput-4  
    Click Element    data:testid:layer-list-0-floating-settings-0-header-close-button
    # Trigger spectral matching
    Click Element    data:testid:image-list-1-matching-z
    # Relocate animator widget
    Drag And Drop    //*[contains(text(), "Animator")]    //*[contains(text(), "Y Profile: Cursor")]
    Click Element    ${ANIMATOR_IMAGE_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    # Click channel slider to set a new channel as active
    Click Element    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div[1]
    # set 1st image as active
    Click Element    ${VIEWER_00_ZOOM_TO_FIT_BUTTON}
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_after_XYZR_${key}.png
    # check screenshots
    PNG Images Should Be Different    check_after_XY_${key}.png    check_after_XYR_${key}.png
    PNG Images Should Be Different    check_after_XYR_${key}.png    check_after_XYZR_${key}.png
    Remove Files    check_after_XY_${key}.png    check_after_XYR_${key}.png    check_after_XYZR_${key}.png
    
    # test workspace snapshot
    Mouse Over    ${VIEWER_00_CANVAS}
    Test Workspace Snapshot
    
    [Teardown]    Kill carta_backend And Close Browser

Setting New Matching References
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Append Image    HD163296_CO_2_1_subimage.fits
    Append Image    S255_CH3CN_subcube.fits

    # get a screenshot before setting new referneces 
    ${key}=    Generate Random String    8
    Capture Element Screenshot    data:testid:layer-list-0-content    check_before_setting_new_ref_${key}.png
    # set the 3rd image as XYZR references
    Open Context Menu    data:testid:image-list-2-matching-xy
    Click Element    //*[contains(text(), "Set as all references")]
    Capture Element Screenshot    data:testid:layer-list-0-content    check_after_setting_new_ref_${key}.png
    # trigger XYZR matching
    Click Element    data:testid:image-list-2-matching-xy
    Page Should Contain    Could not enable spatial matching of HD163296_CO_2_1.mom0.fits to reference image S255_CH3CN_subcube.fits. No valid transform was found.
    Page Should Contain    Could not enable spatial matching of HD163296_CO_2_1_subimage.fits to reference image S255_CH3CN_subcube.fits. No valid transform was found.
    Capture Element Screenshot    ${VIEWER_DIV}    check_after_XY_${key}.png
    Click Element    data:testid:image-list-2-matching-z
    Capture Element Screenshot    ${VIEWER_DIV}    check_after_XYZ_${key}.png
    Click Element    data:testid:image-list-2-matching-r
    Capture Element Screenshot    ${VIEWER_DIV}    check_after_XYZR_${key}.png
    # check screenshots
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    # XY 
    PNG Pixel XY Should Match RGBA    check_before_setting_new_ref_${key}.png    274,40,28,33,39,255
    # R
    PNG Pixel XY Should Match RGBA    check_before_setting_new_ref_${key}.png    364,40,28,33,39,255
    # Z
    PNG Pixel XY Should Match RGBA    check_before_setting_new_ref_${key}.png    304,60,28,33,39,255
    # T
    PNG Pixel XY Should Match RGBA    check_before_setting_new_ref_${key}.png    334,80,28,33,39,255
    # XY
    PNG Pixel XY Should Match RGBA    check_after_setting_new_ref_${key}.png    274,80,28,33,39,255
    # Z
    PNG Pixel XY Should Match RGBA    check_after_setting_new_ref_${key}.png    304,80,28,33,39,255
    # T
    PNG Pixel XY Should Match RGBA    check_after_setting_new_ref_${key}.png    334,80,28,33,39,255
    # R
    PNG Pixel XY Should Match RGBA    check_after_setting_new_ref_${key}.png    364,80,28,33,39,255
    ELSE
    # XY 
    PNG Pixel XY Should Match RGBA    check_before_setting_new_ref_${key}.png    274,40,28,33,39,255
    # R
    PNG Pixel XY Should Match RGBA    check_before_setting_new_ref_${key}.png    364,40,28,33,39,255
    # Z
    PNG Pixel XY Should Match RGBA    check_before_setting_new_ref_${key}.png    304,60,28,33,39,255
    # T
    PNG Pixel XY Should Match RGBA    check_before_setting_new_ref_${key}.png    334,80,28,33,39,255
    # XY
    PNG Pixel XY Should Match RGBA    check_after_setting_new_ref_${key}.png    274,80,28,33,39,255
    # Z
    PNG Pixel XY Should Match RGBA    check_after_setting_new_ref_${key}.png    304,80,28,33,39,255
    # T
    PNG Pixel XY Should Match RGBA    check_after_setting_new_ref_${key}.png    334,80,28,33,39,255
    # R
    PNG Pixel XY Should Match RGBA    check_after_setting_new_ref_${key}.png    364,80,28,33,39,255
    END

    PNG Images Should Be Different    check_after_XY_${key}.png    check_after_XYZ_${key}.png
    PNG Images Should Be Different    check_after_XYZ_${key}.png    check_after_XYZR_${key}.png

    Remove Files    check_after_XY_${key}.png    check_after_XYZ_${key}.png    check_after_XYZR_${key}.png    check_before_setting_new_ref_${key}.png    check_after_setting_new_ref_${key}.png
    
    # test workspace snapshot
    Click Element    ${VIEWER_00_CANVAS}
    Click Element    ${VIEWER_01_CANVAS}
    Test Workspace Snapshot
    
    [Teardown]    Kill carta_backend And Close Browser


Quick Unmatching All With XYZR Buttons
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1_subimage.fits
    Append Image    HD163296_13CO_2-1_subimage.fits
    Append Image    HD163296_C18O_2-1_subimage.fits
    # Trigger XYZR matching
    Click Element    data:testid:image-list-0-matching-xy
    Click Element    data:testid:image-list-0-matching-z
    Click Element    data:testid:image-list-0-matching-r
    Change Raster Colormap    tab10
    Sleep    1
    # set new references
    Open Context Menu    data:testid:image-list-2-matching-xy
    Click Element    //*[contains(text(), "Set as all references")]
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_after_matching_${key}.png
    # Trigger XYZR unmatching
    Click Element    data:testid:image-list-2-matching-xy
    Click Element    data:testid:image-list-2-matching-z
    Click Element    data:testid:image-list-2-matching-r
    Capture Element Screenshot    ${VIEWER_DIV}    check_after_unmatching_${key}.png
    # configure zoom level, channel, and raster config of the 3rd image
    Click Element    ${VIEWER_01_ZOOM_TO_FIT_BUTTON}
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_after_unmatching_set_zoom_${key}.png
    Click Element    data:testid:clip-button-90
    Capture Element Screenshot    ${VIEWER_DIV}    check_after_unmatching_set_clip_${key}.png
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    Capture Element Screenshot    ${VIEWER_DIV}    check_after_unmatching_set_channel_${key}.png

    # check screenshots
    Set Selenium Speed    0
    PNG Images Should Be Identical    check_after_matching_${key}.png    check_after_unmatching_${key}.png

    PNG Images Should Be Different    check_after_unmatching_${key}.png    check_after_unmatching_set_zoom_${key}.png
    PNG Pixel XY Should Match RGBA    check_after_unmatching_set_zoom_${key}.png    124,73,23,190,207,255
    PNG Pixel XY Should Match RGBA    check_after_unmatching_set_zoom_${key}.png    674,100,140,86,75,255
    PNG Pixel XY Should Match RGBA    check_after_unmatching_set_zoom_${key}.png    102,355,214,39,40,255

    PNG Images Should Be Different    check_after_unmatching_${key}.png    check_after_unmatching_set_clip_${key}.png
    PNG Pixel XY Should Match RGBA    check_after_unmatching_set_clip_${key}.png    124,73,23,190,207,255
    PNG Pixel XY Should Match RGBA    check_after_unmatching_set_clip_${key}.png    674,100,140,86,75,255
    PNG Pixel XY Should Match RGBA    check_after_unmatching_set_clip_${key}.png    165,386,31,119,180,255

    PNG Images Should Be Different    check_after_unmatching_${key}.png    check_after_unmatching_set_channel_${key}.png
    PNG Pixel XY Should Match RGBA    check_after_unmatching_set_channel_${key}.png    124,73,23,190,207,255
    PNG Pixel XY Should Match RGBA    check_after_unmatching_set_channel_${key}.png    674,100,140,86,75,255
    PNG Pixel XY Should Match RGBA    check_after_unmatching_set_channel_${key}.png    128,381,31,119,180,255

    Remove Files    check_after_matching_${key}.png    check_after_unmatching_${key}.png    check_after_unmatching_set_zoom_${key}.png    check_after_unmatching_set_clip_${key}.png    check_after_unmatching_set_channel_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Match Images Using DATEOBS to Form a Time Series
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    variable_source_09.fits
    Append Image    variable_source_04.fits
    Append Image    variable_source_10.fits
    Append Image    variable_source_08.fits

    # trigger DATEOBS matching for all images
    Click Element    data:testid:image-list-3-matching-t

    # switch to the animator widget
    Click Element    //*[contains(text(), "Animator")]
    # verify time series is formed with the correct order
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    01-01 16:00
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[2]    01-02 13:20
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[3]    01-02 18:40
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[4]    01-03 00:00

    # switch to the image list to disable DATEOBS matching for the 1st image (image id=1)
    Click Element    //*[contains(text(), "Image List")]
    Click Element    data:testid:image-list-1-matching-t

    # switch back to the animator widget
    Click Element    //*[contains(text(), "Animator")]
    # verify time series is formed with the correct order
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[1]    01-02 13:20
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[2]    01-02 18:40
    Element Should Contain    //*[@id="root"]/div/div[16]/div/div[10]/div/div/div/div/div[2]/div[2]/div[1]/div/div[2]/div[3]    01-03 00:00

    # switch back to the image list and unmatch all images using DATEOBS
    Click Element    //*[contains(text(), "Image List")]
    Repeat Keyword    2    Click Element    data:testid:image-list-3-matching-t

    # switch back to the animator widget
    Click Element    //*[contains(text(), "Animator")]
    Element Should Not Contain    data:testid:animator-0-content    Time series

    # form a time series via the file menu
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Form Time Series")]
    Element Should Contain    data:testid:animator-0-content    Time series

    # test workspace snapshot
    Mouse Over    ${VIEWER_11_CANVAS}
    Test Workspace Snapshot    99.956    # as anti-aliasing tolerance

    [Teardown]    Kill carta_backend And Close Browser


Channels Of Spectrally Matched Cubes
    [Documentation]    The cubes have different lines, channel widths and numbers of channels. The matched channels have the same velocity.
    [Setup]    Setup Matching Test
    Load Initial Image    ${CO_IMAGE}
    Append Image    ${13CO_IMAGE}
    Append Image    ${C18O_IMAGE}
    Click Matching Button    0    Z
    Matching Should Be    XY=reference,-,-    Z=reference,matched,matched    R=reference,-,-
    @{files}=    Create List    ${CO_IMAGE}    ${13CO_IMAGE}    ${C18O_IMAGE}
    # the image that is changed, and the place on the slider of its channels in screen pixels from the center
    FOR    ${index}    ${offset}    IN    0    0    0    -40    1    20    2    -20
        Click On Channel Slider    ${index}    ${offset}
        Channels Should Be Matched    ${files}    ${index}    Radio velocity
    END
    # an image that is not matched keeps its channel
    Click Matching Button    1    Z
    ${before}=    Get Channels    3
    Click On Channel Slider    0    0
    ${after}=    Get Channels    3
    Should Be Equal    ${before}[1]    ${after}[1]
    Should Not Be Equal    ${before}[2]    ${after}[2]
    [Teardown]    Teardown Matching Test


Spectral Matching Types
    [Documentation]    The first and the third cube have the same rest frequency. The frequencies of the second one do not overlap with the
    ...                ones of the first one.
    [Setup]    Setup Matching Test
    @{files}=    Create List    CO_6_5_z20_cube.fits    CO_5_4_z20_cube.fits    CO_multiline_z20_cube.fits
    Load Initial Image    ${files}[0]
    Append Image    ${files}[1]
    Append Image    ${files}[2]
    Click Matching Button    0    Z
    Click On Channel Slider    0    0
    FOR    ${type}    IN    Channel    Frequency    Radio velocity    Vacuum wavelength    Optical velocity    Air wavelength
        Set Spectral Matching Type    ${type}
        # the channels are matched again when the type is changed
        Channels Should Be Matched    ${files}    0    ${type}
        Click On Channel Slider    0    ${{30 if '${type}' in ('Channel', 'Radio velocity', 'Air wavelength') else -30}}
        Channels Should Be Matched    ${files}    0    ${type}
    END
    [Teardown]    Teardown Matching Test


Channels Outside Of Matched Cube
    [Setup]    Setup Matching Test
    Load Initial Image    ${CO_IMAGE}
    Append Image    ${13CO_IMAGE}
    Append Image    ${C18O_IMAGE}
    Click Matching Button    0    Z
    # the velocities go up with the channel in the first cube, and down in the others
    @{files}=    Create List    ${CO_IMAGE}    ${13CO_IMAGE}    ${C18O_IMAGE}
    Click Animator Button    0    ${ANIMATOR_LAST_BUTTON}
    Channels Should Be Matched    ${files}    0    Radio velocity
    ${channels}=    Get Channels    3
    Should Be Equal    ${channels}    ${{[249, 0, 0]}}
    Click Animator Button    0    ${ANIMATOR_FIRST_BUTTON}
    Channels Should Be Matched    ${files}    0    Radio velocity
    ${channels}=    Get Channels    3
    Should Be Equal    ${channels}[1]    ${109}
    [Teardown]    Teardown Matching Test


Positions In Spatially Matched Images
    [Documentation]    The image pairs have different coordinate systems, pixel sizes and centers.
    [Setup]    Setup Matching Test
    Load Initial Image    model.fits
    Append Image    model_imregrid_galactic.fits
    Open Cursor Info
    Positions Should Be Matched    model.fits    model_imregrid_galactic.fits
    Load Image    HL_Tau.POLI.fits
    Append Image    HL_tau_Stokes_hypercube_IQU.pbcor.fits
    Positions Should Be Matched    HL_Tau.POLI.fits    HL_tau_Stokes_hypercube_IQU.pbcor.fits
    Load Image    Gaussian2.fits
    Append Image    Gaussian_SE2.fits
    Positions Should Be Matched    Gaussian2.fits    Gaussian_SE2.fits
    [Teardown]    Teardown Matching Test


Regions Of Matched Images
    [Documentation]    Matched images share the regions. An image gets its own ones with the same place on the sky when it is unmatched.
    [Setup]    Setup Matching Test
    Load Initial Image    model.fits
    Append Image    model_imregrid_galactic.fits
    Click Matching Button    1    XY
    Select Image In List    0
    Create Rectangle Region    300    200    400    200
    # change it with the second image as the active one. The dialog has the coordinates of the reference image
    Select Image In List    1
    Open Region Dialog From Region List    2
    Fill Region Fields    X Coordinate=1500
    Select Image In List    0
    Region Should Be    1500    200    400    200    0
    Click Matching Button    1    XY
    ${x}    ${y}    ${scale}    ${angle}=    Get Matched Position    ${INITIAL_IMAGE_FOLDER}/model.fits    ${INITIAL_IMAGE_FOLDER}/model_imregrid_galactic.fits    1500    200
    Select Image In List    1
    Region Should Be    ${x}    ${y}    ${{400 * ${scale}}}    ${{200 * ${scale}}}    ${angle}
    # the regions are independent now
    Open Region Dialog From Region List    2
    Fill Region Fields    X Coordinate=1000
    Select Image In List    0
    Region Should Be    1500    200    400    200    0
    [Teardown]    Teardown Matching Test


Zoom And Pan Of Matched Images
    [Documentation]    The pixels of the second image are 2.5 times larger. Both panels should show the same part of the sky.
    [Setup]    Setup Matching Test
    Load Initial Image    HL_Tau.POLI.fits
    Append Image    HL_tau_Stokes_hypercube_IQU.pbcor.fits
    Open Cursor Info
    Click Matching Button    1    XY
    ${fit}=    Get View Of Matched Images
    FOR    ${panel}    IN    1-0    0-0
        Mouse Over    css:#image-panel-${panel} .region-stage
        Click Element    css:#image-panel-${panel} [data-testid="zoom-to-fit-button"]
        ${before}=    Get View Of Matched Images
        Click Element    css:#image-panel-${panel} [data-testid="zoom-in-button"]
        ${zoomed}=    Get View Of Matched Images
        Should Be Equal As Numbers    ${{($before[2] - $before[0]) / ($zoomed[2] - $zoomed[0])}}    2    precision=2
        # the image moves from the place where the first step of the mouse starts dragging
        Perform Mouse Actions    css:#image-panel-${panel} .region-stage    .move_to_element_with_offset($element, -20, 0).click_and_hold().move_by_offset(5, 0).move_by_offset(20, 10).move_by_offset(20, 10).release()
        Sleep    0.5
        ${panned}=    Get View Of Matched Images
        # the image moves by 40 screen pixels to the right and 20 down. 120 screen pixels are between the two places of the view
        ${pixel}=    Evaluate    ($zoomed[2] - $zoomed[0]) / 120
        Values Should Match    ${panned}    ${{[$zoomed[0] - 40 * $pixel, $zoomed[1] + 20 * $pixel, $zoomed[2] - 40 * $pixel, $zoomed[3] + 20 * $pixel]}}    ${{2 * $pixel}}
    END
    [Teardown]    Teardown Matching Test


Raster Scaling Of Matched Images
    [Setup]    Setup Matching Test
    Load Initial Image    ${CO_IMAGE}
    Append Image    ${13CO_IMAGE}
    ${first}=    Get Raster Settings    0
    ${second}=    Get Raster Settings    1
    Should Not Be Equal    ${first}    ${second}
    # the matched image gets the settings of the reference
    Click Matching Button    1    R
    Matching Should Be    XY=reference,-    Z=reference,-    R=reference,matched
    ${second}=    Get Raster Settings    1
    Should Be Equal    ${second}    ${first}
    # a change of one image is used for both
    FOR    ${index}    ${percentile}    ${colormap}    IN    0    90    viridis    1    99    tab10
        ${before}=    Get Raster Settings    0
        Select Image In List    ${index}
        Click Element    data:testid:clip-button-${percentile}
        Change Raster Colormap    ${colormap}
        ${first}=    Get Raster Settings    0
        ${second}=    Get Raster Settings    1
        Should Be Equal    ${first}    ${second}
        FOR    ${old}    ${new}    IN ZIP    ${before}    ${first}
            Should Not Be Equal    ${old}    ${new}
        END
    END
    # not after the image is unmatched
    Click Matching Button    1    R
    Select Image In List    1
    Click Element    data:testid:clip-button-95
    ${unchanged}=    Get Raster Settings    0
    Should Be Equal    ${unchanged}    ${first}
    ${second}=    Get Raster Settings    1
    Should Not Be Equal    ${second}    ${first}
    [Teardown]    Teardown Matching Test


Separate Matching References
    [Setup]    Setup Matching Test
    Load Initial Image    ${CO_IMAGE}
    Append Image    ${13CO_IMAGE}
    Append Image    ${C18O_IMAGE}
    Append Image    HD163296_CO_2_1.mom0.fits
    Matching Should Be    XY=reference,-,-,-    Z=reference,-,-,disabled    R=reference,-,-,-
    Set Matching Reference    1    Set as spatial reference
    Set Matching Reference    2    Set as spectral reference
    Set Matching Reference    3    Set as raster scaling reference
    Matching Should Be    XY=-,reference,-,-    Z=-,-,reference,disabled    R=-,-,-,reference
    # a click on the button of the reference matches all, and another one unmatches all
    Click Matching Button    1    XY
    Click Matching Button    2    Z
    Click Matching Button    3    R
    Matching Should Be    XY=matched,reference,matched,matched    Z=matched,matched,reference,disabled    R=matched,matched,matched,reference
    @{files}=    Create List    ${CO_IMAGE}    ${13CO_IMAGE}    ${C18O_IMAGE}
    Click On Channel Slider    2    0
    Channels Should Be Matched    ${files}    2    Radio velocity
    # the images stay matched when a matched image is the new reference
    Set Matching Reference    0    Set as spatial reference
    Matching Should Be    XY=reference,matched,matched,matched    Z=matched,matched,reference,disabled    R=matched,matched,matched,reference
    Click Matching Button    0    XY
    Click Matching Button    2    Z
    Click Matching Button    3    R
    Matching Should Be    XY=reference,-,-,-    Z=-,-,reference,disabled    R=-,-,-,reference
    # an image without channels cannot be a spectral reference
    Open Context Menu    data:testid:image-list-3-matching-xy
    Menu Item Should Be Disabled    Set as spectral reference    ${True}
    Menu Item Should Be Disabled    Set as raster scaling reference    ${True}
    Menu Item Should Be Disabled    Set as spatial reference    ${False}
    [Teardown]    Teardown Matching Test


Closing Matching Reference
    [Documentation]    The first one of the other images is the new reference. The images are unmatched, as the message says, except for
    ...                the raster scaling.
    [Setup]    Setup Matching Test
    Load Initial Image    ${CO_IMAGE}
    Append Image    ${13CO_IMAGE}
    Append Image    ${C18O_IMAGE}
    Click Matching Button    0    XY
    Click Matching Button    0    Z
    Click Matching Button    0    R
    Matching Should Be    XY=reference,matched,matched    Z=reference,matched,matched    R=reference,matched,matched
    Close Image In List    0
    Wait Until Page Contains    2 images that are matched to this image will be unmatched.
    Click Element    ${ALERT}//*[normalize-space(text())="Cancel"]
    Matching Should Be    XY=reference,matched,matched    Z=reference,matched,matched    R=reference,matched,matched
    Close Image In List    0
    Click Element    ${ALERT}//*[normalize-space(text())="OK"]
    Wait Until Page Does Not Contain Element    ${IMAGE_LIST_THIRD_IMAGE_NAME}
    Element Text Should Be    ${IMAGE_LIST_FIRST_IMAGE_NAME}    ${13CO_IMAGE}
    Matching Should Be    XY=reference,-    Z=reference,-    R=reference,matched
    # the new reference can be used
    Click Matching Button    0    XY
    Click Matching Button    0    Z
    Matching Should Be    XY=reference,matched    Z=reference,matched    R=reference,matched
    # closing an image that is not a reference
    Close Image In List    1
    Wait Until Page Does Not Contain Element    ${IMAGE_LIST_SECOND_IMAGE_NAME}
    Matching Should Be    XY=reference    Z=reference    R=reference
    [Teardown]    Teardown Matching Test


Images That Cannot Be Matched
    [Setup]    Setup Matching Test
    Load Initial Image    HL_Tau.POLI.fits
    # an image without coordinates
    Append Image    minimal_header.fits
    Matching Should Be    XY=reference,-    Z=disabled,disabled    R=reference,-
    Click Matching Button    1    XY
    Wait Until Page Contains    Could not enable spatial matching of minimal_header.fits to reference image HL_Tau.POLI.fits. No valid transform was found.
    Matching Should Be    XY=reference,-    Z=disabled,disabled    R=reference,-
    # the menu of the button in the image viewer
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Menu Item Should Be Disabled    Spectral (VRAD) and spatial    ${True}
    Menu Item Should Be Disabled    Spectral (VRAD) only    ${True}
    Menu Item Should Be Disabled    Spatial only    ${False}
    Menu Item Should Be Disabled    None    ${False}
    Press Keys    None    ESCAPE
    # the reference cannot be matched to itself
    Mouse Over    ${VIEWER_00_CANVAS}
    Click Element    ${VIEWER_00_CANVAS}
    Mouse Over    ${VIEWER_00_CANVAS}
    Click Element    css:#image-panel-0-0 [data-testid="match-button"]
    Menu Item Should Be Disabled    Spatial only    ${True}
    Menu Item Should Be Disabled    None    ${True}
    [Teardown]    Teardown Matching Test


Automatic Matching Of Appended Images
    [Documentation]    The preference has a checkbox for each type of matching.
    [Setup]    Setup Matching Test
    Load Initial Image    ${CO_IMAGE}
    Append Image    ${13CO_IMAGE}
    Matching Should Be    XY=reference,-    Z=reference,-    R=reference,-
    FOR    ${type}    ${xy}    ${z}    ${r}    IN
    ...    Spatial    matched    -    -
    ...    Spectral    -    matched    -
    ...    Raster    -    -    matched
        Toggle Matching On Append    ${type}
        Load Image    ${CO_IMAGE}
        Append Image    ${13CO_IMAGE}
        Append Image    HD163296_CO_2_1.mom0.fits
        Matching Should Be    XY=reference,${xy},${xy}    Z=reference,${z},disabled    R=reference,${r},${r}
        Toggle Matching On Append    ${type}
    END
    # all of them
    FOR    ${type}    IN    Spatial    Spectral    Raster
        Toggle Matching On Append    ${type}
    END
    Load Image    ${CO_IMAGE}
    Append Image    ${13CO_IMAGE}
    Matching Should Be    XY=reference,matched    Z=reference,matched    R=reference,matched
    [Teardown]    Teardown Matching Test


Members And Order Of Time Series
    [Documentation]    The numbers in the names of the images are in the order of their dates.
    [Setup]    Setup Matching Test
    Load Initial Image    variable_source_09.fits
    Append Image    variable_source_04.fits
    # an image without a date
    Append Image    qa_xyProfiler.fits
    Append Image    variable_source_10.fits
    Append Image    variable_source_08.fits
    # the button of the active image adds all
    Matching Should Be    T=-,-,disabled,-,-
    Click Matching Button    4    T
    Matching Should Be    T=matched,matched,disabled,matched,matched
    Images Of Time Series Should Be    variable_source_08.fits    variable_source_09.fits    variable_source_10.fits    variable_source_04.fits    variable_source_08.fits
    # the button of another image removes only this one
    Click Matching Button    0    T
    Matching Should Be    T=-,matched,disabled,matched,matched
    Images Of Time Series Should Be    variable_source_08.fits    variable_source_10.fits    variable_source_04.fits    variable_source_08.fits
    # the images without a date are the last ones
    Show Widget    layer-list-0
    Open Context Menu    data:testid:image-list-0-matching-xy
    Click Element    data:testid:layer-list-sort-images-by-time
    FOR    ${index}    ${name}    IN ENUMERATE    variable_source_04.fits    variable_source_08.fits    variable_source_09.fits    variable_source_10.fits    qa_xyProfiler.fits
        Wait Until Element Contains    data:testid:image-list-${index}-image-name    ${name}
    END
    Matching Should Be    T=matched,matched,-,matched,disabled
    [Teardown]    Teardown Matching Test


Matching Restored From Workspace
    [Setup]    Setup Matching Test
    Load Initial Image    ${CO_IMAGE}
    Append Image    ${13CO_IMAGE}
    Append Image    ${C18O_IMAGE}
    Set Matching Reference    1    Set as spatial reference
    Set Matching Reference    2    Set as spectral reference
    Click Matching Button    1    XY
    Click Matching Button    2    Z
    Click Matching Button    0    R
    # only some of the images
    Click Matching Button    0    XY
    Click Matching Button    1    Z
    Click Matching Button    2    R
    Set Spectral Matching Type    Channel
    Click On Channel Slider    2    0
    @{expected}=    Create List    XY=-,reference,matched    Z=matched,-,reference    R=reference,matched,-
    Matching Should Be    @{expected}
    ${channels}=    Get Channels    3
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Save Workspace']
    Input Text    //input[@placeholder="Enter workspace name"]    tmp_matching
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Save']
    Dismiss Toast    Workspace saved
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Load Initial Image    ${CO_IMAGE}
    Load Workspace    matching
    Wait Until Page Contains Element    ${IMAGE_LIST_THIRD_IMAGE_NAME}
    Matching Should Be    @{expected}
    ${restored}=    Get Channels    3
    Should Be Equal    ${restored}    ${channels}
    # the type is still "Channel"
    Click On Channel Slider    2    30
    ${channels}=    Get Channels    3
    Should Be Equal    ${channels}[0]    ${channels}[2]
    Should Not Be Equal    ${channels}[2]    ${restored}[2]
    [Teardown]    Teardown Matching Test


Unmatching Layer Of Color Blending
    [Documentation]    The layers have to be matched to the first one, so there is a message before a layer is unmatched.
    [Setup]    Setup Matching Test
    Load Initial Image    disk_0.fits
    Append Image    disk_1.fits
    Append Image    disk_2.fits
    Click Matching Button    0    XY
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Multi-Color Blending']
    ${layers}=    Set Variable    //*[@data-testid="render-config-0-content"]//*[text()="disk_1.fits" or text()="disk_2.fits"]
    Wait Until Page Contains Element    ${layers}    limit=2
    Click Matching Button    1    XY
    Wait Until Page Contains    Layers in the color blending images will be removed.
    Click Element    ${ALERT}//*[normalize-space(text())="Cancel"]
    Matching Should Be    XY=reference,matched,matched
    Click Matching Button    1    XY
    Click Element    ${ALERT}//*[normalize-space(text())="OK"]
    Matching Should Be    XY=reference,-,matched
    Wait Until Page Does Not Contain Element    //*[@data-testid="render-config-0-content"]//*[text()="disk_1.fits"]
    Page Should Contain Element    //*[@data-testid="render-config-0-content"]//*[text()="disk_2.fits"]
    [Teardown]    Teardown Matching Test


View Of Unmatched Image
    [Documentation]    The image should stay as it is when it is unmatched. CARTA uses the zoom of the reference without the ratio of the
    ...                pixel sizes, so the image suddenly gets 2.5 times smaller.
    [Setup]    Setup Matching Test
    Load Initial Image    HL_Tau.POLI.fits
    Append Image    HL_tau_Stokes_hypercube_IQU.pbcor.fits
    Open Cursor Info
    Click Matching Button    1    XY
    ${matched}=    Get View    1    1-0
    Click Matching Button    1    XY
    Matching Should Be    XY=reference,-
    ${unmatched}=    Get View    1    1-0
    Values Should Match    ${unmatched}    ${matched}    0.05
    [Teardown]    Teardown Matching Test


View After Change Of Spatial Reference
    [Documentation]    The images should stay as they are when a matched image is the new reference. CARTA uses the zoom of the old
    ...                reference without the ratio of the pixel sizes.
    [Setup]    Setup Matching Test
    Load Initial Image    HL_Tau.POLI.fits
    Append Image    HL_tau_Stokes_hypercube_IQU.pbcor.fits
    Open Cursor Info
    Click Matching Button    1    XY
    ${before}=    Get View Of Matched Images
    Set Matching Reference    1    Set as spatial reference
    Matching Should Be    XY=matched,reference
    ${after}=    Get View Of Matched Images
    Values Should Match    ${after}    ${before}    0.1
    [Teardown]    Teardown Matching Test


Spectral Matching Type Native
    [Documentation]    The native coordinate has no unit that two images share, so images cannot be matched in it. The settings of the image
    ...                list should offer the other types only.
    [Setup]    Setup Matching Test
    Load Initial Image    HD163296_CO_2_1.fits
    Append Image    ${CO_IMAGE}
    Show Widget    layer-list-0
    Click Element    data:testid:layer-list-0-header-settings-button
    Click Element    css:.layer-list-settings-panel [role="tab"]
    ${types}=    Get List Items    css:.layer-list-settings-panel select
    ${expected}=    Create List    Radio velocity    Optical velocity    Frequency    Vacuum wavelength    Air wavelength    Channel
    Lists Should Be Equal    ${types}    ${expected}    ignore_order=True
    [Teardown]    Teardown Matching Test


Layers Of Matched Images
    [Documentation]    Matched images show the contours and the vectors of each other. The buttons in the image list hide the layers of an image in all panels.
    [Setup]    Setup Generated Image Test
    # red contours of the first image, green ones of the second image, and blue vectors of the first image
    Create File    ${PRIVATE_HOME}/${CONFIG}/preferences.json
    ...    {"version": 2, "telemetryConsentShown": true, "telemetryMode": "none", "colormap": "greys", "contourColor": "#FF0000", "contourThickness": 3, "vectorOverlayColor": "#0000FF"}
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Create FITS File    ${TEST_FOLDER}/a.fits    -32    (100 + x) * np.choose(np.indices(x.shape)[0], [1, 0.3, 0.1 + y / 400])    100    80    3    &{SKY_IMAGE_HEADER}
    ...    CTYPE3='STOKES'    CRVAL3=1.0    CRPIX3=1.0    CDELT3=1.0
    Create FITS File    ${TEST_FOLDER}/b.fits    -32    100 + y    100    80    &{SKY_IMAGE_HEADER}
    Load Generated Image    a.fits
    Show Contours    150
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Load Generated Image    b.fits    Append Image    Append
    Show Contours    140    color=00FF00
    Click Matching Button    1    XY
    Mouse Over    css:#image-panel-0-0 .region-stage
    Click Element    css:#image-panel-0-0 [data-testid="zoom-to-fit-button"]
    Layers Should Be    0-0    raster    red    green    blue
    Layers Should Be    1-0    raster    red    green    blue
    Click Layer Button    0    R
    Layers Should Be    0-0    red    green    blue
    Layers Should Be    1-0    raster    red    green    blue
    Click Layer Button    0    C
    Layers Should Be    0-0    green    blue
    Layers Should Be    1-0    raster    green    blue
    Click Layer Button    0    V
    Layers Should Be    0-0    green
    Layers Should Be    1-0    raster    green
    Click Layer Button    1    C
    Layers Should Be    0-0
    Layers Should Be    1-0    raster
    # show them again
    FOR    ${index}    ${button}    IN    0    R    0    C    0    V    1    C
        Click Layer Button    ${index}    ${button}
    END
    Layers Should Be    0-0    raster    red    green    blue
    Layers Should Be    1-0    raster    red    green    blue
    [Teardown]    Teardown Load Image Test


Close Other Images
    [Documentation]    The image that remains is the new reference, and another image can be matched to it.
    [Setup]    Setup Generated Image Test
    FOR    ${name}    IN    a    b    c    d
        Create FITS File    ${TEST_FOLDER}/${name}.fits    -32    x    100    80    4    &{SKY_IMAGE_HEADER}    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E6
        ...    CUNIT3='Hz'    RESTFRQ=1E11    SPECSYS='LSRK'
    END
    Load Generated Image    a.fits
    Load Generated Image    b.fits    Append Image    Append
    Load Generated Image    c.fits    Append Image    Append
    FOR    ${button}    IN    XY    Z    R
        Click Matching Button    0    ${button}
    END
    Matching Should Be    XY=reference,matched,matched    Z=reference,matched,matched    R=reference,matched,matched
    Open Context Menu    data:testid:image-list-1-matching-xy
    Click Element    //a[contains(@class, "bp6-menu-item") and normalize-space()="Close other images"]
    Images Should Be    b.fits    active=b.fits
    Matching Should Be    XY=reference    Z=reference    R=reference
    Open Context Menu    data:testid:image-list-0-matching-xy
    Menu Item Should Be Disabled    Close other images    ${True}
    Press Keys    None    ESCAPE
    Load Generated Image    d.fits    Append Image    Append
    FOR    ${button}    IN    XY    Z    R
        Click Matching Button    1    ${button}
    END
    Matching Should Be    XY=reference,matched    Z=reference,matched    R=reference,matched
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Setup Matching Test
    [Documentation]    The preferences and the workspaces are saved in the home folder, so the tests use their own one for CARTA.
    Use Private Preferences
    Setup carta_backend And Open Browser To CARTA

Teardown Matching Test
    Kill carta_backend And Close Browser
    Remove Private Preferences

Set Matching Reference
    [Arguments]    ${index}    ${item}
    Show Widget    layer-list-0
    Open Context Menu    data:testid:image-list-${index}-matching-xy
    Click Element    //a[contains(@class, "bp6-menu-item") and normalize-space()="${item}"]
    # the menu fades out, and it covers the buttons until then
    Wait Until Page Does Not Contain Element    //a[contains(@class, "bp6-menu-item") and normalize-space()="${item}"]

Menu Item Should Be Disabled
    [Arguments]    ${item}    ${expected}
    ${class}=    Get Element Attribute    //a[contains(@class, "bp6-menu-item") and normalize-space()="${item}"]    class
    Should Be Equal    ${{'bp6-disabled' in $class}}    ${expected}    msg=The state of the menu item "${item}" is wrong

Close Image In List
    [Arguments]    ${index}
    Show Widget    layer-list-0
    Open Context Menu    data:testid:image-list-${index}-matching-xy
    Click Element    //a[contains(@class, "bp6-menu-item") and normalize-space()="Close image"]

Set Spectral Matching Type
    [Arguments]    ${type}
    Show Widget    layer-list-0
    Click Element    data:testid:layer-list-0-header-settings-button
    Click Element    css:.layer-list-settings-panel [role="tab"]
    Select From List By Label    css:.layer-list-settings-panel select    ${type}
    Click Element    data:testid:layer-list-0-floating-settings-0-header-close-button

Toggle Matching On Append
    [Arguments]    ${type}
    Click Element    data:testid:preference-dialog-button
    Click Element    //*[@data-testid="preference-dialog"]//*[@role="tab" and normalize-space()="Global"]
    Click Element    //*[@data-testid="preference-dialog"]//label[contains(@class, "wcs-matching") and normalize-space()="${type}"]
    Click Element    data:testid:preference-dialog-header-close-button

Click On Channel Slider
    [Documentation]    Make an image active, and click on the slider of its channels. The offset is from the center in screen pixels.
    [Arguments]    ${index}    ${offset}
    Select Image In List    ${index}
    Show Widget    animator-0
    Perform Mouse Actions    ${ANIMATOR_SLIDER}    .move_to_element_with_offset($element, ${offset}, 0).click()
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10

Click Animator Button
    [Arguments]    ${index}    ${button}
    Select Image In List    ${index}
    Show Widget    animator-0
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    Click Element    ${button}
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10

Get Channels
    [Documentation]    Return the channels in the image list.
    [Arguments]    ${n_images}
    Show Widget    layer-list-0
    @{channels}=    Create List
    FOR    ${index}    IN RANGE    ${n_images}
        ${channel}=    Get Text    css:[data-testid="layer-list-0-content"] .bp6-table-cell-row-${index}.bp6-table-cell-col-3
        Append To List    ${channels}    ${{int($channel)}}
    END
    RETURN    ${channels}

Channels Should Be Matched
    [Documentation]    Compare the channels of all images with the ones for the channel of one of them.
    [Arguments]    ${files}    ${index}    ${type}
    Wait Until Keyword Succeeds    5s    0.3s    Channels Should Be Matched Now    ${files}    ${index}    ${type}

Channels Should Be Matched Now
    [Arguments]    ${files}    ${index}    ${type}
    ${channels}=    Get Channels    ${{len($files)}}
    FOR    ${file}    ${channel}    IN ZIP    ${files}    ${channels}
        ${expected}=    Get Matched Channel    ${INITIAL_IMAGE_FOLDER}/${files}[${index}]    ${INITIAL_IMAGE_FOLDER}/${file}    ${channels}[${index}]    ${type}
        Should Be Equal As Integers    ${channel}    ${expected}    msg=The channel of ${file} is wrong for "${type}" and the channel ${channels}[${index}] of ${files}[${index}]
    END

Get Cursor Position
    [Documentation]    Move the mouse to an offset from the center of a panel. Return the position in the image with the index.
    [Arguments]    ${index}    ${panel}    ${x}    ${y}
    # move away first, so that the position is updated
    Move Mouse Off The Plots
    Perform Mouse Actions    css:#image-panel-${panel} .region-stage    .move_to_element_with_offset($element, ${{${x} - 5}}, ${y}).move_by_offset(5, 0)
    Sleep    0.4
    ${text}=    Get Text    data:testid:simple-table-${index}-4
    ${position}=    Evaluate    [float(value) for value in $text.split()]
    RETURN    ${position}

Get View
    [Documentation]    Return the positions in the image at two places of a panel. They show the zoom and the center of the image.
    [Arguments]    ${index}    ${panel}
    ${start}=    Get Cursor Position    ${index}    ${panel}    -60    -40
    ${end}=    Get Cursor Position    ${index}    ${panel}    60    40
    RETURN    ${{$start + $end}}

Get View Of Matched Images
    [Documentation]    Check that both panels show the same part of the sky, and return the view of the first image. The centers of the
    ...                panels can be at different fractions of a screen pixel, so the places can differ by one screen pixel.
    ${view}=    Get View    0    0-0
    ${other}=    Get View    0    1-0
    Values Should Match    ${other}    ${view}    ${{1.1 * abs($view[2] - $view[0]) / 120}}
    RETURN    ${view}

Positions Should Be Matched
    [Documentation]    Match the second image, and compare the positions of the cursor in both images.
    [Arguments]    ${file}    ${other_file}
    Click Matching Button    1    XY
    Matching Should Be    XY=reference,matched
    FOR    ${panel}    ${x}    ${y}    IN    0-0    -50    30    0-0    70    -60    1-0    30    50    1-0    -80    -70
        ${other_position}=    Get Cursor Position    1    ${panel}    ${x}    ${y}
        ${text}=    Get Text    data:testid:simple-table-0-4
        ${expected}=    Get Matched Position    ${INITIAL_IMAGE_FOLDER}/${file}    ${INITIAL_IMAGE_FOLDER}/${other_file}    @{{$text.split()}}
        Values Should Match    ${other_position}    ${{$expected[:2]}}    0.003
    END

Get Raster Settings
    [Documentation]    Return the limits and the colormap of an image.
    [Arguments]    ${index}
    Select Image In List    ${index}
    Sleep    0.3
    ${min}=    Get Value    data:testid:clip-min-input
    ${max}=    Get Value    data:testid:clip-max-input
    ${colormap}=    Get Element Attribute    ${COLORMAP_DROPDOWN}    innerHTML
    RETURN    ${{[$min, $max, $colormap]}}

Images Of Time Series Should Be
    [Documentation]    Check the name of the active image in the animator, also after each click on the next button.
    [Arguments]    @{expected}
    Show Widget    animator-0
    Click Element    //*[@data-testid="animator-time-series-slider"]//*[text()="Time series"]
    FOR    ${index}    ${name}    IN ENUMERATE    @{expected}
        IF    ${index} > 0    Click Element    ${ANIMATOR_NEXT_BUTTON}
        Wait Until Element Contains    css:.animator-sliders .slider-info    ${name}    timeout=3
    END

Show Contours
    [Documentation]    Draw one contour of the active image.
    [Arguments]    ${level}    ${color}=${None}
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Input Text    css:[data-testid="contour-config-level-input-form"] input    ${level}
    Press Keys    None    RETURN
    IF    $color
        Click Element    data:testid:contour-dailog-styling-tab-title
        Select Color    ${CONTOUR_DIALOG}//button[contains(@class, "color-swatch-button")]    ${color}
    END
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}

Click Layer Button
    [Arguments]    ${index}    ${button}
    Show Widget    layer-list-0
    Click Element    //*[@data-testid="layer-list-0-content"]//*[contains(@class, "bp6-table-cell-row-${index} ")]//a[normalize-space()="${button}" and not(@data-testid)]
    # the tooltip of the button would cover others
    Move Mouse Off The Plots
    Wait Until Page Does Not Contain Element    css:.bp6-tooltip

Layers Should Be
    [Documentation]    Check the layers that a panel shows. "raster" is the image, and the contours and vectors have different colors.
    [Arguments]    ${panel}    @{layers}
    Wait Until Keyword Succeeds    5s    0.5s    Check Layers    ${panel}    ${layers}

Check Layers
    [Arguments]    ${panel}    ${layers}
    Move Mouse Off The Plots
    Capture Element Screenshot    css:#image-panel-${panel} .region-stage    ${TEST_FOLDER}/panel.png
    FOR    ${layer}    ${color}    IN    raster    30,30,30    red    255,0,0    green    0,255,0    blue    0,0,255
        ${count}=    Get Number Of Pixels With Color    ${TEST_FOLDER}/panel.png    ${color}    30
        IF    $count is None    RETURN
        IF    $layer in $layers
            Should Be True    ${count} > 100    msg=The panel ${panel} does not show the layer "${layer}"
        ELSE
            Should Be True    ${count} < 20    msg=The panel ${panel} shows the layer "${layer}"
        END
    END
