*** Settings ***
Documentation     Check various rendering at pixel level
...               The expected values of the raster and contour tests are computed from the pixel values in the image files and
...               the formulas in the shaders.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/PixelLibrary.py


*** Variables ***
${RENDER_CONFIG}    //*[contains(@class, "render-config-container")]
${VECTOR_DIALOG}    //*[contains(@class, "vector-overlay-dialog")]

# pixel_shader_test.fits: the values of the columns are 0 to 9, and NaN. The positions are in the screenshot of the viewer
${COLUMN_Y}    212
@{COLUMN_X}    76    136    196    256    318    380    440    502    562    626
${NAN_COLUMN_X}    688
${NAN_COLOR}    19,124,189
# the colormap tab10 has ten constant colors, so the color shows in which tenth of the color range a pixel is
@{TAB10}    31,119,180    255,127,14    44,160,44    214,39,40    148,103,189    140,86,75    227,119,194    127,127,127
...    188,189,34    23,190,207

${CONTOUR_COLOR}    35,133,81
# the plots with the histogram of the image
${CONTOUR_HISTOGRAM}    ${CONTOUR_DIALOG}//*[contains(@class, "histogram-plot")]//*[contains(@class, "konvajs-content")]
${CLIP_HISTOGRAM}    ${RENDER_CONFIG}//*[contains(@class, "konvajs-content")]
# small_gaussian.fits: where the row through the center crosses the contour levels, in image pixels from the center.
# The default contour rounding of CARTA is a quarter of a pixel
&{CONTOUR_RADIUS}    0.1=4.75    0.15=4.25    0.2=3.75    0.3=3.25    0.4=3    0.5=2.5    0.55=2.25    0.7=1.75    0.9=1
${CONTOUR_CENTER_X}    379
${CONTOUR_CENTER_Y}    217
${CONTOUR_ZOOM}    16.9

${CATALOG_COLOR}    0,163,150

${LAYER_1}    //*[contains(@class, "layer-config") and .//label[normalize-space()="Layer 1"]]
${LAYER_2}    //*[contains(@class, "layer-config") and .//label[normalize-space()="Layer 2"]]
${LAYER_3}    //*[contains(@class, "layer-config") and .//label[normalize-space()="Layer 3"]]
# HL_Tau_StokesIQUV_clean.pbcor.fits: two rows of 8 x 8 pixel averages, from the 30th column (in mJy/beam and in %)
&{POLARIZED_INTENSITY}    257=${{[0.1470, 0.3235, 0.6127, 0.9074, 0.7225, 0.3062, 0.0803, 0.0978, 0.0453]}}
...    204=${{[0.0217, 0.0768, 0.0837, 0.1139, 0.5134, 0.7429, 0.6238, 0.3723, 0.1591]}}
&{FRACTIONAL_POLARIZATION}    257=${{[1.0907, 1.1539, 1.2548, 1.2000, 0.8528, 0.4754, 0.2064, 0.4479, 0.5200]}}
...    204=${{[0.3080, 0.3985, 0.2323, 0.1755, 0.5344, 0.8088, 1.0372, 1.0626, 0.8269]}}
@{VECTOR_X}    313    339    366    392    419    445    472    498    525


*** Test Cases ***
Raster Image Rendering
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    pixel_shader_test.fits
    Change Raster Colormap    tab10
    #Sleep    0.5
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    # test pixel shader
    Set Selenium Speed    0
    PNG Pixel XY Should Match RGBA    check_${key}.png    76,212,31,119,180,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    136,212,255,127,14,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    196,212,44,160,44,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    256,212,214,39,40,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    318,212,148,103,189,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    380,212,140,86,75,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    440,212,227,119,194,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    502,212,127,127,127,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    562,212,188,189,34,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    626,212,23,190,207,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    688,212,19,124,189,255
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser

