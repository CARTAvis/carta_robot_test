*** Settings ***
Documentation     Check various rendering at pixel level
Resource          ../resource.robot
Library           ../utilities/PixelLibrary.py

*** Variables ***
${REGION_DIALOG}    //*[@data-testid="region-dialog"]
${SETTINGS_PANEL}    //*[contains(@id, "tab-panel_imageViewSettingsTabs")]

# default colors
${REGION_COLOR}    46,230,214
${ANNOTATION_COLOR}    255,186,1
${OVERLAY_COLOR}    33,93,176
${OVERLAY_COLOR_DARK}    76,144,240
${BEAM_COLOR}    115,128,145
${BEAM_COLOR_DARK}    171,179,191
${BACKGROUND_COLOR}    246,247,249
${BACKGROUND_COLOR_DARK}    37,42,49

# dice_one.fits: 101 x 101 pixels. The positions are in the screenshot of the viewer
${DICE_CENTER_X}    379.5
${DICE_CENTER_Y}    216.5
${DICE_ZOOM}    4.188
# The annotations are created with a click on the center of the viewer
${VIEWER_CENTER_X}    378
${VIEWER_CENTER_Y}    235

# m16_f0770w.fits: directions on the screen, counterclockwise from the right in degrees
${M16_NORTH}    -7.2
${M16_EAST}    82.8

# the part of the viewer that is searched for the beam, without the ticks of the frame
${BEAM_AREA}    52,280,230,420

# colors in the colormap tab10
@{TAB10}    31,119,180    255,127,14    44,160,44    214,39,40    148,103,189    140,86,75    227,119,194    127,127,127
...    188,189,34    23,190,207
# pixel_shader_test.fits: the values of the columns are 0 to 9. The positions are in the screenshot of the viewer
${COLUMN_Y}    212
@{COLUMN_X}    76    136    196    256    318    380    440    502    562    626

# the areas of the labels in the screenshot of the viewer, for the ruler from "Draw Ruler" and the label offsets in "Ruler Annotation"
${RULER_LABEL}    235 312 320 345
${RULER_X_LABEL}    285 225 375 262
${RULER_Y_LABEL}    435 302 520 338


*** Test Cases ***
Region Canvas Rendering
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    pixel_shader_test.fits
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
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
    Click Element    //*[contains(text(), "Styling")]
    Press Keys    data:testid:region-dialog-line-width-input    DELETE
    Input Text    data:testid:region-dialog-line-width-input    3
    Click Element    data:testid:region-dialog-header-close-button
    #Sleep    0.5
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
    # set region inactive
    Set Selenium Speed    ${DELAY}
    Press Keys    ${VIEWER_DIV}    ESCAPE
    Mouse Out    ${VIEWER_DIV}
    #Sleep    0.5
    Capture Element Screenshot    ${VIEWER_DIV}    check2_${key}.png
    Set Selenium Speed    0
    # control points
    PNG Pixel XY Should Match RGBA    check2_${key}.png    348,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    348,217,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    348,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    380,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    410,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    410,217,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    410,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    380,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    379,172,207,68,70,255
    # rectangle sides
    PNG Pixel XY Should Match RGBA    check2_${key}.png    348,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    348,202,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    364,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    395,186,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    410,202,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    410,233,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    395,248,46,230,214,255
    PNG Pixel XY Should Match RGBA    check2_${key}.png    364,248,46,230,214,255    
    Remove Files    check_${key}.png    check2_${key}.png
    [Teardown]    Kill carta_backend And Close Browser

GUI Initialization
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # close file browser dialog
    Click Element    data:testid:file-browser-dialog-header-close-button
    # region / annotation shortcut buttons
    Element Attribute Value Should Be    ${POINT_REGION_SHORTCUT_BUTTON}    disabled    true
    Element Attribute Value Should Be    ${LINE_REGION_SHORTCUT_BUTTON}    disabled    true
    Element Attribute Value Should Be    ${RECTANGLE_REGION_SHORTCUT_BUTTON}    disabled    true
    Element Attribute Value Should Be    ${ELLIPSE_REGION_SHORTCUT_BUTTON}    disabled    true
    Element Attribute Value Should Be    ${POLYGON_REGION_SHORTCUT_BUTTON}    disabled    true
    Element Attribute Value Should Be    ${POLYLINE_REGION_SHORTCUT_BUTTON}    disabled    true
    Element Attribute Value Should Be    data:testid:annotation-shortcut-dropdown    disabled    true
    # region list widget
    Click Element    id:RegionListWidgetButton
    Element Should Contain    data:testid:region-list-1-header-title    Region List
    Element Should Contain    data:testid:region-list-1-content    No file loaded
    Click Element    data:testid:region-list-1-header-close-button
    # log widget
    Click Element    id:LogWidgetButton
    Element Should Contain    data:testid:log-0-header-title    Log
    Element Should Contain    data:testid:log-0-content    AST library loaded
    Element Should Contain    data:testid:log-0-content    Compute module loaded
    Click Element    data:testid:log-0-header-close-button
    # spatial profiler widget
    Click Element    id:SpatialProfilerButton
    Element Should Contain    data:testid:spatial-profiler-2-header-title    X Profile: Cursor
    Click Element    data:testid:spatial-profiler-2-header-settings-button
    Element Should Contain    data:testid:spatial-profiler-2-floating-settings-0-header-title    X Spatial Profile Settings: Cursor
    Element Should Contain    data:testid:spatial-profiler-2-floating-settings-0-content    Styling
    Click Element    data:testid:spatial-profiler-2-floating-settings-0-header-close-button
    Click Element    data:testid:spatial-profiler-2-header-close-button
    # spectral profiler widget
    Click Element    id:SpectralProfilerButton
    Element Should Contain    data:testid:spectral-profiler-0-header-title    Z Profile
    Element Should Contain    data:testid:spectral-profiler-0-content    Image
    Click Element    data:testid:spectral-profiler-0-header-settings-button
    Element Should Contain    data:testid:spectral-profiler-0-floating-settings-0-header-title    Z Profile Settings
    Element Should Contain    data:testid:spectral-profiler-0-floating-settings-0-content    Conversion
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    data:testid:spectral-profiler-0-header-close-button
    # statistics widget
    Click Element    id:StatisticsWidgetButton
    Element Should Contain    data:testid:stats-0-header-title    Statistics
    Element Should Contain    data:testid:stats-0-content    No stats data
    Click Element    data:testid:stats-0-header-close-button
    # histogram widget
    Click Element    id:HistogramWidgetButton
    Element Should Contain    data:testid:histogram-0-header-title    Histogram
    Element Should Contain    data:testid:histogram-0-content    No file loaded
    Click Element    data:testid:histogram-0-header-settings-button
    Element Should Contain    data:testid:histogram-0-floating-settings-0-header-title    Histogram Settings
    Element Should Contain    data:testid:histogram-0-floating-settings-0-content    Configuration
    Click Element    data:testid:histogram-0-floating-settings-0-header-close-button
    Click Element    data:testid:histogram-0-header-close-button
    # animator widget
    Click Element    id:AnimatorWidgetButton
    Element Should Contain    data:testid:animator-1-header-title    Animator
    Element Should Contain    data:testid:animator-1-content    No file loaded
    Click Element    data:testid:animator-1-header-close-button
    # render config widget
    Click Element    id:RenderConfigurationWidgetButton
    Element Should Contain    data:testid:render-config-1-header-title    Render Configuration
    Element Should Contain    data:testid:render-config-1-content    No file loaded
    Click Element    data:testid:render-config-1-header-settings-button
    Element Should Contain    data:testid:render-config-1-floating-settings-0-header-title    Render Configuration Settings
    Element Should Contain    data:testid:render-config-1-floating-settings-0-content    Line color (Primary)
    Click Element    data:testid:render-config-1-floating-settings-0-header-close-button
    Click Element    data:testid:render-config-1-header-close-button
    # Stokes analysis widget
    Click Element    id:StokesAnalysisWidgetButton
    Element Should Contain    data:testid:stokes-0-header-title    Stokes Analysis
    Element Should Contain    data:testid:stokes-0-content    Image
    Click Element    data:testid:stokes-0-header-settings-button
    Element Should Contain    data:testid:stokes-0-floating-settings-0-header-title    Stokes Analysis Settings
    Element Should Contain    data:testid:stokes-0-floating-settings-0-content    Conversion
    Click Element    data:testid:stokes-0-floating-settings-0-header-close-button
    Click Element    data:testid:stokes-0-header-close-button
    # image list widget
    Click Element    id:ImageListWidgetButton
    Element Should Contain    data:testid:layer-list-1-header-title    Image List
    Element Should Contain    data:testid:layer-list-1-content    No file loaded
    Click Element    data:testid:layer-list-1-header-settings-button
    Element Should Contain    data:testid:layer-list-1-floating-settings-0-header-title    Image List Settings
    Element Should Contain    data:testid:layer-list-1-floating-settings-0-content    Matching
    Click Element    data:testid:layer-list-1-floating-settings-0-header-close-button
    Click Element    data:testid:layer-list-1-header-close-button
    # catalog widget
    Click Element    id:CatalogWidgetButton
    Element Should Contain    data:testid:catalog-overlay-component-0-header-title    Catalog
    Element Should Contain    data:testid:catalog-overlay-component-0-content    No catalog file loaded
    Click Element    data:testid:catalog-overlay-component-0-header-settings-button
    Element Should Contain    data:testid:catalog-overlay-component-0-floating-settings-0-header-title    Catalog Settings
    Element Should Contain    data:testid:catalog-overlay-component-0-floating-settings-0-content    Major
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    Click Element    data:testid:catalog-overlay-component-0-header-close-button
    # spectral line query widget
    Click Element    id:SpectralLineQueryWidgetButton
    Element Should Contain    data:testid:spectral-line-query-0-header-title    Spectral Line Query
    Element Should Contain    data:testid:spectral-line-query-0-content    Range
    Click Element    data:testid:spectral-line-query-0-header-close-button
    # cursor info widget
    Click Element    id:CursorInfoWidgetButton
    Element Should Contain    data:testid:cursor-info-0-header-title    Cursor Info
    Element Should Contain    data:testid:cursor-info-0-content    No file loaded
    Click Element    data:testid:cursor-info-0-header-close-button
    # pv generator widget
    Click Element    id:PVGeneratorButton
    Element Should Contain    data:testid:pv-generator-0-header-title    PV Generator
    Element Should Contain    data:testid:pv-generator-0-content    PV cut
    Click Element    data:testid:pv-generator-0-header-close-button
    # file header dialog
    Element Attribute Value Should Be    data:testid:file-info-dialog-button    aria-disabled    true
    # preferences dialog
    Click Element    data:testid:preference-dialog-button
    Element Should Contain    data:testid:preference-dialog    Preferences
    Element Should Contain    data:testid:preference-dialog    Global
    Click Element    data:testid:preference-dialog-header-close-button
    # contour config dialog
    Element Attribute Value Should Be    data:testid:contour-dialog-button    aria-disabled    true
    # vector overlay dialog
    Element Attribute Value Should Be    data:testid:vector-dialog-button    aria-disabled    true
    # image fitting dialog
    Element Attribute Value Should Be    data:testid:fitting-dialog-button    aria-disabled    true
    # online data query dialog
    Click Element    data:testid:online-data-query-dialog-button
    Element Should Contain    data:testid:online-data-query-dialog    Online Data Query
    Element Should Contain    id:bp6-tab-title_onlineQueryDialogTabs_0    Catalog
    Element Should Contain    id:bp6-tab-panel_onlineQueryDialogTabs_0    No file loaded
    Element Should Contain    id:bp6-tab-title_onlineQueryDialogTabs_1    HiPS Survey
    Click Element    id:bp6-tab-title_onlineQueryDialogTabs_1
    Element Should Contain    id:bp6-tab-panel_onlineQueryDialogTabs_1    Query by object
    Click Element    data:testid:online-data-query-dialog-header-close-button
    # region config dialog
    Load Image    cosmos_spitzer3.6micron.fits
    #   create a rectangle region
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    Press Keys    None    DELETE
    Element Should Contain    data:testid:region-dialog    No region selected
    Element Should Contain    data:testid:region-dialog    Select a region using the list or image view
    Click Element    data:testid:region-dialog-header-close-button
    # catalog histogram and scatter plot widgets
    #   refer to catalog_widget.robot to save testing time
    [Teardown]    Kill carta_backend And Close Browser


