*** Settings ***
Documentation     Check the features in the popout image viewer
...               The tests from "Zoom And Size Of Popout Viewer" on compare the positions and the values with the ones that are calculated
...               from the size of the viewer and the image file.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/PixelLibrary.py
Suite Setup       Use Private Download Folder
Suite Teardown    Remove Private Download Folder


*** Variables ***
${IMAGE}    HD163296_CO_2_1_subimage.fits
${IMAGE_WIDTH}    324
${IMAGE_HEIGHT}    273
@{IMAGE_CENTER}    ${161.5}    ${136}
${OTHER_IMAGE}    HD163296_13CO_2-1_subimage.fits
${LAYOUT_DIALOG}    //*[contains(@class, "layout-dialog")]
# drag the image by 40 screen pixels to the right and 20 down. It moves from the place where the first step starts dragging
${PAN}    .move_to_element_with_offset($element, -20, 0).click_and_hold().move_by_offset(5, 0).move_by_offset(20, 10).move_by_offset(20, 10).release()



*** Test Cases ***
Popout And Restore Image Viewer
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image   S255_CH3CN_subcube.fits
    Change Raster Colormap    tab10
    # popout image viewer
    Click Element    data:testid:image-view-header-popout-button
    Switch Window    NEW
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    Set Window Size    800    800
    ELSE
    Set Window Size    800    768
    END
    Sleep    1
    Click Element    data:testid:zoom-to-fit-button
    Mouse Out    data:testid:image-view-content
    Sleep    1
    ${key}=    Generate Random String    8
    Capture Page Screenshot    popout_image_viewer_${key}.png
    Switch Window    MAIN
    Capture Page Screenshot    main_browser_${key}.png
    Switch Window    NEW
    # need to use JS to close the popout window so that the viewer can be restored to the main window
    Execute JavaScript	window.close()
    Switch Window    MAIN
    Sleep    1
    Click Element    data:testid:zoom-to-fit-button
    Mouse Out    data:testid:image-view-content
    Sleep    1
    Capture Page Screenshot    main_browser_restored_${key}.png
    # verify screenshots
    PNG Pixel XY Should Match RGBA    popout_image_viewer_${key}.png    488,370,23,190,207,255
    PNG Pixel XY Should Match RGBA    main_browser_${key}.png    729,399,19,124,189,255
    PNG Pixel XY Should Match RGBA    main_browser_restored_${key}.png    446,313,23,190,207,255
    PNG Images Should Be Different    main_browser_${key}.png    main_browser_restored_${key}.png
    
    Remove Files    popout_image_viewer_${key}.png    main_browser_${key}.png    main_browser_restored_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Popout Image Viewer - layout
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # enable popout image viewer
    Click Element    data:testid:image-view-header-popout-button
    Switch Window    NEW
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    Set Window Size    800    800
    ELSE
    Set Window Size    800    768
    END
    Sleep    1
    Switch Window    MAIN
    Load Initial Image   S255_CH3CN_subcube.fits
    Change Raster Colormap    tab10
    Append Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.fits
    Change Raster Colormap    tab10    
    # apply zoom to fit
    Switch Window    NEW
    Mouse Over    id:image-panel-0-0
    Click Element    data:testid:zoom-to-1x-fit-button
    Mouse Over    id:image-panel-1-0
    Click Element    data:testid:zoom-to-fit-button
    Mouse Out    id:image-panel-1-0
    Sleep    1
    
    ${key}=    Generate Random String    8
    Capture Page Screenshot    popout_image_viewer_layout_multipanel_view_${key}.png
    # switch to single panel view
    Click Element    data:testid:image-view-header-multipanel-view-switch
    Sleep    1
    Click Element    data:testid:zoom-to-fit-button
    Mouse Out    data:testid:image-view-content
    Sleep    1
    Capture Page Screenshot    popout_image_viewer_layout_single_panel_view_${key}.png
    # enable channel map view
    Click Element    data:testid:image-view-header-channel-map-button
    Switch Window    MAIN
    # enable channel map view widget
    Click Element    id:ChannelMapControlButton
    Input Text    //*[@id="numericInput-4"]    3    clear=True
    Input Text    //*[@id="numericInput-5"]    3    clear=True
    Sleep    1
    Switch Window    NEW
    Click Element    data:testid:zoom-to-fit-button
    Mouse Out    data:testid:image-view-content
    Sleep    1
    Capture Page Screenshot    popout_image_viewer_layout_channel_map_view_${key}.png
    # switch back to multi-panel view
    Click Element    data:testid:image-view-header-multipanel-view-switch
    Click Element    data:testid:image-view-header-multipanel-view-switch
    Sleep    2
    Capture Page Screenshot    popout_image_viewer_layout_multipanel_view_2_${key}.png
    # zoom and pan in the popout viewer
    Click Element    id:image-panel-0-0
    Click Element    data:testid:zoom-in-button
    Drag And Drop By Offset    id:image-panel-1-0    100    100
    Mouse Out    id:image-panel-1-0
    Sleep    1
    Capture Page Screenshot    popout_image_viewer_layout_multipanel_view_2_zoom_pan_${key}.png

    # verify screenshots
    PNG Two Pixels Should Have Matched RGBA    popout_image_viewer_layout_multipanel_view_${key}.png    246,353,608,334
    PNG Pixel XY Should Match RGBA    popout_image_viewer_layout_single_panel_view_${key}.png    487,371,23,190,207,255
    PNG Two Pixels Should Have Matched RGBA    popout_image_viewer_layout_channel_map_view_${key}.png    190,140,668,543
    PNG Images Should Be Different    popout_image_viewer_layout_multipanel_view_${key}.png    popout_image_viewer_layout_multipanel_view_2_${key}.png
    PNG Images Should Be Different    popout_image_viewer_layout_multipanel_view_2_${key}.png    popout_image_viewer_layout_multipanel_view_2_zoom_pan_${key}.png

    Remove Files    popout_image_viewer_layout_multipanel_view_${key}.png    popout_image_viewer_layout_single_panel_view_${key}.png    popout_image_viewer_layout_channel_map_view_${key}.png    popout_image_viewer_layout_multipanel_view_2_${key}.png    popout_image_viewer_layout_multipanel_view_2_zoom_pan_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Popout Image Viewer - rendering modes
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # enable popout image viewer
    Click Element    data:testid:image-view-header-popout-button
    Switch Window    NEW
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    Set Window Size    800    800
    ELSE
    Set Window Size    800    768
    END
    Sleep    1
    Switch Window    MAIN
    # raster rendering mode
    Load Initial Image   dice_one.fits
    Change Raster Colormap    tab10
    # contour rendering mode
    Click Element    data:testid:contour-dialog-button
    Input Text    css:[data-testid="contour-config-level-input-form"] input    0.6
    Click Element    //*[contains(text(), "Styling")]
    Input Text    data:testid:contour-thickness-input    5
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    # vector rendering mode
    Click Element    data:testid:vector-dialog-button
    Click Element    ${VECTOR_FIELD_RENDERING_STYLING_TAB}
    Input Text    ${VECTOR_FIELD_RENDERING_LINE_THICKNESS_INPUT}    5
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    # catalog rendering
    Click Element    data:testid:online-data-query-dialog-button
    # reset mirror site list to default order
    Click Element    data:testid:catalog-query-mirror-select-button
    Click Element    data:testid:catalog-query-reset-mirrors-button
    Mouse Out    data:testid:catalog-query-reset-mirrors-button
    # use harvard mirror
    Click Element    data:testid:catalog-query-use-mirror-url-1-button
    Click Element    data:testid:catalog-query-mirror-select-button
    Click Element    //a[contains(., "Query")]
    Wait Until Page Does Not Contain    Online Data Query    timeout=30 
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    Click Element    data:testid:catalog-size-button
    Click Element    data:testid:catalog-settings-shape-dropdown
    Click Element    data:testid:catalog-settings-shape-circle-filled

    # switch to the popout viewer and capture screenshots
    Switch Window    NEW
    Click Element    data:testid:zoom-to-fit-button
    Mouse Out    data:testid:image-view-content
    Sleep    1
    ${key}=    Generate Random String    8
    Capture Page Screenshot    check_${key}.png
    # raster
    PNG Pixel XY Should Match RGBA    check_${key}.png    410,334,23,190,207,255
    # contour
    PNG Pixel XY Should Match RGBA    check_${key}.png    464,330,35,133,81,255
    # vector
    PNG Pixel XY Should Match RGBA    check_${key}.png    397,335,35,133,81,255
    # catalog
    PNG Pixel XY Should Match RGBA    check_${key}.png    47,617,0,163,150,255

    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Popout Image Viewer - multicolor blending
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # enable popout image viewer
    Click Element    data:testid:image-view-header-popout-button
    Load Initial Image    disk_0.fits
    Change Raster Colormap    Red
    Append Image    disk_1.fits
    Change Raster Colormap    Green
    Append Image    disk_2.fits
    Change Raster Colormap    Blue
    Click Element    data:testid:image-list-0-matching-xy
    # enable multi-color blending
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Multi-Color Blending")]
    # switch to the popout viewer and capture screenshots
    Switch Window    NEW
    Sleep    1
    ${key}=    Generate Random String    8
    Capture Page Screenshot    check_${key}.png

    # change color theme
    Switch Window    MAIN
    Click Element    //*[normalize-space(text())='Apply color set']
    Click Element    //*[normalize-space(text())='CMY']
    Switch Window    NEW
    Sleep    1
    Capture Page Screenshot    check2_${key}.png
    
    PNG Pixel XY Should Match RGBA    check_${key}.png    575,255,255,0,0,255
    PNG Images Should Be Different    check_${key}.png    check2_${key}.png

    Remove Files    check_${key}.png    check2_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Popout Image Viewer - animator
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # enable popout image viewer
    Click Element    data:testid:image-view-header-popout-button
    Load Initial Image    M17_SWex.fits
    Switch Window    NEW
    Sleep    1
    ${key}=    Generate Random String    8
    Capture Page Screenshot    initial_${key}.png
    Switch Window    MAIN
    Click Element    //*[contains(text(), "Animator")]
    Repeat Keyword    3    Click Element    ${ANIMATOR_SPINBOX_DOWN}
    Set Selenium Speed    0
    Wait Until CPU Usage Is Below    threshold=80    timeout=30    check_interval=1
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Wait Until Element Contains    ${ANIMATOR_SLIDER_HANDLE}    5    timeout=10
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Set Selenium Speed    ${DELAY}
    Switch Window    NEW
    Sleep    1
    Capture Page Screenshot    final_${key}.png
    PNG Images Should Be Different    initial_${key}.png    final_${key}.png
    # the popout viewer shows the channel of the animator
    Switch Window    MAIN
    ${channel}=    Get Text    ${ANIMATOR_SLIDER_HANDLE}
    Switch Window    NEW
    Cursor Values Should Be    a[${channel}]    a=M17_SWex.fits

    Remove Files    initial_${key}.png    final_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Popout Image Viewer - region analytics
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # enable popout image viewer
    Click Element    data:testid:image-view-header-popout-button
    Load Initial Image    S255_CH3CN_subcube.fits
    # create a region using the region button in the main window
    Click Element    data:testid:rectangle-region-shortcut-button
    Switch Window    NEW
    Drag And Drop By Offset    data:testid:image-view-content   100    100
    Switch Window    MAIN
    ${key}=    Generate Random String    8
    # check region spectral profile
    Click Element    id:SpectralProfilerButton
    Capture Element Screenshot    data:testid:spectral-profiler-0-plot    spectral_profile_before_${key}.png
    Click Element    data:testid:spectral-profiler-0-header-close-button
    # check region statistics
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    # just to check if the table is updated
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    e+1 Jy/beam
    Click Element    data:testid:stats-0-header-close-button
    # check region histogram
    Click Element    id:HistogramWidgetButton
    Capture Element Screenshot    data:testid:histogram-0-plot    histogram_before_${key}.png
    Click Element    data:testid:histogram-0-header-close-button

    # switch to the popout viewer and modify the region
    Switch Window    NEW
    Click Element    data:testid:image-view-content
    Drag And Drop By Offset    data:testid:image-view-content   150    150

    # switch back to the main window and check if the region analytics are updated
    Switch Window    MAIN

    # check region spectral profile
    Click Element    id:SpectralProfilerButton
    Capture Element Screenshot    data:testid:spectral-profiler-0-plot    spectral_profile_after_${key}.png
    Click Element    data:testid:spectral-profiler-0-header-close-button
    # check region statistics
    Click Element    id:StatisticsWidgetButton
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    e-1 Jy/beam
    Click Element    data:testid:stats-0-header-close-button
    # check region histogram
    Click Element    id:HistogramWidgetButton
    Capture Element Screenshot    data:testid:histogram-0-plot    histogram_after_${key}.png
    Click Element    data:testid:histogram-0-header-close-button

    # remove rectangel region
    Click Element    //*[contains(text(), "Region List")]
    Click Element    //*[contains(text(), "Region 1")]
    Press Keys    None    DELETE

    # spatial profiler
    Switch Window    NEW
    Mouse Over    data:testid:image-view-content
    Double Click Element    data:testid:toolbar-region-creating-button
    Click Element    //*[normalize-space(text())='Line']
    Drag And Drop By Offset    data:testid:image-view-content   100    100
    Switch Window    MAIN
    Capture Element Screenshot    data:testid:spatial-profiler-0-plot    spatial_profile_before_${key}.png
    Switch Window    NEW
    Click Element    data:testid:image-view-content
    Drag And Drop By Offset    data:testid:image-view-content   -100    100
    Switch Window    MAIN
    Capture Element Screenshot    data:testid:spatial-profiler-0-plot    spatial_profile_after_${key}.png

    # verify the screenshots
    PNG Images Should Be Different    spectral_profile_before_${key}.png    spectral_profile_after_${key}.png
    PNG Images Should Be Different    histogram_before_${key}.png    histogram_after_${key}.png
    PNG Images Should Be Different    spatial_profile_before_${key}.png    spatial_profile_after_${key}.png

    Remove Files    spectral_profile_before_${key}.png    spectral_profile_after_${key}.png    histogram_before_${key}.png    histogram_after_${key}.png    spatial_profile_before_${key}.png    spatial_profile_after_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Popout Image Viewer - interactive PV
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # enable popout image viewer
    Click Element    data:testid:image-view-header-popout-button
    Load Initial Image    S255_CH3CN_subcube.fits
    Click Element    data:testid:line-region-shortcut-button
    Switch Window    NEW
    Drag And Drop By Offset    data:testid:image-view-content   100    -100

    Switch Window    MAIN
    ${before}=    Get Fields Of First Region

    # enable interactive PV
    Click Element    id:PVGeneratorButton
    Click Element    ${PV_GENERATOR_PV_CUT_REGION_DROPDOWN}
    Click Element    //*[@data-testid="pv-generator-pv-cut-region-dropdown"]/option[contains(text(), "Region 1")]
    Click Element    //a[contains(., "Start preview")]
    Sleep    1
    # capture a screenshot of the interactive PV image
    ${key}=    Generate Random String    8
    Capture Element Screenshot    data:testid:pv-generator-0-pv-preview-0-content    before_${key}.png

    # update PV cut
    Switch Window    NEW
    ${width}    ${height}=    Get Element Size    ${STAGE}
    Drag And Drop By Offset    data:testid:image-view-content   50    50

    # switch back to the main window and check if the interactive PV is updated
    Switch Window    MAIN
    Sleep    1
    Click Element    data:testid:pv-generator-0-pv-preview-0-content
    Capture Element Screenshot    data:testid:pv-generator-0-pv-preview-0-content    after_${key}.png

    # verify the screenshots
    PNG Images Should Be Different    before_${key}.png    after_${key}.png
    # the preview is the active image
    Select First Image
    ${after}=    Get Fields Of First Region
    # the line follows the mouse. The image has 100 x 100 pixels
    FOR    ${name}    ${sign}    IN    X Coordinate    1    X Coordinate 2    1    Y Coordinate    -1    Y Coordinate 2    -1
        ${moved}=    Evaluate    float($after[$name]) - float($before[$name])
        Values Should Match    ${{[$moved]}}    ${{[${sign} * 50 * 100 / min($width, $height)]}}    0.05
    END
    
    Remove Files    before_${key}.png    after_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Popout Image Viewer - image fitting
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # enable popout image viewer
    Click Element    data:testid:image-view-header-popout-button
    Load Initial Image    dice_one.fits
    # capture a screenshot of the original image
    Switch Window    NEW
    Sleep    1
    ${key}=    Generate Random String    8
    Capture Page Screenshot    original_${key}.png


    # enable image fitting dialog and trigger fitting
    Switch Window    MAIN
    Click Element    data:testid:fitting-dialog-button
    Click Element    data:testid:image-fitting-fit-button
    Sleep    1
    Element Should Contain    data:testid:image-fitting-result-tab    Component #1:

    # switch to the popout viewer and capture a screenshot of the fitted image
    Switch Window    NEW
    Sleep    1
    Capture Page Screenshot    fitted_${key}.png

    # verify the screenshots
    PNG Images Should Be Different    original_${key}.png    fitted_${key}.png

    Remove Files    original_${key}.png    fitted_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Zoom And Size Of Popout Viewer
    [Documentation]    The zoom and the center of the image are calculated from the positions of the cursor.
    [Setup]    Setup Popout Test
    Load Initial Image    ${IMAGE}
    Open Cursor Info
    Pop Out Image Viewer
    Click Toolbar Button    zoom-to-fit-button
    ${zoom}=    Get Zoom To Fit
    View Should Be    ${zoom}    @{IMAGE_CENTER}
    Click Toolbar Button    zoom-to-1x-fit-button
    View Should Be    1    @{IMAGE_CENTER}
    Click Toolbar Button    zoom-in-button
    View Should Be    2    @{IMAGE_CENTER}
    Click Toolbar Button    zoom-out-button
    View Should Be    1    @{IMAGE_CENTER}
    # the mouse wheel keeps the position under the mouse
    ${before}=    Get Cursor Position In Popout    60    40
    Perform Mouse Actions    ${STAGE}    .scroll_from_origin(selenium.webdriver.common.actions.wheel_input.ScrollOrigin.from_element($element, 60, 40), 0, -240)
    Sleep    0.5
    ${after}=    Get Cursor Position In Popout    60    40
    Values Should Match    ${after}    ${before}    0.1
    ${zoom}    ${x}    ${y}=    Get View Of Popout
    Should Be True    ${zoom} > 1.1
    # a larger window shows more of the image with the same zoom
    ${width}    ${height}=    Get Element Size    ${STAGE}
    Set Window Size    1000    700
    Sleep    1
    ${new_width}    ${new_height}=    Get Element Size    ${STAGE}
    Should Be Equal As Integers    ${{${new_width} - ${width}}}    200
    Should Be True    ${new_height} < ${height}
    View Should Be    ${zoom}    ${x}    ${y}
    Click Toolbar Button    zoom-to-fit-button
    ${zoom}=    Get Zoom To Fit
    View Should Be    ${zoom}    @{IMAGE_CENTER}
    [Teardown]    Teardown Popout Test