Contour Image Rendering
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    small_gaussian.fits
    Change Raster Colormap    nipy_spectral
    Click Element    data:testid:contour-dialog-button
    Input Text    css:[data-testid="contour-config-level-input-form"] input    0.6
    Click Element    //*[contains(text(), "Styling")]
    Fill Input Field    data:testid:contour-thickness-input    5
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    #Sleep    0.5
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    # test contour shader
    Set Selenium Speed    0
    PNG Pixel XY Should Match RGBA    check_${key}.png    379,196,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    367,200,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    362,205,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    358,217,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    362,229,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    367,234,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    379,238,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    391,234,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    396,229,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    400,217,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    396,205,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    392,200,35,133,81,255
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Catalog Image Overlay Rendering
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    model.fits
    Load Catalog File  model_fits_fk4.xml
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_X_DROPDOWN}
    Click Element    //a[contains(., "RA_d")]
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_Y_DROPDOWN}
    Click Element    //a[contains(., "DEC_d")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    Click Element    //a[contains(., "Size")]
    Click Element    data:testid:catalog-settings-shape-dropdown
    Click Element    data:testid:catalog-settings-shape-circle-filled
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    Click Element    data:testid:catalog-overlay-component-0-header-close-button
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Set Selenium Speed    0
    # catalog points
    PNG Pixel XY Should Match RGBA    check_${key}.png    122,167,0,163,150,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    99,213,0,163,150,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    78,260,0,163,150,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    621,161,0,163,150,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    657,197,0,163,150,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    691,234,0,163,150,255
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Vector Field Rendering With A Stokes Continuum Cube
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HL_Tau_StokesIQUV_clean.pbcor.fits
    Mouse Over    ${VIEWER_DIV}
    Repeat Keyword    2    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    # with pixel averaging toggle enabled, set averaging width (px) to 6
    Clear Input Field    ${VECTOR_FIELD_RENDERING_AVERAGING_WIDTH_INPUT}
    Input Text    ${VECTOR_FIELD_RENDERING_AVERAGING_WIDTH_INPUT}    6
    Click Element    ${VECTOR_FIELD_RENDERING_STYLING_TAB}
    Fill Input Field    ${VECTOR_FIELD_RENDERING_LINE_THICKNESS_INPUT}    2
    Fill Input Field    ${VECTOR_FIELD_RENDERING_LINE_LENGTH_MAX_INPUT}    40
    # apply a 90 degree offset
    Press Keys    ${VECTOR_FIELD_RENDERING_ROTATION_OFFSET_INPUT}    ARROW_LEFT+9
    Click Element    ${VECTOR_FIELD_RENDERING_CONFIGURATION_TAB}
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_computed_PI_PA_${key}.png
    # enable and apply a threshold then re-render
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_THRESHOLD_TOGGLE}
    Click Element    ${VECTOR_FIELD_RENDERING_THRESHOLD_OPTION_DROPDOWN}
    Click Element    //*[@id="bp6-tab-panel_undefined_0"]/div/div[5]/div/div/select/option[2]
    Press Keys    ${VECTOR_FIELD_RENDERING_THRESHOLD_INPUT}    0.005
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Capture Element Screenshot    ${VIEWER_DIV}    check_computed_PI_PA_with_threshold_${key}.png
    # enable and apply debiasing then re-render
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_DEBIASING_TOGGLE}
    Press Keys    ${VECTOR_FIELD_RENDERING_STOKES_Q_ERROR_INPUT}    0.0001
    Press Keys    ${VECTOR_FIELD_RENDERING_STOKES_U_ERROR_INPUT}    0.0001
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Capture Element Screenshot    ${VIEWER_DIV}    check_computed_PI_PA_with_threshold_with_debiasing_${key}.png
    # render computed angle-only field
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN}
    Click Element    ${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN_NONE}
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Capture Element Screenshot    ${VIEWER_DIV}    check_computed_PA_with_threshold_with_debiasing_${key}.png
    # render computed intensity-only field
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON} 
    Click Element    ${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN}
    Click Element    ${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN_COMPUTED_PI}
    Click Element    ${VECTOR_FIELD_RENDERING_ANGULAR_SOURCE_DROPDOWN}
    Click Element    ${VECTOR_FIELD_RENDERING_ANGULAR_SOURCE_DROPDOWN_NONE}
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Capture Element Screenshot    ${VIEWER_DIV}    check_computed_PI_with_threshold_with_debiasing_${key}.png
    # clear vector field rendering
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLEAR_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Capture Element Screenshot    ${VIEWER_DIV}    check_cleared_${key}.png
    # verify screenshots
    Set Selenium Speed    0
    PNG Images Should Be Different    check_cleared_${key}.png    check_computed_PI_PA_${key}.png
    PNG Images Should Be Different    check_computed_PI_PA_${key}.png    check_computed_PI_PA_with_threshold_${key}.png
    #PNG Images Should Be Different    check_computed_PI_PA_with_threshold_${key}.png    check_computed_PI_PA_with_threshold_with_debiasing_${key}.png
    PNG Images Should Be Different    check_computed_PI_PA_with_threshold_with_debiasing_${key}.png    check_computed_PA_with_threshold_with_debiasing_${key}.png
    PNG Images Should Be Different    check_computed_PA_with_threshold_with_debiasing_${key}.png    check_computed_PI_with_threshold_with_debiasing_${key}.png
    PNG Images Should Be Different    check_computed_PI_with_threshold_with_debiasing_${key}.png    check_cleared_${key}.png

    # check check_computed_PI_PA_${key}.png
    PNG Two Pixels Should Have Matched RGBA    check_computed_PI_PA_${key}.png    421,211,410,230
    PNG Two Pixels Should Have Matched RGBA    check_computed_PI_PA_${key}.png    421,211,351,306
    PNG Two Pixels Should Have Matched RGBA    check_computed_PI_PA_${key}.png    421,211,376,200
    PNG Two Pixels Should Have Matched RGBA    check_computed_PI_PA_${key}.png    421,211,217,359
    PNG Two Pixels Should Not Have Matched RGBA    check_computed_PI_PA_${key}.png    421,211,214,362
    
    # check check_computed_PI_PA_with_threshold_${key}.png
    PNG Two Pixels Should Have Matched RGBA    check_computed_PI_PA_with_threshold_${key}.png    421,211,410,230
    PNG Two Pixels Should Have Matched RGBA    check_computed_PI_PA_with_threshold_${key}.png    421,211,351,306
    PNG Two Pixels Should Have Matched RGBA    check_computed_PI_PA_with_threshold_${key}.png    421,211,376,200
    PNG Two Pixels Should Not Have Matched RGBA    check_computed_PI_PA_with_threshold_${key}.png    421,211,217,359
    PNG Two Pixels Should Not Have Matched RGBA    check_computed_PI_PA_with_threshold_${key}.png   421,211,214,362

    # check check_computed_PI_PA_with_threshold_with_debiasing_${key}.png
    PNG Two Pixels Should Have Matched RGBA    check_computed_PI_PA_with_threshold_with_debiasing_${key}.png    421,211,410,230
    PNG Two Pixels Should Have Matched RGBA    check_computed_PI_PA_with_threshold_with_debiasing_${key}.png    421,211,351,306
    PNG Two Pixels Should Not Have Matched RGBA    check_computed_PI_PA_with_threshold_with_debiasing_${key}.png    421,211,376,200
    PNG Two Pixels Should Not Have Matched RGBA    check_computed_PI_PA_with_threshold_with_debiasing_${key}.png    421,211,217,359
    PNG Two Pixels Should Not Have Matched RGBA    check_computed_PI_PA_with_threshold_with_debiasing_${key}.png   421,211,214,362

    # check check_computed_PA_with_threshold_with_debiasing_${key}.png
    PNG Two Pixels Should Have Matched RGBA    check_computed_PA_with_threshold_with_debiasing_${key}.png    426,224,405,256
    PNG Two Pixels Should Have Matched RGBA    check_computed_PA_with_threshold_with_debiasing_${key}.png    426,224,303,353
    PNG Two Pixels Should Not Have Matched RGBA    check_computed_PA_with_threshold_with_debiasing_${key}.png    426,224,214,362
    
    # check check_computed_PI_with_threshold_with_debiasing_${key}.png
    PNG Two Pixels Should Have Matched RGBA    check_computed_PI_with_threshold_with_debiasing_${key}.png    353,217,359,223
    PNG Two Pixels Should Have Matched RGBA    check_computed_PI_with_threshold_with_debiasing_${key}.png    353,217,395,121
    PNG Two Pixels Should Not Have Matched RGBA    check_computed_PI_with_threshold_with_debiasing_${key}.png    353,217,395,124
    PNG Two Pixels Should Not Have Matched RGBA    check_computed_PI_with_threshold_with_debiasing_${key}.png    353,217,356,180

    Remove Files    check_computed_PI_PA_${key}.png    check_computed_PI_PA_with_threshold_${key}.png    check_computed_PI_PA_with_threshold_with_debiasing_${key}.png    
    Remove Files    check_computed_PA_with_threshold_with_debiasing_${key}.png    check_computed_PI_with_threshold_with_debiasing_${key}.png    check_cleared_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Vector Field Rendering With A POLI Image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HL_Tau.POLI.fits
    Mouse Over    ${VIEWER_DIV}
    Repeat Keyword    2    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_ANGULAR_SOURCE_DROPDOWN}
    Click Element    ${VECTOR_FIELD_RENDERING_ANGULAR_SOURCE_DROPDOWN_NONE}
    Click Element    ${VECTOR_FIELD_RENDERING_THRESHOLD_TOGGLE}
    Press Keys    ${VECTOR_FIELD_RENDERING_THRESHOLD_INPUT}    0.0001
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_pixel_as_PI_with_threshold_${key}.png
    # verify screenshots
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_pixel_as_PI_with_threshold_${key}.png    383,221,388,226
    PNG Two Pixels Should Have Matched RGBA    check_pixel_as_PI_with_threshold_${key}.png    383,221,398,198
    PNG Two Pixels Should Not Have Matched RGBA    check_pixel_as_PI_with_threshold_${key}.png    383,221,383,198

    Remove files    check_pixel_as_PI_with_threshold_${key}.png

    # the size of a block shows the average of its pixels
    Set Selenium Speed    ${DELAY}
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Fill Input    ${VECTOR_FIELD_RENDERING_AVERAGING_WIDTH_INPUT}    8
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    ${blocks}=    Get Block Averages    ${INITIAL_IMAGE_FOLDER}/HL_Tau.POLI.fits    8    image[0, 0]
    ${values}=    Evaluate    {(int(x // 8), int(y // 8)): value for x, y, value in $blocks if value > 0.0001}
    # the rows and columns of "POLARIZED_INTENSITY"
    &{rows}=    Create Dictionary    257=${{[$values.get((column, 30), 0) for column in range(29, 38)]}}    204=${{[$values.get((column, 32), 0) for column in range(29, 38)]}}
    Vector Blocks Should Have Sizes    ${rows}    ${{min($values.values())}}    ${{max($values.values())}}
    [Teardown]    Kill carta_backend And Close Browser


Vector Field Rendering With A POLA Image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HL_Tau.POLA.fits
    Mouse Over    ${VIEWER_DIV}
    Repeat Keyword    2    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN}
    Click Element    ${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN_NONE}
    Click Element    ${VECTOR_FIELD_RENDERING_STYLING_TAB}
    Fill Input Field    ${VECTOR_FIELD_RENDERING_LINE_THICKNESS_INPUT}    2
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_pixel_as_PA_with_threshold_${key}.png
    # verify screenshots
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_pixel_as_PA_with_threshold_${key}.png    417,232,433,242
    PNG Two Pixels Should Have Matched RGBA    check_pixel_as_PA_with_threshold_${key}.png    417,232,341,229
    PNG Two Pixels Should Have Matched RGBA    check_pixel_as_PA_with_threshold_${key}.png    417,232,350,245
    PNG Two Pixels Should Not Have Matched RGBA    check_pixel_as_PA_with_threshold_${key}.png    417,232,328,229

    Remove files    check_pixel_as_PA_with_threshold_${key}.png

    # the direction of a vector is the average of the angles in 8 x 8 pixels
    Set Selenium Speed    ${DELAY}
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CONFIGURATION_TAB}
    Fill Input    ${VECTOR_FIELD_RENDERING_AVERAGING_WIDTH_INPUT}    8
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    ${blocks}=    Get Block Averages    ${INITIAL_IMAGE_FOLDER}/HL_Tau.POLA.fits    8    image[0, 0]
    Vectors Should Follow    ${blocks}    512    ${4}

    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Vector Field Rendering With A Stokes Line Cube
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    # disable pixel averaging by setting averaging width (px) to 1
    Clear Input Field    ${VECTOR_FIELD_RENDERING_AVERAGING_WIDTH_INPUT}
    Input Text    ${VECTOR_FIELD_RENDERING_AVERAGING_WIDTH_INPUT}    1
    Click Element    ${VECTOR_FIELD_RENDERING_STYLING_TAB}
    Fill Input Field    ${VECTOR_FIELD_RENDERING_LINE_THICKNESS_INPUT}    2
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_channel_0_${key}.png
    Click Element    //*[contains(text(), "Animator")]
    Repeat Keyword    5    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Capture Element Screenshot    ${VIEWER_DIV}    check_channel_5_${key}.png
    PNG Images Should Be Different    check_channel_0_${key}.png    check_channel_5_${key}.png
    # The angle is a half of the one from Stokes Q to Stokes U. The faint vectors are too short for a comparison, and the axes cover
    # the ones at the edge
    FOR    ${channel}    IN    5    0
        IF    ${channel} == 0    Click Element    ${ANIMATOR_FIRST_BUTTON}
        ${blocks}=    Get Block Averages    ${INITIAL_IMAGE_FOLDER}/IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits    1    image[1, ${channel}]    image[2, ${channel}]
        ${maximum}=    Evaluate    max(math.hypot(q, u) for x, y, q, u in $blocks)    modules=math
        ${vectors}=    Evaluate    [(x, y, math.degrees(math.atan2(u, q)) / 2) for x, y, q, u in $blocks if math.hypot(q, u) > 0.6 * $maximum and 0 < x < 22 and 0 < y < 22]    modules=math
        Vectors Should Follow    ${vectors}    23    ${1}
    END
    Remove files    check_channel_0_${key}.png    check_channel_5_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Multicolor Rendering
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    disk_0.fits
    Change Raster Colormap    Red
    Append Image    disk_1.fits
    Change Raster Colormap    Green
    Append Image    disk_2.fits
    Change Raster Colormap    Blue
    # enable spatial matching and adjust zoom level
    Click Element    ${IMAGE_LIST_SECOND_MATCHING_XY}
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${IMAGE_LIST_THIRD_MATCHING_XY}
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    ${VIEWER_10_ZOOM_TO_FIT_BUTTON}
    # enable multicolor blending
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Multi-Color Blending")]

    Mouse Out    ${VIEWER_DIV}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_rgb_${key}.png

    # close the 2nd image
    Click Element    ${VIEWER_10_CANVAS}
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Close Image")]
    Click Element    //*[contains(text(), "OK")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_rgb_remove_layer_${key}.png

    # Append a new image
    Append Image    disk_1.fits
    Change Raster Colormap    Green
    Click Element    ${IMAGE_LIST_FOURTH_MATCHING_XY}

    # join the new image into the blending image
    Click Element    ${VIEWER_01_CANVAS}
    Click Element    //*[normalize-space(text())='Add layer']
    Click Element At Coordinates    //*[normalize-space(text())='Add layer']    0    -30
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_rgb_add_layer_${key}.png

    # change alpha value
    #Sleep    90
    # set the red channel alpha from 1.0 to 0.5
    Repeat Keyword    5    Click Element    //*[@id="root"]/div/div[16]/div/div[6]/div/div/div/div[2]/div/div/span[1]/div/div[2]/button[2]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_rgb_reduce_alpha_${key}.png

    Set Selenium Speed    0
    PNG Pixel XY Should Match RGBA    check_rgb_${key}.png    568,290,255,0,0,255    # Red
    PNG Pixel XY Should Match RGBA    check_rgb_${key}.png    610,373,0,255,0,255    # Green
    PNG Pixel XY Should Match RGBA    check_rgb_${key}.png    527,373,0,0,255,255    # Blue
    PNG Pixel XY Should Match RGBA    check_rgb_${key}.png    541,333,255,0,255,255    # Magenta
    PNG Pixel XY Should Match RGBA    check_rgb_${key}.png    595,333,255,255,0,255    # Yellow
    PNG Pixel XY Should Match RGBA    check_rgb_${key}.png    568,377,0,255,255,255    # Cyan
    PNG Pixel XY Should Match RGBA    check_rgb_${key}.png    568,340,255,255,255,255    # White
    PNG Pixel XY Should Match RGBA    check_rgb_${key}.png    568,260,0,0,0,255    # Black

    PNG Pixel XY Should Match RGBA    check_rgb_remove_layer_${key}.png    190,289,255,0,0,255    # Red
    PNG Pixel XY Should Match RGBA    check_rgb_remove_layer_${key}.png    150,370,0,0,255,255    # Blue
    PNG Pixel XY Should Match RGBA    check_rgb_remove_layer_${key}.png    225,370,0,0,0,255    # Black

    PNG Pixel XY Should Match RGBA    check_rgb_add_layer_${key}.png    190,289,255,0,0,255    # Red
    PNG Pixel XY Should Match RGBA    check_rgb_add_layer_${key}.png    150,370,0,0,255,255    # Blue
    PNG Pixel XY Should Match RGBA    check_rgb_add_layer_${key}.png    225,370,0,255,0,255    # Green

    PNG Pixel XY Should Match RGBA    check_rgb_reduce_alpha_${key}.png    191,295,128,0,0,255    # reduced Red
    PNG Pixel XY Should Match RGBA    check_rgb_reduce_alpha_${key}.png    166,332,128,0,255,255    # reduced Magenta
    PNG Pixel XY Should Match RGBA    check_rgb_reduce_alpha_${key}.png    207,332,128,255,0,255    # reduced Yellow
    PNG Pixel XY Should Match RGBA    check_rgb_reduce_alpha_${key}.png    191,342,128,255,255,255    # reduced White

    Remove files    check_rgb_${key}.png    check_rgb_remove_layer_${key}.png    check_rgb_add_layer_${key}.png    check_rgb_reduce_alpha_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Layer Management With Multicolor Image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # ubuntu CI workaround, otherwise files cannot be selected correctly for an unknown reason
    Set Selenium Speed    1.0
    Input Text    ${FILE_FILTER}    gaussian_
    Wait Until Element Contains    ${FILE_LIST}    gaussian_0.fits
    Sleep    0.2
    # select three images and load as a RGB-blended image
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    Click Element    //*[normalize-space(text())='gaussian_0.fits']
    Click Element    //*[normalize-space(text())='gaussian_1.fits']    modifier=COMMAND
    Click Element    //*[normalize-space(text())='gaussian_2.fits']    modifier=COMMAND
    ELSE
    Click Element    //*[normalize-space(text())='gaussian_0.fits']
    Click Element    //*[normalize-space(text())='gaussian_1.fits']    modifier=CTRL
    Click Element    //*[normalize-space(text())='gaussian_2.fits']    modifier=CTRL
    END
    Set Selenium Speed    0.2
    Click Element    //*[normalize-space(text())='Load with RGB blending']
    Wait Until Page Does Not Contain Element    ${PROGRESS_CLOUD} 

    Click Element    ${VIEWER_00_CANVAS}
    Click Element    ${VIEWER_00_ZOOM_TO_FIT_BUTTON}
    Click Element    data:testid:contour-dialog-button
    Input Text    css:[data-testid="contour-config-level-input-form"] input    0.002
    Click Element    //*[contains(text(), "Styling")]
    Fill Input Field    data:testid:contour-thickness-input    3
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}

    Click Element    ${VIEWER_01_CANVAS}
    Click Element    data:testid:contour-dialog-button
    Input Text    css:[data-testid="contour-config-level-input-form"] input    0.002
    Click Element    //*[contains(text(), "Styling")]
    Fill Input Field    data:testid:contour-thickness-input    3
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}

    Click Element    ${VIEWER_10_CANVAS}
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_ANGULAR_SOURCE_DROPDOWN}
    Click Element    ${VECTOR_FIELD_RENDERING_ANGULAR_SOURCE_DROPDOWN_NONE}
    Click Element    ${VECTOR_FIELD_RENDERING_THRESHOLD_TOGGLE}
    Press Keys    ${VECTOR_FIELD_RENDERING_THRESHOLD_INPUT}    0.002
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    
    Click Element    ${VIEWER_11_CANVAS}
    Repeat Keyword    2    Click Element    ${VIEWER_11_ZOOM_IN_BUTTON}

    Mouse Out    ${VIEWER_DIV}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_full_${key}.png
    
    # TODO: create testid of layer control buttons
    # hide then show R of image 0
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[2]/div/span[1]
    Capture Element Screenshot    ${VIEWER_DIV}    check_hide_R_image0_${key}.png
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[2]/div/span[1]

    # hide then show C of image 0
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[2]/div/span[2]
    Capture Element Screenshot    ${VIEWER_DIV}    check_hide_C_image0_${key}.png
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[2]/div/span[2]

    # hide then show R of image 1
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[7]/div/span[1]
    Capture Element Screenshot    ${VIEWER_DIV}    check_hide_R_image1_${key}.png
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[7]/div/span[1]

    # hide then show V of image 1
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[7]/div/span[2]
    Capture Element Screenshot    ${VIEWER_DIV}    check_hide_V_image1_${key}.png
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[7]/div/span[2]

    # hide then show R of image 2
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[12]/div/span[1]
    Capture Element Screenshot    ${VIEWER_DIV}    check_hide_R_image2_${key}.png
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[12]/div/span[1]

    # hide then show C of image 2
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[12]/div/span[2]
    Capture Element Screenshot    ${VIEWER_DIV}    check_hide_C_image2_${key}.png
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[12]/div/span[2]

    # hide then show R of image 3 (multicolor image)
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[17]/div/span[1]
    Capture Element Screenshot    ${VIEWER_DIV}    check_hide_R_image3_${key}.png
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[17]/div/span[1]

    # hide then show C of image 3 (multicolor image)
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[17]/div/span[2]
    Capture Element Screenshot    ${VIEWER_DIV}    check_hide_C_image3_${key}.png
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[17]/div/span[2]

    # hide then show V of image 3 (multicolor image)
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[17]/div/span[3]
    Capture Element Screenshot    ${VIEWER_DIV}    check_hide_V_image3_${key}.png
    Click Element    //*[@id="root"]/div/div[16]/div/div[9]/div/div/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[17]/div/span[3]

    Set Selenium Speed    0
    # full
    # upper contour in each panel
    PNG Pixel XY Should Match RGBA    check_full_${key}.png    190,80,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_full_${key}.png    570,80,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_full_${key}.png    190,316,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_full_${key}.png    570,316,35,133,81,255
    # bottom-left contour in each panel
    PNG Pixel XY Should Match RGBA    check_full_${key}.png    117,118,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_full_${key}.png    496,118,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_full_${key}.png    117,353,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_full_${key}.png    496,353,35,133,81,255
    # bottom-right vector in each panel
    PNG Pixel XY Should Match RGBA    check_full_${key}.png    245,126,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_full_${key}.png    624,126,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_full_${key}.png    245,361,35,133,81,255
    PNG Pixel XY Should Match RGBA    check_full_${key}.png    624,361,35,133,81,255

    # hide then show R of image 0
    PNG Pixel XY Should Match RGBA    check_hide_R_image0_${key}.png    200,100,246,247,249,255
    PNG Pixel XY Should Match RGBA    check_hide_R_image0_${key}.png    570,350,0,194,191,255

    # hide then show C of image 0
    PNG Two Pixels Should Not Have Matched RGBA    check_hide_C_image0_${key}.png    190,80,570,80
    PNG Two Pixels Should Not Have Matched RGBA    check_hide_C_image0_${key}.png    190,80,190,316
    PNG Two Pixels Should Not Have Matched RGBA    check_hide_C_image0_${key}.png    190,80,570,316

    # hide then show R of image 1
    PNG Pixel XY Should Match RGBA    check_hide_R_image1_${key}.png    570,100,246,247,249,255
    PNG Pixel XY Should Match RGBA    check_hide_R_image1_${key}.png    570,350,198,0,191,255

    # hide then show V of image 1
    PNG Two Pixels Should Not Have Matched RGBA    check_hide_V_image1_${key}.png    245,126,624,126
    PNG Two Pixels Should Not Have Matched RGBA    check_hide_V_image1_${key}.png    245,126,245,361
    PNG Two Pixels Should Not Have Matched RGBA    check_hide_V_image1_${key}.png    245,126,624,361

    # hide then show R of image 2
    PNG Pixel XY Should Match RGBA    check_hide_R_image2_${key}.png    200,330,246,247,249,255
    PNG Pixel XY Should Match RGBA    check_hide_R_image2_${key}.png    580,330,219,184,0,255

    # hide then show C of image 2
    PNG Two Pixels Should Not Have Matched RGBA    check_hide_C_image2_${key}.png    117,118,496,118
    PNG Two Pixels Should Not Have Matched RGBA    check_hide_C_image2_${key}.png    117,118,117,353
    PNG Two Pixels Should Not Have Matched RGBA    check_hide_C_image2_${key}.png    117,118,496,353

    # hide then show R of image 3 (multicolor image)
    PNG Pixel XY Should Match RGBA    check_hide_R_image3_${key}.png    580,330,246,247,249,255

    # hide then show C of image 3 (multicolor image)
    PNG Two Pixels Should Not Have Matched RGBA    check_hide_C_image3_${key}.png    190,80,570,316
    PNG Two Pixels Should Not Have Matched RGBA    check_hide_C_image3_${key}.png    117,118,496,353

    # hide then show V of image 3 (multicolor image)
    PNG Two Pixels Should Not Have Matched RGBA    check_hide_V_image3_${key}.png    245,126,624,361

    Remove Files    check_full_${key}.png
    Remove Files    check_hide_R_image0_${key}.png    check_hide_C_image0_${key}.png
    Remove Files    check_hide_R_image1_${key}.png    check_hide_V_image1_${key}.png
    Remove Files    check_hide_R_image2_${key}.png    check_hide_C_image2_${key}.png
    Remove Files    check_hide_R_image3_${key}.png    check_hide_C_image3_${key}.png    check_hide_V_image3_${key}.png

    # test workspace snapshot
    Test Workspace Snapshot    99.504    # due to anti-aliasing

    [Teardown]    Kill carta_backend And Close Browser