Standard Coordinate Grid And Orthogonal Offset Grid Rendering
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    model.fits
    Append Image    model_imregrid_galactic.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Click Element    //*[contains(text(), "Spatial only")]
    Click Element    ${VIEWER_10_ZOOM_TO_FIT_BUTTON}
    Click Element    ${VIEWER_10_GRID_BUTTON}
    # make grid line thicker
    Click Element    data:testid:image-view-header-settings-button
    Click Element    //*[normalize-space(text())='Grids']
    Input Text    id:numericInput-14    3    clear=True
    Click Element    //*[normalize-space(text())='Grids']
    Click Element    data:testid:image-view-floating-settings-0-header-close-button
    Mouse Out    ${VIEWER_DIV}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    grid_wcs_${key}.png
    Click Element    ${VIEWER_10_WCS_BUTTON}
    Click Element    //*[contains(text(), "FK5")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_fk5_${key}.png
    Click Element    ${VIEWER_10_WCS_BUTTON}
    Click Element    //*[contains(text(), "FK4")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_fk4_${key}.png
    Click Element    ${VIEWER_10_WCS_BUTTON}
    Click Element    //*[contains(text(), "ECL")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_ecl_${key}.png    
    Click Element    ${VIEWER_10_WCS_BUTTON}
    Click Element    //*[contains(text(), "ICRS")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_icrs_${key}.png
    Click Element    ${VIEWER_10_WCS_BUTTON}
    Click Element    //*[contains(text(), "IMG")]
    Click Element    //*[normalize-space(text())='OK']
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_img_${key}.png
    Click Element    ${VIEWER_10_WCS_BUTTON}
    Click Element    //*[contains(text(), "GAL")]
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Click Element    //*[contains(text(), "Spatial only")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_gal_${key}.png
    

    Click Element    ${VIEWER_10_WCS_BUTTON}
    Click Element    //*[contains(text(), "Offset")]
    Mouse Out    ${VIEWER_DIV}

    # change FOV and the origin of the offset grid
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Clear Input Field    id:numericInput-30
    Input Text     id:numericInput-30    70.0    clear=True
    Clear Input Field    id:numericInput-31
    Input Text     id:numericInput-31    0.0    clear=True
    Clear Input Field    id:numericInput-32
    Input Text     id:numericInput-32    10deg    clear=True
    Clear Input Field    id:numericInput-34
    Input Text     id:numericInput-34    70.0    clear=True
    Clear Input Field    id:numericInput-35
    Input Text     id:numericInput-35    0.0    clear=True   
    Double Click Element    id:numericInput-30
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON} 

    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_gal_offset_${key}.png
    Click Element    ${VIEWER_10_WCS_BUTTON}
    Click Element    //*[contains(text(), "FK5")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_fk5_offset_${key}.png
    Click Element    ${VIEWER_10_WCS_BUTTON}
    Click Element    //*[contains(text(), "FK4")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_fk4_offset_${key}.png
    Click Element    ${VIEWER_10_WCS_BUTTON}
    Click Element    //*[contains(text(), "ECL")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_ecl_offset_${key}.png    
    Click Element    ${VIEWER_10_WCS_BUTTON}
    Click Element    //*[contains(text(), "ICRS")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_icrs_offset_${key}.png
    Click Element    ${VIEWER_10_WCS_BUTTON}
    Click Element    //*[contains(text(), "IMG")]
    Click Element    //*[normalize-space(text())='OK']
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_img_offset_${key}.png
    Click Element    ${VIEWER_10_WCS_BUTTON}
    Click Element At Coordinates    ${VIEWER_10_WCS_BUTTON}    0    -235
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Click Element    //*[contains(text(), "Spatial only")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_wcs_offset_${key}.png
    Click Element    ${VIEWER_10_WCS_BUTTON}
    Click Element    //*[contains(text(), "Offset")]
    Click Element    ${VIEWER_10_WCS_BUTTON}
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_wcs_2_${key}.png

    # verify screenshots
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    grid_wcs_${key}.png    93,315,472,315
    PNG Two Pixels Should Not Have Matched RGBA    grid_wcs_${key}.png    93,315,472,318

    PNG Two Pixels Should Have Matched RGBA    grid_fk5_${key}.png    237,397,569,400
    PNG Two Pixels Should Not Have Matched RGBA    grid_fk5_${key}.png    237,397,570,402

    PNG Two Pixels Should Have Matched RGBA    grid_fk4_${key}.png    187,400,566,400
    PNG Two Pixels Should Not Have Matched RGBA    grid_fk4_${key}.png    187,400,568,404

    PNG Two Pixels Should Have Matched RGBA    grid_ecl_${key}.png    59,126,438,125
    PNG Two Pixels Should Not Have Matched RGBA    grid_ecl_${key}.png    59,126,440,128

    PNG Two Pixels Should Have Matched RGBA    grid_icrs_${key}.png    190,400,569,400
    PNG Two Pixels Should Not Have Matched RGBA    grid_icrs_${key}.png    190,400,571,403

    PNG Two Pixels Should Have Matched RGBA    grid_gal_${key}.png    93,316,472,316
    PNG Two Pixels Should Not Have Matched RGBA    grid_gal_${key}.png    93,316,473,320 

    PNG Two Pixels Should Have Matched RGBA    grid_img_${key}.png    134,186,520,315
    PNG Two Pixels Should Not Have Matched RGBA    grid_img_${key}.png    134,186,620,149 

    PNG Two Pixels Should Have Matched RGBA    grid_gal_offset_${key}.png    190,217,569,217
    PNG Two Pixels Should Not Have Matched RGBA    grid_gal_offset_${key}.png    190,217,572,217
    PNG Two Pixels Should Have Matched RGBA    grid_gal_offset_${key}.png    190,217,573,300

    PNG Two Pixels Should Have Matched RGBA    grid_fk5_offset_${key}.png    189,217,568,217
    PNG Two Pixels Should Not Have Matched RGBA    grid_fk5_offset_${key}.png    189,217,571,218
    PNG Two Pixels Should Have Matched RGBA    grid_fk5_offset_${key}.png    189,217,550,343

    PNG Two Pixels Should Have Matched RGBA    grid_fk4_offset_${key}.png    189,217,568,217
    PNG Two Pixels Should Not Have Matched RGBA    grid_fk4_offset_${key}.png    189,217,571,218
    PNG Two Pixels Should Have Matched RGBA    grid_fk4_offset_${key}.png    189,217,550,343

    PNG Two Pixels Should Have Matched RGBA    grid_ecl_offset_${key}.png    189,217,568,217
    PNG Two Pixels Should Not Have Matched RGBA    grid_ecl_offset_${key}.png    189,217,571,219
    PNG Two Pixels Should Have Matched RGBA    grid_ecl_offset_${key}.png    189,217,523,329

    PNG Two Pixels Should Have Matched RGBA    grid_icrs_offset_${key}.png    189,217,568,217
    PNG Two Pixels Should Not Have Matched RGBA    grid_icrs_offset_${key}.png    189,217,571,218
    PNG Two Pixels Should Have Matched RGBA    grid_icrs_offset_${key}.png    189,217,551,343

    PNG Two Pixels Should Have Matched RGBA    grid_wcs_offset_${key}.png    190,217,569,217
    PNG Two Pixels Should Not Have Matched RGBA    grid_wcs_offset_${key}.png    190,217,572,217
    PNG Two Pixels Should Have Matched RGBA    grid_wcs_offset_${key}.png    190,217,536,343

    PNG Two Pixels Should Have Matched RGBA    grid_img_offset_${key}.png    190,216,569,217
    PNG Two Pixels Should Not Have Matched RGBA    grid_img_offset_${key}.png    190,216,571,215
    PNG Two Pixels Should Have Matched RGBA    grid_img_offset_${key}.png    190,216,667,314

    PNG Two Pixels Should Have Matched RGBA    grid_wcs_2_${key}.png    190,217,569,217
    PNG Two Pixels Should Not Have Matched RGBA    grid_wcs_2_${key}.png    190,217,572,217
    PNG Two Pixels Should Have Matched RGBA    grid_wcs_2_${key}.png    190,217,573,300

    Remove Files    grid_wcs_${key}.png    grid_fk5_${key}.png    grid_fk4_${key}.png    grid_ecl_${key}.png    grid_gal_${key}.png    grid_icrs_${key}.png    grid_wcs_2_${key}.png    grid_img_${key}.png
    Remove Files    grid_wcs_offset_${key}.png    grid_fk5_offset_${key}.png    grid_fk4_offset_${key}.png    grid_ecl_offset_${key}.png    grid_gal_offset_${key}.png    grid_icrs_offset_${key}.png    grid_img_offset_${key}.png
    
    # test workspace snapshot
    Mouse Over    ${VIEWER_10_CANVAS}
    Test Workspace Snapshot
    
    [Teardown]    Kill carta_backend And Close Browser