Cursor In Popout Viewer
    [Setup]    Setup Popout Test
    Load Initial Image    ${IMAGE}
    Pop Out Image Viewer
    Click Toolbar Button    zoom-to-fit-button
    FOR    ${x}    ${y}    IN    30    20    -140    -90    201    77
        Cursor Information Should Be Correct    ${x}    ${y}
    END
    # the profiles in the main window are the ones of the cursor
    ${x}    ${y}=    Get Expected Position    201    77
    ${x}    ${y}=    Evaluate    round(${x}), round(${y})
    Switch Window    MAIN
    ${profiles}=    Export Spatial Profiles    widget=0
    ${profile}=    Get Exported Data    ${profiles}    ${IMAGE} X profile
    ${expected}=    Get Expected Values    ${IMAGE}    image[0, 0, ${y}, :]
    Values Should Match    ${{[value for position, value in $profile]}}    ${expected}    1e-6
    # the key "F" freezes the cursor
    Switch Window    NEW
    Hover Over Image    30    20
    ${frozen}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
    Press Keys    None    f
    Hover Over Image    -100    -100
    ${text}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
    Should Be Equal    ${text}    ${frozen}
    Press Keys    None    f
    Cursor Information Should Be Correct    -100    -100
    [Teardown]    Teardown Popout Test