Tile Rendering with Different MIP
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    multiscale_pattern_5120x5120.fits
    Append Image    downsampled_2x2.fits
    Append Image    downsampled_4x4.fits
    Append Image    downsampled_8x8.fits
    # match all the images spatially
    Click Element    data:testid:image-list-0-matching-xy
    # enable raster config matching for all images using the shortcut
    Click Element    data:testid:image-list-0-matching-r
    # set image zoom level to 1:1
    Mouse Over    ${VIEWER_11_CANVAS}
    Click Element    //*[@id="image-panel-1-1"]/div[8]/span[7]/a
    # change colormap
    Change Raster Colormap    tab10
    # take screenshot and perform pixel checks
    Mouse Out    ${VIEWER_DIV}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    tile_mip_${key}.png
    Set Selenium Speed    0
    PNG Pixel XY Should Match RGBA    tile_mip_${key}.png    189,99,140,86,75,255
    PNG Two Pixels Should Have Matched RGBA    tile_mip_${key}.png    189,99,568,99
    PNG Two Pixels Should Have Matched RGBA    tile_mip_${key}.png    189,99,189,334
    PNG Two Pixels Should Have Matched RGBA    tile_mip_${key}.png    189,99,568,334
    Remove Files    tile_mip_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Webglreport Test
    ${key}=    Generate Random String    8
    Set Selenium Speed    ${DELAY}
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    IF    '${BROWSER}' == 'headlesschrome'
    Open Browser    browser=${BROWSER}    service=executable_path=${CHROMEDRIVER_PATH}    options=add_argument("--use-gl=angle");add_argument("--force-color-profile=srgb")
    Set Window Size    ${WINDOW_SIZE_X}    ${WINDOW_SIZE_Y}
    END
    IF    '${BROWSER}' == 'chrome'
    Open Browser    browser=${BROWSER}    service=executable_path=${CHROMEDRIVER_PATH}    options=add_argument("--force-color-profile=srgb")
    Set Window Size    ${WINDOW_SIZE_X}    ${${WINDOW_SIZE_Y}+${WINDOW_SIZE_dY}}
    END
    ELSE
    IF    '${BROWSER}' == 'headlesschrome'
    Open Browser    browser=${BROWSER}    service=executable_path=${CHROMEDRIVER_PATH}    options=add_argument("--use-gl=angle");add_argument("--use-angle=swiftshader");add_argument("--force-color-profile=srgb")
    Set Window Size    ${WINDOW_SIZE_X}    ${WINDOW_SIZE_Y}
    END
    IF    '${BROWSER}' == 'chrome'
    Open Browser    browser=${BROWSER}    service=executable_path=${CHROMEDRIVER_PATH}    options=add_argument("--force-color-profile=srgb")
    Set Window Size    ${WINDOW_SIZE_X}    ${${WINDOW_SIZE_Y}+${WINDOW_SIZE_dY}}
    END
    END
    Go To    https://webglreport.com/?v\=1
    Wait Until Page Contains    WebGL
    Page Should Contain    This browser supports WebGL 1
    Capture Page Screenshot    WebGL1_${key}.png
    Go To    https://webglreport.com/?v\=2
    Wait Until Page Contains    WebGL
    Page Should Contain    This browser supports WebGL 2
    Capture Page Screenshot    WebGL2_${key}.png
    # check screenshots for WebGL support
    PNG Pixel XY Should Match RGBA    WebGL1_${key}.png    400,150,0,169,0,255
    PNG Pixel XY Should Match RGBA    WebGL2_${key}.png    400,150,0,169,0,255

    Remove Files    WebGL1_${key}.png    WebGL2_${key}.png
    [Teardown]    Close Browser