AST Rendering XY Labels
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    pixel_shader_test.fits
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Set Selenium Speed    0
    OCR Test    check_${key}.png    296 447 461 467 "Right ascension (ICRS)"
    OCR Test    check_${key}.png    2 148 21 279 "Declination (ICRS)" --rotation 90
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Polar Offset Coordinate Grid Rendering 
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    gaussian_equal_distance.fits
    Click Element    data:testid:grid-button
    # make grid line thicker
    Click Element    data:testid:image-view-header-settings-button
    Click Element    //*[normalize-space(text())='Grids']
    Input Text    id:numericInput-14    3    clear=True
    Click Element    //*[normalize-space(text())='Grids']
    Click Element    data:testid:image-view-floating-settings-0-header-close-button
    Click Element    data:testid:overlay-coordinate-button
    Click Element    //*[contains(text(), "Offset")]
    Click Element    //*[contains(text(), "Pole")]
    # change FOV and the origin of the offset grid
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Clear Input Field    id:numericInput-30
    Input Text    id:numericInput-30    14:40:00    clear=True
    Clear Input Field    id:numericInput-31
    Input Text    id:numericInput-31    -30:00:00    clear=True
    Clear Input Field    id:numericInput-32
    Input Text    id:numericInput-32    30deg    clear=True
    Clear Input Field    id:numericInput-34
    Input Text    id:numericInput-34    14:40:00    clear=True    
    Clear Input Field    id:numericInput-35
    Input Text    id:numericInput-35    -30:00:00    clear=True   
    Click Element    id:numericInput-30
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON} 
    # change to tab10 colormap
    Change Raster Colormap    tab10

    # take screenshot and perform pixel checks
    Mouse Out    ${VIEWER_DIV}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    grid_polar_offset_wcs_${key}.png

    Click Element    data:testid:overlay-coordinate-button
    Click Element    //*[contains(text(), "FK5")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_polar_offset_fk5_${key}.png

    Click Element    data:testid:overlay-coordinate-button
    Click Element    //*[contains(text(), "FK4")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_polar_offset_fk4_${key}.png

    Click Element    data:testid:overlay-coordinate-button
    Click Element    //*[contains(text(), "GAL")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_polar_offset_gal_${key}.png

    Click Element    data:testid:overlay-coordinate-button
    Click Element    //*[contains(text(), "ECL")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_polar_offset_ecl_${key}.png

    Click Element    data:testid:overlay-coordinate-button
    Click Element    //*[contains(text(), "ICRS")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_polar_offset_icrs_${key}.png

    Click Element    data:testid:overlay-coordinate-button
    Click Element    //*[contains(text(), "IMG")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_polar_offset_img_${key}.png

    Click Element    data:testid:overlay-coordinate-button
    Click Element    //*[contains(text(), "Offset")]
    Click Element    //*[contains(text(), "WCS")]
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    grid_polar_offset_disabled_${key}.png

    # verify screenshots
    Set Selenium Speed    0
    PNG Pixel XY Should Match RGBA    grid_polar_offset_wcs_${key}.png    380,217,33,93,176,255
    PNG Pixel XY Should Match RGBA    grid_polar_offset_wcs_${key}.png    394,113,33,93,176,255
    PNG Pixel XY Should Match RGBA    grid_polar_offset_wcs_${key}.png    346,133,33,93,176,255
    PNG Pixel XY Should Match RGBA    grid_polar_offset_wcs_${key}.png    308,176,33,93,176,255
    PNG Pixel XY Should Match RGBA    grid_polar_offset_wcs_${key}.png    289,230,33,93,176,255
    PNG Pixel XY Should Match RGBA    grid_polar_offset_wcs_${key}.png    296,281,33,93,176,255
    PNG Pixel XY Should Match RGBA    grid_polar_offset_wcs_${key}.png    325,316,33,93,176,255
    PNG Pixel XY Should Match RGBA    grid_polar_offset_wcs_${key}.png    370,324,33,93,176,255
    PNG Pixel XY Should Match RGBA    grid_polar_offset_wcs_${key}.png    417,304,33,93,176,255
    PNG Pixel XY Should Match RGBA    grid_polar_offset_wcs_${key}.png    456,261,33,93,176,255
    PNG Pixel XY Should Match RGBA    grid_polar_offset_wcs_${key}.png    474,207,33,93,176,255
    PNG Pixel XY Should Match RGBA    grid_polar_offset_wcs_${key}.png    467,156,33,93,176,255
    PNG Pixel XY Should Match RGBA    grid_polar_offset_wcs_${key}.png    438,122,33,93,176,255
    OCR Test    grid_polar_offset_wcs_${key}.png    300 445 465 468 "Offset colatitude (deg)"
    OCR Test    grid_polar_offset_wcs_${key}.png    1 142 24 300 "Offset longitude (deg)" --rotation 90

    PNG Images Should Be Identical    grid_polar_offset_wcs_${key}.png    grid_polar_offset_fk5_${key}.png
    PNG Images Should Be Different    grid_polar_offset_wcs_${key}.png    grid_polar_offset_fk4_${key}.png
    PNG Images Should Be Different    grid_polar_offset_wcs_${key}.png    grid_polar_offset_gal_${key}.png
    PNG Images Should Be Different    grid_polar_offset_wcs_${key}.png    grid_polar_offset_ecl_${key}.png
    PNG Images Should Be Identical    grid_polar_offset_wcs_${key}.png    grid_polar_offset_icrs_${key}.png
    PNG Images Should Be Different    grid_polar_offset_wcs_${key}.png    grid_polar_offset_img_${key}.png
    OCR Test    grid_polar_offset_img_${key}.png    290 448 466 468 "X offset coordinate (pixel)"
    OCR Test    grid_polar_offset_img_${key}.png    1 128 24 306 "Y offset coordinate (pixel)" --rotation 90
    PNG Images Should Be Different    grid_polar_offset_wcs_${key}.png    grid_polar_offset_disabled_${key}.png

    # check source positions
    PNG Pixel XY Should Match RGBA    grid_polar_offset_disabled_${key}.png    378,214,23,190,207,255 
    PNG Pixel XY Should Match RGBA    grid_polar_offset_disabled_${key}.png    438,122,23,190,207,255    

    Remove Files    grid_polar_offset_wcs_${key}.png    grid_polar_offset_fk5_${key}.png    grid_polar_offset_fk4_${key}.png    grid_polar_offset_gal_${key}.png    grid_polar_offset_ecl_${key}.png    grid_polar_offset_icrs_${key}.png    grid_polar_offset_img_${key}.png    grid_polar_offset_disabled_${key}.png
    
    # test workspace snapshot
    Test Workspace Snapshot
    
    [Teardown]    Kill carta_backend And Close Browser

Region Styling
    [Documentation]    Check the color, the line width and the dashes of a rectangle region with 40 x 40 image pixels.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    dice_one.fits
    Create Region On Image    ${RECTANGLE_REGION_SHORTCUT_BUTTON}    X Coordinate=50    Y Coordinate=50    Width=40    Height=40
    Deselect Region
    ${path}=    Get Rectangle Path    50    50    40    40
    ${path}=    Place On Dice Image    ${path}
    ${image}=    Capture Viewer
    Color Should Follow Paths    ${image}    ${REGION_COLOR}    ${{[$path]}}
    Color Should Cross Line At    ${image}    row 200    ${REGION_COLOR}    ${{[295.7, 463.3]}}    50    710    width=2
    Remove Files    ${image}
    # solid line with a custom color and width
    Open Region Styling    ${VIEWER_DIV}
    Select Color    ${REGION_DIALOG}//label[normalize-space()="Color"]/following-sibling::div//button    FF0000
    Fill Input    ${REGION_DIALOG}//input[@placeholder="Line width"]    6
    Close Region Dialog
    Deselect Region
    ${image}=    Capture Viewer
    Color Should Follow Paths    ${image}    255,0,0    ${{[$path]}}    tolerance=5
    Color Should Cross Line At    ${image}    row 200    255,0,0    ${{[295.7, 463.3]}}    50    710    width=6
    Color Should Cross Line At    ${image}    column 330    255,0,0    ${{[132.7, 300.3]}}    30    420    width=6
    Remove Files    ${image}
    # the dashes start in the top left corner. A dash and a gap have the same length
    Open Region Styling    ${VIEWER_DIV}
    Fill Input    ${REGION_DIALOG}//input[@placeholder="Dash length"]    10
    Close Region Dialog
    Deselect Region
    ${image}=    Capture Viewer
    ${dashes}=    Evaluate    [295.7 + 5 + 20 * index for index in range(1, 8)]
    Color Should Cross Line At    ${image}    row 133    255,0,0    ${dashes}    307    450    width=10
    Remove Files    ${image}
    [Teardown]    Kill carta_backend And Close Browser