Pan Image In Popout Viewer
    [Documentation]    The image is loaded after the viewer is popped out. See also "Drag After Popping Out Loaded Image".
    [Setup]    Setup Popout Test
    Pop Out Image Viewer
    Switch Window    MAIN
    Load Initial Image    ${IMAGE}
    Open Cursor Info
    Switch Window    NEW
    Click Toolbar Button    zoom-to-fit-button
    Image Should Follow Dragging
    # a click with the modifier key moves the position to the center
    ${x}    ${y}=    Get Cursor Position In Popout    50    40
    ${zoom}=    Get Zoom To Fit
    ${key}=    Get Modifier Key
    Perform Mouse Actions    ${STAGE}    .key_down('${key}').move_to_element_with_offset($element, 50, 40).click().key_up('${key}')
    Sleep    0.5
    View Should Be    ${zoom}    ${x}    ${y}
    [Teardown]    Teardown Popout Test


Create Regions In Popout Viewer
    [Documentation]    Create each type of region with the button in the popout viewer. The region list is in the main window.
    [Setup]    Setup Popout Test
    Load Initial Image    ${IMAGE}
    Pop Out Image Viewer
    Click Toolbar Button    zoom-to-fit-button
    ${drag}=    Set Variable    .move_to_element_with_offset($element, -100, -80).click_and_hold().move_by_offset(20, 20).move_by_offset(60, 40).release()
    ${clicks}=    Set Variable    .move_to_element_with_offset($element, -100, -80).click().pause(0.4).move_by_offset(80, 0).click().pause(0.4).move_by_offset(0, 60).click().pause(0.4).move_by_offset(-80, 0).double_click()
    # the actions, and the points of the region as offsets from the center of the image. Dragging starts at the
    # center of a region. The dialog has the ends and the center of a line, and the center
    # and two corners of a rectangle
    FOR    ${type}    ${actions}    ${points}    IN
    ...    Point    .move_to_element_with_offset($element, -60, -50).click()    ${{[(-60, -50)]}}
    ...    Line    ${drag}    ${{[(-180, -140), (-20, -20), (-100, -80)]}}
    ...    Rectangle    ${drag}    ${{[(-100, -80), (-180, -20), (-20, -140)]}}
    ...    Ellipse    ${drag}    ${{[(-100, -80)]}}
    ...    Polygon    ${clicks}    ${{[(-100, -80), (-20, -80), (-20, -20), (-100, -20)]}}
    ...    Polyline    ${clicks}    ${{[(-100, -80), (-20, -80), (-20, -20), (-100, -20)]}}
        Hover Over Image    250    200
        Double Click Element    data:testid:toolbar-region-creating-button
        Click Element    //*[contains(@class, "bp6-popover")]//*[normalize-space(text())="${type}"]
        Perform Mouse Actions    ${STAGE}    ${actions}
        Sleep    0.5
        @{expected}=    Create List
        FOR    ${point}    IN    @{points}
            ${x}    ${y}=    Get Expected Position    @{point}
            Append To List    ${expected}    ${x}    ${y}
        END
        Switch Window    MAIN
        Points Of Region Should Be    ${type}    ${expected}
        Press Keys In Popout    DELETE
        Wait Until Page Does Not Contain Element    data:testid:region-list-table-row-2
        Switch Window    NEW
    END
    # the ruler is an annotation
    Click Toolbar Button    toolbar-distance-measuring-button
    Perform Mouse Actions    ${STAGE}    ${drag}
    Sleep    0.5
    ${x}    ${y}=    Get Expected Position    -100    -80
    ${x_end}    ${y_end}=    Get Expected Position    -20    -20
    Switch Window    MAIN
    Points Of Region Should Be    Ruler    ${{[${x}, ${y}, ${x_end}, ${y_end}]}}
    [Teardown]    Teardown Popout Test