Raster Scaling Functions
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Pixel Shader Test Image
    # the formulas have the default alpha and gamma
    Raster Colors Should Follow    x
    FOR    ${scaling}    ${formula}    IN
    ...    Log    log(1000 * x + 1) / log(1001)
    ...    Square root    sqrt(x)
    ...    Squared    x ** 2
    ...    Gamma    x ** 0.3
    ...    Power    (0.01 ** x - 1) / (0.01 - 1)
    ...    Sinh    sinh(3 * x) / sinh(3)
    ...    Asinh    asinh(10 * x) / asinh(10)
    ...    Linear    x
        Select Scaling    ${RENDER_CONFIG}    ${scaling}
        Raster Colors Should Follow    ${formula}
    END
    [Teardown]    Kill carta_backend And Close Browser


Raster Scaling Parameters
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Pixel Shader Test Image
    # linear scaling has no parameter
    Element Should Be Disabled    ${RENDER_CONFIG}//*[contains(@class, "scaling-parameter-control")]//input
    FOR    ${scaling}    ${parameter}    ${value}    ${formula}    ${default_formula}    IN
    ...    Log    Alpha    10    log(10 * x + 1) / log(11)    log(1000 * x + 1) / log(1001)
    ...    Gamma    Gamma    2.5    x ** 2.5    x ** 0.3
    ...    Power    Alpha    100    (100 ** x - 1) / 99    (0.01 ** x - 1) / (0.01 - 1)
    ...    Sinh    Alpha    0.2    sinh(5 * x) / sinh(5)    sinh(3 * x) / sinh(3)
    ...    Asinh    Alpha    1    asinh(x) / asinh(1)    asinh(10 * x) / asinh(10)
        Select Scaling    ${RENDER_CONFIG}    ${scaling}
        Fill Labelled Input    ${RENDER_CONFIG}    ${parameter}    ${value}
        Raster Colors Should Follow    ${formula}
        Click Element    ${RENDER_CONFIG}//button[contains(@class, "scaling-parameter-reset")]
        Raster Colors Should Follow    ${default_formula}
    END
    [Teardown]    Kill carta_backend And Close Browser


Raster Clipping And Colormap Inversion
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Pixel Shader Test Image
    # a lower percentile never has a wider range
    ${previous_min}=    Set Variable    ${0}
    ${previous_max}=    Set Variable    ${9}
    FOR    ${rank}    IN    99.9    99    95    90
        Click Element    data:testid:clip-button-${rank}
        ${min}=    Get Value    ${RENDER_CONFIG_CLIP_MIN_CUBE}
        ${max}=    Get Value    ${RENDER_CONFIG_CLIP_MAX_CUBE}
        Should Be True    ${previous_min} < ${min} < ${max} < ${previous_max}
        Raster Colors Should Follow    x    clip_min=${min}    clip_max=${max}
        ${previous_min}=    Set Variable    ${min}
        ${previous_max}=    Set Variable    ${max}
    END

    # the pixels outside the custom range have the first and the last color
    Set Clip Values    1.5    7.5
    Raster Colors Should Follow    x    clip_min=1.5    clip_max=7.5
    Click Element    css:[data-testid="render-config-invert-colormap-toggle"] + span
    Raster Colors Should Follow    1 - x    clip_min=1.5    clip_max=7.5
    # the inversion is applied after the scaling
    Select Scaling    ${RENDER_CONFIG}    Squared
    Raster Colors Should Follow    1 - x ** 2    clip_min=1.5    clip_max=7.5
    Click Element    css:[data-testid="render-config-invert-colormap-toggle"] + span
    Raster Colors Should Follow    x ** 2    clip_min=1.5    clip_max=7.5
    [Teardown]    Kill carta_backend And Close Browser


Raster Bias And Contrast
    [Documentation]    The formulas are the ones of the smoothed bias and contrast, which is the default.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Pixel Shader Test Image
    Click Element    ${RENDER_CONFIG}//button[contains(., "Bias / Contrast")]
    # the bias has no effect with a contrast of 1
    Fill Labelled Input    ${RENDER_CONFIG}    Bias    0.5
    Raster Colors Should Follow    x
    Fill Labelled Input    ${RENDER_CONFIG}    Contrast    0.4
    Raster Colors Should Follow    (x - 0.25) * 0.4 + 0.25
    Fill Labelled Input    ${RENDER_CONFIG}    Contrast    0
    Raster Colors Should Follow    0.25
    # a contrast above 1 uses a logistic function
    Fill Labelled Input    ${RENDER_CONFIG}    Contrast    1.5
    ${logistic}=    Set Variable    (1 / (1 + exp(-6 * ({} - 0.75))))
    ${at_x}=    Evaluate    $logistic.format('x')
    ${at_0}=    Evaluate    $logistic.format('0')
    ${at_1}=    Evaluate    $logistic.format('1')
    Raster Colors Should Follow    (${at_x} - ${at_0}) / (${at_1} - ${at_0})
    # reset both
    Click Element    ${RENDER_CONFIG}//label[starts-with(normalize-space(), "Bias")]/following-sibling::div//button[.//*[@data-icon="refresh"]]
    Click Element    ${RENDER_CONFIG}//label[starts-with(normalize-space(), "Contrast")]/following-sibling::div//button[.//*[@data-icon="refresh"]]
    Labelled Input Should Be    ${RENDER_CONFIG}    Bias    0
    Labelled Input Should Be    ${RENDER_CONFIG}    Contrast    1
    Raster Colors Should Follow    x
    [Teardown]    Kill carta_backend And Close Browser


NaN Color And Pixel Grid
    [Documentation]    CARTA saves these settings as preferences, so this test uses its own home folder for CARTA.
    [Setup]    Run Keywords    Use Private Preferences    AND    Setup carta_backend And Open Browser To CARTA
    Load Pixel Shader Test Image
    Raster Colors Should Follow    x
    Select Color    ${RENDER_CONFIG}//*[contains(@class, "nan-color-button")]//button    00FF00
    Raster Colors Should Follow    x    nan_color=0,255,0

    # the grid lines are at the edges of the image pixels, and have an opacity of 25% at this zoom level
    ${image}=    Capture Viewer
    Pixel Grid Should Be Visible    ${image}    ${COLUMN_Y}    ${COLUMN_X}    ${False}
    Remove Files    ${image}
    Toggle Pixel Grid
    # the centers of the image pixels keep their colors
    Raster Colors Should Follow    x    nan_color=0,255,0
    ${image}=    Capture Viewer
    Pixel Grid Should Be Visible    ${image}    ${COLUMN_Y}    ${COLUMN_X}    ${True}
    Remove Files    ${image}
    Toggle Pixel Grid
    ${image}=    Capture Viewer
    Pixel Grid Should Be Visible    ${image}    ${COLUMN_Y}    ${COLUMN_X}    ${False}
    Remove Files    ${image}
    [Teardown]    Run Keywords    Kill carta_backend And Close Browser    AND    Remove Private Preferences


Contour Level Generators
    [Documentation]    The image is a Gaussian, so each level is a circle around its center.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    small_gaussian.fits
    Change Raster Colormap    greys
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Set Contour Smoothing    No smoothing
    Click Element    data:testid:contour-dailog-styling-tab-title
    Fill Input    data:testid:contour-thickness-input    3
    Generate Contour Levels    start-step-multiplier    Start=0.2    Step=0.1    N=3    Multiplier=2
    Contour Levels Should Be    0.20    0.30    0.50
    Applied Contours Should Be At Levels    0.2    0.3    0.5
    Generate Contour Levels    min-max-scaling    Min=0.1    Max=0.9    N=5
    Contour Levels Should Be    0.10    0.30    0.50    0.70    0.90
    Applied Contours Should Be At Levels    0.1    0.3    0.5    0.7    0.9
    Generate Contour Levels    min-max-scaling    Min=0.1    Max=0.9    N=5    scaling=Squared
    Contour Levels Should Be    0.10    0.15    0.30    0.55    0.90
    Applied Contours Should Be At Levels    0.1    0.15    0.3    0.55    0.9
    Generate Contour Levels    percentages-ref.value    Reference=1    N=3    Upper (%)=90    Lower (%)=20
    Contour Levels Should Be    0.20    0.55    0.90
    Applied Contours Should Be At Levels    0.2    0.55    0.9
    # the default list of sigmas is -5, 5, 9, 13, and 17. The image has only values from 0 to 1
    Generate Contour Levels    mean-sigma-list    Mean=0    Sigma=0.1
    Contour Levels Should Be    -0.50    0.50    0.90    1.30    1.70
    Applied Contours Should Be At Levels    0.5    0.9
    [Teardown]    Kill carta_backend And Close Browser


