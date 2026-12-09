*** Settings ***
Documentation     Catalog file loading, sorting, filtering, and rendering tests
Resource          ../resource.robot
#Library    XML

*** Variables ***
${MAGIC_INDEX}    17
${MAGIC_INDEX2}    18

*** Test Cases ***
Catalog Filtering And Sorting
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    cosmos_spitzer3.6micron.fits
    Load Catalog File    cosmos_mega_simbad.xml
    # dock the catalog widget and close widgets to create more space
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${IMAGE_LIST_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    # apply a filter to the ANG_DIST column
    Input Text    data:testid:filterable-table-filter-input-1    50..100
    Click Element    ${CATALOG_WIDGET_FILTER_BUTTON}

    # check the context in the filtering info field and the context in the lower table
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of 1732 filtered entries. Total 100000 entries
    Element Should Contain    data:testid:filterable-table-0-1    50.060001373291016
    Element Should Contain    data:testid:filterable-table-0-2    COSMOS 1611507
    Element Should Contain    data:testid:filterable-table-0-3    Galaxy
    # workaround for Blueprint Table: two duplicated tables are created, and only the second one is interactable
    Click Element    (//label[@data-testid="filterable-table-header-1"])[2]
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of 1732 filtered entries. Total 100000 entries
    Element Should Contain    data:testid:filterable-table-0-1    50.060001373291016
    Element Should Contain    data:testid:filterable-table-0-2    COSMOS 1611507
    Element Should Contain    data:testid:filterable-table-0-3    Galaxy
    Click Element     (//label[@data-testid="filterable-table-header-1"])[2]
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of 1732 filtered entries. Total 100000 entries
    Element Should Contain    data:testid:filterable-table-0-1    99.9800033569336
    Element Should Contain    data:testid:filterable-table-0-2    COSMOS 1612741
    Element Should Contain    data:testid:filterable-table-0-3    Galaxy
    Click Element     (//label[@data-testid="filterable-table-header-2"])[2]
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of 1732 filtered entries. Total 100000 entries
    Element Should Contain    data:testid:filterable-table-0-1    54.189998626708984
    Element Should Contain    data:testid:filterable-table-0-2    2MASS J09583283+0144413
    Element Should Contain    data:testid:filterable-table-0-3    Star

    Click Element    ${CATALOG_WIDGET_RESET_BUTTON}
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of total 100000 entries

    # apply a filter to the OTYPE_S column
    Input Text    data:testid:filterable-table-filter-input-3    SN
    Click Element    ${CATALOG_WIDGET_FILTER_BUTTON}

    # check the context in the filtering info field and the context in the lower table
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of 60 filtered entries. Total 100000 entries
    Element Should Contain    data:testid:filterable-table-0-1    29.3799991607666
    Element Should Contain    data:testid:filterable-table-0-2    SNLS 07D2kh
    Element Should Contain    data:testid:filterable-table-0-3    SN

    # apply another filter to the ANG_DIST column
    Input Text     data:testid:filterable-table-filter-input-1    50..100
    Click Element    ${CATALOG_WIDGET_FILTER_BUTTON}

    # check the context in the filtering info field and the context in the lower table
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 2 of 2 filtered entries. Total 100000 entries
    Element Should Contain    data:testid:filterable-table-0-1    58.400001525878906
    Element Should Contain    data:testid:filterable-table-0-2    [RRS2014] COS12Rea
    Element Should Contain    data:testid:filterable-table-0-3    SN

    # test workspace
    Mouse Over    ${VIEWER_DIV}
    # hide MAIN_ID column by setting the toggle to OFF
    Click Element    css:[data-testid="catalog-header-table-switch-2"] + span
    Test Workspace Snapshot    99.852
    [Teardown]    Kill carta_backend And Close Browser


Catalog Column Show And Hide
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    cosmos_spitzer3.6micron.fits
    Load Catalog File    cosmos_mega_simbad.xml
    # dock the catalog widget and close widgets to create more space
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${IMAGE_LIST_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    # hide TYPED_ID column by setting the toggle to OFF
    Click Element    css:[data-testid="catalog-header-table-switch-0"] + span
    # hide ANG_DIST column by setting the toggle to OFF
    Click Element    css:[data-testid="catalog-header-table-switch-1"] + span
    # hide MAIN_ID column by setting the toggle to OFF
    Click Element    css:[data-testid="catalog-header-table-switch-2"] + span
    # check the context in the lower table
    Element Should Contain    data:testid:filterable-table-0-0    Galaxy
    Element Should Contain    data:testid:filterable-table-0-1    150.116684
    Element Should Contain    data:testid:filterable-table-0-2    2.235136
    Element Should Contain    data:testid:filterable-table-0-3    NaN

    # show ANG_DIST column by setting the toggle to ON
    Click Element    css:[data-testid="catalog-header-table-switch-1"] + span
    # check the context in the lower table
    Element Should Contain    data:testid:filterable-table-0-0    1.2400000095367432
    Element Should Contain    data:testid:filterable-table-0-1    Galaxy
    Element Should Contain    data:testid:filterable-table-0-2    150.116684
    Element Should Contain    data:testid:filterable-table-0-3    2.235136

    # show TYPED_ID column by setting the toggle to ON
    Click Element    css:[data-testid="catalog-header-table-switch-0"] + span
    # check the context in the lower table
    Element Should Contain    data:testid:filterable-table-0-0    ${EMPTY}
    Element Should Contain    data:testid:filterable-table-0-1    1.2400000095367432
    Element Should Contain    data:testid:filterable-table-0-2    Galaxy
    Element Should Contain    data:testid:filterable-table-0-3    150.116684

    # show MAIN_ID column by setting the toggle to ON
    Click Element    css:[data-testid="catalog-header-table-switch-2"] + span
    # check the context in the lower table
    Element Should Contain    data:testid:filterable-table-0-0    ${EMPTY}
    Element Should Contain    data:testid:filterable-table-0-1    1.2400000095367432
    Element Should Contain    data:testid:filterable-table-0-2    ZFOURGE COSMOS  5366
    Element Should Contain    data:testid:filterable-table-0-3    Galaxy    
    [Teardown]    Kill carta_backend And Close Browser


Catalog Rendering As Image Overlay With Column Mapping
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    cosmos_spitzer3.6micron.fits
    Load Catalog File    cosmos_0_simbad.xml
    # dock the catalog widget and close widgets to create more space
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${IMAGE_LIST_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    # set up ra and dec column for rendering image overlay
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_X_DROPDOWN}
    Click Element    //a[contains(., "RA_d")]
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_Y_DROPDOWN}
    Click Element    //a[contains(., "DEC_d")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}

    # set up size mapping
    # click the size button to launch the settings dialog
    Click Element    data:testid:catalog-size-button
    # click the shape dropdown menu to see its context
    Click Element    data:testid:catalog-settings-shape-dropdown
    # select the line segment shape
    Click Element    data:testid:catalog-settings-shape-linesegment-filled
    # click the column dropdown menu to set up size mapping with respect to the ANG_DIST column
    Click Element    data:testid:catalog-settings-major-size-column-dropdown
    Click Element    //a[contains(., "ANG_DIST")]
    # click the thickness spinbox to increase the thickness of the line segment shape
    Repeat Keyword    4    Click Element    data:testid:catalog-settings-thickness-input-increment-button

    # set up color mapping
    # click the color tab
    Click Element    data:testid:catalog-settings-color-tab-title
    # click the column dropdown menu to set up color mapping with respect to the ANG_DIST column
    Click Element    data:testid:catalog-settings-color-column-dropdown
    Click Element    //a[contains(., "ANG_DIST")]
    # click the color map dropdown menu to select the tab10 color map
    Click Element    css:[data-testid="catalog-settings-color-tab"] [data-testid="colormap-dropdown"]
    Scroll Element Into View    //*[contains(text(), "tab10")]
    Click Element    //*[contains(text(), "tab10")]  

    # set up orientation mapping
    # click the orientation tab
    Click Element    data:testid:catalog-settings-orientation-tab-title
    # click the column dropdown menu to set up orientation mapping with respect to the ANG_DIST column
    Click Element    data:testid:catalog-settings-orientation-column-dropdown
    Click Element    //a[contains(., "ANG_DIST")]

    # close the settings dialog by clicking the x button at the top-right corner
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    
    # use the zoom-in button to zoom in
    Mouse Over    ${VIEWER_DIV}
    Repeat Keyword    4    Click Element   ${VIEWER_00_ZOOM_IN_BUTTON}
    Mouse Out    ${VIEWER_DIV}
    
    #Sleep    1
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png

    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    233,216,331,225
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    215,142,383,218
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    237,352,299,68
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    454,114,112,338
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    64,69,459,382

    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    233,216,215,142
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    233,216,236,352
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    233,216,454,114
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    233,216,64,69
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    215,142,236,352
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    215,142,454,114
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    215,142,64,69
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    236,352,454,114
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    236,352,64,69
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    454,114,64,69

    # test workspace
    Test Workspace Snapshot    99.852

    # remove the catalog image overlay by clicking the reset button
    Click Element    ${CATALOG_WIDGET_RESET_BUTTON}
    Capture Element Screenshot    ${VIEWER_DIV}    check2_${key}.png
    PNG Images Should Be Different    check_${key}.png    check2_${key}.png

    Remove Files    check_${key}.png    check2_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Catalog Rendering As Scatter Plot
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    cosmos_spitzer3.6micron.fits
    Load Catalog File    cosmos_0_simbad.xml
    # dock the catalog widget and close widgets to create more space
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${IMAGE_LIST_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    # enable scatter plot with x=ANG_DIST y=RA_d
    Click Element    ${CATALOG_WIDGET_RENDERING_TYPE_DROPDOWN}
    Click Element    //a[contains(., "2D scatter")]
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_X_DROPDOWN}
    Click Element    //a[contains(., "ANG_DIST")]
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_Y_DROPDOWN}
    Click Element    //a[contains(., "RA_d")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    
    Mouse Over    data:testid:catalog-scatter-plot
    Mouse Out    data:testid:catalog-scatter-plot

    ${key}=    Generate Random String    8
    Capture Element Screenshot    data:testid:catalog-scatter-plot    check_${key}.png
    # click the plot button in the catalog scatter plot widget
    Click Element    data:testid:catalog-plot-widget-plot-button
    Capture Element Screenshot    data:testid:catalog-scatter-plot    check2_${key}.png
    # click the x dropdown menu in the catalog scatter plot widget to select DEC_d
    Click Element    data:testid:catalog-plot-widget-x-dropdown
    Click Element    //a[contains(., "DEC_d")]
    Capture Element Screenshot    data:testid:catalog-scatter-plot    check3_${key}.png

    # click the statistic source dropdown menu to select ANG_DIST
    Click Element    data:testid:catalog-plot-widget-stat-dropdown
    Click Element    //a[contains(., "ANG_DIST")]
    # mouse over the scatter plot element
    Mouse Over    data:testid:catalog-scatter-plot
    # check the context in the info field of the scatter plot widget
    Element Should Contain    data:testid:catalog-plot-info    DEC_d: 2.21986, RA_d: 150.08929
    Element Should Contain    data:testid:catalog-plot-info    ANG_DIST - count: 20000, valid count: 20000, mean: 2.9599e+2, rms: 3.1643e+2, stddev: 1.1191e+2, min: 1.2400e+0, max: 4.6845e+2

    # click the linear fit button in the catalog scatter plot widget
    Click Element    data:testid:catalog-plot-widget-fit-button
    Capture Element Screenshot    data:testid:catalog-scatter-plot    check4_${key}.png

    # close the catalog file and check the state of the scatter plot widget
    Click Element    ${CATALOG_WIDGET_CLOSE_BUTTON}
    Element Should Contain    data:testid:catalog-plot-0-header-title    Catalog 2D scatter
    Element Should Contain    data:testid:catalog-plot-0-content    No catalog file loaded

    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    281,90,643,134
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    281,90,643,130
    PNG Images Should Be Different    check_${key}.png    check2_${key}.png
    PNG Images Should Be Different    check_${key}.png    check3_${key}.png
    PNG Images Should Be Different    check_${key}.png    check4_${key}.png
    PNG Images Should Be Different    check2_${key}.png    check3_${key}.png
    PNG Images Should Be Different    check2_${key}.png    check4_${key}.png
    PNG Images Should Be Different    check3_${key}.png    check4_${key}.png
    
    Remove Files    check_${key}.png    check2_${key}.png    check3_${key}.png    check4_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Catalog Rendering As Histogram Plot
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    cosmos_spitzer3.6micron.fits
    Load Catalog File    cosmos_0_simbad.xml
    # dock the catalog widget and close widgets to create more space
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${IMAGE_LIST_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    # enable histogram plot
    Click Element    ${CATALOG_WIDGET_RENDERING_TYPE_DROPDOWN}
    Click Element    //a[contains(., "Histogram")]
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_X_DROPDOWN}
    Click Element    //a[contains(., "ANG_DIST")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}

    ${key}=    Generate Random String    8
    Capture Element Screenshot    data:testid:catalog-histogram-plot    check_${key}.png
    # click the plot button in the catalog histogram plot widget
    Click Element    data:testid:catalog-plot-widget-plot-button
    # set the bins from 8 to 80
    Clear Input Field    data:testid:catalog-plot-widget-bin-input
    Input Text    data:testid:catalog-plot-widget-bin-input    80
    Click Element    //*[normalize-space(text())='Log scale']    
    Capture Element Screenshot    data:testid:catalog-histogram-plot    check2_${key}.png
    # click the x dropdown menu in the catalog histogram plot widget to select DEC_d 
    Click Element    data:testid:catalog-plot-widget-x-dropdown
    Click Element    //a[contains(., "DEC_d")]
    Capture Element Screenshot    data:testid:catalog-histogram-plot    check3_${key}.png
    
    # mouse over the histogram plot element
    Mouse Over    data:testid:catalog-histogram-plot
    # click the statistic source dropdown menu to select DEC_d
    Click Element    data:testid:catalog-plot-widget-stat-dropdown
    Click Element    //a[contains(., "DEC_d")]
    # check the context in the info field of the catalog histogram plot widget
    Element Should Contain    data:testid:catalog-plot-info    DEC_d: 2.22389574725, Count: 342
    Element Should Contain    data:testid:catalog-plot-info    DEC_d - count: 20000, valid count: 20000, mean: 2.2492e+0, rms: 2.2500e+0, stddev: 6.0720e-2, min: 2.1053e+0, max: 2.3650e+0

    # close the catalog file and check the state of the histogram plot widget
    Click Element    ${CATALOG_WIDGET_CLOSE_BUTTON}
    Element Should Contain    data:testid:catalog-plot-0-header-title    Catalog Histogram
    Element Should Contain    data:testid:catalog-plot-0-content    No catalog file loaded

    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    288,122,364,58
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    288,122,364,56
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    89,93,232,41
    PNG Two Pixels Should Not Have Matched RGBA    check2_${key}.png    89,93,232,39
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    89,69,232,35
    PNG Two Pixels Should Not Have Matched RGBA    check3_${key}.png    89,69,232,33
    PNG Images Should Be Different    check_${key}.png    check2_${key}.png
    PNG Images Should Be Different    check_${key}.png    check2_${key}.png
    PNG Images Should Be Different    check_${key}.png    check3_${key}.png
    PNG Images Should Be Different    check2_${key}.png    check3_${key}.png
    
    Remove Files    check_${key}.png    check2_${key}.png    check3_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Linked Catalog Visualization
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    cosmos_spitzer3.6micron.fits
    Mouse Over    ${VIEWER_DIV}
    Load Catalog File    cosmos_0_simbad.xml
    # dock the catalog widget and close widgets to create more space
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${IMAGE_LIST_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    # set up image overlay, scatter plot and histogram plot
    # plot image overlay with x=RA_d and y=DEC_d
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_X_DROPDOWN}
    Click Element    //a[contains(., "RA_d")]
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_Y_DROPDOWN}
    Click Element    //a[contains(., "DEC_d")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}

    # plot scatter plot with x=RA_d
    Click Element    ${CATALOG_WIDGET_RENDERING_TYPE_DROPDOWN}
    Click Element    //a[contains(., "2D scatter")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    data:testid:catalog-scatter-plot    check_scatter_${key}.png

    # plot histogram plot with x=RA_d
    Click Element    ${CATALOG_WIDGET_RENDERING_TYPE_DROPDOWN}
    Click Element    //a[contains(., "Histogram")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}

    Drag And Drop By Offset    data:testid:catalog-plot-1-header-title    350    0

    Capture Element Screenshot    data:testid:catalog-histogram-plot    check_histogram_${key}.png
    # click the histogram plot element
    Click Element    data:testid:catalog-histogram-plot
    Sleep    0.2
    Capture Element Screenshot    data:testid:catalog-histogram-plot    check_histogram_selected_${key}.png

    # test workspace
    Test Workspace Snapshot    99.855

    # close the catalog histogram plot widget
    Click Element    data:testid:catalog-plot-1-header-close-button
    Capture Element Screenshot    data:testid:catalog-scatter-plot    check_scatter_selected_${key}.png
    # close the catalog scatter plot widget
    Click Element    data:testid:catalog-plot-0-header-close-button

    #Sleep    1
    # check the context in the catalog table
    Element Should Contain    data:testid:filterable-table-192-1    41.5099983215332
    Capture Element Screenshot    ${VIEWER_DIV}    check_image_overlay_selected_${key}.png
    Capture Element Screenshot    css:[class*="catalog-overlay-data-container"]    check_table_selected_${key}.png

    Click Element    ${CATALOG_WIDGET_RESET_BUTTON}
    Element Should Contain    data:testid:filterable-table-0-1    1.2400000095367432
    Capture Element Screenshot    css:[class*="catalog-overlay-data-container"]    check_table_reset_${key}.png
    Capture Element Screenshot    ${VIEWER_DIV}    check_image_overlay_reset_${key}.png

    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_histogram_selected_${key}.png    338,29,338,241
    PNG Two Pixels Should Not Have Matched RGBA    check_histogram_selected_${key}.png    338,29,343,32
    PNG Images Should Be Different    check_histogram_selected_${key}.png    check_histogram_${key}.png
    PNG Two Pixels Should Have Matched RGBA    check_scatter_selected_${key}.png    338,14,338,230
    PNG Two Pixels Should Not Have Matched RGBA    check_scatter_selected_${key}.png    338,14,345,13
    PNG Images Should Be Different    check_scatter_selected_${key}.png    check_scatter_${key}.png
    PNG Images Should Be Different    check_image_overlay_selected_${key}.png    check_image_overlay_reset_${key}.png
    PNG Two Pixels Should Have Matched RGBA    check_table_selected_${key}.png    190,70,190,190
    PNG Two Pixels Should Not Have Matched RGBA    check_table_selected_${key}.png    190,70,190,90
    PNG Images Should Be Different    check_table_selected_${key}.png    check_table_reset_${key}.png

    Remove Files    check_scatter_${key}.png    check_scatter_selected_${key}.png    check_histogram_${key}.png    check_histogram_selected_${key}.png    check_image_overlay_selected_${key}.png    check_image_overlay_reset_${key}.png    check_table_selected_${key}.png    check_table_reset_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Catalog Rendering As Image Overlay With Angular Size Mapping
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    fake_image.fits
    Change Raster Colormap    greys
    Load Catalog File    fake_catalog.fits
    # dock the catalog widget and close widgets to create more space
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${IMAGE_LIST_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0
    # set up a filter
    Input Text     data:testid:filterable-table-filter-input-2    <150.15
    Click Element    data:testid:catalog-filter-button
    # enable catalog image overlay
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    # configure angular size mapping
    Click Element    data:testid:catalog-size-button
    # switch to ellipse marker
    Click Element    data:testid:catalog-settings-shape-dropdown
    Click Element    data:testid:catalog-settings-shape-ellipse-lined
    # switch to angular size mode
    Click Element    //a[contains(., "Angular size")]
    Click Element    data:testid:catalog-settings-major-size-column-dropdown
    Click Element    //a[contains(., "major_axis")]
    Click Element    //*[@id="bp6-tab-panel_catalogSettings_3"]/div/div[2]/div/div/button
    Click Element    //a[contains(., "minor_axis")]
    # size unit to degree
    Click Element    //*[@id="bp6-tab-panel_catalogSettings_3"]/div/div[3]/div/div/button
    Click Element    //a[contains(., "deg")]
    # click the thickness spinbox to increase the thickness of the ellipse shape
    Repeat Keyword    8    Click Element    data:testid:catalog-settings-thickness-input-increment-button
    # set up orientation mapping
    # click the orientation tab
    Click Element    data:testid:catalog-settings-orientation-tab-title
    # click the column dropdown menu to set up orientation mapping with respect to the ANG_DIST column
    Click Element    data:testid:catalog-settings-orientation-column-dropdown
    Click Element    //a[contains(., "pa")]
    # configure color mapping using the dec column
    Click Element    data:testid:catalog-settings-color-tab-title
    Click Element    data:testid:catalog-settings-color-column-dropdown
    Click Element    //*[@id="listbox-19"]/li[3]
    Click Element    //*[@id="bp6-tab-panel_catalogSettings_2"]/div/div[4]/div/div[3]/div/div/button
    Click Element    //*[normalize-space(text())='tab10']
    
    # close the settings dialog
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button

    # center soutce "FAKE-J003"
    Click Element    //*[contains(text(), "FAKE-J003")]
    # zoom in the image view
    Mouse Over    ${VIEWER_DIV}
    Repeat Keyword    3    Click Element    data:testid:zoom-in-button
    # disable source highlight
    Click Element    //*[contains(text(), "FAKE-J003")]

    # take a screenshot
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_diameter_${key}.png

    # switch to radius mode
    Click Element    data:testid:catalog-size-button
    Click Element    data:testid:catalog-settings-axis-type-radius-button
    # close the settings dialog
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    # take a screenshot        
    Capture Element Screenshot    ${VIEWER_DIV}    check_radius_${key}.png

    # check full FOV
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:zoom-out-button
    Click Element    data:testid:zoom-to-fit-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_full_fov_${key}.png

    # check screenshots
    PNG Pixel XY Should Match RGBA    check_diameter_${key}.png    261,197,227,119,194,255
    PNG Pixel XY Should Match RGBA    check_radius_${key}.png    245,171,227,119,194,255
    PNG Pixel XY Should Match RGBA    check_full_fov_${key}.png    260,78,23,190,207,255
    PNG Pixel XY Should Match RGBA    check_full_fov_${key}.png    367,263,214,39,40,255
    Remove Files    check_diameter_${key}.png    check_radius_${key}.png    check_full_fov_${key}.png

    # test workspace
    Test Workspace Snapshot    99.852

    [Teardown]    Kill carta_backend And Close Browser



Catalog Rendering As Image Overlay With Custom Size
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    fake_image.fits
    Change Raster Colormap    greys
    Load Catalog File    fake_catalog.fits
    # dock the catalog widget and close widgets to create more space
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${IMAGE_LIST_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0
    # enable catalog image overlay
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    # configure angular size mapping
    Click Element    data:testid:catalog-size-button
    # increase rendering thickness
    Repeat Keyword    6    Click Element    data:testid:catalog-settings-thickness-input-increment-button
    
    # size in screen pixel
    Input Text    data:testid:catalog-settings-size-input    20
    # close the settings dialog
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    # take a screenshot of the catalog overlay with custom size
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_screen_pixel_${key}.png

    # size in image pixel
    Click Element    data:testid:catalog-size-button
    Input Text    data:testid:catalog-settings-size-input    50
    Click Element   //*[@id="bp6-tab-panel_catalogSettings_3"]/div/div[1]/div/div/div/div/div
    Click Element    //*[normalize-space(text())='image px']
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    Capture Element Screenshot    ${VIEWER_DIV}    check_image_pixel_${key}.png

    # size in arcsecond (skip milliarcsecond test)
    Click Element    data:testid:catalog-size-button
    Click Element   //*[@id="bp6-tab-panel_catalogSettings_3"]/div/div[1]/div/div/div/div/div
    Click Element    //*[@id="listbox-32"]/li[4]
    Input Text    data:testid:catalog-settings-size-input    90
    Click Element    //*[normalize-space(text())='Thickness']
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    Capture Element Screenshot    ${VIEWER_DIV}    check_arcsecond_${key}.png

    # size in arcminute
    Click Element    data:testid:catalog-size-button
    Click Element   //*[@id="bp6-tab-panel_catalogSettings_3"]/div/div[1]/div/div/div/div/div
    Click Element    //*[@id="listbox-41"]/li[5]/a
    Input Text    data:testid:catalog-settings-size-input    2
    Click Element    //*[normalize-space(text())='Thickness']
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    Capture Element Screenshot    ${VIEWER_DIV}    check_arcminute_${key}.png

    # size in degree
    Click Element    data:testid:catalog-size-button
    Click Element   //*[@id="bp6-tab-panel_catalogSettings_3"]/div/div[1]/div/div/div/div/div
    Click Element    //*[@id="listbox-50"]/li[6]
    Input Text    data:testid:catalog-settings-size-input    0.05
    Click Element    //*[normalize-space(text())='Thickness']
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    Capture Element Screenshot    ${VIEWER_DIV}    check_degree_${key}.png

    # verify screenshots
    Set Selenium Speed    0
    PNG Pixel XY Should Match RGBA    check_screen_pixel_${key}.png    260,71,0,163,150,255
    PNG Pixel XY Should Match RGBA    check_image_pixel_${key}.png    260,61,0,163,150,255
    PNG Pixel XY Should Match RGBA    check_arcsecond_${key}.png    260,57,0,163,150,255
    PNG Pixel XY Should Match RGBA    check_arcminute_${key}.png    260,49,0,163,150,255
    PNG Pixel XY Should Match RGBA    check_degree_${key}.png    260,32,0,163,150,255

    Remove Files    check_screen_pixel_${key}.png    check_image_pixel_${key}.png    check_arcsecond_${key}.png    check_arcminute_${key}.png    check_degree_${key}.png
    
    # test workspace
    Mouse Over    ${VIEWER_DIV}
    Test Workspace Snapshot    99.852
    [Teardown]    Kill carta_backend And Close Browser