Edit Region In Popout Viewer
    [Documentation]    The image is loaded after the viewer is popped out. See also "Drag After Popping Out Loaded Image".
    [Setup]    Setup Popout Test
    Pop Out Image Viewer
    Switch Window    MAIN
    Load Initial Image    ${IMAGE}
    Switch Window    NEW
    Click Toolbar Button    zoom-to-fit-button
    Create Rectangle In Popout
    Region Should Follow Dragging
    # the dialog is in the main window
    ${x}    ${y}=    Get Expected Position    60    30
    Perform Mouse Actions    ${STAGE}    .move_to_element_with_offset($element, 60, 30).double_click()
    Page Should Not Contain Element    data:testid:region-dialog
    Switch Window    MAIN
    Wait Until Page Contains Element    data:testid:region-dialog
    Set Region Properties In Image Coordinate    X Coordinate=100
    Region Should Be    100    ${y}    ${{140 / $ZOOM}}    ${{110 / $ZOOM}}    0
    [Teardown]    Teardown Popout Test


Keyboard Shortcuts In Popout Viewer
    [Setup]    Setup Popout Test
    Load Initial Image    ${IMAGE}
    Pop Out Image Viewer
    Click Toolbar Button    zoom-to-fit-button
    Create Rectangle In Popout
    ${x}    ${y}=    Get Expected Position    0    0
    # an arrow key moves the region by 10 screen pixels, or by 20 with the shift key
    Press Keys    None    ARROW_UP
    Press Keys    None    SHIFT+ARROW_RIGHT
    ${x}    ${y}=    Evaluate    ${x} + 20 / $ZOOM, ${y} + 10 / $ZOOM
    Switch Window    MAIN
    Region Should Be    ${x}    ${y}    ${{120 / $ZOOM}}    ${{90 / $ZOOM}}    0
    Region Icon Should Be    2    lock    unlock
    Region Icon Should Be    2    visibility    eye-open
    FOR    ${keys}    ${icon}    ${name}    IN
    ...    l    lock    lock
    ...    SHIFT+l    lock    unlock
    # the region is transparent after the first time, and hidden after the second one
    ...    h    visibility    eye-open
    ...    h    visibility    eye-off
    ...    SHIFT+h    visibility    eye-open
        Press Keys In Popout    ${keys}
        Region Icon Should Be    2    ${icon}    ${name}
    END
    # copy and paste
    ${modifier}=    Evaluate    'COMMAND' if sys.platform == 'darwin' else 'CTRL'    modules=sys
    Page Should Not Contain Element    data:testid:region-list-table-row-3
    Press Keys In Popout    ${modifier}+c
    Press Keys In Popout    ${modifier}+v
    Wait Until Page Contains Element    data:testid:region-list-table-row-3
    # the pasted region is the selected one
    Press Keys In Popout    DELETE
    Wait Until Page Does Not Contain Element    data:testid:region-list-table-row-3
    Region Should Be    ${x}    ${y}    ${{120 / $ZOOM}}    ${{90 / $ZOOM}}    0
    # nothing is selected after the escape key
    Press Keys In Popout    ESCAPE
    Press Keys In Popout    DELETE
    Page Should Contain Element    data:testid:region-list-table-row-2
    [Teardown]    Teardown Popout Test