Contour Dashes And Color Mapping
    [Documentation]    The image is a Gaussian with a negative offset, so that it has contours with negative and with positive
    ...                levels. The four levels are at 0, 2/7, 5/7, and 1 of the color range.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Click Element    //button[contains(., "Filter")]
    Click Element    //*[contains(text(), "Image arithmetic")]
    Input Text    //input[@placeholder="Enter an image arithmetic expression"]    "small_gaussian.fits"-0.5
    Click Element    //*[contains(text(), "Load expression")]
    Wait Until Page Does Not Contain    File Browser    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Change Raster Colormap    greys
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Set Contour Smoothing    No smoothing
    Generate Contour Levels    mean-sigma-list    Mean=0    Sigma=1    levels=-0.3,-0.1,0.2,0.4
    Contour Levels Should Be    -0.30    -0.10    0.20    0.40
    Click Element    data:testid:contour-dailog-styling-tab-title
    Fill Input    data:testid:contour-thickness-input    3
    # a constant color. The default is dashed lines for the negative levels only
    Select Contour Dashes    None
    Select Color    ${CONTOUR_DIALOG}//button[contains(@class, "color-swatch-button")]    FF0000
    ${image}=    Apply And Capture Contours
    Contours Should Be At Levels    ${image}    255,0,0    0.2    0.4    0.7    0.9
    Remove Files    ${image}
    # the color of each level
    Select From List By Label    ${CONTOUR_DIALOG}//select[option[normalize-space()="Color-mapped"]]    Color-mapped
    Click Element    ${CONTOUR_DIALOG}//*[@data-testid="colormap-dropdown"]
    Click Element    //*[contains(@class, "colormap-select-popover")]//*[normalize-space(text())="tab10"]
    ${solid}=    Contour Colors Should Be    0    2    7    9
    # dashes
    ${dashed}=    Set Contour Dashes And Count Pixels    Dashed    0    2    7    9
    ${negative}=    Set Contour Dashes And Count Pixels    Negative only    0    2    7    9
    IF    '${PIXEL_TESTING}' == 'True'
        # three quarters of a dashed line are visible
        FOR    ${index}    IN RANGE    4
            ${ratio}=    Evaluate    $dashed[${index}] / $solid[${index}]
            Should Be True    0.6 < ${ratio} < 0.9    msg=Dashed: level ${index} has ${ratio} of the pixels
        END
        Should Be Equal    ${negative}[:2]    ${dashed}[:2]
        Should Be Equal    ${negative}[2:]    ${solid}[2:]
    END
    ${none}=    Set Contour Dashes And Count Pixels    None    0    2    7    9
    Should Be Equal    ${none}    ${solid}
    # inversion, bias and contrast of the colormap
    Click Element    css:[data-testid="contour-invert-colormap-toggle"] + span
    Contour Colors Should Be    9    7    2    0
    Click Element    css:[data-testid="contour-invert-colormap-toggle"] + span
    Fill Labelled Input    ${CONTOUR_DIALOG}    Bias    0.25
    Contour Colors Should Be    0    0    4    7
    Fill Labelled Input    ${CONTOUR_DIALOG}    Bias    0
    Fill Labelled Input    ${CONTOUR_DIALOG}    Contrast    0.5
    Contour Colors Should Be    2    3    6    7
    [Teardown]    Kill carta_backend And Close Browser


Contour Smoothing
    [Documentation]    The expected positions are computed from the image with the same smoothing.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    small_gaussian.fits
    Change Raster Colormap    greys
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Set Contour Smoothing    No smoothing
    Generate Contour Levels    mean-sigma-list    Mean=0    Sigma=1    levels=0.15,0.5
    Click Element    data:testid:contour-dailog-styling-tab-title
    Fill Input    data:testid:contour-thickness-input    3
    Applied Contours Should Be At Levels    0.15    0.5
    FOR    ${mode}    ${factor}    ${radii}    IN
    ...    Gaussian    3    4.5,2.25
    ...    Gaussian    4    4.5,2
    ...    Block    5    4.5,1.5
    ...    No smoothing    5    4.25,2.5
        Set Contour Smoothing    ${mode}    ${factor}
        ${image}=    Apply And Capture Contours
        Contours Should Have Radii    ${image}    ${CONTOUR_COLOR}    ${radii}
        Remove Files    ${image}
    END
    [Teardown]    Kill carta_backend And Close Browser


Contours Follow Channel And Can Be Cleared
    [Documentation]    The source is the pixel at the center of image_IQU.fits. In Stokes Q, it is 0.75 in the channel 0, and
    ...                -0.89 in the channel 120. The other pixels are between -0.32 and 0.32 in these channels.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Change Raster Colormap    greys
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes Q
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Set Contour Smoothing    No smoothing
    Generate Contour Levels    mean-sigma-list    Mean=0    Sigma=1    levels=-0.5,0.5
    Click Element    data:testid:contour-dailog-styling-tab-title
    Fill Input    data:testid:contour-thickness-input    3
    Select From List By Label    ${CONTOUR_DIALOG}//select[option[normalize-space()="Color-mapped"]]    Color-mapped
    Click Element    ${CONTOUR_DIALOG}//*[@data-testid="colormap-dropdown"]
    Click Element    //*[contains(@class, "colormap-select-popover")]//*[normalize-space(text())="tab10"]
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    Visible Contours Should Be    negative=${False}    positive=${True}
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    Click Element    ${ANIMATOR_SLIDER_HANDLE}
    ${keys}=    Evaluate    ['ARROW_RIGHT'] * 120
    Press Keys    None    @{keys}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Velocity: 120.0000
    Visible Contours Should Be    negative=${True}    positive=${False}
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    Visible Contours Should Be    negative=${False}    positive=${True}
    # clear the contours, and draw them again
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Click Element    ${CONTOUR_DIALOG}//a[normalize-space()="Clear"]
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    Visible Contours Should Be    negative=${False}    positive=${False}
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    Visible Contours Should Be    negative=${False}    positive=${True}
    [Teardown]    Kill carta_backend And Close Browser


Vector Fractional Intensity
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Draw Polarized Intensity As Blocks
    Vector Blocks Should Have Sizes    ${POLARIZED_INTENSITY}    0.020911    0.90739
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_DIALOG}//label[normalize-space()="Fractional"]
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_STYLING_TAB}
    Page Should Contain Element    ${VECTOR_DIALOG}//label[normalize-space()="Intensity (%)"]
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Vector Blocks Should Have Sizes    ${FRACTIONAL_POLARIZATION}    0.152342    1.553344
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_DIALOG}//label[normalize-space()="Absolute"]
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Vector Blocks Should Have Sizes    ${POLARIZED_INTENSITY}    0.020911    0.90739
    [Teardown]    Kill carta_backend And Close Browser


Vector Styling
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Draw Polarized Intensity As Blocks
    Open Vector Styling
    ${intensity}=    Set Variable    ${VECTOR_DIALOG}//label[starts-with(normalize-space(), "Intensity (")]/following-sibling::div
    ${width}=    Set Variable    ${VECTOR_DIALOG}//label[starts-with(normalize-space(), "Block width")]/following-sibling::div
    # blocks outside the intensity range have the minimum or the maximum width
    Fill Labelled Input    ${intensity}    Min    2e-4
    Fill Labelled Input    ${intensity}    Max    6e-4
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Vector Blocks Should Have Sizes    ${POLARIZED_INTENSITY}    0.2    0.6
    Open Vector Styling
    Fill Labelled Input    ${width}    Max    24
    Fill Labelled Input    ${width}    Min    8
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Vector Blocks Should Have Sizes    ${POLARIZED_INTENSITY}    0.2    0.6    8    24
    # a color for each intensity
    Open Vector Styling
    Click Element    ${VECTOR_FIELD_RENDERING_COLOR_MODE_DROPDOWN}
    Click Element    ${VECTOR_FIELD_RENDERING_COLOR_MODE_DROPDOWN_COLORMAPPED}
    Click Element    ${VECTOR_DIALOG}//*[@data-testid="colormap-dropdown"]
    Click Element    //*[contains(@class, "colormap-select-popover")]//*[normalize-space(text())="tab10"]
    Fill Labelled Input    ${intensity}    Min    0
    Fill Labelled Input    ${intensity}    Max    1e-3
    Vector Blocks Should Have Colors    x
    Click Element    css:[data-testid="vector-field-invert-colormap-toggle"] + span
    Vector Blocks Should Have Colors    1 - x
    Click Element    css:[data-testid="vector-field-invert-colormap-toggle"] + span
    Fill Labelled Input    ${VECTOR_DIALOG}    Bias    0.25
    Vector Blocks Should Have Colors    x - 0.25
    Fill Labelled Input    ${VECTOR_DIALOG}    Bias    0
    Fill Labelled Input    ${VECTOR_DIALOG}    Contrast    0.5
    Vector Blocks Should Have Colors    (x - 0.5) * 0.5 + 0.5
    [Teardown]    Kill carta_backend And Close Browser


Catalog Shapes
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    fake_image.fits
    Change Raster Colormap    greys
    Load Catalog File    fake_catalog.fits
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    Click Element    data:testid:catalog-size-button
    # move the settings dialog away from the image
    Drag And Drop By Offset    //*[contains(text(), "Catalog Settings")]    600    0
    # these are all shapes that do not appear in the other tests
    Fill Input    data:testid:catalog-settings-size-input    40
    FOR    ${shape}    IN    box-lined    circle-lined    hexagon-lined    hexagon-lined-2    rhomb-lined    triangle-lined-up
    ...    triangle-lined-down    cross-filled    x-filled
        Select Catalog Shape    ${shape}
        Catalog Markers Should Be    ${shape}    40    2
    END
    # size and thickness
    Fill Input    data:testid:catalog-settings-thickness-input    5
    Catalog Markers Should Be    x-filled    40    5
    Select Catalog Shape    box-lined
    Catalog Markers Should Be    box-lined    40    5
    Fill Input    data:testid:catalog-settings-size-input    24
    Fill Input    data:testid:catalog-settings-thickness-input    3
    Catalog Markers Should Be    box-lined    24    3
    [Teardown]    Kill carta_backend And Close Browser


Blending Layers
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    disk_0.fits
    Change Raster Colormap    Red
    Append Image    disk_1.fits
    Change Raster Colormap    Green
    Append Image    disk_2.fits
    Change Raster Colormap    Blue
    Click Element    ${IMAGE_LIST_SECOND_MATCHING_XY}
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${IMAGE_LIST_THIRD_MATCHING_XY}
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    ${VIEWER_10_ZOOM_TO_FIT_BUTTON}
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Multi-Color Blending")]
    Blended Colors Should Be    255,0,0    0,255,0    0,0,255
    # change the colormap of a layer
    Select Layer Colormap    ${LAYER_3}    Green
    Blended Colors Should Be    255,0,0    0,255,0    0,255,0
    Select Layer Colormap    ${LAYER_3}    Blue
    Blended Colors Should Be    255,0,0    0,255,0    0,0,255
    # remove the layer of disk_1.fits, and disk_2.fits is in the layer 2
    Click Element    ${LAYER_2}//button[.//*[@data-icon="small-cross"]]
    Page Should Not Contain Element    ${LAYER_3}
    ${selected}=    Get Selected List Label    ${LAYER_2}//select[contains(@class, "image-column") or parent::*[contains(@class, "image-column")]]
    Should Be Equal    ${selected}    disk_2.fits
    Blended Colors Should Be    255,0,0    0,0,0    0,0,255
    # replace the image of the layer
    Select From List By Label    ${LAYER_2}//select[contains(@class, "image-column") or parent::*[contains(@class, "image-column")]]    disk_1.fits
    Blended Colors Should Be    255,0,0    0,255,0    0,0,0
    # the first layer cannot be removed
    Page Should Not Contain Element    ${LAYER_1}//button[.//*[@data-icon="small-cross"] and not(contains(@style, "hidden"))]
    [Teardown]    Kill carta_backend And Close Browser


