*** Settings ***
Documentation     Test region of interest support in CARTA 
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/PixelLibrary.py
Library           ../utilities/CatalogLibrary.py
Library           ../utilities/RegionLibrary.py


*** Test Cases ***
Region selecting, centering, locking, and deleting
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Load Region File    all_region_generated_with_carta.crtf
    
    Click Element    //*[contains(text(), "Region List")]
    Click Element    ${X_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0
    Click Element At Coordinates    ${VIEWER_DIV}    50    -150
    Mouse Out    ${VIEWER_DIV}
    #Sleep    1
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_polygon_selected_from_viewer_${key}.png
    Click Element    data:testid:region-list-table-row-7
    Capture Element Screenshot    ${VIEWER_DIV}    check_polyline_selected_from_list_${key}.png
    Click Element    data:testid:region-list-table-row-6-center-cell
    Capture Element Screenshot    ${VIEWER_DIV}    check_polygon_center_fov_${key}.png
    Click Element    data:testid:region-list-table-row-6
    Capture Element Screenshot    ${VIEWER_DIV}    check_polygon_center_fov_selected_${key}.png
    Click Element    data:testid:region-list-table-row-6-lock-cell
    Capture Element Screenshot    ${VIEWER_DIV}    check_polygon_center_fov_selected_locked_${key}.png
    Press Keys    None    DELETE
    Verify Region List Table Cell Content    6    5    Region 5
    Verify Region List Table Cell Content    6    6    Polygon
    Capture Element Screenshot    ${VIEWER_DIV}    check_polygon_center_fov_selected_locked_tried_delete_${key}.png
    Click Element    data:testid:region-list-table-row-6-lock-cell
    Mouse Out    data:testid:region-list-table-row-6-lock-cell
    Capture Element Screenshot    ${VIEWER_DIV}    check_polygon_center_fov_selected_locked_tried_delete_unlocked_${key}.png
    Press Keys    None    DELETE
    Verify Region List Table Cell Content    6    5    Region 6
    Verify Region List Table Cell Content    6    6    Polyline
    
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_polygon_selected_from_viewer_${key}.png    290,67,259,130
    PNG Two Pixels Should Have Matched RGBA    check_polygon_selected_from_viewer_${key}.png    290,67,323,144
    PNG Two Pixels Should Have Matched RGBA    check_polygon_selected_from_viewer_${key}.png    290,67,377,129
    PNG Two Pixels Should Have Matched RGBA    check_polygon_selected_from_viewer_${key}.png    290,67,341,67
    PNG Two Pixels Should Not Have Matched RGBA    check_polygon_selected_from_viewer_${key}.png    290,67,316,67

    PNG Two Pixels Should Have Matched RGBA    check_polyline_selected_from_list_${key}.png    256,220,310,168
    PNG Two Pixels Should Have Matched RGBA    check_polyline_selected_from_list_${key}.png    256,220,364,224
    PNG Two Pixels Should Have Matched RGBA    check_polyline_selected_from_list_${key}.png    256,220,413,179
    PNG Two Pixels Should Not Have Matched RGBA    check_polyline_selected_from_list_${key}.png    256,220,283,195

    PNG Images Should Be Different    check_polyline_selected_from_list_${key}.png    check_polygon_center_fov_${key}.png    
    PNG Images Should Be Identical    check_polygon_center_fov_selected_locked_${key}.png    check_polygon_center_fov_selected_locked_tried_delete_${key}.png
    PNG Images Should Be Identical    check_polygon_center_fov_selected_${key}.png    check_polygon_center_fov_selected_locked_tried_delete_unlocked_${key}.png

    Remove Files    check_polygon_selected_from_viewer_${key}.png    check_polyline_selected_from_list_${key}.png    check_polygon_center_fov_${key}.png
    Remove Files    check_polygon_center_fov_selected_${key}.png    check_polygon_center_fov_selected_locked_${key}.png
    Remove Files    check_polygon_center_fov_selected_locked_tried_delete_${key}.png    check_polygon_center_fov_selected_locked_tried_delete_unlocked_${key}.png
    
    [Teardown]    Kill carta_backend And Close Browser


Creating Regions And Export As Region Files
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    # point
    Create Point Region At Coordinates    ${VIEWER_DIV}    -100    -100
    # line
    Click Element    ${LINE_REGION_SHORTCUT_BUTTON}
    Drag And Drop By Offset    ${VIEWER_DIV}    -65    50
    # rectangle
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Drag And Drop By Offset    ${VIEWER_DIV}    -60    80
    # ellipse
    Click Element    ${ELLIPSE_REGION_SHORTCUT_BUTTON}
    Drag And Drop By Offset    ${VIEWER_DIV}    -100    50
    # polygon
    Click Element    ${POLYGON_REGION_SHORTCUT_BUTTON}
    Click Element At Coordinates    ${VIEWER_DIV}    75    -75
    Click Element At Coordinates    ${VIEWER_DIV}    50    120
    Double Click Element    ${VIEWER_DIV}
    # polyline
    Click Element    ${POLYLINE_REGION_SHORTCUT_BUTTON}
    Click Element At Coordinates    ${VIEWER_DIV}    0    100
    Click Element At Coordinates    ${VIEWER_DIV}    -80    80
    Click Element At Coordinates    ${VIEWER_DIV}    80    60
    Double Click Element    ${VIEWER_DIV} 
    
    Click Element    //*[contains(text(), "Region List")]
    Click Element    ${X_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0
    Click Element At Coordinates    ${VIEWER_DIV}    50    -150

    Set Selenium Speed    0
    Verify Region List Table Cell Content    2    5    Region 1
    Verify Region List Table Cell Content    2    6    Point
    Verify Region List Table Cell Content    2    7    17:56:21.6556900185
    Verify Region List Table Cell Content    2    7    -21:57:18.1728612209
    Verify Region List Table Cell Content    2    8    ${EMPTY}
    Verify Region List Table Cell Content    2    9    0.0
    
    Verify Region List Table Cell Content    3    5    Region 2
    Verify Region List Table Cell Content    3    6    Line
    Verify Region List Table Cell Content    3    7    17:56:21.2886455617
    Verify Region List Table Cell Content    3    7    -21:57:23.2792706952
    Verify Region List Table Cell Content    3    8    8.3750907916"
    Verify Region List Table Cell Content    3    9    307.6
    
    Verify Region List Table Cell Content    4    5    Region 3
    Verify Region List Table Cell Content    4    6    Rectangle
    Verify Region List Table Cell Content    4    7    17:56:21.2886455617
    Verify Region List Table Cell Content    4    7    -21:57:23.2792706952
    Verify Region List Table Cell Content    4    8    6.1276595745"
    Verify Region List Table Cell Content    4    8    8.1702127660"
    Verify Region List Table Cell Content    4    9    0.0

    Verify Region List Table Cell Content    5    5    Region 4
    Verify Region List Table Cell Content    5    6    Ellipse
    Verify Region List Table Cell Content    5    7    17:56:21.2886455617
    Verify Region List Table Cell Content    5    7    -21:57:23.2792706952
    Verify Region List Table Cell Content    5    8    2.5531914894"
    Verify Region List Table Cell Content    5    8    5.1063829787"
    Verify Region List Table Cell Content    5    9    0.0

    Verify Region List Table Cell Content    6    5    Region 5
    Verify Region List Table Cell Content    6    6    Polygon
    Verify Region List Table Cell Content    6    7    17:56:21.1510021967
    Verify Region List Table Cell Content    6    7    -21:57:24.4282036623
    Verify Region List Table Cell Content    6    8    3.8297872340"
    Verify Region List Table Cell Content    6    8    9.9574468085"
    Verify Region List Table Cell Content    6    9    0.0

    Verify Region List Table Cell Content    7    5    Region 6
    Verify Region List Table Cell Content    7    6    Polyline
    Verify Region List Table Cell Content    7    7    17:56:21.2886455981
    Verify Region List Table Cell Content    7    7    -21:57:25.8324621846
    Verify Region List Table Cell Content    7    8    8.1702127660"
    Verify Region List Table Cell Content    7    8    5.1063829787"
    Verify Region List Table Cell Content    7    9    0.0

    # export as region files
    Set Selenium Speed    ${DELAY}
    
    # unique names, since the folder of the images is shared with other test runs
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}

    # save as a crtf region file in world coordinate
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Export Regions")]
    Input Text    //input[@placeholder="Enter file name"]    e2e_check_region_world_${KEY}.crtf
    Click Element    //*[contains(text(), "Export regions")]

    # save as a crtf region file in pixel coordinate
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Export Regions")]
    Click Element    //*[contains(text(), "World")]
    Click Element    //*[contains(text(), "Pixel coordinates")]
    Input Text    //input[@placeholder="Enter file name"]    e2e_check_region_pixel_${KEY}.crtf
    Click Element    //*[contains(text(), "Export regions")]

    # save as a ds9 region file in pixel coordinate
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Export Regions")]
    Click Element    data:testid:export-region-file-type-dropdown
    Click Element    //*[contains(text(), "DS9 region file")]
    Input Text    //input[@placeholder="Enter file name"]    e2e_check_region_pixel_${KEY}.reg
    Click Element    //*[contains(text(), "Export regions")]

    # save as a ds9 region file in world coordinate
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Export Regions")]
    Click Element    //*[contains(text(), "Pixel")]
    Click Element    //*[contains(text(), "World coordinates")]
    Input Text    //input[@placeholder="Enter file name"]    e2e_check_region_world_${KEY}.reg
    Click Element    //*[contains(text(), "Export regions")]

    # compare generated regions files with snapshot region files
    Set Selenium Speed    0
    ${test_world_crtf} =    Get File    ${INITIAL_IMAGE_FOLDER}/e2e_check_region_world_${KEY}.crtf
    ${snapshot_world_crtf} =    Get File    ${SNAPSHOT_FOLDER}/e2e_check_region_world.crtf
    Should Be Equal As Strings    ${test_world_crtf}    ${snapshot_world_crtf}

    ${test_pixel_crtf} =    Get File    ${INITIAL_IMAGE_FOLDER}/e2e_check_region_pixel_${KEY}.crtf
    ${snapshot_pixel_crtf} =    Get File    ${SNAPSHOT_FOLDER}/e2e_check_region_pixel.crtf
    Should Be Equal As Strings    ${test_pixel_crtf}    ${snapshot_pixel_crtf}

    ${test_pixel_ds9} =    Get File    ${INITIAL_IMAGE_FOLDER}/e2e_check_region_pixel_${KEY}.reg
    ${snapshot_pixel_ds9} =    Get File    ${SNAPSHOT_FOLDER}/e2e_check_region_pixel.reg
    Should Be Equal As Strings    ${test_pixel_ds9}    ${snapshot_pixel_ds9}

    ${test_world_ds9} =    Get File    ${INITIAL_IMAGE_FOLDER}/e2e_check_region_world_${KEY}.reg
    ${snapshot_world_ds9} =    Get File    ${SNAPSHOT_FOLDER}/e2e_check_region_world.reg
    Should Be Equal As Strings    ${test_world_ds9}    ${snapshot_world_ds9}

    [Teardown]    Run Keywords    Kill carta_backend And Close Browser    AND    Remove Files    ${INITIAL_IMAGE_FOLDER}/e2e_check_region_*_${KEY}.*


Shared Region And Region Inheritance
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Click Element    //*[contains(text(), "Region List")]
    Click Element    ${X_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0
    Click Element At Coordinates    ${VIEWER_DIV}    50    -150

    # create a point region
    Create Point Region At Coordinates    ${VIEWER_DIV}    -50    -50

    Append Image    HD163296_CO_2_1.mom1.fits
    Page Should Not Contain Element    data:testid:region-list-table-row-2
    # match image with the XY button
    Click Element    //*[contains(text(), "Image List")]
    Click Element    ${IMAGE_LIST_SECOND_MATCHING_XY}
    Click Element    //*[contains(text(), "Region List")]
    Verify Region List Table Cell Content    2    5    Region 1

    # unmatch image with the XY button
    Click Element    //*[contains(text(), "Image List")]
    Click Element    ${IMAGE_LIST_SECOND_MATCHING_XY}
    Click Element    //*[contains(text(), "Region List")]
    Verify Region List Table Cell Content    2    5    Region 2
    # set a new active image
    Click Element    //*[contains(text(), "Image List")]
    Click Element    ${IMAGE_LIST_FIRST_IMAGE_NAME}
    Click Element    //*[contains(text(), "Region List")]
    Verify Region List Table Cell Content    2    5    Region 1

    # set the 2nd image as active by clicking it in the image list
    Click Element    //*[contains(text(), "Image List")]
    Click Element    ${IMAGE_LIST_SECOND_IMAGE_NAME}
    # create a new region on the unmatched 2nd image
    Create Point Region At Coordinates    ${VIEWER_10_CANVAS}    20    -50
    Click Element    //*[contains(text(), "Region List")]
    Verify Region List Table Cell Content    3    5    Region 3

    # match the 2nd image
    Click Element    //*[contains(text(), "Image List")]
    Click Element    ${IMAGE_LIST_SECOND_MATCHING_XY}
    Click Element    //*[contains(text(), "Region List")]
    Verify Region List Table Cell Content    2    5    Region 1
    Verify Region List Table Cell Content    3    5    Region 4
    # set a new active image
    Click Element    //*[contains(text(), "Image List")]
    Click Element    ${IMAGE_LIST_FIRST_IMAGE_NAME}
    Click Element    //*[contains(text(), "Region List")]
    Verify Region List Table Cell Content    2    5    Region 1
    Verify Region List Table Cell Content    3    5    Region 4

    # unmatch again
    Click Element    //*[contains(text(), "Image List")]
    Click Element    ${IMAGE_LIST_SECOND_MATCHING_XY}
    Click Element    //*[contains(text(), "Region List")]
    Verify Region List Table Cell Content    2    5    Region 1
    Verify Region List Table Cell Content    3    5    Region 4
    # set a new active image
    Click Element    //*[contains(text(), "Image List")]
    Click Element    ${IMAGE_LIST_SECOND_IMAGE_NAME}
    Click Element    //*[contains(text(), "Region List")]
    Verify Region List Table Cell Content    2    5    Region 5
    Verify Region List Table Cell Content    3    5    Region 6

    # test workspace snapshot
    Test Workspace Snapshot
    [Teardown]    Kill carta_backend And Close Browser



Loading 4000 Regions From A File
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Click Element    //*[contains(text(), "Region List")]
    Click Element    ${X_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0
    Click Element At Coordinates    ${VIEWER_DIV}    50    -150

    Load Region File    box_region_n_4000.crtf
    Wait Until Page Does Not Contain    Importing regions    timeout=10
    #Sleep    1

    # scroll the region list to the very bottom
    Assign Id To Element    css:[data-testid="region-list-table"] > div:nth-child(2)    tmp_REGIONLIST
    Execute Javascript    window.document.getElementById("tmp_REGIONLIST").scrollTo(0, 200000)

    Page Should Contain    Region 4000

    # test workspace snapshot
    Execute Javascript    window.document.getElementById("tmp_REGIONLIST").scrollTo(0, -200000)
    Test Workspace Snapshot    99.854    # due to anti-aliasing tolerance

    [Teardown]    Kill carta_backend And Close Browser


Loading Regions on Active Matched Image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    m51cm3i_8_small.fits
    Append Image    m51_151_MHz.fits
    # match m51_151_MHz.fits to m51cm3i_8_small.fits by clicking the XY button in the image list
    Click Element    ${IMAGE_LIST_SECOND_MATCHING_XY}
    Load Region File    region_004.crtf
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png

    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    118,72,497,72
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    139,149,518,149
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    163,120,542,120
    Remove Files    check_${key}.png
    Regions Of File 004 Should Be Loaded
    [Teardown]    Kill carta_backend And Close Browser


Loading Regions on Active Reference Image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    m51cm3i_8_small.fits
    Append Image    m51_151_MHz.fits
    # match m51_151_MHz.fits to m51cm3i_8_small.fits by clicking the XY button in the image list
    Click Element    ${IMAGE_LIST_SECOND_MATCHING_XY}
    # set m51cm3i_8_small.fits as active by clicking it in the image list
    Click Element    ${IMAGE_LIST_FIRST_IMAGE_NAME}
    Load Region File    region_004.crtf
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png

    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    118,72,497,72
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    139,149,518,149
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    163,120,542,120
    Remove Files    check_${key}.png
    Regions Of File 004 Should Be Loaded
    [Teardown]    Kill carta_backend And Close Browser




Manipulating Multiple Regions
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Append Image    HD163296_CO_2_1.mom1.fits
    Click Element    ${IMAGE_LIST_SECOND_MATCHING_XY}
    # create two regions on the 2nd image
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Drag And Drop By Offset    ${VIEWER_10_CANVAS}    -50    -50
    Click Element    ${LINE_REGION_SHORTCUT_BUTTON}
    Drag And Drop By Offset    ${VIEWER_10_CANVAS}    -80    120
    # multi-select the two regions
    Click Element    //*[contains(text(), "Region List")]
    Click Element    //*[contains(text(), "Region 1")]    SHIFT
    # take a screenshot of the multi-selected regions
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_multi-selected_regions_${key}.png
    # enable region config dialog
    Double Click Element    ${VIEWER_10_CANVAS}
    # Check the content in the region config dialog
    Element Should Contain    data:testid:region-dialog    Editing 2 Regions (HD163296_CO_2_1.mom1.fits)
    Element Should Contain    data:testid:region-dialog    Color
    Element Should Contain    data:testid:region-dialog    Line width (px)
    Element Should Contain    data:testid:region-dialog    Dash length (px)
    # set different color, line width, and dash length for the two regions
    Click Element    //*[@id="root"]/div/div[2]/div/div[1]/div[3]/div/div[2]/div/div/div/div[1]/div/span/button
    #Sleep    120
    Clear Element Text    //*[starts-with(@id, 'w-color-editable-input-')]
    Input Text    //*[starts-with(@id, 'w-color-editable-input-')]    00FF16    Clear=True
    Click Element    //*[@id="root"]/div/div[2]/div/div[1]/div[3]/div/div[2]/div/div/div/div[1]/div/span/button     
    Fill Input Field    data:testid:region-dialog-line-width-input    4
    Input Text    //input[@placeholder="Dash length"]    4
    Click Element    data:testid:region-dialog-header-close-button
    # take a screenshot after changing the config
    Capture Element Screenshot    ${VIEWER_DIV}    check_multi-selected_regions_config_changed_${key}.png
    # enable region config dialog again
    Double Click Element    ${VIEWER_10_CANVAS}
    # lock region
    Click Element    data:testid:region-dialog-lock-button
    Click Element    data:testid:region-dialog-header-close-button
    Capture Element Screenshot    ${VIEWER_DIV}    check_multi-selected_regions_locked_${key}.png
    # unlock region
    Click Element    //*[contains(text(), "Region 2")]
    Click Element    //*[contains(text(), "Region 1")]    SHIFT
    Double Click Element    //*[contains(text(), "Region 1")]
    Click Element    data:testid:region-dialog-lock-button
    # semi-hide region
    Click Element    data:testid:region-dialog-visibility-button
    Click Element    data:testid:region-dialog-header-close-button
    Capture Element Screenshot    ${VIEWER_DIV}    check_multi-selected_regions_semi_hidden_${key}.png
    # unhide region
    Double Click Element    ${VIEWER_10_CANVAS}
    Repeat Keyword    2    Click Element    data:testid:region-dialog-visibility-button
    # export region 
    Click Element    data:testid:region-dialog-export-button
    Element Should Contain    data:testid:file-browser-dialog    Selected 2 / 2 elements.
    Click Element    data:testid:file-browser-dialog-header-close-button
    Click Element    data:testid:region-dialog-header-close-button
    # copy and paste region
    Click Element    ${VIEWER_10_CANVAS}
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    Press Keys    None    COMMAND+c
    Press Keys    None    COMMAND+v
    ELSE
    Press Keys    None    CONTROL+c
    Press Keys    None    CONTROL+v
    END
    # take a screenshot after copying and pasting the regions
    Capture Element Screenshot    ${VIEWER_DIV}    check_multi-selected_regions_copied_pasted_${key}.png

    # verify props of the copied and moved regions
    Verify Region List Table Cell Content    4    5    Region 3
    Verify Region List Table Cell Content    4    6    Rectangle
    Verify Region List Table Cell Content    4    7    17:56:21.2134006686
    Verify Region List Table Cell Content    4    7    -21:57:23.3813974917
    Verify Region List Table Cell Content    4    8    0.0
    
    Verify Region List Table Cell Content    5    5    Region 4
    Verify Region List Table Cell Content    5    6    Line
    Verify Region List Table Cell Content    5    7    17:56:21.3602197126
    Verify Region List Table Cell Content    5    7    -21:57:21.6792695287
    Verify Region List Table Cell Content    5    8    326.3

    # move region by keyboard
    Click Element    ${VIEWER_10_CANVAS}    
    Repeat Keyword    5    Press Keys    None    ARROW_RIGHT
    Mouse Out    ${VIEWER_DIV}
    # take a screenshot after moving the regions
    Capture Element Screenshot    ${VIEWER_DIV}    check_multi-selected_region_moved_${key}.png
    # verify props of the moved region
    Verify Region List Table Cell Content    3    5    Region 2
    Verify Region List Table Cell Content    3    6    Line
    Verify Region List Table Cell Content    3    7    17:56:21.1032865442
    Verify Region List Table Cell Content    3    7    -21:57:22.3601157729
    Verify Region List Table Cell Content    3    8    326.3
        
    # delete region
    Press Keys    None    DELETE
    # take a screenshot after delete a region
    Capture Element Screenshot    ${VIEWER_DIV}    check_delete_a_region_${key}.png
    # verify the regions are deleted
    Page Should Contain    Region 1
    Page Should Not Contain    Region 2
    Page Should Contain    Region 3
    Page Should Contain    Region 4

    # verify screenshots
    Set Selenium Speed    0
    PNG Pixel XY Should Match RGBA    check_multi-selected_regions_${key}.png    138,267,255,255,255,255
    PNG Pixel XY Should Match RGBA    check_multi-selected_regions_${key}.png    109,337,181,181,181,255
    PNG Two Pixels Should Have Matched RGBA    check_multi-selected_regions_${key}.png    138,267,517,266
    PNG Two Pixels Should Have Matched RGBA    check_multi-selected_regions_${key}.png    109,337,488,337

    PNG Images Should Be Different    check_multi-selected_regions_${key}.png    check_multi-selected_regions_config_changed_${key}.png
    PNG Images Should Be Different    check_multi-selected_regions_config_changed_${key}.png    check_multi-selected_regions_locked_${key}.png
    PNG Images Should Be Different    check_multi-selected_regions_config_changed_${key}.png    check_multi-selected_regions_semi_hidden_${key}.png
    
    PNG Pixel XY Should Match RGBA    check_multi-selected_regions_copied_pasted_${key}.png    537,286,181,181,181,255
    PNG Pixel XY Should Match RGBA    check_multi-selected_regions_copied_pasted_${key}.png    467,323,255,255,255,255

    PNG Pixel XY Should Match RGBA    check_multi-selected_region_moved_${key}.png    537,336,255,255,255,255

    PNG Pixel XY Should Match RGBA    check_delete_a_region_${key}.png    537,336,19,124,189,255
    PNG Pixel XY Should Match RGBA    check_delete_a_region_${key}.png    537,286,255,255,255,255

    Remove Files    check_multi-selected_regions_${key}.png    check_multi-selected_regions_config_changed_${key}.png    check_multi-selected_regions_locked_${key}.png    check_multi-selected_regions_semi_hidden_${key}.png    check_multi-selected_regions_copied_pasted_${key}.png    check_multi-selected_region_moved_${key}.png    check_delete_a_region_${key}.png
    
    # test workspace snapshot
    Test Workspace Snapshot
    
    [Teardown]    Kill carta_backend And Close Browser

Dynamic Region Dialog For Multiple Regions
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    # create annotations
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-vector
    Click Element    ${VIEWER_DIV}
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-vector
    Click Element    ${VIEWER_DIV}
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-text
    Click Element    ${VIEWER_DIV}
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-text
    Click Element    ${VIEWER_DIV}
    Click Element    data:testid:annotation-shortcut-dropdown        
    Click Element    data:testid:annotation-shortcut-dropdown-compass
    Click Element    ${VIEWER_DIV}
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-compass
    Click Element    ${VIEWER_DIV}
    Click Element    data:testid:annotation-shortcut-dropdown        
    Click Element    data:testid:annotation-shortcut-dropdown-ruler
    Click Element    ${VIEWER_DIV}
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-ruler
    Click Element    ${VIEWER_DIV}        

    # activate region list widget
    Click Element    //*[contains(text(), "Region List")]

    # Check vector common parameters
    Click Element    //*[contains(text(), "Annotation 1")]
    Click Element    //*[contains(text(), "Annotation 2")]    modifier=SHIFT
    Double Click Element    //*[contains(text(), "Annotation 2")]
    # relocate the region dialog
    Drag And Drop By Offset    id:title-bp-dialog-14    -300    0

    Element Should Contain    data:testid:region-dialog    Color
    Element Should Contain    data:testid:region-dialog    Line width (px)
    Element Should Contain    data:testid:region-dialog    Dash length (px)
    Element Should Contain    data:testid:region-dialog    Arrowhead length (px)
    Element Should Contain    data:testid:region-dialog    Arrowhead width (px)

    # Check text common parameters
    Click Element    //*[contains(text(), "Annotation 3")]
    Click Element    //*[contains(text(), "Annotation 4")]    modifier=SHIFT
    Element Should Contain    data:testid:region-dialog    Color
    Element Should Contain    data:testid:region-dialog    Font size (px)
    Element Should Contain    data:testid:region-dialog    Font
    Element Should Contain    data:testid:region-dialog    Font style
    Element Should Contain    data:testid:region-dialog    Text alignment

    # Check compass common parameters
    Click Element    //*[contains(text(), "Annotation 5")]
    Click Element    //*[contains(text(), "Annotation 6")]    modifier=SHIFT
    Element Should Contain    data:testid:region-dialog    North label offset
    Element Should Contain    data:testid:region-dialog    East label offset
    Element Should Contain    data:testid:region-dialog    Show arrowhead

    # Check ruler common parameters
    Click Element    //*[contains(text(), "Annotation 7")]
    Click Element    //*[contains(text(), "Annotation 8")]    modifier=SHIFT
    Element Should Contain    data:testid:region-dialog    Number of decimals
    Element Should Contain    data:testid:region-dialog    Show auxiliary lines
    Element Should Contain    data:testid:region-dialog    Show auxiliary labels

    # check vector and text common parameters
    Click Element    //*[contains(text(), "Annotation 2")]
    Click Element    //*[contains(text(), "Annotation 3")]    modifier=SHIFT
    Element Should Contain    data:testid:region-dialog    Color
    Element Should Not Contain    data:testid:region-dialog    Arrowhead length (px)

    # check text and compass common parameters
    Click Element    //*[contains(text(), "Annotation 4")]
    Click Element    //*[contains(text(), "Annotation 5")]    modifier=SHIFT
    Element Should Contain    data:testid:region-dialog    Color
    Element Should Contain    data:testid:region-dialog    Font size (px)
    Element Should Not Contain    data:testid:region-dialog    North label offset

    # check compass and ruler common parameters
    Click Element    //*[contains(text(), "Annotation 6")]
    Click Element    //*[contains(text(), "Annotation 7")]    modifier=SHIFT
    Element Should Contain    data:testid:region-dialog    Font style
    Element Should Not Contain    data:testid:region-dialog    Number of decimals

    [Teardown]    Kill carta_backend And Close Browser

Region Control Point Keyboard Interaction
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    ${before}=    Get Numbers Of Region
    Click Element    ${VIEWER_DIV}
    # Select bottom-left control point
    Click Element At Coordinates    ${VIEWER_DIV}    -17    14
    # resize
    Repeat Keyword    5    Press Keys    None    ARROW_LEFT
    Repeat Keyword    5    Press Keys    None    ARROW_DOWN
    # select rotation control point
    Click Element At Coordinates    ${VIEWER_DIV}    -27    -30
    # rotate
    Repeat Keyword    10    Press Keys    None    ARROW_LEFT
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_control_point_${key}.png

    # verify screenshot
    PNG Pixel XY Should Match RGBA    check_control_point_${key}.png    343,205,0,124,187,255
    PNG Pixel XY Should Match RGBA    check_control_point_${key}.png    320,306,255,255,255,255
    
    Remove Files    check_control_point_${key}.png
    ${after}=    Get Numbers Of Region
    # A key moves the corner by 10 pixels of the screen, and the opposite corner is fixed. It rotates the region by one degree. The image has
    # 432 pixels in the height of the viewer
    ${width}    ${height}=    Get Element Size    ${STAGE}
    ${size}=    Evaluate    5 * 10 * 432 / ${height}
    ${expected}=    Evaluate    [x + change for x, change in zip($before, (-$size / 2, -$size / 2, $size, $size, 10))]
    Numbers Should Be Close    ${after}    ${expected}    1e-3
    [Teardown]    Kill carta_backend And Close Browser

Export And Import Of Regions
    [Documentation]    All types of regions are the same after an export and an import, for both file types and both types of coordinates. The
    ...    declination is 60, where a difference in right ascension is twice as large as the one on the sky.
    [Setup]    Setup Region Test    CRVAL2=60.0
    @{regions}=    Create List    Point 20 30 0    Ellipse 50 40 10 5 300    Rectangle 30 40 10 20 30    Line 20 15 22.3607 116.6    Polygon 70 65 20 10 0    Polyline 80 25 20 10 0
    @{names}=    Create List    a point    an ellipse    a rectangle    a line    a polygon    a polyline
    Import Regions    regions.reg
    ...    image
    ...    point(21,31) # text={a point} color=red
    ...    ellipse(51,41,10,5,30) # text={an ellipse} color=green width=4
    ...    box(31,41,10,20,30) # text={a rectangle} color=yellow dash=1 dashlist=6 6
    ...    line(11,11,31,21) # text={a line}
    ...    polygon(61,61,81,61,81,71) # text={a polygon}
    ...    polyline(71,21,91,21,91,31) # text={a polyline}
    Regions Should Be    @{regions}
    Region Names Should Be    @{names}
    FOR    ${name}    ${coordinates}    ${header}    IN
    ...    pixel.reg    Pixel    \# Region file format: DS9
    ...    world.reg    World    \# Region file format: DS9
    ...    pixel.crtf    Pixel    \#CRTF
    ...    world.crtf    World    \#CRTF
        Export Region File    ${name}    ${coordinates}
        ${text}=    Get File    ${TEST_FOLDER}/${name}
        Should Start With    ${text}    ${header}
        Delete All Regions
        Import Region File    ${name}
        Regions Should Be    @{regions}
        Region Names Should Be    @{names}
        Region Fields Should Be    1    Color=rgb(255, 0, 0)    X Coordinate=20    Y Coordinate=30
        Region Fields Should Be    2    Color=rgb(0, 128, 0)    Line width=4    Dash length=0
        Region Fields Should Be    5    X Coordinate=60    Y Coordinate=60    X Coordinate 2=80    Y Coordinate 2=60    X Coordinate 3=80    Y Coordinate 3=70
        # a CASA file only has the type of the line
        IF    $name.endswith('.reg')    Region Fields Should Be    3    Color=rgb(255, 255, 0)    Dash length=6
    END
    [Teardown]    Teardown Load Image Test

Export Of Regions On Matched Image
    [Documentation]    This test fails because of an issue of CARTA: in a ds9 file in pixels, the positions on a matched image start at 0 instead of 1,
    ...    and the radius of a circle is in arcsec. The pixels of the matched image are half as large.
    [Setup]    Setup Region Test
    Load Matched Image
    Import Regions    regions.reg    image    circle(51,41,5)    box(31,31,10,20,0)
    Export Region File    pixel.crtf    Pixel
    Shape In Region File Should Be    ${TEST_FOLDER}/pixel.crtf    circle    100    80    10    unit=pix
    Export Region File    world.reg    World
    Shape In Region File Should Be    ${TEST_FOLDER}/world.reg    circle    150    2    18    unit="
    Export Region File    pixel.reg    Pixel
    Run Keyword And Continue On Failure    Shape In Region File Should Be    ${TEST_FOLDER}/pixel.reg    box    61    61    20    40    0
    Shape In Region File Should Be    ${TEST_FOLDER}/pixel.reg    circle    101    81    10
    [Teardown]    Teardown Load Image Test

Region Dialog In Image And World Coordinates
    [Documentation]    Each change is checked in the region list, whose values are in world coordinates.
    [Setup]    Setup Region Test
    Import Regions    regions.reg    image    box(41,41,20,10,0)    ellipse(41,61,10,5,0)    line(61,61,81,71)    point(21,21)
    Region Fields Should Be    1    X Coordinate=40    Y Coordinate=40    Width=20    Height=10    X Coordinate 2=30    Y Coordinate 2=35    X Coordinate 3=50    Y Coordinate 3=45    P.A.=0
    Region Fields Should Be    1    Width=72.0000000000"    Height=36.0000000000"    coordinates=World
    # size, center, and corners of a rectangle
    Open Region Dialog    1
    Fill Region Field    Width    30
    Fill Region Field    Height    16
    Fill Region Field    X Coordinate    50
    Fill Region Field    Y Coordinate    30
    Close Region Dialog
    Regions Should Be    Rectangle 50 30 30 16 0    Ellipse 40 60 10 5 270    Line 70 65 22.3607 116.6    Point 20 20 0
    Open Region Dialog    1
    # the opposite corner is fixed
    Fill Region Field    X Coordinate    25    index=2
    Fill Region Field    Y Coordinate    42    index=3
    Close Region Dialog
    Regions Should Be    Rectangle 45 32 40 20 0    Ellipse 40 60 10 5 270    Line 70 65 22.3607 116.6    Point 20 20 0
    Open Region Dialog    1
    Fill Region Field    P.A.    25
    Close Region Dialog
    # world coordinates
    ${longitude}    ${latitude}=    FitsLibrary.Get Coordinates At Position    ${TEST_FOLDER}/sky.fits    60    30
    Open Region Dialog    1    World
    ${text}=    Format Angle    ${longitude}    h:m:s
    Fill Region Field    X WCS coordinate    ${text}
    ${text}=    Format Angle    ${latitude}    d:m:s
    Fill Region Field    Y WCS coordinate    ${text}
    Fill Region Field    Width    0.6'
    Fill Region Field    Height    72"
    Close Region Dialog
    Open Region Dialog    2
    Fill Region Field    Semi-major    12
    Fill Region Field    Semi-minor    4
    Fill Region Field    P.A.    30
    Close Region Dialog
    # the center of a line does not change with its length and angle
    Open Region Dialog    3
    Fill Region Field    Length    10
    Fill Region Field    P.A.    90
    Close Region Dialog
    Open Region Dialog    4    World
    ${text}=    Format Angle    ${longitude}    h:m:s
    Fill Region Field    X WCS coordinate    ${text}
    Close Region Dialog
    Regions Should Be    Rectangle 60 30 10 20 25    Ellipse 40 60 12 4 30    Line 70 65 10 90    Point 60 20 0    tolerance=0.05
    [Teardown]    Teardown Load Image Test

Creation Modes Of Regions
    [Documentation]    A region is drawn from its center, or with the modifier key from a corner. The shift key makes the width and the height the same.
    [Setup]    Setup Region Test
    Zoom Image To Fit
    ${modifier}=    Evaluate    'COMMAND' if sys.platform == 'darwin' else 'CONTROL'    modules=sys
    FOR    ${type}    ${keys}    ${region}    IN
    ...    rectangle    ${EMPTY}    Rectangle 40 30 32 16 0
    ...    rectangle    SHIFT    Rectangle 40 30 32 32 0
    ...    rectangle    ${modifier}    Rectangle 48 34 16 8 0
    ...    rectangle    SHIFT ${modifier}    Rectangle 48 38 16 16 0
    ...    ellipse    ${EMPTY}    Ellipse 40 30 8 16 0
    ...    ellipse    SHIFT    Ellipse 40 30 16 16 0
    ...    ellipse    ${modifier}    Ellipse 48 34 4 8 0
    ...    ellipse    SHIFT ${modifier}    Ellipse 48 38 8 8 0
    ...    line    ${EMPTY}    Line 40 30 35.777 116.6
    ...    line    ${modifier}    Line 48 34 17.889 116.6
        Click Element    data:testid:${type}-region-shortcut-button
        Drag On Image    ${{(40, 30)}}    ${{(56, 38)}}    @{{$keys.split()}}
        Regions Should Be    ${region}    tolerance=0.5
        Delete All Regions
    END
    [Teardown]    Teardown Load Image Test

Selection And Keys Of Regions
    [Documentation]    Select regions with a box, the mouse and the tab key, then lock, hide and move them with keys. An arrow key moves the regions by 10
    ...    pixels of the screen, with shift by 20, and with alt by one pixel of the image.
    [Setup]    Setup Region Test
    Zoom Image To Fit
    Import Regions    regions.reg    image    point(21,21) # text={A}    box(41,41,20,10,0) # text={B}    box(71,41,10,20,30) # text={C}    ellipse(41,61,10,5,0) # text={D}
    Drag On Image    ${{(25, 25)}}    ${{(90, 52)}}    SHIFT
    Selected Regions Should Be    B    C
    # lock
    Press Keys    None    l
    Region Icons Should Be    lock    unlock    lock    lock    unlock
    Press Keys    None    ARROW_RIGHT
    Sleep    0.5
    Regions Should Be    Point 20 20 0    Rectangle 40 40 20 10 0    Rectangle 70 40 10 20 30    Ellipse 40 60 10 5 270
    Press Keys    None    SHIFT+l
    Region Icons Should Be    lock    unlock    unlock    unlock    unlock
    # move
    ${positions}    ${zoom}=    Get Screen Positions    ${{[(0, 0)]}}
    Press Keys    None    ARROW_RIGHT
    ${step}=    Evaluate    10 / ${zoom}
    Regions Should Be    Point 20 20 0    Rectangle ${{40 + ${step}}} 40 20 10 0    Rectangle ${{70 + ${step}}} 40 10 20 30    Ellipse 40 60 10 5 270
    Press Keys    None    SHIFT+ARROW_DOWN
    Press Keys    None    ALT+ARROW_LEFT
    Regions Should Be    Point 20 20 0    Rectangle ${{39 + ${step}}} ${{40 - 2 * ${step}}} 20 10 0    Rectangle ${{69 + ${step}}} ${{40 - 2 * ${step}}} 10 20 30    Ellipse 40 60 10 5 270
    # hide: the regions are first transparent
    Press Keys    None    h
    Region Icons Should Be    visibility    eye-open    eye-open    eye-open    eye-open
    Press Keys    None    h
    Region Icons Should Be    visibility    eye-open    eye-off    eye-off    eye-open
    Press Keys    None    SHIFT+h
    Region Icons Should Be    visibility    eye-open    eye-open    eye-open    eye-open
    # single regions
    Press Keys    None    ESCAPE
    Selected Regions Should Be
    Click Region On Image    40    60
    Selected Regions Should Be    D
    Press Keys    None    TAB
    Selected Regions Should Be    A
    Press Keys    None    TAB
    Selected Regions Should Be    B
    Press Keys    None    SHIFT+TAB
    Selected Regions Should Be    A
    Press Keys    None    DELETE
    Region Names Should Be    B    C    D
    [Teardown]    Teardown Load Image Test

Points Of Polygon And Polyline
    [Documentation]    A double click on a side adds a point, and one on a point removes it. A polygon has at least three points.
    [Setup]    Setup Region Test
    Zoom Image To Fit
    FOR    ${type}    IN    polygon    polyline
        Import Regions    region.reg    image    ${type}(21,21,61,21,61,61)
        Click Region On Image    40    20
        # a click on the side selects the region, a double click adds the point
        Double Click On Image    50    20
        ${fields}=    Get Points Of Region
        Points Should Be Close    ${fields}    20    20    50    20    60    20    60    60
        # drag the new point
        Drag On Image    ${{(50, 20)}}    ${{(45, 10)}}
        ${fields}=    Get Points Of Region
        Points Should Be Close    ${fields}    20    20    45    10    60    20    60    60
        Double Click On Image    60    20
        ${fields}=    Get Points Of Region
        Points Should Be Close    ${fields}    20    20    45    10    60    60
    END
    Import Regions    region.reg    image    polygon(21,21,61,21,61,61)
    Click Region On Image    40    20
    Double Click On Image    60    20
    ${fields}=    Get Points Of Region
    Points Should Be Close    ${fields}    20    20    60    20    60    60
    [Teardown]    Teardown Load Image Test

Appearance Of Regions
    [Documentation]    Check the outlines, line widths, dashes and the opacity on the image.
    [Setup]    Setup Region Test
    Zoom Image To Fit
    Import Regions    regions.reg
    ...    image
    ...    box(26,56,20,10,30) # color=red width=2
    ...    ellipse(71,56,15,8,30) # color=lime width=2
    ...    polygon(11,11,31,11,31,26) # color=yellow width=2
    ...    line(51,11,91,11) # color=magenta width=7
    ...    line(51,26,91,26) # color=cyan width=4 dash=1 dashlist=12 12
    Number Of Regions Should Be    5
    Capture Regions    regions.png
    ${image}=    Set Variable    ${TEST_FOLDER}/regions.png
    ${points}    ${zoom}=    Get Screen Positions    ${{[(25, 55), (70, 55), (10, 10), (30, 10), (30, 25), (50, 10), (90, 10), (50, 25)]}}
    ${box}=    Get Rectangle Path    @{points}[0]    ${{20 * ${zoom}}}    ${{10 * ${zoom}}}    -30
    Color Should Follow Paths    ${image}    255,0,0    ${{[$box]}}
    ${ellipse}=    Get Ellipse Path    @{points}[1]    ${{15 * ${zoom}}}    ${{8 * ${zoom}}}    -30
    Color Should Follow Paths    ${image}    0,255,0    ${{[$ellipse]}}
    Color Should Follow Paths    ${image}    255,255,0    ${{[[*$points[2:5], $points[2]]]}}
    Color Should Have Bounds    ${image}    255,0,255    ${{[$points[5][0], $points[5][1] - 3, $points[6][0], $points[5][1] + 3]}}
    Color Should Cross Line At    ${image}    column ${{round(($points[5][0] + $points[6][0]) / 2)}}    255,0,255    ${{[$points[5][1]]}}    ${{$points[5][1] - 20}}    ${{$points[5][1] + 20}}    width=7    width_tolerance=1
    ${row}=    Evaluate    round($points[7][1])
    ${start}=    Set Variable    ${points}[7][0]
    Color Should Cross Line At    ${image}    row ${row}    0,255,255    ${{[$start + 0.5 + 6 + 24 * index for index in range(5)]}}    ${{$start - 5}}    ${{$start + 119}}    width=12
    Color Should Cross Line At    ${image}    column ${{round($start + 6)}}    0,255,255    ${{[$points[7][1]]}}    ${{$row - 20}}    ${{$row + 20}}    width=4
    # change the appearance in the dialog
    Open Region Dialog    4
    Fill Region Field    Line width    3
    Fill Region Field    Dash length    10
    Close Region Dialog
    # one step of the visibility is half of the opacity, then the region is hidden
    Click Element    data:testid:region-list-table-row-3
    Mouse Over    ${STAGE}
    Press Keys    None    h
    Capture Regions    changed.png
    ${image}=    Set Variable    ${TEST_FOLDER}/changed.png
    ${row}=    Evaluate    round($points[5][1])
    ${start}=    Set Variable    ${points}[5][0]
    Color Should Cross Line At    ${image}    row ${row}    255,0,255    ${{[$start + 0.5 + 5 + 20 * index for index in range(5)]}}    ${{$start - 5}}    ${{$start + 99}}    width=10
    Color Should Cross Line At    ${image}    column ${{round($start + 5)}}    255,0,255    ${{[$points[5][1]]}}    ${{$row - 20}}    ${{$row + 20}}    width=3
    Color Should Follow Paths    ${image}    0,128,0    ${{[$ellipse]}}
    Color Should Follow Paths    ${image}    255,0,0    ${{[$box]}}
    [Teardown]    Teardown Load Image Test

Regions After Matching And Unmatching
    [Documentation]    Matched images share the regions. After the images are unmatched, each one has its own regions at the same sky positions.
    [Setup]    Setup Region Test
    @{regions}=    Create List    Ellipse 30 40 10 5 300    Rectangle 60 40 10 20 30    Line 40 65 22.3607 116.6    Polygon 80 65 10 10 0
    # the same regions in the pixels of the second image
    @{half_regions}=    Create List    Ellipse 60 80 20 10 300    Rectangle 120 80 20 40 30    Line 80 130 44.7214 116.6    Polygon 160 130 20 20 0
    Import Regions    regions.reg    image    ellipse(31,41,10,5,30)    box(61,41,10,20,30)    line(31,61,51,71)    polygon(76,61,86,61,86,71)
    Load Matched Image
    Regions Should Be    @{half_regions}    image=half.fits    scale=1.8    tolerance=0.1
    # move a region on the matched image: 10 pixels of the second image are 5 of the first one
    Open Region Dialog    2    World
    ${longitude}    ${latitude}=    FitsLibrary.Get Coordinates At Position    ${TEST_FOLDER}/half.fits    130    80
    ${text}=    Format Angle    ${longitude}    h:m:s
    Fill Region Field    X WCS coordinate    ${text}
    Close Region Dialog
    Set List Value    ${half_regions}    1    Rectangle 130 80 20 40 30
    Set List Value    ${regions}    1    Rectangle 65 40 10 20 30
    Regions Should Be    @{half_regions}    image=half.fits    scale=1.8    tolerance=0.1
    Click Matching Button    1    XY
    Show Widget    region-list-0
    Regions Should Be    @{half_regions}    image=half.fits    scale=1.8    tolerance=0.1
    Delete All Regions
    Select Image In List    0
    Show Widget    region-list-0
    Regions Should Be    @{regions}    tolerance=0.1
    [Teardown]    Teardown Load Image Test

Regions In Workspace
    [Documentation]    A workspace restores the regions with their names, appearance, locks and visibility.
    [Setup]    Setup Region Test
    @{regions}=    Create List    Point 20 30 0    Ellipse 50 40 10 5 300    Rectangle 30 40 10 20 30    Line 20 15 22.3607 116.6    Polygon 70 65 20 10 0
    Import Regions    regions.reg
    ...    image
    ...    point(21,31) # text={a, b = c}
    ...    ellipse(51,41,10,5,30) # text={my ellipse} color=red width=4
    ...    box(31,41,10,20,30) # color=yellow width=3 dash=1 dashlist=6 6
    ...    line(11,11,31,21)
    ...    polygon(61,61,81,61,81,71)
    Open Region Dialog    1
    Fill Region Field    Enter a region name    a, b = c
    Close Region Dialog
    FOR    ${cell}    IN    3-lock    4-visibility    4-visibility
        Click Element    data:testid:region-list-table-row-${cell}-cell
        # the tooltip covers the next row
        Mouse Over    data:testid:image-view-header-title
        Wait Until Page Does Not Contain Element    css:.bp6-tooltip
    END
    Region Icons Should Be    lock    unlock    lock    lock    unlock    unlock
    Region Icons Should Be    visibility    eye-open    eye-open    eye-off    eye-open    eye-open
    Regions Should Be    @{regions}
    Save Workspace And Reload Page    tmp_regions
    Load Workspace    regions
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    sky.fits
    Show Widget    region-list-0
    Regions Should Be    @{regions}
    Region Names Should Be    a, b = c    my ellipse    Region 3    Region 4    Region 5
    Region Icons Should Be    lock    unlock    lock    lock    unlock    unlock
    Region Icons Should Be    visibility    eye-open    eye-open    eye-off    eye-open    eye-open
    Region Fields Should Be    2    Color=rgb(255, 0, 0)    Line width=4    Dash length=0
    Region Fields Should Be    3    Color=rgb(255, 255, 0)    Line width=3    Dash length=6
    [Teardown]    Teardown Load Image Test

Coordinates And Regions At VLBI Scale
    [Documentation]    A pixel has 18 microarcsec, as in images of jets with very long baselines. The regions of a file in pixels are exported with sky coordinates
    ...                and imported again, and must have the same positions and sizes. This test fails because of an issue of CARTA: the sizes in a CRTF or DS9 file
    ...                have only four decimal places of an arcsec, so 0.00036" are 0.0004" afterwards. The positions in a CRTF file are rounded to 36 microarcsec.
    [Setup]    Setup Region Test    CDELT1=-5E-9    CDELT2=5E-9    BMAJ=3E-8    BMIN=2E-8    BPA=20.0
    @{regions}=    Create List    Rectangle 43 40 20 10 0    Ellipse 33 60 10 5 300    Line 70 65 22.3607 116.6    Point 20 20 0
    Import Regions    regions.reg    image    box(44,41,20,10,0)    ellipse(34,61,10,5,30)    line(61,61,81,71)    point(21,21)
    Regions Should Be    @{regions}    scale=1.8e-5
    Region Fields Should Be    1    Width=0.0003600000"    Height=0.0001800000"    coordinates=World    tolerance=1e-9
    FOR    ${name}    IN    world.crtf    world.reg
        Export Region File    ${name}    World
        ${content}=    Get File    ${TEST_FOLDER}/${name}
        Log    ${content}
        Delete All Regions
        Import Region File    ${name}
        # the positions in the file may be rounded to 0.1 pixels
        Run Keyword And Continue On Failure    Regions Should Be    @{regions}    scale=1.8e-5    tolerance=0.15
        Import Regions    regions.reg    image    box(44,41,20,10,0)    ellipse(34,61,10,5,30)    line(61,61,81,71)    point(21,21)
    END
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Regions Of File 004 Should Be Loaded
    [Documentation]    Compare the region list with the coordinates in the file "region_004.crtf". They are converted to pixels of the image
    ...                m51_151_MHz.fits, which have 5 arcsec. The reference image has the system B1950, and CARTA converts it twice with different
    ...                libraries. This moves the regions by 0.2 arcsec.
    Enlarge Region List
    ${image}=    Set Variable    ${INITIAL_IMAGE_FOLDER}/m51_151_MHz.fits
    @{expected}=    Create List
    FOR    ${shape}    ${longitude}    ${latitude}    ${width}    ${height}    ${angle}    IN
    ...    Rectangle    13:29:53.18115    47:12:32.8968    125.7063    152.4931    0
    ...    Ellipse    13:29:48.86630    47:14:30.1023    123.6431    72.1266    0
    ...    Rectangle    13:30:00.23140    47:15:15.3191    41.2152    47.3965    0
        ${x}    ${y}=    FitsLibrary.Get Position At Coordinates    ${image}    ${longitude}    ${latitude}
        Append To List    ${expected}    ${shape} ${x} ${y} ${{${width} / 5}} ${{${height} / 5}} ${angle}
    END
    ${rows}=    Get Region List
    RegionLibrary.Regions Should Be    ${rows}    ${image}    ${expected}    tolerance=0.06    scale=5

Get Numbers Of Region
    [Documentation]    Return the center x and y, the width, the height and the angle of the first region in the region dialog.
    Show Widget    region-list-0
    Open Region Dialog    1
    ${fields}=    Get Region Fields
    Close Region Dialog
    RETURN    ${{[float($fields[name]) for name in ('X Coordinate', 'Y Coordinate', 'Width', 'Height', 'P.A.')]}}

Load Matched Image
    [Documentation]    Append an image of the same part of the sky whose pixels are half as large, and match it to the first one.
    Create FITS File    ${TEST_FOLDER}/half.fits    -32    0 * x    200    160    &{SKY_IMAGE_HEADER}    CRPIX1=101.0    CRPIX2=81.0    CDELT1=-0.0005    CDELT2=0.0005
    Load Generated Image    half.fits    item=Append Image    button=Append
    Click Matching Button    1    XY
    Show Widget    region-list-0

Get Points Of Region
    [Documentation]    Return the coordinates of all points of the first region.
    Open Region Dialog    1
    ${fields}=    Get Region Fields
    Close Region Dialog
    ${names}=    Evaluate    [f'{axis} Coordinate{number}' for number in ('', ' 2', ' 3', ' 4', ' 5') for axis in 'XY']
    ${points}=    Evaluate    [float($fields[name]) for name in $names if name in $fields]
    RETURN    ${points}

Points Should Be Close
    [Arguments]    ${points}    @{expected}
    Length Should Be    ${points}    ${{len($expected)}}
    Values Should Match    ${points}    ${expected}    0.6