Region Visibility And Lock
    [Documentation]    A region is hidden in two steps with the key "h", and locked with the key "l". The color is blended with
    ...                the image, which is known from the screenshot in which the region is hidden.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    dice_one.fits
    Create Region On Image    ${RECTANGLE_REGION_SHORTCUT_BUTTON}    X Coordinate=50    Y Coordinate=50    Width=40    Height=40
    Open Region Styling    ${VIEWER_DIV}
    Fill Input    ${REGION_DIALOG}//input[@placeholder="Line width"]    6
    Close Region Dialog
    ${visible}=    Capture Viewer
    Press Keys    None    h
    ${semi_transparent}=    Capture Viewer
    Press Keys    None    h
    ${hidden}=    Capture Viewer
    Press Keys    None    h
    ${visible_again}=    Capture Viewer
    # two points on each of the vertical edges
    ${edge}=    Evaluate    [(296, 180), (296, 250), (463, 180), (463, 250)]
    ${number}=    Get Number Of Pixels With Color    ${hidden}    ${REGION_COLOR}    60
    IF    $number is not None    Should Be Equal As Integers    ${number}    0
    Color Should Have Opacity    ${visible}    ${hidden}    ${edge}    ${REGION_COLOR}    1
    Color Should Have Opacity    ${semi_transparent}    ${hidden}    ${edge}    ${REGION_COLOR}    0.5
    Color Should Have Opacity    ${visible_again}    ${hidden}    ${edge}    ${REGION_COLOR}    1
    # the corners are covered by the anchors, which are white in the center, unless the region is locked
    ${corners}=    Evaluate    [(296, 133), (463, 133), (296, 300), (463, 300)]
    Color Should Have Opacity    ${visible}    ${hidden}    ${corners}    255,255,255    1
    Press Keys    None    l
    ${locked}=    Capture Viewer
    Color Should Have Opacity    ${locked}    ${hidden}    ${{$edge + $corners}}    ${REGION_COLOR}    0.7
    Press Keys    None    l
    ${unlocked}=    Capture Viewer
    Color Should Have Opacity    ${unlocked}    ${hidden}    ${corners}    255,255,255    1
    Color Should Have Opacity    ${unlocked}    ${hidden}    ${edge}    ${REGION_COLOR}    1
    # show and unlock all regions. Hidden regions cannot be unlocked
    Press Keys    None    l
    Press Keys    None    h    h
    ${hidden_and_locked}=    Capture Viewer
    Images Should Show The Same    ${hidden_and_locked}    ${hidden}
    Press Keys    None    SHIFT+h
    ${all_visible}=    Capture Viewer
    Color Should Have Opacity    ${all_visible}    ${hidden}    ${edge}    ${REGION_COLOR}    0.7
    Press Keys    None    SHIFT+l
    ${all_unlocked}=    Capture Viewer
    Color Should Have Opacity    ${all_unlocked}    ${hidden}    ${edge}    ${REGION_COLOR}    1
    Remove Files    ${visible}    ${semi_transparent}    ${hidden}    ${visible_again}    ${locked}    ${unlocked}    ${hidden_and_locked}    ${all_visible}    ${all_unlocked}
    [Teardown]    Kill carta_backend And Close Browser

Region Shapes And Anchors
    [Documentation]    Compare the drawn regions with their geometry, and check the colors of the anchors.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    dice_one.fits
    # rotated ellipse. The major axis points up if the position angle is 0
    Create Region On Image    ${ELLIPSE_REGION_SHORTCUT_BUTTON}    X Coordinate=50    Y Coordinate=50    Semi-major=30    Semi-minor=15    P.A.=30
    Deselect Region
    ${path}=    Get Ellipse Path    50    50    15    30    30
    ${path}=    Place On Dice Image    ${path}
    Region Should Follow Path    ${path}    ${REGION_COLOR}
    Delete Region    ${VIEWER_DIV}
    # rotated rectangle
    Create Region On Image    ${RECTANGLE_REGION_SHORTCUT_BUTTON}    X Coordinate=50    Y Coordinate=50    Width=50    Height=20    P.A.=30
    Deselect Region
    ${path}=    Get Rectangle Path    50    50    50    20    30
    ${path}=    Place On Dice Image    ${path}
    Region Should Follow Path    ${path}    ${REGION_COLOR}
    Delete Region    ${VIEWER_DIV}
    # line. The drag starts at its center
    Click Element    ${LINE_REGION_SHORTCUT_BUTTON}
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element($element).click_and_hold().move_by_offset(60, 40).move_by_offset(60, 40).release()
    Deselect Region
    ${path}=    Get Path Around Viewer Center    ${{[(-120, -80), (120, 80)]}}
    Region Should Follow Path    ${path}    ${REGION_COLOR}
    Delete Region    ${VIEWER_DIV}
    # polygon. A selected point is blue
    Click Element    ${POLYGON_REGION_SHORTCUT_BUTTON}
    Draw Polygon    ${{[(-80, -80), (80, -80), (120, 80), (-80, 80)]}}
    ${image}=    Capture Viewer
    Anchor Should Have Color    ${image}    -80    -80    255,255,255
    Anchor Should Have Color    ${image}    120    80    255,255,255
    Remove Files    ${image}
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, 120, 80).click()
    ${image}=    Capture Viewer
    Anchor Should Have Color    ${image}    -80    -80    255,255,255
    Anchor Should Have Color    ${image}    120    80    0,124,187
    Remove Files    ${image}
    # the first key press deselects the point, and the second one deselects the region
    Deselect Region
    Deselect Region
    ${path}=    Get Path Around Viewer Center    ${{[(-80, -80), (80, -80), (120, 80), (-80, 80), (-80, -80)]}}
    Region Should Follow Path    ${path}    ${REGION_COLOR}
    Click Element At Coordinates    ${VIEWER_DIV}    0    0
    Press Keys    None    DELETE
    # a polygon which crosses itself is pink
    Click Element    ${POLYGON_REGION_SHORTCUT_BUTTON}
    Draw Polygon    ${{[(-80, -80), (80, 80), (80, -80), (-80, 80)]}}
    Deselect Region
    ${path}=    Get Path Around Viewer Center    ${{[(-80, -80), (80, 80), (80, -80), (-80, 80), (-80, -80)]}}
    Region Should Follow Path    ${path}    245,73,139
    ${image}=    Capture Viewer
    ${number}=    Get Number Of Pixels With Color    ${image}    ${REGION_COLOR}    40
    IF    $number is not None    Should Be Equal As Integers    ${number}    0
    Remove Files    ${image}
    [Teardown]    Kill carta_backend And Close Browser

Anchors Of Two Selected Regions
    [Documentation]    If two regions are selected, only the anchors of the active region are white.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    dice_one.fits
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, -120, 80).click_and_hold().move_by_offset(20, 20).move_by_offset(20, 20).release()
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, 120, 80).click_and_hold().move_by_offset(20, 20).move_by_offset(20, 20).release()
    ${image}=    Capture Viewer
    Anchor Should Have Color    ${image}    160    120    255,255,255
    Anchor Should Have Color    ${image}    -160    120    ${REGION_COLOR}
    Remove Files    ${image}
    Click Element    //*[contains(text(), "Region List")]
    Click Element    //*[contains(text(), "Region 1")]
    Click Element    //*[contains(text(), "Region 2")]    modifier=SHIFT
    ${image}=    Capture Viewer
    Anchor Should Have Color    ${image}    160    120    255,255,255
    Anchor Should Have Color    ${image}    -160    120    181,181,181
    Remove Files    ${image}
    [Teardown]    Kill carta_backend And Close Browser

Point Annotation Styling
    [Documentation]    Compare the shapes of a point annotation with ideal shapes. The outline has a width of 2 pixels.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    dice_one.fits
    # the point is below the source in the image
    Create Annotation    point
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, 100, 100).click()
    Double Click Element At Offset    ${VIEWER_DIV}    100    100
    Click Element    data:testid:region-dialog-styling-tab-title
    Fill Input    ${REGION_DIALOG}//input[@placeholder="Point size"]    40
    Close Region Dialog
    ${square}=    Evaluate    [(-20, -20), (20, -20), (20, 20), (-20, 20), (-20, -20)]
    ${diamond}=    Evaluate    [(0, -20), (20, 0), (0, 20), (-20, 0), (0, -20)]
    ${circle}=    Get Ellipse Path    0    0    20    20
    # filled shapes have a different width in the row that is 10 pixels above the center
    Filled Point Should Have Width    42
    Select Point Shape    @data-icon="full-circle"
    Filled Point Should Have Width    36.7
    Select Point Shape    *[@d="M 8 14 L 14 8 L 8 2 L 2 8 Z"] and not(contains(@style, "fill: none"))
    Filled Point Should Have Width    22.8
    Select Point Shape    @data-icon="square"
    Lined Point Should Follow Paths    ${square}
    Select Point Shape    @data-icon="circle"
    Lined Point Should Follow Paths    ${circle}
    Select Point Shape    *[@d="M 8 14 L 14 8 L 8 2 L 2 8 Z"] and contains(@style, "fill: none")
    Lined Point Should Follow Paths    ${diamond}
    Select Point Shape    @data-icon="plus"
    Lined Point Should Follow Paths    ${{[(-20, 0), (20, 0)]}}    ${{[(0, -20), (0, 20)]}}
    Select Point Shape    @data-icon="cross"
    Lined Point Should Follow Paths    ${{[(-20, -20), (20, 20)]}}    ${{[(20, -20), (-20, 20)]}}
    [Teardown]    Kill carta_backend And Close Browser

Text Annotation Styling
    [Documentation]    The alignment moves the text to the edges of the box of the annotation, which is 300 x 150 pixels. The font
    ...                size changes the size of the text.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    dice_one.fits
    Create Annotation    text
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element($element).click_and_hold().move_by_offset(100, 50).move_by_offset(50, 25).release()
    Double Click Element    ${VIEWER_DIV}
    Fill Input    ${REGION_DIALOG}//textarea    HHHH
    Close Region Dialog
    ${small}=    Set Text Style And Get Bounds    Font size=20
    ${large}=    Set Text Style And Get Bounds    Font size=40
    IF    '${PIXEL_TESTING}' == 'True'
        ${width}=    Evaluate    $large[2] - $large[0]
        ${height}=    Evaluate    $large[3] - $large[1]
        # the height of a capital letter is about 0.72 of the font size
        Should Be True    abs(${height} - 0.72 * 40) <= 2    msg=The height of the text is ${height}
        Should Be True    abs(${width} - 2 * ($small[2] - $small[0])) <= 3    msg=The widths are ${small} and ${large}
        Should Be True    abs(($large[0] + $large[2]) / 2 - ${VIEWER_CENTER_X}) <= 2    msg=The text is not in the center: ${large}
    END
    # The text moves to an edge of the box, so it moves by half of the free space. The free height is measured with the font size
    FOR    ${alignment}    ${dx}    ${dy}    IN
    ...    Upper left    -1    -1
    ...    Lower right    1    1
    ...    Top    0    -1
    ...    Right    1    0
        ${bounds}=    Set Text Style And Get Bounds    Text alignment=${alignment}
        IF    '${PIXEL_TESTING}' == 'True'
            ${expected}=    Evaluate    [$large[0] + ${dx} * (300 - ${width}) / 2, $large[1] + ${dy} * (150 - 40) / 2]
            Should Be True    all(abs(a - b) <= 4 for a, b in zip($bounds, $expected))    msg=${alignment}: the top left corner should be ${expected}, but the bounds are ${bounds}
        END
    END
    [Teardown]    Kill carta_backend And Close Browser