Workspace With Rendering Settings
    [Documentation]    The settings of the raster, the contours, and the vectors in a workspace are not the default ones.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Draw Polarized Intensity As Blocks
    Select Scaling    ${RENDER_CONFIG}    Asinh
    Fill Labelled Input    ${RENDER_CONFIG}    Alpha    0.5
    Set Clip Values    0.001    0.1
    Click Element    css:[data-testid="render-config-invert-colormap-toggle"] + span
    Click Element    ${RENDER_CONFIG}//button[contains(., "Bias / Contrast")]
    Fill Labelled Input    ${RENDER_CONFIG}    Bias    0.3
    Fill Labelled Input    ${RENDER_CONFIG}    Contrast    0.8
    # the restored widget is scrolled to the top, and does not show these two
    Click Element    ${RENDER_CONFIG}//button[contains(., "Bias / Contrast")]
    Scroll Element Into View    ${RENDER_CONFIG_CLIP_MIN_CUBE}
    # contours
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Set Contour Smoothing    Block    3
    Generate Contour Levels    mean-sigma-list    Mean=0    Sigma=1    levels=0.01,0.03,0.05
    Click Element    data:testid:contour-dailog-styling-tab-title
    Fill Input    data:testid:contour-thickness-input    2
    Select Contour Dashes    Dashed
    Select From List By Label    ${CONTOUR_DIALOG}//select[option[normalize-space()="Color-mapped"]]    Color-mapped
    Click Element    ${CONTOUR_DIALOG}//*[@data-testid="colormap-dropdown"]
    Click Element    //*[contains(@class, "colormap-select-popover")]//*[normalize-space(text())="tab10"]
    Click Element    css:[data-testid="contour-invert-colormap-toggle"] + span
    Fill Labelled Input    ${CONTOUR_DIALOG}    Bias    0.2
    Fill Labelled Input    ${CONTOUR_DIALOG}    Contrast    0.7
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    # vectors
    Open Vector Styling
    ${width}=    Set Variable    ${VECTOR_DIALOG}//label[starts-with(normalize-space(), "Block width")]/following-sibling::div
    Fill Labelled Input    ${width}    Min    5
    Click Element    ${VECTOR_FIELD_RENDERING_COLOR_MODE_DROPDOWN}
    Click Element    ${VECTOR_FIELD_RENDERING_COLOR_MODE_DROPDOWN_COLORMAPPED}
    Click Element    css:[data-testid="vector-field-invert-colormap-toggle"] + span
    Fill Labelled Input    ${VECTOR_DIALOG}    Bias    0.1
    Fill Labelled Input    ${VECTOR_DIALOG}    Contrast    1.2
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Test Workspace Snapshot    99.9
    # the settings in the widgets and dialogs are also restored
    Element Text Should Be    ${RENDER_CONFIG}//label[normalize-space()="Scaling"]/following-sibling::div//button    Asinh
    Labelled Input Should Be    ${RENDER_CONFIG}    Alpha    0.5
    Click Element    ${RENDER_CONFIG}//button[contains(., "Bias / Contrast")]
    Labelled Input Should Be    ${RENDER_CONFIG}    Bias    0.3
    Labelled Input Should Be    ${RENDER_CONFIG}    Contrast    0.8
    Checkbox Should Be Selected    data:testid:render-config-invert-colormap-toggle
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Click Element    data:testid:contour-dailog-level-tab-title
    Contour Levels Should Be    1.00e-2    3.00e-2    5.00e-2
    Click Element    data:testid:contour-dailog-config-tab-title
    ${mode}=    Get Selected List Label    ${CONTOUR_DIALOG}//select[option[normalize-space()="Gaussian"]]
    Should Be Equal    ${mode}    Block
    Labelled Input Should Be    ${CONTOUR_DIALOG}    Smoothing factor    3
    Click Element    data:testid:contour-dailog-styling-tab-title
    Element Text Should Be    ${CONTOUR_DIALOG}//label[normalize-space()="Dashes"]/following-sibling::div//button    Dashed
    Checkbox Should Be Selected    data:testid:contour-invert-colormap-toggle
    Labelled Input Should Be    ${CONTOUR_DIALOG}    Bias    0.2
    Labelled Input Should Be    ${CONTOUR_DIALOG}    Contrast    0.7
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    Open Vector Styling
    Labelled Input Should Be    ${width}    Min    5
    Checkbox Should Be Selected    data:testid:vector-field-invert-colormap-toggle
    Labelled Input Should Be    ${VECTOR_DIALOG}    Bias    0.1
    Labelled Input Should Be    ${VECTOR_DIALOG}    Contrast    1.2
    [Teardown]    Kill carta_backend And Close Browser


Raster Clipping To Full Range
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Pixel Shader Test Image
    Click Element    data:testid:clip-button-100
    ${min}=    Get Value    ${RENDER_CONFIG_CLIP_MIN_CUBE}
    ${max}=    Get Value    ${RENDER_CONFIG_CLIP_MAX_CUBE}
    Should Be Equal As Numbers    ${min}    0    precision=5
    Should Be Equal As Numbers    ${max}    9    precision=5
    Raster Colors Should Follow    x
    [Teardown]    Kill carta_backend And Close Browser


Contour Data Source And Lock
    [Documentation]    A locked data source is always the active image. An unlocked one does not change with the active image.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/a.fits    -32    x + 100 * np.arange(3).reshape(-1, 1, 1)    100    80    3    &{SKY_IMAGE_HEADER}
    ...    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E6    CUNIT3='Hz'
    Create FITS File    ${TEST_FOLDER}/b.fits    -32    1000 + y    100    80    &{SKY_IMAGE_HEADER}
    Load Generated Image    a.fits
    Load Generated Image    b.fits    Append Image    Append
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    # the dialog should not cover the image list
    Drag And Drop By Offset    ${CONTOUR_DIALOG}//*[contains(@class, "bp6-dialog-header")]    -250    0
    Contour Source Should Be    1: b.fits    is_locked=${True}
    # the active image follows the source
    Select Contour Source    0: a.fits
    Images Should Be    a.fits    b.fits    active=a.fits
    # the source follows the active image
    Select Image In List    1
    Contour Source Should Be    1: b.fits    is_locked=${True}
    # they are independent now
    Click Element    ${CONTOUR_DIALOG}//*[contains(@class, "lock-button")]
    Contour Source Should Be    1: b.fits    is_locked=${False}
    Select Contour Source    0: a.fits
    Images Should Be    a.fits    b.fits    active=b.fits
    Generate Contour Levels    min-max-scaling    Min=20    Max=60    N=3
    Contour Levels Should Be    20.00    40.00    60.00
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Contours Should Be In Images    a.fits
    Select Image In List    0
    Select Image In List    1
    Contour Source Should Be    0: a.fits    is_locked=${False}
    Contour Levels Should Be    20.00    40.00    60.00
    # the lock takes the active image, which has no levels
    Click Element    ${CONTOUR_DIALOG}//*[contains(@class, "lock-button")]
    Contour Source Should Be    1: b.fits    is_locked=${True}
    Contour Levels Should Be
    [Teardown]    Teardown Load Image Test


Contour Levels From Histogram
    [Documentation]    A click on the histogram adds a level, a right-click removes the closest one, and a level can be dragged. The histogram of a cube has the
    ...                values of all channels.
    [Setup]    Setup Generated Image Test
    # the values are from 0 to 99 in the first channel, and from 200 to 299 in the last one
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    x + 100 * np.arange(3).reshape(-1, 1, 1)    100    80    3    &{SKY_IMAGE_HEADER}
    ...    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E6    CUNIT3='Hz'
    Load Generated Image    cube.fits
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    # the lines at these values are not behind the green area, which is around the mean value
    Generate Contour Levels    min-max-scaling    Min=15    Max=85    N=2
    ${channel_width}=    Locate Histogram Lines    15    85
    Click Histogram At    50
    Contour Levels Should Be Near    15    50    85
    Click Histogram At    60
    Contour Levels Should Be Near    15    50    60    85
    Click Histogram At    45    context_click
    Contour Levels Should Be Near    15    60    85
    Drag Histogram Line    15    30
    Contour Levels Should Be Near    30    60    85
    # the plot shows the range from 0 to 299 for the cube
    Generate Contour Levels    min-max-scaling    Min=15    Max=50    N=2
    ${channel_width}=    Evaluate    ${channel_width} * (50 - 15) / (85 - 15)
    Select Contour Histogram    Per-cube
    ${cube_width}=    Locate Histogram Lines    15    50
    Values Should Match    ${{[${cube_width} / ${channel_width}]}}    ${{[99 / 299]}}    0.02
    Generate Contour Levels    min-max-scaling    Min=15    Max=280    N=2
    Locate Histogram Lines    15    280
    Click Histogram At    250
    Contour Levels Should Be Near    15    250    280    tolerance=1
    [Teardown]    Teardown Load Image Test


Clip Lines Of Histogram
    [Documentation]    Drag the lines of the clip values in the render configuration, and check the values and the colors of the image. A click sets the lower
    ...                value, and a right-click the upper one.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Pixel Shader Test Image
    Set Clip Values    1.5    7.5
    Locate Histogram Lines    1.5    7.5    plot=${CLIP_HISTOGRAM}
    Drag Histogram Line    1.5    3.5    ${CLIP_HISTOGRAM}
    Clip Values And Colors Should Be Near    3.5    7.5
    Drag Histogram Line    7.5    5.5    ${CLIP_HISTOGRAM}
    Clip Values And Colors Should Be Near    3.5    5.5
    # a line stops at the other one
    Drag Histogram Line    3.5    7    ${CLIP_HISTOGRAM}
    ${min}=    Get Value    ${RENDER_CONFIG_CLIP_MIN_CUBE}
    Should Be True    3.5 < ${min} < 5.6
    Clip Values And Colors Should Be Near    ${min}    5.5
    Click Histogram At    2.5    plot=${CLIP_HISTOGRAM}
    Clip Values And Colors Should Be Near    2.5    5.5
    Click Histogram At    6.5    context_click    ${CLIP_HISTOGRAM}
    Clip Values And Colors Should Be Near    2.5    6.5
    [Teardown]    Kill carta_backend And Close Browser


Vectors From Angle Image In Radians
    [Documentation]    Angle images of polarization surveys can be in radians, as the one of the MeerKAT survey of the Large Magellanic Cloud. The same angles in degrees
    ...                must give the same vectors. This test fails because of an issue of CARTA: the unit is ignored, and the manual asks for degrees.
    [Setup]    Setup Generated Image Test
    # the angle is 10, 25, 40 ... degrees in blocks of 20 columns
    ${angle}=    Set Variable    10.0 + x // 20 * 15
    Create FITS File    ${TEST_FOLDER}/deg.fits    -32    ${angle}    100    80    &{SKY_IMAGE_HEADER}    BUNIT='deg'
    Create FITS File    ${TEST_FOLDER}/rad.fits    -32    np.radians(${angle})    100    80    &{SKY_IMAGE_HEADER}    BUNIT='rad'
    FOR    ${name}    IN    deg    rad
        Load Generated Image    ${name}.fits
        Change Raster Colormap    greys
        Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
        # the angles are the pixel values, and all vectors have the same length
        Click Element    ${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN}
        Click Element    ${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN_NONE}
        Fill Input    ${VECTOR_FIELD_RENDERING_AVERAGING_WIDTH_INPUT}    20
        Click Element    ${VECTOR_FIELD_RENDERING_STYLING_TAB}
        Fill Input    ${VECTOR_FIELD_RENDERING_LINE_THICKNESS_INPUT}    2
        Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
        Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
        Mouse Over    data:testid:image-view-header-title
        Sleep    1    reason=wait for the vector data
        # the column that is left out has a gray that is too similar to the color of the vectors
        ${positions}    ${zoom}=    Get Screen Positions    ${{[(x, y) for x in (9.5, 29.5, 49.5, 89.5) for y in (29.5, 49.5)]}}
        Capture Element Screenshot    ${STAGE}    ${TEST_FOLDER}/${name}.png
        ${vectors}=    Evaluate    [(*position, angle) for position, angle in zip($positions, (10, 10, 25, 25, 40, 40, 70, 70))]
        Vectors Should Have Angles    ${TEST_FOLDER}/${name}.png    ${CONTOUR_COLOR}    ${vectors}    tolerance=5
    END
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Capture Viewer
    [Documentation]    Take a screenshot of the image viewer without the mouse on it, and return the file name.
    Mouse Over    data:testid:image-view-header-title
    ${key}=    Generate Random String    8
    ${image}=    Set Variable    check_${key}.png
    Capture Element Screenshot    ${VIEWER_DIV}    ${image}
    RETURN    ${image}