Several Images In Popout Viewer
    [Setup]    Setup Popout Test
    @{names}=    Create List    ${IMAGE}    ${OTHER_IMAGE}    disk_0.fits    disk_1.fits    disk_2.fits
    Load Initial Image    ${names}[0]
    FOR    ${name}    IN    @{names}[1:]
        Append Image    ${name}
    END
    Pop Out Image Viewer
    # the active image is on the second page
    Popout Should Show    ${names}[4]    1
    Click Element    data:testid:image-view-header-previous-page-button
    Popout Should Show    ${names}[0]    4
    Click Element    data:testid:image-view-header-next-page-button
    Popout Should Show    ${names}[4]    1
    Click Element    data:testid:image-view-header-previous-page-button
    # a click selects an image, also in the main window
    Perform Mouse Actions    css:#image-panel-1-0 .region-stage    .move_to_element($element).click()
    Popout Should Show    ${names}[1]    4
    Switch Window    MAIN
    Active Image In List Should Be    ${names}[1]
    Select Image In List    2
    Switch Window    NEW
    Popout Should Show    ${names}[2]    4
    # one image at a time
    Click Element    data:testid:image-view-header-multipanel-view-switch
    Popout Should Show    ${names}[2]    1
    Click Element    data:testid:image-view-header-next-page-button
    Popout Should Show    ${names}[3]    1
    Click Element    data:testid:image-view-header-previous-page-button
    Click Element    data:testid:image-view-header-previous-page-button
    Popout Should Show    ${names}[1]    1
    [Teardown]    Teardown Popout Test


Match Images In Popout Viewer
    [Setup]    Setup Popout Test
    Pop Out Image Viewer
    Switch Window    MAIN
    Load Initial Image    ${IMAGE}
    Open Cursor Info
    Append Image    ${OTHER_IMAGE}
    Matching Should Be    XY=reference,-    Z=reference,-
    Switch Window    NEW
    ${panel}=    Set Variable    css:#image-panel-1-0 .region-stage
    Mouse Over    ${panel}
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Click Element    //*[contains(@class, "bp6-popover")]//*[normalize-space(text())="Spectral (VRAD) and spatial"]
    Switch Window    MAIN
    Matching Should Be    XY=reference,matched    Z=reference,matched
    # zoom in and pan with the second image. The first one follows
    Switch Window    NEW
    Mouse Over    ${panel}
    Click Element    css:#image-panel-1-0 [data-testid="zoom-to-1x-fit-button"]
    ${start}=    Get Cursor Position In Popout    0    0    panel=0-0
    Mouse Over    ${panel}
    Click Element    css:#image-panel-1-0 [data-testid="zoom-in-button"]
    Perform Mouse Actions    ${panel}    ${PAN}
    Sleep    0.5
    # 40 and 20 screen pixels with a zoom of 2
    ${end}=    Get Cursor Position In Popout    0    0    panel=0-0
    Values Should Match    ${end}    ${{[$start[0] - 20, $start[1] + 10]}}    0.6
    FOR    ${name}    IN    0-0    1-0
        ${first}=    Get Cursor Position In Popout    30    20    panel=${name}
        ${second}=    Get Cursor Position In Popout    30    20    panel=${name}    index=1
        ${expected}=    Get Matched Position    ${INITIAL_IMAGE_FOLDER}/${IMAGE}    ${INITIAL_IMAGE_FOLDER}/${OTHER_IMAGE}    @{first}
        Values Should Match    ${second}    ${expected}[:2]    0.003
    END
    [Teardown]    Teardown Popout Test


Toolbar Of Popout Viewer
    [Setup]    Setup Popout Test
    Load Initial Image    ${IMAGE}
    Open Cursor Info
    Pop Out Image Viewer
    # the menus and the tooltips are in the same window
    Click Toolbar Button    overlay-coordinate-button
    Click Element    //*[contains(@class, "bp6-popover")]//*[normalize-space(text())="GAL"]
    Hover Over Image    0    0
    Switch Window    MAIN
    Element Text Should Be    data:testid:simple-table-0-2    GALACTIC
    Page Should Not Contain Element    css:.bp6-tooltip
    Switch Window    NEW
    Hover Over Image    0    0
    Mouse Over    data:testid:grid-button
    Wait Until Element Is Visible    css:.bp6-tooltip
    Switch Window    MAIN
    Page Should Not Contain Element    css:.bp6-tooltip
    Switch Window    NEW
    # the grid is drawn on the image
    ${key}=    Generate Random String    8
    ${without_grid}=    Capture Popout    ${key}_1
    Click Toolbar Button    grid-button
    ${with_grid}=    Capture Popout    ${key}_2
    Click Toolbar Button    grid-button
    ${again}=    Capture Popout    ${key}_3
    Images Should Show The Same    ${again}    ${without_grid}
    Run Keyword And Expect Error    *pixels of*are different from*    Images Should Show The Same    ${with_grid}    ${without_grid}
    # the image has more space without the labels
    ${width}    ${height}=    Get Element Size    ${STAGE}
    Click Toolbar Button    toggle-labels-button
    ${new_width}    ${new_height}=    Get Element Size    ${STAGE}
    Should Be True    ${new_width} > ${width} + 20 and ${new_height} > ${height} + 20
    Click Toolbar Button    toggle-labels-button
    ${new_width}    ${new_height}=    Get Element Size    ${STAGE}
    Should Be Equal    ${{(${new_width}, ${new_height})}}    ${{(${width}, ${height})}}
    Remove Files    ${without_grid}    ${with_grid}    ${again}
    [Teardown]    Teardown Popout Test