Compass Annotation
    [Documentation]    Compare the arrows with the directions to the north and to the east. In m16_f0770w.fits the north is on the
    ...                right side. The expected angles are from the WCS of the image and astropy.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    m16_f0770w.fits
    Create Annotation    compass
    Click Element    ${VIEWER_DIV}
    Double Click Element At Offset    ${VIEWER_DIV}    50    6
    Click Element    data:testid:region-dialog-styling-tab-title
    # draw lines without arrowheads
    Fill Input    ${REGION_DIALOG}//input[@placeholder="Length"]    0
    Fill Input    ${REGION_DIALOG}//input[@placeholder="Width"]    0
    Close Region Dialog
    Deselect Region
    ${image}=    Capture Viewer
    ${path}=    Evaluate    [(100 * math.cos(math.radians(angle)), -100 * math.sin(math.radians(angle))) for angle in (${M16_NORTH}, ${M16_EAST})]    modules=math
    ${path}=    Get Path Around Viewer Center    ${{[$path[0], (0, 0), $path[1]]}}
    # the region does not include the labels
    Color Should Follow Paths    ${image}    ${ANNOTATION_COLOR}    ${{[$path]}}    region=370,134,480,260    tolerance=2.5
    Remove Files    ${image}
    # without a WCS, the north is up and the east is on the left side
    Load Grey Image Again    minimal_header.fits
    Create Annotation    compass
    Click Element    ${VIEWER_DIV}
    Deselect Region
    Compass Arrowheads Should Be    north=True    east=True
    Select Compass Arrowheads    North
    Compass Arrowheads Should Be    north=True    east=False
    Select Compass Arrowheads    East
    Compass Arrowheads Should Be    north=False    east=True
    [Teardown]    Kill carta_backend And Close Browser

Ruler Annotation
    [Documentation]    The ruler shows the distance, and the distances along the two axes. The expected values are the offset of the
    ...                mouse divided by the zoom, and multiplied by the pixel size of 0.03 arcsec.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    dice_one.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:toolbar-distance-measuring-button
    Draw Ruler
    # move the labels away from the lines
    Set Ruler Style    Number of decimals=3    Font size=20    Text X offset=50    Text Y offset=-10    X label Y offset=30    Y label X offset=-45
    ${image}=    Capture Viewer
    OCR Test    ${image}    ${RULER_LABEL} '1.571"'
    OCR Test    ${image}    ${RULER_X_LABEL} '1.433"'
    OCR Test    ${image}    ${RULER_Y_LABEL} '0.645"'
    Ruler Lines Should Be Visible    ${image}    auxiliary=True
    Remove Files    ${image}
    Toggle Ruler Setting    Show auxiliary labels
    ${image}=    Capture Viewer
    OCR Test    ${image}    ${RULER_LABEL} '1.571"'
    OCR Test    ${image}    ${RULER_X_LABEL} ""
    OCR Test    ${image}    ${RULER_Y_LABEL} ""
    Ruler Lines Should Be Visible    ${image}    auxiliary=True
    Remove Files    ${image}
    Toggle Ruler Setting    Show auxiliary lines
    ${image}=    Capture Viewer
    Ruler Lines Should Be Visible    ${image}    auxiliary=False
    Remove Files    ${image}
    # without a WCS, the distance is in pixels. The clip values make the image white
    Load Grey Image Again    minimal_header.fits
    Fill Input    ${RENDER_CONFIG_CLIP_MAX_CUBE}    1000
    Create Annotation    ruler
    Draw Ruler
    Set Ruler Style    Number of decimals=2    Font size=20    Text X offset=50    Text Y offset=-10    X label Y offset=30    Y label X offset=-45
    ${image}=    Capture Viewer
    OCR Test    ${image}    ${RULER_LABEL} "5.18pix"
    OCR Test    ${image}    ${RULER_X_LABEL} "4.73pix"
    OCR Test    ${image}    ${RULER_Y_LABEL} "2.13pix"
    Remove Files    ${image}
    [Teardown]    Kill carta_backend And Close Browser

Drawing A Region On An Annotation Does Not Move It
    [Documentation]    When a region is drawn, the drag can start on an existing annotation, which must stay where it is.
    ...                The test fails for some types, because they still react to the mouse while a region is drawn.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    [Template]    Draw Region On Annotation
    # type and where the drag starts
    rectangle    0    -30
    point    0    0
    compass    0    -50
    ruler    50    30
    [Teardown]    Kill carta_backend And Close Browser

Colorbar Position And Ticks
    [Documentation]    The values from 0 to 9 are drawn along the colorbar, which is as long as the image view.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Pixel Shader Test Image
    ${image}=    Capture Viewer
    # the right colorbar is drawn from the row 428 to the row 5
    FOR    ${index}    ${color}    IN ENUMERATE    @{TAB10}
        Color Should Cross Line At    ${image}    column 725    ${color}    ${{[428 - 42.3 * (${index} + 0.5)]}}    7    427    width=42.3    width_tolerance=3    color_tolerance=5
    END
    Color Should Cross Line At    ${image}    column 733    ${OVERLAY_COLOR}    ${{[428 - 423 * value / 9 for value in (2, 4, 6, 8)]}}    8    425    color_tolerance=20
    # the number 4 is rotated by default, so it is wider than high
    ${bounds}=    Get Bounds Of Color    ${image}    ${OVERLAY_COLOR}    738,225,757,255    90
    IF    $bounds    Should Be True    ${bounds}[2] - ${bounds}[0] > ${bounds}[3] - ${bounds}[1]
    Remove Files    ${image}
    Select Colorbar Setting    Numbers rotation    0
    ${image}=    Capture Viewer
    ${bounds}=    Get Bounds Of Color    ${image}    ${OVERLAY_COLOR}    745,225,757,255    90
    IF    $bounds    Should Be True    ${bounds}[2] - ${bounds}[0] < ${bounds}[3] - ${bounds}[1]
    Remove Files    ${image}
    Select Colorbar Setting    Numbers rotation    -90
    # the horizontal colorbars are drawn from the column 43 to the column 754
    FOR    ${position}    ${row}    ${tick_row}    IN    Bottom    428    436    Top    33    26
        Select Colorbar Setting    Position    ${position}
        ${image}=    Capture Viewer
        FOR    ${index}    ${color}    IN ENUMERATE    @{TAB10}
            Color Should Cross Line At    ${image}    row ${row}    ${color}    ${{[43 + 71.1 * (${index} + 0.5)]}}    45    752    width=71.1    position_tolerance=2.5    width_tolerance=3    color_tolerance=5
        END
        Color Should Cross Line At    ${image}    row ${tick_row}    ${OVERLAY_COLOR}    ${{[43 + 711 * value / 9 for value in range(1, 9)]}}    46    750    color_tolerance=20
        Remove Files    ${image}
    END
    Select Colorbar Setting    Position    Right
    # hide the parts of the colorbar. Its border is at the columns 721 and 736
    Toggle Setting And Close    Colorbar    Ticks
    ${image}=    Capture Viewer
    Color Should Cross Line At    ${image}    column 733    ${OVERLAY_COLOR}    ${{[]}}    8    425    color_tolerance=20
    Color Should Cross Line At    ${image}    row 200    ${OVERLAY_COLOR}    ${{[721, 736]}}    719    738    color_tolerance=20
    Remove Files    ${image}
    Toggle Setting And Close    Colorbar    Border
    ${image}=    Capture Viewer
    Color Should Cross Line At    ${image}    row 200    ${OVERLAY_COLOR}    ${{[]}}    719    738    color_tolerance=20
    Remove Files    ${image}
    Toggle Setting And Close    Colorbar    Numbers
    ${image}=    Capture Viewer
    # the colorbar moves to the right, because there is more space for the image
    Color Should Cross Line At    ${image}    column 745    ${TAB10}[1]    ${{[428 - 42.3 * 1.5]}}    7    427    width=42.3    width_tolerance=3    color_tolerance=5
    Color Should Cross Line At    ${image}    row 200    ${OVERLAY_COLOR}    ${{[]}}    736    758    color_tolerance=20
    Remove Files    ${image}
    [Teardown]    Kill carta_backend And Close Browser

Colorbar Hover
    [Documentation]    If the mouse is on the colorbar, the value is shown, and the pixels with lower values are grey.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Pixel Shader Test Image
    Hover Colorbar
    Wait Until Page Contains Element    css:.colorbar-info
    ${text}=    Get Text    css:.colorbar-info
    Should Match Regexp    ${text}    ^Colorscale: 3\\.4\\d{4}e\\+0 Jy/pixel$
    ${greys}=    Evaluate    [','.join(3 * [str(round(255 * value / 9))]) for value in range(4)]
    Column Colors Should Be    ${{$greys + $TAB10[4:]}}
    # the colors are restored if the mouse is not on the colorbar
    Mouse Over    data:testid:image-view-header-title
    Page Should Not Contain Element    css:.colorbar-info
    Column Colors Should Be    ${TAB10}
    Toggle Setting And Close    Colorbar    Interactive
    Hover Colorbar
    Page Should Not Contain Element    css:.colorbar-info
    Column Colors Should Be    ${TAB10}
    [Teardown]    Kill carta_backend And Close Browser

Beam Shape
    [Documentation]    Compare the beam with the size and the position angle in the header. The beam is in the bottom left corner,
    ...                with a distance of 10 pixels to the border.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # the major and the minor axis are in image pixels
    Load Grey Image    dice_one.fits
    Mouse Over    ${VIEWER_DIV}
    Repeat Keyword    2    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    ${paths}=    Get Beam Paths    major=5.0160    minor=3.6155    angle=11.515    zoom=${{4 * 423 / 101}}
    Beam Should Follow Paths    ${paths}    region=52,330,130,420
    Load Grey Image Again    HL_Tau.POLI.fits
    Mouse Over    ${VIEWER_DIV}
    Repeat Keyword    2    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    ${paths}=    Get Beam Paths    major=16.6815    minor=11.9457    angle=-53.414    zoom=${{4 * 423 / 512}}
    Beam Should Follow Paths    ${paths}
    # move the beam to the right and up
    Open Viewer Settings    Beam
    Fill Input    ${SETTINGS_PANEL}\[contains(@id, "Beam")]//input[@placeholder="Position (X)"]    100
    Fill Input    ${SETTINGS_PANEL}\[contains(@id, "Beam")]//input[@placeholder="Position (Y)"]    60
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    ${paths}=    Evaluate    [[(x + 100, y - 60) for x, y in path] for path in $paths]
    Beam Should Follow Paths    ${paths}
    # the solid beam is filled, except for the white axes
    Open Viewer Settings    Beam
    Select From List By Label    ${SETTINGS_PANEL}\[contains(@id, "Beam")]//label[normalize-space()="Type"]/following-sibling::div//select    Solid
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    ${image}=    Capture Viewer
    ${bounds}=    Evaluate    [f(point[axis] for point in $paths[0]) for f in (min, max) for axis in (0, 1)]
    Color Should Have Bounds    ${image}    ${BEAM_COLOR}    ${bounds}    region=${BEAM_AREA}    tolerance=2    color_tolerance=20
    ${inside}=    Evaluate    [((point[0] + $paths[1][0][0]) / 2, (point[1] + $paths[1][0][1]) / 2) for point in $paths[0][45::90]]
    Color Should Have Opacity    ${image}    ${image}    ${inside}    ${BEAM_COLOR}    1
    Remove Files    ${image}
    Toggle Setting And Close    Beam    Visible
    ${image}=    Capture Viewer
    Color Should Have Opacity    ${image}    ${image}    ${inside}    255,255,255    1    tolerance=25
    Remove Files    ${image}
    [Teardown]    Kill carta_backend And Close Browser