Load Pixel Shader Test Image
    Load Initial Image    pixel_shader_test.fits
    Change Raster Colormap    tab10

Labelled Input
    [Documentation]    Return the locator of the input field with the label.
    [Arguments]    ${parent}    ${label}
    RETURN    ${parent}//label[starts-with(normalize-space(), "${label}")]/following-sibling::div//input

Fill Labelled Input
    [Documentation]    Replace the value in the input field with the label.
    [Arguments]    ${parent}    ${label}    ${value}
    ${input}=    Labelled Input    ${parent}    ${label}
    Fill Input    ${input}    ${value}

Labelled Input Should Be
    [Arguments]    ${parent}    ${label}    ${expected}
    ${input}=    Labelled Input    ${parent}    ${label}
    ${value}=    Get Value    ${input}
    Should Be Equal As Numbers    ${value}    ${expected}

Fill Input
    [Arguments]    ${input}    ${value}
    Scroll Element Into View    ${input}
    Clear Input Field    ${input}
    Press Keys    None    ${value}    TAB

Set Clip Values
    [Arguments]    ${min}    ${max}
    Fill Input    ${RENDER_CONFIG_CLIP_MIN_CUBE}    ${min}
    Fill Input    ${RENDER_CONFIG_CLIP_MAX_CUBE}    ${max}

Select Scaling
    [Arguments]    ${parent}    ${scaling}
    ${dropdown}=    Set Variable    ${parent}//label[normalize-space()="Scaling"]/following-sibling::div//button
    Click Element    ${dropdown}
    Click Element    //*[contains(@class, "colormap-select-popover")]//a[normalize-space()="${scaling}"]
    Wait Until Page Does Not Contain Element    //*[contains(@class, "colormap-select-popover")]
    Element Text Should Be    ${dropdown}    ${scaling}

Raster Colors Should Follow
    [Documentation]    Check the colors of pixel_shader_test.fits. The formula gives the position in the colormap for x, which is
    ...                the pixel value normalized by the clip values. NaN pixels always have the same color.
    [Arguments]    ${formula}    ${clip_min}=0    ${clip_max}=9    ${nan_color}=${NAN_COLOR}
    ${values}=    Evaluate    list(range(10))
    ${indexes}=    Get Scaled Color Indexes    ${values}    ${clip_min}    ${clip_max}    ${formula}    10
    @{colors}=    Create List
    FOR    ${index}    IN    @{indexes}
        ${color}=    Set Variable If    $index is None    ${EMPTY}    ${TAB10}[${{$index or 0}}]
        Append To List    ${colors}    ${color}
    END
    Append To List    ${colors}    ${nan_color}
    ${xs}=    Evaluate    $COLUMN_X + [$NAN_COLUMN_X]
    ${image}=    Capture Viewer
    Pixels In Row Should Have Colors    ${image}    ${COLUMN_Y}    ${xs}    ${colors}
    Remove Files    ${image}

Toggle Pixel Grid
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Click Element    data:testid:image-view-settings-grid-tab-title
    Click Element    //label[normalize-space()="Pixel grid"]/following-sibling::div//label
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}

Set Contour Smoothing
    [Arguments]    ${mode}    ${factor}=${None}
    Click Element    data:testid:contour-dailog-config-tab-title
    Select From List By Label    ${CONTOUR_DIALOG}//select[option[normalize-space()="Gaussian"]]    ${mode}
    IF    $factor    Fill Labelled Input    ${CONTOUR_DIALOG}    Smoothing factor    ${factor}

Generate Contour Levels
    [Documentation]    Set the generator and its parameters, which are given as "label=value", and generate the levels. The
    ...                levels are only for the generator mean-sigma-list, and replace its list of sigmas.
    [Arguments]    ${generator}    @{parameters}    ${levels}=${None}    ${scaling}=${None}
    Click Element    data:testid:contour-dailog-level-tab-title
    Click Element    ${CONTOUR_DIALOG}//label[normalize-space()="Generator"]/following-sibling::div//button
    Click Element    //*[contains(@class, "colormap-select-popover")]//a[normalize-space()="${generator}"]
    FOR    ${parameter}    IN    @{parameters}
        ${label}    ${value}=    Split String    ${parameter}    =
        Fill Labelled Input    ${CONTOUR_DIALOG}//*[contains(@class, "contour-generator-panel")]    ${label}    ${value}
    END
    IF    $scaling    Select Scaling    ${CONTOUR_DIALOG}    ${scaling}
    IF    $levels
        ${list}=    Set Variable    ${CONTOUR_DIALOG}//label[normalize-space()="Sigma list"]/following-sibling::div
        ${n_sigmas}=    Get Element Count    ${list}//button
        Repeat Keyword    ${n_sigmas}    Click Element    ${list}//button
        Click Element    ${list}//input
        Press Keys    None    ${levels}    RETURN
    END
    Click Element    ${CONTOUR_DIALOG}//button[normalize-space()="Generate"]

Contour Levels Should Be
    [Documentation]    Check the levels that the dialog shows.
    [Arguments]    @{expected}
    ${tags}=    Get WebElements    css:[data-testid="contour-config-level-input-form"] [class*="-tag-input-values"] > [class*="-tag"]
    ${levels}=    Evaluate    [tag.text for tag in $tags]
    Lists Should Be Equal    ${levels}    ${expected}

Apply And Capture Contours
    [Documentation]    The dialog is closed for the screenshot, and opened again with the styling tab.
    ${is_enabled}=    Run Keyword And Return Status    Page Should Not Contain Element    //*[@data-testid="contour-config-apply-button" and contains(@class, "-disabled")]
    IF    ${is_enabled}    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    Wait Until Page Does Not Contain Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    Sleep    0.5    reason=wait for the contour data
    ${image}=    Capture Viewer
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Click Element    data:testid:contour-dailog-styling-tab-title
    RETURN    ${image}

Contours Should Have Radii
    [Documentation]    Check where the row through the center of the image crosses the contours. The radii are in image pixels.
    [Arguments]    ${image}    ${color}    ${radii}
    ${xs}=    Evaluate    [${CONTOUR_CENTER_X} + sign * float(r) * ${CONTOUR_ZOOM} for r in $radii.split(',') for sign in (-1, 1)]
    Color Should Cross Row At    ${image}    ${CONTOUR_CENTER_Y}    ${color}    ${xs}

Contours Should Be At Levels
    [Documentation]    Check the contours of small_gaussian.fits.
    [Arguments]    ${image}    ${color}    @{levels}
    @{radii}=    Create List
    FOR    ${level}    IN    @{levels}
        Append To List    ${radii}    ${CONTOUR_RADIUS}[${level}]
    END
    ${radii}=    Evaluate    ','.join($radii)
    Contours Should Have Radii    ${image}    ${color}    ${radii}

Applied Contours Should Be At Levels
    [Arguments]    @{levels}
    ${image}=    Apply And Capture Contours
    Contours Should Be At Levels    ${image}    ${CONTOUR_COLOR}    @{levels}
    Remove Files    ${image}

Contour Colors Should Be
    [Documentation]    Check the colors of the four levels in "Contour Dashes And Color Mapping", which are given as the index
    ...                in tab10. Return the number of pixels with each color.
    [Arguments]    @{indexes}
    ${image}=    Apply And Capture Contours
    # levels can have the same color
    &{levels_by_color}=    Create Dictionary
    FOR    ${index}    ${level}    IN ZIP    ${indexes}    ${{['0.2', '0.4', '0.7', '0.9']}}
        Evaluate    $levels_by_color.setdefault($index, []).append($level)
    END
    FOR    ${index}    ${levels}    IN    &{levels_by_color}
        Contours Should Be At Levels    ${image}    ${TAB10}[${index}]    @{levels}
    END
    ${counts}=    Count Contour Pixels    ${image}    @{indexes}
    Remove Files    ${image}
    RETURN    ${counts}

Count Contour Pixels
    [Arguments]    ${image}    @{indexes}
    @{counts}=    Create List
    FOR    ${index}    IN    @{indexes}
        ${count}=    Get Number Of Pixels With Color    ${image}    ${TAB10}[${index}]
        Append To List    ${counts}    ${count}
    END
    RETURN    ${counts}

Set Contour Dashes And Count Pixels
    [Arguments]    ${mode}    @{indexes}
    Select Contour Dashes    ${mode}
    ${image}=    Apply And Capture Contours
    ${counts}=    Count Contour Pixels    ${image}    @{indexes}
    Remove Files    ${image}
    RETURN    ${counts}

Select Contour Dashes
    [Arguments]    ${mode}
    ${dropdown}=    Set Variable    ${CONTOUR_DIALOG}//label[normalize-space()="Dashes"]/following-sibling::div//button
    Click Element    ${dropdown}
    Click Element    //*[contains(@class, "-popover-content")]//a[normalize-space()="${mode}"]
    Element Text Should Be    ${dropdown}    ${mode}

Visible Contours Should Be
    [Documentation]    Wait until the contours in "Contours Follow Channel And Can Be Cleared" are the expected ones.
    [Arguments]    ${negative}    ${positive}
    Wait Until Keyword Succeeds    10s    0.5s    Current Contours Should Be    ${negative}    ${positive}

Current Contours Should Be
    [Arguments]    ${negative}    ${positive}
    ${image}=    Capture Viewer
    ${counts}=    Count Contour Pixels    ${image}    0    9
    Remove Files    ${image}
    IF    '${PIXEL_TESTING}' == 'True'
        Should Be True    (${counts}[0] > 100) == ${negative} and (${counts}[1] > 100) == ${positive}    msg=Pixels with the colors of the levels: ${counts}
    END