Export Image From Popout Viewer
    [Setup]    Setup Popout Test
    Load Initial Image    ${IMAGE}
    Pop Out Image Viewer
    Click Toolbar Button    zoom-to-fit-button
    ${key}=    Generate Random String    8
    ${screen}=    Capture Popout    ${key}
    ${width}    ${height}=    Get Image Size    ${screen}
    Empty Directory    ${DOWNLOAD_FOLDER}
    Hover Over Image    0    0
    Press Keys    None    ALT+e
    Exported Image Should Be    ${screen}    ${width}    ${height}    1
    Click Toolbar Button    export-image-view-button
    Click Element    //*[contains(@class, "bp6-popover")]//*[normalize-space(text())="High (200%)"]
    Exported Image Should Be    ${screen}    ${width}    ${height}    2
    Remove Files    ${screen}
    [Teardown]    Teardown Popout Test


Dock Popout Viewer
    [Setup]    Setup Popout Test
    Load Initial Image    ${IMAGE}
    Append Image    ${OTHER_IMAGE}
    Select Image In List    0
    Click Element    data:testid:image-view-header-multipanel-view-switch
    ${viewer}=    Get Element Size    data:testid:image-view-content
    ${render_config}=    Get Element Size    data:testid:render-config-0-content
    Pop Out Image Viewer
    Click Toolbar Button    zoom-to-1x-fit-button
    Click Toolbar Button    zoom-in-button
    Create Rectangle In Popout    zoom=2
    Switch Window    MAIN
    Page Should Not Contain Element    ${STAGE}
    ${larger}=    Get Element Size    data:testid:render-config-0-content
    Should Be True    $larger[1] > $render_config[1] + 100
    Dock Image Viewer
    # the layout is the same as before
    ${docked}=    Get Element Size    data:testid:image-view-content
    Values Should Match    ${docked}    ${viewer}    2
    ${docked}=    Get Element Size    data:testid:render-config-0-content
    Values Should Match    ${docked}    ${render_config}    2
    # the active image, the region and the zoom are kept
    Element Should Contain    data:testid:image-view-header-title    ${IMAGE}
    Region Should Be    @{IMAGE_CENTER}    60    45    0
    Mouse Over    ${STAGE}
    Mouse Over    data:testid:zoom-in-button
    Wait Until Element Contains    css:.bp6-tooltip    Current: 2.00x
    # pop it out again
    Pop Out Image Viewer
    Element Should Contain    data:testid:image-view-header-title    ${IMAGE}
    Page Should Contain Element    ${STAGE}
    [Teardown]    Teardown Popout Test


Save Layout And Workspace With Popout Viewer
    [Documentation]    Neither can be saved until the viewer is docked.
    [Setup]    Setup Popout Test
    Load Initial Image    ${IMAGE}
    Pop Out Image Viewer
    Switch Window    MAIN
    Save Layout    popout_test
    Wait Until Page Contains    Cannot save layout while an image view is popped out. Please dock it first.
    Click Element    //*[contains(@class, "bp6-alert")]//*[normalize-space(text())="OK"]
    Page Should Not Contain Element    ${LAYOUT_DIALOG}//td//*[normalize-space(text())="popout_test"]
    Click Element    data:testid:layout-dialog-header-close-button
    Open Workspace Dialog To Save    tmp_popout
    Page Should Contain    Cannot save workspace while an image view is popped out. Please dock it first.
    ${save}=    Set Variable    //*[contains(@class, "workspace-dialog")]//a[normalize-space()="Save"]
    ${class}=    Get Element Attribute    ${save}    class
    Should Contain    ${class}    bp6-disabled
    Dock Image Viewer
    Wait Until Page Does Not Contain    Cannot save workspace while
    Click Element    ${save}
    Dismiss Toast    Workspace saved
    Save Layout    popout_test
    Wait Until Page Contains Element    ${LAYOUT_DIALOG}//td//*[normalize-space(text())="popout_test"]
    [Teardown]    Teardown Popout Test


Popout Viewer Is Closed By Main Window
    [Documentation]    The popout window is closed when there is a new layout, when the page is loaded again, and when the backend stops.
    [Setup]    Setup Popout Test
    Load Initial Image    ${IMAGE}
    Pop Out Image Viewer
    Number Of Windows Should Be    2
    Switch Window    MAIN
    Click Element    //*[normalize-space(text())='View']
    Click Element    //*[normalize-space(text())='Layout']
    Mouse Over    //*[normalize-space(text())='Cube View']
    Click Element    //*[normalize-space(text())='Apply']
    Click Element    data:testid:layout-dialog-header-close-button
    Number Of Windows Should Be    1
    Wait Until Page Contains Element    ${STAGE}
    Element Should Contain    data:testid:image-view-header-title    ${IMAGE}
    Pop Out Image Viewer
    Number Of Windows Should Be    2
    Switch Window    MAIN
    Terminate carta_backend
    Wait Until Page Contains    You have been disconnected from the server.    timeout=10
    Number Of Windows Should Be    1
    Page Should Contain Element    ${STAGE}
    Run carta_backend
    Sleep    2
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Load Initial Image    ${IMAGE}
    Pop Out Image Viewer
    Number Of Windows Should Be    2
    Switch Window    MAIN
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Number Of Windows Should Be    1
    Page Should Contain Element    data:testid:image-view-header-popout-button
    [Teardown]    Teardown Popout Test