Absolute Positions Of Grid Lines
    [Documentation]    The expected positions are computed with astropy from the WCS of the image.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    dice_one.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:grid-button
    ${image}=    Capture Viewer
    # each 0.05 seconds in RA and 0.5 arcsec in Dec. The rows and columns are not in the bright source
    FOR    ${row}    IN    60    120    300
        Color Should Cross Line At    ${image}    row ${row}    ${OVERLAY_COLOR}    ${{[115.0, 214.6, 314.2, 413.8, 513.4, 613.0]}}    60    700    color_tolerance=115
    END
    FOR    ${column}    IN    80    200    600
        Color Should Cross Line At    ${image}    column ${column}    ${OVERLAY_COLOR}    ${{[77.9, 147.7, 217.5, 287.3, 357.1]}}    30    410    color_tolerance=115
    END
    Remove Files    ${image}
    # each 0.0002 degrees in Galactic longitude and latitude
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:overlay-coordinate-button
    Click Element    //*[contains(@class,"menu-item")]//*[normalize-space(text())="GAL"]
    ${image}=    Capture Viewer
    Color Should Cross Line At    ${image}    row 60    ${OVERLAY_COLOR}    ${{[85.1, 113.3, 227.8, 294.6, 342.4, 457.0, 504.2, 571.5, 686.1]}}    60    700    position_tolerance=3.5    color_tolerance=115
    Color Should Cross Line At    ${image}    row 300    ${OVERLAY_COLOR}    ${{[96.6, 105.0, 211.2, 314.5, 325.7, 440.3, 524.1, 554.9, 669.4]}}    60    700    position_tolerance=3.5    color_tolerance=115
    Remove Files    ${image}
    # custom gap of 5 pixels in X and 2 pixels in Y. The zoom is 42.3, and the center of the pixel 0 is at 189.2,406.9
    Load Grey Image Again    minimal_header.fits
    # the grid stays enabled when another image is loaded
    Open Viewer Settings    Grids
    Toggle Setting    Grids    Custom gap
    Fill Input    (${SETTINGS_PANEL}\[contains(@id, "Grids")]//input[@placeholder="Gap"])[1]    5
    Fill Input    (${SETTINGS_PANEL}\[contains(@id, "Grids")]//input[@placeholder="Gap"])[2]    2
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    ${image}=    Capture Viewer
    Color Should Cross Line At    ${image}    row 60    ${OVERLAY_COLOR}    ${{[189.2, 400.7, 612.2]}}    60    700    color_tolerance=20
    Color Should Cross Line At    ${image}    column 100    ${OVERLAY_COLOR}    ${{[68.5, 153.1, 237.7, 322.3, 406.9]}}    30    420    color_tolerance=20
    Remove Files    ${image}
    [Teardown]    Kill carta_backend And Close Browser

Labels Axes And Title
    [Documentation]    The image becomes larger if there is no space needed for the labels and the numbers.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    dice_one.fits
    ${image}=    Capture Viewer
    Image Frame Should Be    ${image}    left=43    bottom=428
    Remove Files    ${image}
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:toggle-labels-button
    ${image}=    Capture Viewer
    Image Frame Should Be    ${image}    left=6    bottom=455
    # the frame is close to the border, and there is no text below it
    Color Should Cross Line At    ${image}    row 462    ${OVERLAY_COLOR}    ${{[]}}    0    716    color_tolerance=90
    Remove Files    ${image}
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:toggle-labels-button
    # interior labelling: the numbers are inside the image, and only the labels are outside
    Open Viewer Settings    Global
    Select From List By Label    ${SETTINGS_PANEL}//label[normalize-space()="Labelling"]/following-sibling::div//select    Interior
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    ${image}=    Capture Viewer
    Image Frame Should Be    ${image}    left=26    bottom=445
    OCR Test    ${image}    280 368 330 390 "54.40"
    OCR Test    ${image}    280 448 480 470 "Right ascension (ICRS)"
    Color Should Cross Line At    ${image}    row 100    ${OVERLAY_COLOR}    ${{[]}}    30    710
    Remove Files    ${image}
    Toggle Setting And Close    Axes    Visible
    ${image}=    Capture Viewer
    Color Should Cross Line At    ${image}    row 100    ${OVERLAY_COLOR}    ${{[604]}}    30    710
    Color Should Cross Line At    ${image}    column 240    ${OVERLAY_COLOR}    ${{[366]}}    30    369
    Remove Files    ${image}
    # the default title is the file name
    Toggle Setting And Close    Title    Visible
    ${image}=    Capture Viewer
    Color Should Cross Line At    ${image}    column 100    ${OVERLAY_COLOR}    ${{[33]}}    25    60
    OCR Test    ${image}    300 0 460 30 "dice_ one.fits"    # workaround due to OCR accuracy issue
    Remove Files    ${image}
    [Teardown]    Kill carta_backend And Close Browser

Axes Without WCS And Of PV Image
    [Documentation]    Check the labels, and the positions of the major ticks, which are computed from the header.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    minimal_header.fits
    ${image}=    Capture Viewer
    OCR Test    ${image}    300 445 460 470 "X coordinate (pixel)"
    OCR Test    ${image}    3 100 24 330 "coordinate (pixel)" --rotation 90    # the OCR does not find the letter Y
    Remove Files    ${image}
    Load Grey Image Again    carta_pv.fits
    ${image}=    Capture Viewer
    OCR Test    ${image}    300 445 460 470 "OFFSET (arcsec)"
    OCR Test    ${image}    3 77 25 360 "[LSRK] Radio velocity (km/s)" --rotation 90
    Remove Files    ${image}
    [Teardown]    Kill carta_backend And Close Browser

Dark Theme
    [Documentation]    The overlay and the beam have other colors in the dark theme. The theme is a preference.
    [Setup]    Run Keywords    Use Private Preferences    AND    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    dice_one.fits
    Select Theme    Dark
    Overlay Should Have Colors    ${OVERLAY_COLOR_DARK}    beam=${BEAM_COLOR_DARK}    background=${BACKGROUND_COLOR_DARK}
    Select Theme    Light
    Overlay Should Have Colors    ${OVERLAY_COLOR}    beam=${BEAM_COLOR}    background=${BACKGROUND_COLOR}
    [Teardown]    Run Keywords    Kill carta_backend And Close Browser    AND    Remove Private Preferences

Frozen Cursor Marker
    [Documentation]    The key "f" freezes the cursor. The marker is drawn at its position in all matched images.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    dice_one.fits
    Append Image    dice_one.fits
    Change Raster Colormap    greys
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Click Element    //*[contains(text(), "Spatial only")]
    Perform Mouse Actions    ${VIEWER_10_CANVAS}    .move_to_element_with_offset($element, 60, 80)
    Press Keys    None    f
    ${info}=    Get Text    css:#image-panel-1-0 [data-testid="viewer-cursor-info-bar"]
    Perform Mouse Actions    ${VIEWER_10_CANVAS}    .move_to_element_with_offset($element, -60, -80)
    Element Text Should Be    css:#image-panel-1-0 [data-testid="viewer-cursor-info-bar"]    ${info}
    ${image}=    Capture Viewer
    # the marker has a size of 26 pixels and a black border. The panels have a distance of 379 pixels
    ${x}    ${y}=    Get Position In Viewer    ${VIEWER_10_CANVAS}    60    80
    ${bounds}=    Evaluate    [${x} - 13, ${y} - 13, ${x} + 13, ${y} + 13]
    Color Should Have Bounds    ${image}    0,0,0    ${bounds}    region=430,260,710,420    tolerance=2    color_tolerance=30
    ${bounds}=    Evaluate    [${x} - 392, ${y} - 13, ${x} - 366, ${y} + 13]
    Color Should Have Bounds    ${image}    0,0,0    ${bounds}    region=60,260,330,420    tolerance=2    color_tolerance=30
    Remove Files    ${image}
    Press Keys    None    f
    ${image}=    Capture Viewer
    Color Should Cross Line At    ${image}    row ${{round(${y}) - 8}}    0,0,0    ${{[]}}    430    710
    Color Should Cross Line At    ${image}    row ${{round(${y}) - 8}}    0,0,0    ${{[]}}    60    330
    Remove Files    ${image}
    [Teardown]    Kill carta_backend And Close Browser

Image View Export
    [Documentation]    The exported image must show the same as the screen, but it has no cursor information.
    [Setup]    Run Keywords    Use Private Download Folder    AND    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    dice_one.fits
    Create Region On Image    ${RECTANGLE_REGION_SHORTCUT_BUTTON}    X Coordinate=50    Y Coordinate=50    Width=40    Height=40
    Deselect Region
    ${screen}=    Capture Viewer
    FOR    ${scale}    ${resolution}    IN    1    Normal (100%)    2    High (200%)    4    Highest (400%)
        ${file}=    Export Image View    ${resolution}
        ${width}    ${height}=    Get Image Size    ${file}
        # the size of the image view is 757.5 x 470.25 pixels
        Should Be Equal As Integers    ${width}    ${{int(757.5 * ${scale})}}
        Should Be Equal As Integers    ${height}    ${{int(470.25 * ${scale})}}
        # the background is opaque and white
        Pixel Should Have RGBA    ${file}    2    2    255,255,255,255
        # The row of the cursor information is excluded. If the image is reduced to the size of the screen, thin lines can be
        # between two pixels
        Images Should Show The Same    ${file}    ${screen}    region=0,30,755,468    tolerance=${{40 if ${scale} == 1 else 130}}    maximum=${{0 if ${scale} == 1 else 20}}
        Remove Files    ${file}
    END
    Remove Files    ${screen}
    [Teardown]    Run Keywords    Kill carta_backend And Close Browser    AND    Remove Private Download Folder

Image View Export With Transparent Background
    [Documentation]    The background of the exported image is transparent, but the raster image and the overlay are opaque.
    [Setup]    Run Keywords    Use Private Preferences    AND    Enable Transparent Image Background    AND    Use Private Download Folder
    ...    AND    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    dice_one.fits
    ${file}=    Export Image View    Normal (100%)
    # the background is transparent outside of the image, but the image is not
    Pixel Should Have RGBA    ${file}    2    2    0,0,0,0
    Pixel Should Have RGBA    ${file}    100    300    0,0,0,0
    Pixel Should Have RGBA    ${file}    379    216    0,0,0,255    tolerance=5
    Pixel Should Have RGBA    ${file}    42    250    33,93,176,255    tolerance=5
    [Teardown]    Run Keywords    Kill carta_backend And Close Browser    AND    Remove Private Preferences    AND    Remove Private Download Folder

Workspace With Annotation And Overlay Styles
    [Documentation]    The styles must be the same after a workspace is restored. The workspace is saved in the private folder.
    [Setup]    Run Keywords    Use Private Preferences    AND    Setup carta_backend And Open Browser To CARTA
    Load Grey Image    dice_one.fits
    Create Annotation    compass
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, -100, 80).click()
    Create Annotation    ruler
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, 20, 50).click_and_hold().move_by_offset(60, 30).move_by_offset(60, 30).release()
    Double Click Element At Offset    ${VIEWER_DIV}    80    80
    Click Element    data:testid:region-dialog-styling-tab-title
    Select Color    ${REGION_DIALOG}//label[normalize-space()="Color"]/following-sibling::div//button    FF0000
    Fill Input    ${REGION_DIALOG}//input[@placeholder="Line width"]    4
    Fill Input    ${REGION_DIALOG}//input[@placeholder="Number of decimals"]    2
    Close Region Dialog
    Deselect Region
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, 0, -100).click_and_hold().move_by_offset(40, 20).move_by_offset(40, 20).release()
    Press Keys    None    h
    Press Keys    None    l
    Deselect Region
    Open Viewer Settings    Colorbar
    Select From List By Label    ${SETTINGS_PANEL}//label[normalize-space()="Position"]/following-sibling::div//select    Top
    Click Element    //*[@role="tab" and normalize-space()="Beam"]
    Select From List By Label    ${SETTINGS_PANEL}\[contains(@id, "Beam")]//label[normalize-space()="Type"]/following-sibling::div//select    Solid
    Click Element    //*[@role="tab" and normalize-space()="Global"]
    Select From List By Label    ${SETTINGS_PANEL}//label[normalize-space()="Labelling"]/following-sibling::div//select    Interior
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    # wait until the size of the image is hidden
    ${image}=    Capture Viewer
    Remove Files    ${image}
    Test Workspace Snapshot
    [Teardown]    Run Keywords    Kill carta_backend And Close Browser    AND    Remove Private Preferences