Draw Polarized Intensity As Blocks
    [Documentation]    Draw a square for each 8 x 8 pixels in which Stokes I is above the threshold. The size and the color of a
    ...                square depend on the polarized intensity only.
    Load Initial Image    HL_Tau_StokesIQUV_clean.pbcor.fits
    Change Raster Colormap    greys
    Mouse Over    ${VIEWER_DIV}
    Repeat Keyword    2    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_ANGULAR_SOURCE_DROPDOWN}
    Click Element    ${VECTOR_FIELD_RENDERING_ANGULAR_SOURCE_DROPDOWN_NONE}
    Fill Input    ${VECTOR_FIELD_RENDERING_AVERAGING_WIDTH_INPUT}    8
    Click Element    ${VECTOR_FIELD_RENDERING_THRESHOLD_TOGGLE}
    Select From List By Label    ${VECTOR_FIELD_RENDERING_THRESHOLD_OPTION_DROPDOWN}    Stokes I
    Fill Input    ${VECTOR_FIELD_RENDERING_THRESHOLD_INPUT}    0.005
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}

Open Vector Styling
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_STYLING_TAB}

Vector Blocks Should Have Sizes
    [Documentation]    Check the blocks in two rows. The values are in the same unit as the intensity range.
    [Arguments]    ${values}    ${intensity_min}    ${intensity_max}    ${width_min}=0    ${width_max}=20
    Sleep    0.5    reason=wait for the vector data
    ${image}=    Capture Viewer
    FOR    ${y}    ${row}    IN    &{values}
        Blocks In Row Should Have Sizes    ${image}    ${y}    ${VECTOR_X}    ${row}    ${intensity_min}    ${intensity_max}
        ...    ${width_min}    ${width_max}    ${CONTOUR_COLOR}
    END
    Remove Files    ${image}

Vectors Should Follow
    [Documentation]    Compare the directions of the vectors in the viewer with angles from north through east. Each item has the position x and y in
    ...                pixels of the image, and the angle. The size is the number of pixels of a square image, which fills the height of the
    ...                viewer if the zoom is 1.
    [Arguments]    ${vectors}    ${size}    ${zoom}
    Sleep    1    reason=wait for the vector data
    ${width}    ${height}=    Get Element Size    ${STAGE}
    ${scale}=    Evaluate    ${zoom} * ${height} / ${size}
    ${screen_vectors}=    Evaluate    [(${CONTOUR_CENTER_X} + (x - (${size} - 1) / 2) * ${scale}, ${CONTOUR_CENTER_Y} - (y - (${size} - 1) / 2) * ${scale}, angle) for x, y, angle in $vectors]
    ${image}=    Capture Viewer
    Vectors Should Have Angles    ${image}    ${CONTOUR_COLOR}    ${screen_vectors}
    Remove Files    ${image}

Vector Blocks Should Have Colors
    [Documentation]    Check the colors in "Vector Styling". The formula gives the position in the colormap for x, which is the
    ...                intensity normalized by the intensity range. The dialog is closed for the screenshot, and opened again.
    [Arguments]    ${formula}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Wait Until Page Does Not Contain Element    ${VECTOR_DIALOG}
    ${image}=    Capture Viewer
    FOR    ${y}    ${values}    IN    &{POLARIZED_INTENSITY}
        ${indexes}=    Get Scaled Color Indexes    ${values}    0    1    ${formula}    10
        @{colors}=    Create List
        FOR    ${index}    IN    @{indexes}
            ${color}=    Set Variable If    $index is None    ${EMPTY}    ${TAB10}[${{$index or 0}}]
            Append To List    ${colors}    ${color}
        END
        Pixels In Row Should Have Colors    ${image}    ${y}    ${VECTOR_X}    ${colors}    tolerance=2
    END
    Remove Files    ${image}
    Open Vector Styling

Blended Colors Should Be
    [Documentation]    Check the pixels that are in one of the disks only, and the pixel that is in all of them.
    [Arguments]    ${disk_0}    ${disk_1}    ${disk_2}
    Mouse Out    ${VIEWER_DIV}
    ${sum}=    Evaluate    ','.join(str(min(255, sum(int(c) for c in cs))) for cs in zip($disk_0.split(','), $disk_1.split(','), $disk_2.split(',')))
    ${image}=    Capture Viewer
    ${colors}=    Create List    ${disk_0}
    Pixels In Row Should Have Colors    ${image}    290    ${{[568]}}    ${colors}
    ${colors}=    Create List    ${disk_2}    ${disk_1}
    Pixels In Row Should Have Colors    ${image}    373    ${{[527, 610]}}    ${colors}
    ${colors}=    Create List    ${sum}
    Pixels In Row Should Have Colors    ${image}    340    ${{[568]}}    ${colors}
    Remove Files    ${image}

Select Catalog Shape
    [Arguments]    ${shape}
    Click Element    data:testid:catalog-settings-shape-dropdown
    Click Element    data:testid:catalog-settings-shape-${shape}

Catalog Markers Should Be
    [Documentation]    Check the markers of two sources in fake_catalog.fits which do not overlap with other markers.
    [Arguments]    ${shape}    ${size}    ${thickness}
    ${image}=    Capture Viewer
    Marker Should Have Shape    ${image}    259    110    ${CATALOG_COLOR}    ${shape}    ${size}    ${thickness}
    Marker Should Have Shape    ${image}    468    259    ${CATALOG_COLOR}    ${shape}    ${size}    ${thickness}
    Remove Files    ${image}

Select Layer Colormap
    [Documentation]    The list scrolls to an item when the item gets the focus. If that happens during the click, CARTA can apply the
    ...                item next to it. So the item gets the focus first, and the click waits until the list stops scrolling.
    [Arguments]    ${layer}    ${colormap}
    ${item}=    Set Variable    //*[contains(@class, "colormap-select-popover")]//a[normalize-space()="${colormap}"]
    Click Element    ${layer}//*[@data-testid="colormap-dropdown"]
    Wait Until Element Is Visible    ${item}
    Set Focus To Element    ${item}
    Wait Until Element Stops Moving    ${item}
    Click Element    ${item}
    Wait Until Page Does Not Contain Element    //*[contains(@class, "colormap-select-popover")]

Contour Source Should Be
    [Arguments]    ${name}    ${is_locked}
    ${icon}=    Set Variable If    ${is_locked}    lock    unlock
    Wait Until Keyword Succeeds    5s    0.2s    List Selection Should Be    data:testid:contour-data-source-dropdown    ${name}
    Page Should Contain Element    ${CONTOUR_DIALOG}//*[contains(@class, "lock-button")]//*[@data-icon="${icon}"]

Select Contour Source
    [Arguments]    ${name}
    Select From List By Label    data:testid:contour-data-source-dropdown    ${name}

Select Contour Histogram
    [Documentation]    Select "Per-cube" or "Per-channel". The cube histogram needs a confirmation.
    [Arguments]    ${item}
    Click Element    ${CONTOUR_DIALOG}//label[normalize-space()="Histogram"]/following-sibling::div//button
    Click Element    //*[contains(@class, "bp6-popover-content")]//a[normalize-space()="${item}"]
    ${alert}=    Run Keyword And Return Status    Wait Until Page Contains Element    css:.bp6-alert    timeout=2
    IF    ${alert}    Click Element    //*[contains(@class, "bp6-alert-footer")]//button[normalize-space()="OK"]
    Wait Until Page Does Not Contain Element    css:.bp6-alert

Contours Should Be In Images
    [Documentation]    Check which images have the button "C" in the image list.
    [Arguments]    @{expected}
    ${rows}=    Get Element Count    css:[data-testid^="image-list-"][data-testid$="-image-name"]
    FOR    ${index}    IN RANGE    ${rows}
        ${name}=    Get Text    data:testid:image-list-${index}-image-name
        ${count}=    Get Element Count    //*[@data-testid="layer-list-0-content"]//*[contains(@class, "bp6-table-cell-row-${index} ")]//a[normalize-space()="C"]
        Should Be Equal    ${{${count} > 0}}    ${{$name in $expected}}    msg=The button for the contours of ${name}
    END

Locate Histogram Lines
    [Documentation]    Find the red lines of the values in the histogram. The positions of other values follow from the first line and the last one.
    ...                Return the distance between these two lines.
    [Arguments]    @{values}    ${plot}=${CONTOUR_HISTOGRAM}
    Mouse Over    data:testid:image-view-header-title
    Sleep    0.5
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${plot}    check_${key}.png
    ${xs}=    Get Vertical Lines Of Color    check_${key}.png    219,55,55
    Remove Files    check_${key}.png
    Length Should Be    ${xs}    ${{len($values)}}
    Set Test Variable    ${LINES}    ${{[[float($values[0]), float($values[-1])], [$xs[0], $xs[-1]]]}}
    RETURN    ${{$xs[-1] - $xs[0]}}

Get Position Of Value
    [Documentation]    Return the horizontal offset of a value from the center of the plot. "Locate Histogram Lines" must be used before.
    [Arguments]    ${value}    ${plot}
    ${width}    ${height}=    Get Element Size    ${plot}
    ${offset}=    Evaluate    round(numpy.polyval(numpy.polyfit(*$LINES, 1), ${value}) - ${width} / 2)    modules=numpy
    RETURN    ${offset}

Click Histogram At
    [Arguments]    ${value}    ${action}=click    ${plot}=${CONTOUR_HISTOGRAM}
    ${offset}=    Get Position Of Value    ${value}    ${plot}
    # a double click would reset the zoom
    Sleep    0.5
    Perform Mouse Actions    ${plot}    .move_to_element_with_offset($element, ${offset}, 0).${action}()
    Sleep    0.7    reason=a single click has an effect after the time for a double click

Drag Histogram Line
    [Arguments]    ${start}    ${end}    ${plot}=${CONTOUR_HISTOGRAM}
    ${start}=    Get Position Of Value    ${start}    ${plot}
    ${end}=    Get Position Of Value    ${end}    ${plot}
    Perform Mouse Actions    ${plot}    .move_to_element_with_offset($element, ${start}, 0).pause(0.3).click_and_hold().move_by_offset(${{(${end} - ${start}) // 2}}, 0).move_by_offset(${{${end} - ${start} - (${end} - ${start}) // 2}}, 0).pause(0.3).release()
    Sleep    0.5

Contour Levels Should Be Near
    [Documentation]    Compare the levels with a tolerance of about one screen pixel.
    [Arguments]    @{expected}    ${tolerance}=0.5
    ${tags}=    Get WebElements    css:[data-testid="contour-config-level-input-form"] [class*="-tag-input-values"] > [class*="-tag"]
    ${levels}=    Evaluate    [float(tag.text) for tag in $tags]
    Values Should Match    ${levels}    ${{[float(value) for value in $expected]}}    ${tolerance}

Clip Values And Colors Should Be Near
    [Documentation]    Compare the clip values with a tolerance of about one screen pixel, and check the colors of the image.
    [Arguments]    ${min}    ${max}    ${tolerance}=0.03
    ${actual_min}=    Get Value    ${RENDER_CONFIG_CLIP_MIN_CUBE}
    ${actual_max}=    Get Value    ${RENDER_CONFIG_CLIP_MAX_CUBE}
    Values Should Match    ${{[float($actual_min), float($actual_max)]}}    ${{[${min}, ${max}]}}    ${tolerance}
    Raster Colors Should Follow    x    ${actual_min}    ${actual_max}