Images And Theme Of Popout Viewer
    [Documentation]    The popout viewer follows the main window.
    [Setup]    Setup Popout Test
    Pop Out Image Viewer
    Switch Window    MAIN
    Load Initial Image    disk_0.fits
    Switch Window    NEW
    Popout Should Show    disk_0.fits    1
    Switch Window    MAIN
    Append Image    ${IMAGE}
    Switch Window    NEW
    Popout Should Show    ${IMAGE}    2
    # the theme
    ${light}=    Get Brightness Of Popout
    Should Be True    ${light} > 200
    Switch Window    MAIN
    Set Theme    Dark
    Switch Window    NEW
    ${dark}=    Get Brightness Of Popout
    Should Be True    ${dark} < 100
    Switch Window    MAIN
    Set Theme    Light
    Switch Window    NEW
    ${again}=    Get Brightness Of Popout
    Should Be Equal    ${again}    ${light}
    # close the images
    Switch Window    MAIN
    Close Active Image
    Switch Window    NEW
    Popout Should Show    disk_0.fits    1
    Switch Window    MAIN
    Close Active Image
    Switch Window    NEW
    Wait Until Page Contains    No file loaded
    Page Should Not Contain Element    ${STAGE}
    Switch Window    MAIN
    Load Image    disk_1.fits
    Switch Window    NEW
    Popout Should Show    disk_1.fits    1
    [Teardown]    Teardown Popout Test


Drag After Popping Out Loaded Image
    [Documentation]    CARTA ignores dragging in the popout viewer when the image is loaded before the viewer is popped out. It works if an
    ...                image is loaded after that, as in "Pan Image In Popout Viewer" and "Edit Region In Popout Viewer".
    [Setup]    Setup Popout Test
    Load Initial Image    ${IMAGE}
    Open Cursor Info
    Pop Out Image Viewer
    Click Toolbar Button    zoom-to-fit-button
    # check both, also if the first one fails
    Run Keyword And Continue On Failure    Image Should Follow Dragging
    Click Toolbar Button    zoom-to-fit-button
    Create Rectangle In Popout
    Region Should Follow Dragging
    [Teardown]    Teardown Popout Test


*** Keywords ***
Setup Popout Test
    [Documentation]    The layouts and the workspaces are saved in the home folder, so the tests use their own one for CARTA.
    Use Private Preferences
    Setup carta_backend And Open Browser To CARTA

Teardown Popout Test
    Kill carta_backend And Close Browser
    Remove Private Preferences

Pop Out Image Viewer
    [Documentation]    Pop out the image viewer of the main window, and switch to the new window.
    Click Element    data:testid:image-view-header-popout-button
    Wait Until Keyword Succeeds    5s    0.2s    Number Of Windows Should Be Now    2
    Switch Window    NEW
    Wait Until Page Contains Element    data:testid:image-view-header-title
    Set Window Size    800    800
    Sleep    1

Dock Image Viewer
    [Documentation]    Close the popout window, and switch to the main window. The keyword "Close Window" does not tell CARTA about it.
    Switch Window    NEW
    Execute Javascript    window.close()
    Switch Window    MAIN
    Wait Until Page Contains Element    data:testid:image-view-header-popout-button
    Sleep    0.5

Get Fields Of First Region
    [Documentation]    Return the fields in the dialog of the first region, in pixels of the image.
    Show Widget    region-list-0
    Open Region Dialog    1
    ${fields}=    Get Region Fields
    Close Region Dialog
    RETURN    ${fields}

Number Of Windows Should Be
    [Arguments]    ${expected}
    Wait Until Keyword Succeeds    5s    0.2s    Number Of Windows Should Be Now    ${expected}

Number Of Windows Should Be Now
    [Arguments]    ${expected}
    ${windows}=    Get Window Handles
    Length Should Be    ${windows}    ${expected}

Get Cursor Position In Popout
    [Documentation]    Return the position in the image with the index. It is in the cursor information widget of the main window.
    [Arguments]    ${x}    ${y}    ${panel}=0-0    ${index}=0
    Hover Over Image    ${x}    ${y}    stage=css:#image-panel-${panel} .region-stage
    Switch Window    MAIN
    ${text}=    Get Text    data:testid:simple-table-${index}-4
    Switch Window    NEW
    ${position}=    Evaluate    [float(value) for value in $text.split()]
    RETURN    ${position}

Get View Of Popout
    [Documentation]    Return the zoom and the position in the center.
    ${start}=    Get Cursor Position In Popout    -100    -60
    ${end}=    Get Cursor Position In Popout    100    60
    RETURN    ${{[200 / ($end[0] - $start[0]), ($start[0] + $end[0]) / 2, ($start[1] + $end[1]) / 2]}}

View Should Be
    [Arguments]    ${zoom}    ${x}    ${y}
    ${view}=    Get View Of Popout
    Should Be True    math.isclose($view[0], float($zoom), rel_tol=0.003)    msg=The zoom is ${view}[0] instead of ${zoom}
    # the center can be at a half of a screen pixel
    Values Should Match    ${view}[1:]    ${{[$x, $y]}}    ${{0.51 / float($zoom) + 0.01}}

Get Zoom To Fit
    [Documentation]    Return the zoom that shows the whole image.
    ${width}    ${height}=    Get Element Size    ${STAGE}
    RETURN    ${{min(${width} / ${IMAGE_WIDTH}, ${height} / ${IMAGE_HEIGHT})}}

Get Expected Position
    [Documentation]    Return the position in the image at an offset from the center, when the whole image is shown.
    [Arguments]    ${x}    ${y}
    ${zoom}=    Get Zoom To Fit
    RETURN    ${{${IMAGE_CENTER}[0] + ${x} / ${zoom}}}    ${{${IMAGE_CENTER}[1] - ${y} / ${zoom}}}

Cursor Information Should Be Correct
    [Documentation]    Compare the position and the value with the image file.
    [Arguments]    ${x}    ${y}
    Hover Over Image    ${x}    ${y}
    ${expected_x}    ${expected_y}=    Get Expected Position    ${x}    ${y}
    ${text}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
    ${actual_x}    ${actual_y}    ${value}=    Evaluate    re.search(r'Image: \\((\\d+), (\\d+)\\);\\s*Value: (\\S+)', $text).groups()    modules=re
    Values Should Match    ${{[$actual_x, $actual_y]}}    ${{[$expected_x, $expected_y]}}    0.75
    ${expected}=    Get Expected Values    ${IMAGE}    image[0, 0, ${actual_y}, ${actual_x}]
    Should Be True    math.isclose(float($value), $expected, rel_tol=2e-5)    msg=The value at ${actual_x},${actual_y} is ${value} instead of ${expected}