*** Keywords ***
Load Grey Image
    [Documentation]    The regions, annotations and overlays are easy to find on a grey image.
    [Arguments]    ${name}
    Load Initial Image    ${name}
    Change Raster Colormap    greys

Load Pixel Shader Test Image
    Load Initial Image    pixel_shader_test.fits
    Change Raster Colormap    tab10

Capture Viewer
    [Documentation]    Take a screenshot of the image viewer without the mouse on it, and return the file name. If the size of the
    ...                image has changed, CARTA shows the new size for a short time.
    Mouse Over    data:testid:image-view-header-title
    Sleep    1    reason=wait until the size is hidden
    ${key}=    Generate Random String    8
    ${image}=    Set Variable    check_${key}.png
    Capture Element Screenshot    ${VIEWER_DIV}    ${image}
    RETURN    ${image}

Fill Input
    [Arguments]    ${input}    ${value}
    Scroll Element Into View    ${input}
    Clear Input Field    ${input}
    Press Keys    None    ${value}    TAB

Select Color
    [Documentation]    Set a color as a hexadecimal number in the color picker which the button opens.
    [Arguments]    ${button}    ${color}
    Click Element    ${button}
    ${input}=    Set Variable    (//*[contains(@class, "color-picker-popup")]//input)[1]
    Wait Until Element Is Visible    ${input}
    Click Element    ${input}
    ${element}=    Get WebElement    ${input}
    Execute Javascript    arguments[0].select();    ARGUMENTS    ${element}
    Press Keys    None    ${color}    TAB
    Press Keys    None    ESCAPE
    Wait Until Page Does Not Contain Element    //*[contains(@class, "color-picker-popup")]

Open Viewer Settings
    [Arguments]    ${tab}
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Click Element    //*[@role="tab" and normalize-space()="${tab}"]

Toggle Setting
    [Documentation]    Click a switch in a tab of the image view settings.
    [Arguments]    ${tab}    ${label}
    ${switch}=    Set Variable    ${SETTINGS_PANEL}\[contains(@id, "${tab}")]//label[normalize-space()="${label}"]/following-sibling::div//label
    Scroll Element Into View    ${switch}
    Click Element    ${switch}

Select Theme
    [Arguments]    ${theme}
    Click Element    //*[normalize-space(text())='View']
    Mouse Over    //*[normalize-space(text())='Theme']
    Click Element    //*[normalize-space(text())='${theme}']

Create Annotation
    [Documentation]    Select the type of the new annotation. It must then be drawn with the mouse.
    [Arguments]    ${type}
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-${type}

Create Region On Image
    [Arguments]    ${button}    @{properties}
    Click Element    ${button}
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    Set Region Properties In Image Coordinate    @{properties}

Open Region Styling
    [Arguments]    ${locator}
    Double Click Element    ${locator}
    Click Element    data:testid:region-dialog-styling-tab-title

Close Region Dialog
    Click Element    data:testid:region-dialog-header-close-button

Deselect Region
    Press Keys    None    ESCAPE

Delete Region
    [Arguments]    ${locator}
    Click Element    ${locator}
    Press Keys    None    DELETE

Draw Polygon
    [Documentation]    Draw a polygon with the points, which are offsets from the center of the viewer.
    [Arguments]    ${points}
    FOR    ${x}    ${y}    IN    @{{[value for point in $points[:-1] for value in point]}}
        Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, ${x}, ${y}).click()
    END
    Double Click Element At Offset    ${VIEWER_DIV}    ${points}[-1][0]    ${points}[-1][1]

Place On Dice Image
    [Documentation]    Convert a path from the pixels of dice_one.fits to the pixels of the screenshot.
    [Arguments]    ${path}
    ${path}=    Evaluate    [(${DICE_CENTER_X} + (x - 50) * ${DICE_ZOOM}, ${DICE_CENTER_Y} - (y - 50) * ${DICE_ZOOM}) for x, y in $path]
    RETURN    ${path}

Get Path Around Viewer Center
    [Documentation]    Convert a path from offsets of the mouse to the pixels of the screenshot.
    [Arguments]    ${path}    ${x}=0    ${y}=0
    ${path}=    Evaluate    [(${VIEWER_CENTER_X} + ${x} + dx, ${VIEWER_CENTER_Y} + ${y} + dy) for dx, dy in $path]
    RETURN    ${path}

Region Should Follow Path
    [Arguments]    ${path}    ${color}
    ${image}=    Capture Viewer
    Color Should Follow Paths    ${image}    ${color}    ${{[$path]}}    tolerance=2.5
    Remove Files    ${image}

Anchor Should Have Color
    [Documentation]    Check the anchor at the offset from the center of the viewer.
    [Arguments]    ${image}    ${x}    ${y}    ${color}
    ${colors}=    Create List    ${color}
    Pixels In Row Should Have Colors    ${image}    ${{${VIEWER_CENTER_Y} + ${y}}}    ${{[${VIEWER_CENTER_X} + ${x}]}}    ${colors}    tolerance=2

Select Point Shape
    [Documentation]    Select a shape in the dialog. The items have no text, so the condition must match the icon.
    [Arguments]    ${icon}
    Double Click Element At Offset    ${VIEWER_DIV}    100    100
    Click Element    data:testid:region-dialog-styling-tab-title
    Click Element    ${REGION_DIALOG}//label[normalize-space()="Shape"]/following-sibling::div//button
    Click Element    //*[contains(@class, "catalog-select")]//li[.//*[${icon}]]
    Wait Until Page Does Not Contain Element    //*[contains(@class, "catalog-select")]
    Close Region Dialog

Filled Point Should Have Width
    [Arguments]    ${width}
    Deselect Region
    ${image}=    Capture Viewer
    ${x}=    Evaluate    ${VIEWER_CENTER_X} + 100
    ${y}=    Evaluate    ${VIEWER_CENTER_Y} + 100
    Color Should Cross Line At    ${image}    row ${{${y} - 10}}    ${ANNOTATION_COLOR}    ${{[${x}]}}    ${{${x} - 60}}    ${{${x} + 60}}    width=${width}
    Color Should Cross Line At    ${image}    column ${x}    ${ANNOTATION_COLOR}    ${{[${y}]}}    ${{${y} - 60}}    ${{${y} + 60}}    width=42    width_tolerance=3
    Remove Files    ${image}

Lined Point Should Follow Paths
    [Arguments]    @{paths}
    Deselect Region
    ${image}=    Capture Viewer
    ${paths}=    Evaluate    [[(${VIEWER_CENTER_X} + 100 + x, ${VIEWER_CENTER_Y} + 100 + y) for x, y in path] for path in $paths]
    Color Should Follow Paths    ${image}    ${ANNOTATION_COLOR}    ${paths}    tolerance=2.5
    Remove Files    ${image}

Load Grey Image Again
    [Documentation]    Replace the loaded image.
    [Arguments]    ${name}
    Load Image    ${name}
    Change Raster Colormap    greys