Image Should Follow Dragging
    [Documentation]    Drag the image by 40 screen pixels to the right and 20 down. The zoom is the one of the whole image.
    ${zoom}=    Get Zoom To Fit
    Perform Mouse Actions    ${STAGE}    ${PAN}
    Sleep    0.5
    View Should Be    ${zoom}    ${{${IMAGE_CENTER}[0] - 40 / ${zoom}}}    ${{${IMAGE_CENTER}[1] + 20 / ${zoom}}}

Create Rectangle In Popout
    [Documentation]    Create a rectangle of 120 x 90 screen pixels in the center. The variable ZOOM is used to compare its size.
    [Arguments]    ${zoom}=${None}
    IF    $zoom is None
        ${zoom}=    Get Zoom To Fit
    END
    Set Test Variable    ${ZOOM}    ${{float($zoom)}}
    Press Keys    None    c
    Perform Mouse Actions    ${STAGE}    .move_to_element($element).click_and_hold().move_by_offset(20, 20).move_by_offset(40, 25).release()
    Sleep    0.5

Region Should Follow Dragging
    [Documentation]    Move the rectangle, and drag its corner. Its center does not move then.
    Perform Mouse Actions    ${STAGE}    .move_to_element($element).click_and_hold().move_by_offset(30, 10).move_by_offset(30, 20).release()
    Sleep    0.5
    ${x}    ${y}=    Get Expected Position    60    30
    Switch Window    MAIN
    Region Should Be    ${x}    ${y}    ${{120 / $ZOOM}}    ${{90 / $ZOOM}}    0
    Switch Window    NEW
    Perform Mouse Actions    ${STAGE}    .move_to_element_with_offset($element, 120, 75).click_and_hold().move_by_offset(5, 5).move_by_offset(5, 5).release()
    Sleep    0.5
    Switch Window    MAIN
    Region Should Be    ${x}    ${y}    ${{140 / $ZOOM}}    ${{110 / $ZOOM}}    0
    Switch Window    NEW

Points Of Region Should Be
    [Documentation]    Check the type in the region list, and all points in the region dialog as a list of x and y.
    [Arguments]    ${type}    ${expected}
    Show Widget    region-list-0
    Wait Until Element Contains    data:testid:region-list-table-row-2    ${type}
    Open Region Dialog From Region List    2
    ${dialog}=    Set Variable    //*[@data-testid="region-dialog"]
    Click Element    ${dialog}//*[contains(text(), "Image")]
    ${inputs}=    Get WebElements    ${dialog}//input[@placeholder="X Coordinate" or @placeholder="Y Coordinate"]
    ${values}=    Evaluate    [input.get_attribute('value') for input in $inputs]
    Click Element    data:testid:region-dialog-header-close-button
    Values Should Match    ${values}    ${expected}    0.01

Region Icon Should Be
    [Arguments]    ${row}    ${cell}    ${icon}
    Show Widget    region-list-0
    Wait Until Page Contains Element    css:[data-testid="region-list-table-row-${row}-${cell}-cell"] [data-icon="${icon}"]

Press Keys In Popout
    [Documentation]    Press keys in the popout window, and switch back to the main window.
    [Arguments]    ${keys}
    Switch Window    NEW
    Press Keys    None    ${keys}
    Sleep    0.3
    Switch Window    MAIN
    Show Widget    region-list-0

Popout Should Show
    [Documentation]    Check the name of the active image, and the number of images on the page.
    [Arguments]    ${name}    ${number}
    Wait Until Element Contains    data:testid:image-view-header-title    ${name}
    Wait Until Page Contains Element    ${STAGE}    limit=${number}

Active Image In List Should Be
    [Arguments]    ${name}
    Show Widget    layer-list-0
    Wait Until Element Contains    css:[data-testid="layer-list-0-content"] .bp6-table-cell-col-0.active    ${name}

Capture Popout
    [Documentation]    Take a screenshot of the images, without the toolbar and the cursor. Return the name of the file.
    [Arguments]    ${key}
    Mouse Over    data:testid:image-view-header-title
    Sleep    0.7
    Capture Element Screenshot    data:testid:viewer-div    popout_${key}.png
    RETURN    ${OUTPUT_DIR}/popout_${key}.png

Exported Image Should Be
    [Documentation]    Compare the exported image with the screenshot, and remove it. The information of the cursor is not exported.
    [Arguments]    ${screen}    ${width}    ${height}    ${scale}
    ${files}=    Wait Until Keyword Succeeds    30s    0.5s    Number Of Downloads Should Be    1    ${IMAGE}*.png
    ${file}=    Set Variable    ${DOWNLOAD_FOLDER}/${files}[0]
    ${size}=    Wait Until Keyword Succeeds    5s    0.5s    Get Image Size    ${file}
    Values Should Match    ${size}    ${{[${scale} * ${width}, ${scale} * ${height}]}}    ${{2 * ${scale}}}
    Images Should Show The Same    ${file}    ${screen}    region=0,45,${width},${height}    tolerance=${{40 if ${scale} == 1 else 130}}    maximum=${{0 if ${scale} == 1 else 40}}
    Remove File    ${file}

Save Layout
    [Documentation]    Save the layout in the layout dialog, which stays open.
    [Arguments]    ${name}
    Click Element    //*[normalize-space(text())='View']
    Click Element    //*[normalize-space(text())='Layout']
    Input Text    //input[@placeholder="New layout name"]    ${name}
    Click Element    ${LAYOUT_DIALOG}//a[normalize-space()="Save"]

Open Workspace Dialog To Save
    [Arguments]    ${name}
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Save Workspace']
    Input Text    //input[@placeholder="Enter workspace name"]    ${name}
    Sleep    0.2

Set Theme
    [Arguments]    ${name}
    Click Element    //*[normalize-space(text())='View']
    Mouse Over    //*[normalize-space(text())='Theme']
    Click Element    //*[normalize-space(text())='${name}']

Get Brightness Of Popout
    [Documentation]    Return the brightness of the background from 0 to 255. It is in the top left corner of the image viewer.
    ${key}=    Generate Random String    8
    ${file}=    Capture Popout    ${key}
    ${brightness}=    Evaluate    PIL.Image.open($file).convert('L').getpixel((3, 3))    modules=PIL.Image
    Remove Files    ${file}
    RETURN    ${brightness}

Close Active Image
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Close Image']