Set Text Style And Get Bounds
    [Documentation]    Change a setting of the text annotation in the center of the viewer, and return the bounds of the text.
    [Arguments]    ${setting}
    ${label}    ${value}=    Split String    ${setting}    =
    Open Region Styling    ${VIEWER_DIV}
    IF    '${label}' == 'Font size'
        Fill Input    ${REGION_DIALOG}//input[@placeholder="Font size"]    ${value}
    ELSE
        Select From List By Label    ${REGION_DIALOG}//label[normalize-space()="${label}"]/following-sibling::div//select    ${value}
    END
    Close Region Dialog
    Deselect Region
    ${image}=    Capture Viewer
    ${bounds}=    Get Bounds Of Color    ${image}    ${ANNOTATION_COLOR}
    Remove Files    ${image}
    RETURN    ${bounds}

Select Compass Arrowheads
    [Documentation]    The dialog is opened with a click on the arrow to the north.
    [Arguments]    ${selection}
    Double Click Element At Offset    ${VIEWER_DIV}    0    -50
    Click Element    data:testid:region-dialog-styling-tab-title
    Select From List By Label    ${REGION_DIALOG}//label[normalize-space()="Show arrowhead"]/following-sibling::div//select    ${selection}
    Close Region Dialog
    Deselect Region

Compass Arrowheads Should Be
    [Documentation]    The compass is in the center of the viewer. The arrows are 100 pixels long. The arrowheads are 10 pixels
    ...                long and wide, so they are 7 pixels wide at a distance of 7 pixels from the tip. The
    ...                border of the arrowhead adds the line width of 2 pixels.
    [Arguments]    ${north}    ${east}
    ${image}=    Capture Viewer
    ${x}    ${y}=    Set Variable    ${VIEWER_CENTER_X}    ${VIEWER_CENTER_Y}
    Color Should Cross Line At    ${image}    row ${{${y} - 93}}    ${ANNOTATION_COLOR}    ${{[${x}]}}    ${{${x} - 30}}    ${{${x} + 30}}    width=${{9 if ${north} else 2}}    color_tolerance=90
    Color Should Cross Line At    ${image}    column ${{${x} - 93}}    ${ANNOTATION_COLOR}    ${{[${y}]}}    ${{${y} - 30}}    ${{${y} + 30}}    width=${{9 if ${east} else 2}}    color_tolerance=90
    Remove Files    ${image}

Draw Ruler
    [Documentation]    Draw a ruler from the offset (-150, 30) to the offset (50, 120) from the center of the viewer.
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, -150, 30).click_and_hold().move_by_offset(100, 45).move_by_offset(100, 45).release()

Open Ruler Styling
    Double Click Element At Offset    ${VIEWER_DIV}    -100    52
    Click Element    data:testid:region-dialog-styling-tab-title

Set Ruler Style
    [Arguments]    @{settings}
    Open Ruler Styling
    FOR    ${setting}    IN    @{settings}
        ${label}    ${value}=    Split String    ${setting}    =
        Fill Input    ${REGION_DIALOG}//input[@placeholder="${label}"]    ${value}
    END
    Close Region Dialog
    Deselect Region

Toggle Ruler Setting
    [Arguments]    ${label}
    Open Ruler Styling
    ${switch}=    Set Variable    ${REGION_DIALOG}//label[normalize-space()="${label}"]/following-sibling::div//label
    Scroll Element Into View    ${switch}
    Click Element    ${switch}
    Close Region Dialog
    Deselect Region

Draw Region On Annotation
    [Documentation]    Create an annotation in the center of the viewer, and draw a region. The drag starts at the offset.
    [Arguments]    ${type}    ${x}    ${y}
    Go To    ${LOGIN URL}
    Wait Until Page Contains    No file selected.
    Load Grey Image    dice_one.fits
    Create Annotation    ${type}
    IF    '${type}' in ('rectangle', 'ruler')
        Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element($element).click_and_hold().move_by_offset(50, 30).move_by_offset(50, 30).release()
    ELSE
        Click Element    ${VIEWER_DIV}
    END
    Deselect Region
    ${before}=    Capture Viewer
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, ${x}, ${y}).click_and_hold().move_by_offset(50, 20).move_by_offset(50, 20).release()
    Deselect Region
    ${after}=    Capture Viewer
    ${bounds}=    Get Bounds Of Color    ${before}    ${ANNOTATION_COLOR}
    IF    $bounds    Color Should Have Bounds    ${after}    ${ANNOTATION_COLOR}    ${bounds}    tolerance=1
    # the region has its center where the drag started
    ${path}=    Get Path Around Viewer Center    ${{[(-100, -40), (100, -40), (100, 40), (-100, 40), (-100, -40)]}}    ${x}    ${y}
    Color Should Follow Paths    ${after}    ${REGION_COLOR}    ${{[$path]}}    tolerance=6
    Remove Files    ${before}    ${after}

Select Colorbar Setting
    [Arguments]    ${label}    ${value}
    Open Viewer Settings    Colorbar
    ${select}=    Set Variable    ${SETTINGS_PANEL}\[contains(@id, "Colorbar")]//label[normalize-space()="${label}"]/following-sibling::div//select
    Scroll Element Into View    ${select}
    Select From List By Label    ${select}    ${value}
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}

Hover Colorbar
    [Documentation]    Move the mouse to the value 3.4 in the colorbar. The value is shown after half a second.
    Mouse Over    css:.colorbar-stage
    Sleep    1    reason=wait until the colorbar reacts to the mouse
    Perform Mouse Actions    css:.colorbar-stage    .move_to_element_with_offset($element, -10, 30).move_by_offset(0, 1)

Column Colors Should Be
    [Documentation]    Check the colors of the columns in pixel_shader_test.fits. The mouse is not moved.
    [Arguments]    ${colors}
    Sleep    0.5    reason=wait for the rendering
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Pixels In Row Should Have Colors    check_${key}.png    ${COLUMN_Y}    ${COLUMN_X}    ${colors}    tolerance=1
    Remove Files    check_${key}.png

Get Beam Paths
    [Documentation]    Return the ellipse and its axes for the beam in the bottom left corner of the viewer. The frame of the image
    ...                has its left side at 43, and its bottom side at 428.
    [Arguments]    ${major}    ${minor}    ${angle}    ${zoom}
    ${ellipse}=    Get Ellipse Path    0    0    ${{${minor} * ${zoom} / 2}}    ${{${major} * ${zoom} / 2}}    ${angle}
    ${x}=    Evaluate    43 + 10 + max(point[0] for point in $ellipse)
    ${y}=    Evaluate    428 - 10 - max(point[1] for point in $ellipse)
    ${ellipse}=    Evaluate    [(${x} + dx, ${y} - dy) for dx, dy in $ellipse]
    ${paths}=    Evaluate    [$ellipse] + [[(${x}, ${y}), $ellipse[index]] for index in (0, 90, 180, 270)]
    RETURN    ${paths}

Beam Should Follow Paths
    [Arguments]    ${paths}    ${region}=${BEAM_AREA}
    ${image}=    Capture Viewer
    Color Should Follow Paths    ${image}    ${BEAM_COLOR}    ${paths}    region=${region}    tolerance=2    color_tolerance=75
    Remove Files    ${image}

Overlay Should Have Colors
    [Arguments]    ${overlay}    ${beam}    ${background}
    ${image}=    Capture Viewer
    # frame of the image and of the colorbar
    ${colors}=    Create List    ${overlay}    ${overlay}    ${overlay}    ${overlay}    ${background}    ${background}
    Pixels In Row Should Have Colors    ${image}    250    ${{[43, 716, 721, 736, 100, 650]}}    ${colors}
    Get Bounds Of Color    ${image}    ${overlay}    300,460,460,470    40
    Get Bounds Of Color    ${image}    ${beam}    50,390,80,420    10
    Remove Files    ${image}

Get Position In Viewer
    [Documentation]    Return the position in the screenshot of the viewer for an offset from the center of an element.
    [Arguments]    ${locator}    ${x_offset}    ${y_offset}
    ${element}=    Get WebElement    ${locator}
    ${viewer}=    Get WebElement    ${VIEWER_DIV}
    ${x}=    Evaluate    $element.rect['x'] - $viewer.rect['x'] + $element.rect['width'] / 2 + ${x_offset}
    ${y}=    Evaluate    $element.rect['y'] - $viewer.rect['y'] + $element.rect['height'] / 2 + ${y_offset}
    RETURN    ${x}    ${y}

Enable Transparent Image Background
    [Documentation]    Must be called after "Use Private Preferences".
    Create File    ${PRIVATE_HOME}/.carta/config/preferences.json    {"version": 2, "telemetryConsentShown": true, "telemetryMode": "none", "transparentImageBackground": true}

Export Image View
    [Documentation]    Export the image view, and return the name of the file.
    [Arguments]    ${resolution}
    Empty Directory    ${DOWNLOAD_FOLDER}
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:export-image-view-button
    Click Element    //*[normalize-space(text())='${resolution}']
    ${files}=    Wait Until Keyword Succeeds    20s    0.5s    Number Of Downloads Should Be    1    *.png
    RETURN    ${DOWNLOAD_FOLDER}/${files}[0]

Ruler Lines Should Be Visible
    [Documentation]    Check two positions at which the ruler from "Draw Ruler" has no labels. The auxiliary lines are at the top and
    ...                on the right side of the ruler.
    [Arguments]    ${image}    ${auxiliary}
    ${rows}=    Evaluate    [265, 278.5] if ${auxiliary} else [278.5]
    ${columns}=    Evaluate    [405.8, 428] if ${auxiliary} else [405.8]
    Color Should Cross Line At    ${image}    column 258    ${ANNOTATION_COLOR}    ${rows}    240    300    color_tolerance=90
    Color Should Cross Line At    ${image}    row 345    ${ANNOTATION_COLOR}    ${columns}    360    440    position_tolerance=2    color_tolerance=90

Toggle Setting And Close
    [Arguments]    ${tab}    ${label}
    Open Viewer Settings    ${tab}
    Toggle Setting    ${tab}    ${label}
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}

Image Frame Should Be
    [Documentation]    Check the left side and the bottom side of the frame around the image. The other sides are at 716 and 5. The row
    ...                and the column are where the frame has no ticks and the image has no numbers.
    [Arguments]    ${image}    ${left}    ${bottom}
    Color Should Cross Line At    ${image}    row 100    ${OVERLAY_COLOR}    ${{[${left}, 716]}}    ${{${left} - 6}}    719
    Color Should Cross Line At    ${image}    column 200    ${OVERLAY_COLOR}    ${{[${bottom}]}}    ${{${bottom} - 40}}    ${{${bottom} + 5}}
