*** Settings ***
Documentation     Catalog file loading, sorting, filtering, and rendering tests
Resource          ../resource.robot
#Library    XML
Library           ../utilities/FitsLibrary.py
Library           ../utilities/PixelLibrary.py
Library           ../utilities/CatalogLibrary.py
Library           ../utilities/RegionLibrary.py

*** Variables ***
${MAGIC_INDEX}    17
${MAGIC_INDEX2}    18
# 40 positions in the image of "Load Sky Image", from the lower left to the upper right
${GRID}    ${{[(8 + 12 * (index % 8), 10 + 14 * (index // 8)) for index in range(40)]}}
# positions with space for large markers
${WIDE_GRID}    ${{[(20, 20), (50, 20), (80, 20), (20, 54), (50, 54), (80, 54)]}}
${SETTINGS_PANEL}    //*[contains(@class, "catalog-settings")]
${SCATTER_PLOT}    data:testid:catalog-scatter-plot
${SCATTER_PLOT_EXPORT_BUTTON}    //*[@data-testid="catalog-scatter-plot"]//a[.//*[@data-icon="th"]]
${HISTOGRAM_PLOT}    data:testid:catalog-histogram-plot
# colors of the points and the bars
${POINT_COLOR}    33,93,176
${BAR_COLOR}    33,93,176
# the bars that are not selected, if others are
${UNSELECTED_BAR_COLOR}    140,169,211

# the components of an ASKAP image of the Galactic plane
${SELAVY_CATALOG}    selavy-image.i.GASKAP_GP_OH_A.SB23442.cont.restored.conv.components.xml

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
    Element Text Should Be    data:testid:filterable-table-0-1    50.060001373291016
    Element Should Contain    data:testid:filterable-table-0-2    COSMOS 1611507
    Element Should Contain    data:testid:filterable-table-0-3    Galaxy
    # workaround for Blueprint Table: two duplicated tables are created, and only the second one is interactable
    Click Element    (//label[@data-testid="filterable-table-header-1"])[2]
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of 1732 filtered entries. Total 100000 entries
    Element Text Should Be    data:testid:filterable-table-0-1    50.060001373291016
    Element Should Contain    data:testid:filterable-table-0-2    COSMOS 1611507
    Element Should Contain    data:testid:filterable-table-0-3    Galaxy
    Click Element     (//label[@data-testid="filterable-table-header-1"])[2]
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of 1732 filtered entries. Total 100000 entries
    Element Text Should Be    data:testid:filterable-table-0-1    99.9800033569336
    Element Should Contain    data:testid:filterable-table-0-2    COSMOS 1612741
    Element Should Contain    data:testid:filterable-table-0-3    Galaxy
    Click Element     (//label[@data-testid="filterable-table-header-2"])[2]
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of 1732 filtered entries. Total 100000 entries
    Element Text Should Be    data:testid:filterable-table-0-1    54.189998626708984
    Element Should Contain    data:testid:filterable-table-0-2    2MASS J09583283+0144413
    Element Should Contain    data:testid:filterable-table-0-3    Star

    Click Element    ${CATALOG_WIDGET_RESET_BUTTON}
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of total 100000 entries

    # apply a filter to the OTYPE_S column
    Input Text    data:testid:filterable-table-filter-input-3    SN
    Click Element    ${CATALOG_WIDGET_FILTER_BUTTON}

    # check the context in the filtering info field and the context in the lower table
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of 60 filtered entries. Total 100000 entries
    Element Text Should Be    data:testid:filterable-table-0-1    29.3799991607666
    Element Should Contain    data:testid:filterable-table-0-2    SNLS 07D2kh
    Element Should Contain    data:testid:filterable-table-0-3    SN

    # apply another filter to the ANG_DIST column
    Input Text     data:testid:filterable-table-filter-input-1    50..100
    Click Element    ${CATALOG_WIDGET_FILTER_BUTTON}

    # check the context in the filtering info field and the context in the lower table
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 2 of 2 filtered entries. Total 100000 entries
    Element Text Should Be    data:testid:filterable-table-0-1    58.400001525878906
    Element Should Contain    data:testid:filterable-table-0-2    [RRS2014] COS12Rea
    Element Should Contain    data:testid:filterable-table-0-3    SN

    # test workspace
    Mouse Over    ${VIEWER_DIV}
    # hide MAIN_ID column by setting the toggle to OFF
    Click Element    css:[data-testid="catalog-header-table-switch-2"] + span
    # the text of number fields can shift by a fraction of a pixel, which changes about 0.15% of the page
    Test Workspace Snapshot    99.84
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
    Element Text Should Be    data:testid:filterable-table-0-1    150.116684
    Element Text Should Be    data:testid:filterable-table-0-2    2.235136
    Element Should Contain    data:testid:filterable-table-0-3    NaN

    # show ANG_DIST column by setting the toggle to ON
    Click Element    css:[data-testid="catalog-header-table-switch-1"] + span
    # check the context in the lower table
    Element Text Should Be    data:testid:filterable-table-0-0    1.2400000095367432
    Element Should Contain    data:testid:filterable-table-0-1    Galaxy
    Element Text Should Be    data:testid:filterable-table-0-2    150.116684
    Element Text Should Be    data:testid:filterable-table-0-3    2.235136

    # show TYPED_ID column by setting the toggle to ON
    Click Element    css:[data-testid="catalog-header-table-switch-0"] + span
    # check the context in the lower table
    Element Should Contain    data:testid:filterable-table-0-0    ${EMPTY}
    Element Text Should Be    data:testid:filterable-table-0-1    1.2400000095367432
    Element Should Contain    data:testid:filterable-table-0-2    Galaxy
    Element Text Should Be    data:testid:filterable-table-0-3    150.116684

    # show MAIN_ID column by setting the toggle to ON
    Click Element    css:[data-testid="catalog-header-table-switch-2"] + span
    # check the context in the lower table
    Element Should Contain    data:testid:filterable-table-0-0    ${EMPTY}
    Element Text Should Be    data:testid:filterable-table-0-1    1.2400000095367432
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
    # the text of number fields can shift by a fraction of a pixel, which changes about 0.15% of the page
    Test Workspace Snapshot    99.84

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
    # the heights of two bars in each plot. The pixels are a few pixels below and above the tops, because the size of the plot area can change
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    326,140,402,72
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    326,140,326,118
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    402,72,402,46
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    89,106,232,50
    PNG Two Pixels Should Not Have Matched RGBA    check2_${key}.png    89,106,89,86
    PNG Two Pixels Should Not Have Matched RGBA    check2_${key}.png    232,50,232,30
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    89,78,232,43
    PNG Two Pixels Should Not Have Matched RGBA    check3_${key}.png    89,78,89,58
    PNG Two Pixels Should Not Have Matched RGBA    check3_${key}.png    232,43,232,23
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

    # test workspace. This can fail because of an issue of CARTA: the workspace has the position to which the catalog table is
    # scrolled, but the table often starts at the first row after the workspace is opened
    Test Workspace Snapshot    99.855

    # close the catalog histogram plot widget
    Click Element    data:testid:catalog-plot-1-header-close-button
    Capture Element Screenshot    data:testid:catalog-scatter-plot    check_scatter_selected_${key}.png
    # close the catalog scatter plot widget
    Click Element    data:testid:catalog-plot-0-header-close-button

    #Sleep    1
    # check the context in the catalog table
    Element Text Should Be    data:testid:filterable-table-192-1    41.5099983215332
    Capture Element Screenshot    ${VIEWER_DIV}    check_image_overlay_selected_${key}.png
    Capture Element Screenshot    css:[class*="catalog-overlay-data-container"]    check_table_selected_${key}.png

    Click Element    ${CATALOG_WIDGET_RESET_BUTTON}
    Wait Until Element Contains    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    of total 20000 entries
    # the table was scrolled to the selected sources, and stays scrolled. Only the visible rows are in the page
    Execute Javascript    document.querySelectorAll('[class*="catalog-overlay-data-container"] .bp6-table-quadrant-scroll-container').forEach(table => {table.scrollTop = 0})
    Wait Until Element Contains    data:testid:filterable-table-0-1    1.2400000095367432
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
    # the text of number fields can shift by a fraction of a pixel, which changes about 0.15% of the page
    Test Workspace Snapshot    99.84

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
    Fill Input Field    data:testid:catalog-settings-size-input    20
    # close the settings dialog
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    # take a screenshot of the catalog overlay with custom size
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_screen_pixel_${key}.png

    # size in image pixel
    Click Element    data:testid:catalog-size-button
    Fill Input Field    data:testid:catalog-settings-size-input    50
    Click Element    //*[normalize-space(text())='Thickness']
    Click Element   //*[@id="bp6-tab-panel_catalogSettings_3"]/div/div[1]/div/div/div/div/div
    Click Element    //*[normalize-space(text())='image px']
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    Capture Element Screenshot    ${VIEWER_DIV}    check_image_pixel_${key}.png

    # size in arcsecond (skip milliarcsecond test)
    Click Element    data:testid:catalog-size-button
    Click Element   //*[@id="bp6-tab-panel_catalogSettings_3"]/div/div[1]/div/div/div/div/div
    Click Element    //*[@id="listbox-32"]/li[4]
    Fill Input Field    data:testid:catalog-settings-size-input    90
    Click Element    //*[normalize-space(text())='Thickness']
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    Capture Element Screenshot    ${VIEWER_DIV}    check_arcsecond_${key}.png

    # size in arcminute
    Click Element    data:testid:catalog-size-button
    Click Element   //*[@id="bp6-tab-panel_catalogSettings_3"]/div/div[1]/div/div/div/div/div
    Click Element    //*[@id="listbox-41"]/li[5]/a
    Fill Input Field    data:testid:catalog-settings-size-input    2
    Click Element    //*[normalize-space(text())='Thickness']
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    Capture Element Screenshot    ${VIEWER_DIV}    check_arcminute_${key}.png

    # size in degree
    Click Element    data:testid:catalog-size-button
    Click Element   //*[@id="bp6-tab-panel_catalogSettings_3"]/div/div[1]/div/div/div/div/div
    Click Element    //*[@id="listbox-50"]/li[6]
    Fill Input Field    data:testid:catalog-settings-size-input    0.05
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
    Test Workspace Snapshot    99.555
    [Teardown]    Kill carta_backend And Close Browser

Number Filters
    [Documentation]    Check the rows for all comparison operators. A range with two dots excludes its limits, and one with three dots includes them.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${values}=    Evaluate    [((7 * index) % 40 - 20) / 10 for index in range(40)]
    Load Sky Catalog    values.vot    ${GRID}    ${{['value double']}}    ${{[[value] for value in $values]}}
    FOR    ${filter}    ${condition}    IN
    ...    ==0.5    x == 0.5
    ...    !=0.5    x != 0.5
    ...    <-0.5    x < -0.5
    ...    <=-0.5    x <= -0.5
    ...    >1.2    x > 1.2
    ...    >=1.2    x >= 1.2
    ...    0.5..1    0.5 < x < 1
    ...    0.5...1    0.5 <= x <= 1
    ...    1..0.5    0.5 < x < 1
    ...    -1.5...-1    -1.5 <= x <= -1
        ${expected}=    Evaluate    [x for x in $values if eval($condition, {'x': x})]
        Enter Column Filter    value    ${filter}
        Click Element    ${CATALOG_WIDGET_FILTER_BUTTON}
        Filtered Column Should Be    value    ${expected}    40
    END
    # only the filtered sources are plotted
    Dock Catalog Widget
    Enter Column Filter    value    >=1.2
    Click Element    ${CATALOG_WIDGET_FILTER_BUTTON}
    Filtered Column Should Be    value    ${{[x for x in $values if x >= 1.2]}}    40
    Plot Catalog
    Sources Should Be At    ${{[position for position, value in zip($GRID, $values) if value >= 1.2]}}
    Click Element    ${CATALOG_WIDGET_RESET_BUTTON}
    Catalog Info Should Be    Showing 1 to 40 of total 40 entries
    Catalog Column Should Be    value    @{values}[:8]
    [Teardown]    Teardown Load Image Test

Text And Boolean Filters
    [Documentation]    A text filter finds a part of the text, and distinguishes capital letters. The filters of several columns are combined.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${rows}=    Evaluate    [[('Star', 'star', 'Galaxy')[index % 3] + f'_{index:02d}', 'TF'[index % 4 == 0]] for index in range(40)]
    Load Sky Catalog    texts.vot    ${GRID}    ${{['name char', 'flag boolean']}}    ${rows}
    FOR    ${name}    ${flag}    ${condition}    IN
    ...    Star    ${EMPTY}    'Star' in name
    ...    star    ${EMPTY}    'star' in name
    ...    tar_1    ${EMPTY}    'tar_1' in name
    ...    ${EMPTY}    true    flag == 'T'
    ...    ${EMPTY}    F    flag == 'F'
    ...    Galaxy    false    'Galaxy' in name and flag == 'F'
        ${expected}=    Evaluate    [name for name, flag in $rows if eval($condition, {'name': name, 'flag': flag})]
        IF    $name    Enter Column Filter    name    ${name}
        IF    $flag    Enter Column Filter    flag    ${flag}
        Click Element    ${CATALOG_WIDGET_FILTER_BUTTON}
        Filtered Column Should Be    name    ${expected}    40
        Click Element    ${CATALOG_WIDGET_RESET_BUTTON}
        Catalog Info Should Be    Showing 1 to 40 of total 40 entries
    END
    [Teardown]    Teardown Load Image Test

Sorting Of Catalog Table
    [Documentation]    A click on the name of a column sorts the rows in ascending order, the next one in descending order.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${values}=    Evaluate    [((7 * index) % 40 - 20) / 10 for index in range(40)]
    ${names}=    Evaluate    [f'Source {(11 * index) % 40:02d}' for index in range(40)]
    Load Sky Catalog    values.vot    ${GRID}    ${{['value double', 'name char']}}    ${{list(zip($values, $names))}}
    FOR    ${column}    ${data}    IN    value    ${values}    name    ${names}
        Click Column Header    ${column}
        Catalog Column Should Be    ${column}    @{{sorted($data)[:8]}}
        Click Column Header    ${column}
        Catalog Column Should Be    ${column}    @{{sorted($data, reverse=True)[:8]}}
    END
    # the rows of the other columns are sorted together
    Click Column Header    value
    Catalog Column Should Be    name    @{{[name for value, name in sorted(zip($values, $names))][:8]}}
    # a filter keeps the order
    Enter Column Filter    value    >0
    Click Element    ${CATALOG_WIDGET_FILTER_BUTTON}
    Filtered Column Should Be    value    ${{sorted(value for value in $values if value > 0)}}    40
    [Teardown]    Teardown Load Image Test

Order Of Rows After Sorting
    [Documentation]    This test fails because of an issue of CARTA: after the third click on the name of a column, the icon shows that the
    ...    table is not sorted, but the rows are in ascending order instead of the order of the file.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${values}=    Evaluate    [((7 * index) % 40 - 20) / 10 for index in range(40)]
    Load Sky Catalog    values.vot    ${GRID}    ${{['value double']}}    ${{[[value] for value in $values]}}
    Catalog Column Should Be    value    @{values}[:8]
    Click Column Header    value
    Catalog Column Should Be    value    @{{sorted($values)[:8]}}
    Click Column Header    value
    Catalog Column Should Be    value    @{{sorted($values, reverse=True)[:8]}}
    Click Column Header    value
    ${index}=    Show Catalog Column    value
    Wait Until Page Contains Element    css:[data-testid="filterable-table-header-${index}"] .sort-icon.inactive
    Catalog Column Should Be    value    @{values}[:8]
    [Teardown]    Teardown Load Image Test


Maximum Number Of Catalog Rows
    [Documentation]    Only the first rows are plotted.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    Load Sky Catalog    grid.vot    ${GRID}
    Dock Catalog Widget
    Plot Catalog
    Sources Should Be At    ${GRID}
    FOR    ${number}    IN    15    40
        Fill Input Field    css:.catalog-max-rows input    ${number}
        Plot Catalog
        Sources Should Be At    ${{$GRID[:${number}]}}
    END
    [Teardown]    Teardown Load Image Test

Selection Of Sources
    [Documentation]    Select sources in the table, also several with the modifier keys, and on the image. The selected sources have another color.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    Load Sky Catalog    grid.vot    ${GRID}    ${{['number int']}}    ${{[[index] for index in range(40)]}}
    Dock Catalog Widget
    Plot Catalog
    ${modifier}=    Evaluate    '\\ue03d' if sys.platform == 'darwin' else '\\ue009'    modules=sys
    Click Catalog Row    3
    # the image is moved, so that the source is in the center
    Sources Should Be At    ${{[(49.5, 39.5)]}}    color=${SELECTED_SOURCE_COLOR}
    Zoom Image To Fit
    Selected Sources Should Be    3
    Click Catalog Row    2
    Zoom Image To Fit
    Selected Sources Should Be    2
    # add single rows, and all rows up to another one
    Click Catalog Row    5    ${modifier}
    Zoom Image To Fit
    Selected Sources Should Be    2    5
    Click Catalog Row    7    \\ue008
    Zoom Image To Fit
    Selected Sources Should Be    2    5    6    7
    # select the closest source on the image
    Mouse Over    ${STAGE}
    Click Element    data:testid:toolbar-catalog-selection-button
    FOR    ${index}    IN    12    33
        Click On Image    ${{($GRID[${index}][0] + 1, $GRID[${index}][1] - 1)}}
        Selected Sources Should Be    ${index}
    END
    # a double click removes the selection
    Double Click Element    ${STAGE}
    Selected Sources Should Be
    [Teardown]    Teardown Load Image Test

Shape And Size Of Markers
    [Documentation]    The size of a circle, a rhombus and a cross is the width in pixels of the screen, and the one of a box and an X is the diagonal.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    Load Sky Catalog    grid.vot    ${WIDE_GRID}
    Dock Catalog Widget
    Plot Catalog
    Sources Should Be At    ${WIDE_GRID}    ${{[10] * 6}}
    # shape and size of the marker, and its width
    FOR    ${shape}    ${size}    ${width}    IN
    ...    circle-lined    30    30
    ...    circle-filled    18    18
    ...    box-lined    40    40 / math.sqrt(2)
    ...    rhomb-lined    36    36
    ...    cross-filled    30    30
    ...    x-filled    40    40 / math.sqrt(2)
        Open Marker Settings    size
        Click Element    data:testid:catalog-settings-shape-dropdown
        Click Element    data:testid:catalog-settings-shape-${shape}
        Fill Input Field    data:testid:catalog-settings-size-input    ${size}
        Close Marker Settings
        ${width}=    Evaluate    ${width}    modules=math
        Sources Should Be At    ${WIDE_GRID}    ${{[${width}] * 6}}    tolerance=3
    END
    # thickness of the line
    Open Marker Settings    size
    Click Element    data:testid:catalog-settings-shape-dropdown
    Click Element    data:testid:catalog-settings-shape-circle-lined
    FOR    ${thickness}    IN    2    8
        Fill Input Field    data:testid:catalog-settings-thickness-input    ${thickness}
        Wait Until Keyword Succeeds    6x    0.5s    Check Marker Shape    ${WIDE_GRID}[3]    circle-lined    40    ${thickness}
    END
    [Teardown]    Teardown Load Image Test

Marker Size From Column
    [Documentation]    The diameter depends linearly, or on the square root, on the values of a column between the clip values. The area is checked at both ends of the range. A source without a value has the default size.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${values}=    Create List    ${0}    ${2}    ${4}    ${6}    ${10}    ${{float('nan')}}
    Load Sky Catalog    sizes.vot    ${WIDE_GRID}    ${{['value double']}}    ${{[[value] for value in $values]}}
    Dock Catalog Widget
    Plot Catalog
    Open Marker Settings    size
    Select In Dropdown    catalog-settings-major-size-column-dropdown    value
    Fill Setting    Size min    10
    Fill Setting    Size max    50
    Close Marker Settings
    ${sizes}=    Get Linear Scale    ${values}[:5]    0    10    10    50
    Sources Should Be At    ${WIDE_GRID}    ${{[*$sizes, 10]}}    tolerance=2
    # values outside of the clip values have the smallest or the largest size
    Open Marker Settings    size
    Fill Setting    Clip min    2
    Fill Setting    Clip max    6
    Close Marker Settings
    ${sizes}=    Get Linear Scale    ${values}[:5]    2    6    10    50
    Sources Should Be At    ${WIDE_GRID}    ${{[*$sizes, 10]}}    tolerance=2
    Open Marker Settings    size
    Fill Setting    Clip min    0
    Fill Setting    Clip max    10
    Select Setting    Scaling    Square root
    Close Marker Settings
    ${sizes}=    Get Linear Scale    ${{[math.sqrt(value / 10) for value in $values[:5]]}}    0    1    10    50
    Sources Should Be At    ${WIDE_GRID}    ${{[*$sizes, 10]}}    tolerance=2
    # the smallest and the largest area in square pixels
    Open Marker Settings    size
    Click Element    ${SETTINGS_PANEL}//a[normalize-space()="Area"]
    Fill Setting    Size max    2000
    Fill Setting    Size min    400
    Fill Setting    Clip min    4
    Fill Setting    Clip max    6
    Close Marker Settings
    ${small}    ${large}=    Evaluate    [2 * math.sqrt(area / math.pi) for area in (400, 2000)]    modules=math
    Sources Should Be At    ${WIDE_GRID}    ${{[$small, $small, $small, $large, $large, None]}}    tolerance=2
    [Teardown]    Teardown Load Image Test

Marker Color From Column
    [Documentation]    The colors depend linearly on the values of a column between the clip values. The color map is gray, so the brightness is the fraction of the range.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${values}=    Create List    ${1}    ${2}    ${3}    ${4}    ${5}    ${6}
    Load Sky Catalog    colors.vot    ${WIDE_GRID}    ${{['value double']}}    ${{[[value] for value in $values]}}
    Dock Catalog Widget
    Plot Catalog
    Open Marker Settings    size
    Click Element    data:testid:catalog-settings-shape-dropdown
    Click Element    data:testid:catalog-settings-shape-circle-filled
    Fill Input Field    data:testid:catalog-settings-size-input    30
    Click Element    data:testid:catalog-settings-color-tab-title
    Select In Dropdown    catalog-settings-color-column-dropdown    value
    ${colormap}=    Set Variable    css:[data-testid="catalog-settings-color-tab"] [data-testid="colormap-dropdown"]
    Click Element    ${colormap}
    Scroll Element Into View    //*[normalize-space(text())="gray"]
    Click Element    //*[normalize-space(text())="gray"]
    Close Marker Settings
    Brightness Of Markers Should Be    ${values}    1    6
    Open Marker Settings    color
    Fill Setting    Clip min    2
    Fill Setting    Clip max    4
    Close Marker Settings
    Brightness Of Markers Should Be    ${values}    2    4
    Open Marker Settings    color
    Click Element    css:[data-testid="catalog-settings-invert-colormap-toggle"] + *
    Close Marker Settings
    Brightness Of Markers Should Be    ${values}    4    2
    [Teardown]    Teardown Load Image Test

Angular Size And Orientation Of Markers
    [Documentation]    The axes of the ellipses are in arcsec, and a pixel of the image has 3.6 arcsec. The position angle is from the north to the east, which is on the left.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    # major axis, minor axis and position angle
    ${ellipses}=    Create List    ${{(48, 48, 0)}}    ${{(60, 30, 0)}}    ${{(60, 30, 90)}}    ${{(60, 24, 30)}}    ${{(54, 27, 120)}}    ${{(36, 18, 45)}}
    Load Sky Catalog    ellipses.vot    ${WIDE_GRID}    ${{['major double arcsec', 'minor double arcsec', 'pa double deg']}}    ${ellipses}
    Dock Catalog Widget
    Plot Catalog
    Open Marker Settings    size
    Click Element    ${SETTINGS_PANEL}//a[normalize-space()="Angular size"]
    Fill Input Field    data:testid:catalog-settings-thickness-input    4
    Select In Dropdown    catalog-settings-major-size-column-dropdown    major
    Close Marker Settings
    # circles with the diameter of the major axis
    Markers Should Be Ellipses    ${{[(major, major, 0) for major, minor, angle in $ellipses]}}
    # the column has the radius of the axis
    Open Marker Settings    size
    Click Element    data:testid:catalog-settings-axis-type-radius-button
    Close Marker Settings
    Markers Should Be Ellipses    ${{[(2 * major, 2 * major, 0) for major, minor, angle in $ellipses]}}
    Open Marker Settings    size
    Click Element    data:testid:catalog-settings-axis-type-diameter-button
    Click Element    data:testid:catalog-settings-shape-dropdown
    Click Element    data:testid:catalog-settings-shape-ellipse-lined
    Select Setting    Minor    minor
    Click Element    data:testid:catalog-settings-orientation-tab-title
    Select In Dropdown    catalog-settings-orientation-column-dropdown    pa
    Close Marker Settings
    Markers Should Be Ellipses    ${ellipses}
    [Teardown]    Teardown Load Image Test

Scatter Plot Of Catalog Columns
    [Documentation]    Check the statistics, the exported data with the linear fit, and the selection of sources in a box.
    [Setup]    Run Keywords    Use Private Download Folder    AND    Setup Generated Image Test
    Load Sky Image
    ${x}=    Evaluate    [float(index) for index in range(40)]
    ${y}=    Evaluate    [2 * x + 3 + 5 * math.sin(x) for x in $x]    modules=math
    # the rectangle of the test needs the first and the last source in the corners of the plot
    ${y}=    Evaluate    [-10.0, *$y[1:-1], 100.0]
    Load Sky Catalog    plot.vot    ${GRID}    ${{['x double', 'y double']}}    ${{list(zip($x, $y))}}
    Dock Catalog Widget
    Plot Catalog
    Select In Dropdown    catalog-rendering-type-dropdown    2D scatter
    Select In Dropdown    catalog-rendering-column-x-dropdown    x
    Select In Dropdown    catalog-rendering-column-y-dropdown    y
    Plot Catalog
    Wait Until Page Contains Element    ${SCATTER_PLOT}
    Select In Dropdown    catalog-plot-widget-stat-dropdown    y
    ${statistics}=    Get Column Statistics    ${y}
    Wait Until Element Contains    data:testid:catalog-plot-info    y - ${statistics}
    Click Element    data:testid:catalog-plot-widget-fit-button
    Exported Scatter Plot Should Be    ${x}    ${y}
    # the area of the plot is found by the points of the sources in its corners
    Mouse Over    ${CATALOG_WIDGET_FILTER_BUTTON}
    Capture Element Screenshot    ${SCATTER_PLOT}    ${TEST_FOLDER}/plot.png
    ${bounds}=    Get Bounds Of Color    ${TEST_FOLDER}/plot.png    ${POINT_COLOR}
    IF    $bounds
        Drag In Plot    ${bounds}    ${{(9.5 / 39, 0)}}    ${{(20.5 / 39, 0.9)}}
        ${selected}=    Evaluate    [index for index in range(10, 21) if $y[index] < -10 + 0.9 * 110]
        Close Catalog Plot
        Selected Sources Should Be    @{selected}
        # hide the other sources on the image and in the table
        Plot Catalog
        Click Element    css:[data-testid="catalog-plot-selected-only-switch"] + *
        Catalog Info Should Be    Showing 1 to ${{len($selected)}} of total 40 entries
        Close Catalog Plot
        Sources Should Be At    ${{[]}}    minimum_size=7
        Sources Should Be At    ${{[$GRID[index] for index in $selected]}}    color=${SELECTED_SOURCE_COLOR}
    END
    [Teardown]    Run Keywords    Teardown Load Image Test    AND    Remove Private Download Folder

Lasso Selection In Scatter Plot
    [Documentation]    Draw an area in the shape of an L around some points. The points between its two arms are not selected.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    # 8 x 5 points, one unit apart
    Load Sky Catalog    plot.vot    ${GRID}    ${{['x double', 'y double']}}    ${{[(index % 8, index // 8) for index in range(40)]}}
    Dock Catalog Widget
    Plot Catalog
    Select In Dropdown    catalog-rendering-type-dropdown    2D scatter
    Select In Dropdown    catalog-rendering-column-x-dropdown    x
    Select In Dropdown    catalog-rendering-column-y-dropdown    y
    Plot Catalog
    Wait Until Page Contains Element    ${SCATTER_PLOT}
    Mouse Over    ${CATALOG_WIDGET_FILTER_BUTTON}
    Capture Element Screenshot    ${SCATTER_PLOT}    ${TEST_FOLDER}/plot.png
    ${bounds}=    Get Bounds Of Color    ${TEST_FOLDER}/plot.png    ${POINT_COLOR}
    Skip If    $bounds is None    The position of the points is unknown without pixel testing.
    Mouse Over    ${SCATTER_PLOT}
    Click Element    data:testid:catalog-scatter-lasso-button
    ${corners}=    Evaluate    [(0.5, 0.5), (5.5, 0.5), (5.5, 1.5), (2.5, 1.5), (2.5, 3.5), (0.5, 3.5), (0.5, 0.5)]
    Draw In Plot    ${bounds}    ${{[(x / 7, y / 4) for x, y in $corners]}}
    Close Catalog Plot
    Selected Sources Should Be    9    10    11    12    13    17    18    25    26
    [Teardown]    Teardown Load Image Test

Histogram Of Catalog Column
    [Documentation]    Check the number of sources in each bin, the statistics, and the selection of the sources of a bar.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${values}=    Evaluate    [(index % 7) ** 2 + index / 10 for index in range(40)]
    Load Sky Catalog    plot.vot    ${GRID}    ${{['value double']}}    ${{[[value] for value in $values]}}
    Dock Catalog Widget
    Plot Catalog
    Select In Dropdown    catalog-rendering-type-dropdown    Histogram
    Select In Dropdown    catalog-rendering-column-x-dropdown    value
    Plot Catalog
    Wait Until Page Contains Element    ${HISTOGRAM_PLOT}
    Select In Dropdown    catalog-plot-widget-stat-dropdown    value
    ${statistics}=    Get Column Statistics    ${values}
    Wait Until Element Contains    data:testid:catalog-plot-info    value - ${statistics}
    # the default number of bins is the square root of the number of sources
    Textfield Value Should Be    data:testid:catalog-plot-widget-bin-input    7
    Bins Of Histogram Should Be    ${values}    7
    Fill Input Field    data:testid:catalog-plot-widget-bin-input    4
    Bins Of Histogram Should Be    ${values}    4
    # select the sources of the third bar
    ${counts}    ${edges}=    Evaluate    numpy.histogram($values, bins=4)    modules=numpy
    Hover Over Bin    2    4
    Click Element At Mouse
    Close Catalog Plot
    Selected Sources Should Be    @{{[index for index, value in enumerate($values) if $edges[2] <= value < $edges[3]]}}
    [Teardown]    Teardown Load Image Test

Workspace With Catalog
    [Documentation]    The filter, the order of the rows and the markers are the same after loading a workspace.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${values}=    Evaluate    [((7 * index) % 40 - 20) / 10 for index in range(40)]
    Load Sky Catalog    values.vot    ${GRID}    ${{['value double']}}    ${{[[value] for value in $values]}}
    Dock Catalog Widget
    Enter Column Filter    value    >=1.2
    Click Element    ${CATALOG_WIDGET_FILTER_BUTTON}
    ${expected}=    Evaluate    [x for x in $values if x >= 1.2]
    Filtered Column Should Be    value    ${expected}    40
    Click Column Header    value
    Catalog Column Should Be    value    @{{sorted($expected)}}
    Plot Catalog
    Open Marker Settings    size
    Click Element    data:testid:catalog-settings-shape-dropdown
    Click Element    data:testid:catalog-settings-shape-circle-filled
    Fill Input Field    data:testid:catalog-settings-size-input    24
    Close Marker Settings
    ${positions}=    Evaluate    [position for position, value in zip($GRID, $values) if value >= 1.2]
    Sources Should Be At    ${positions}    ${{[24] * len($positions)}}
    Save Workspace And Reload Page    tmp_catalog
    Load Workspace    catalog
    Wait Until Page Contains    Catalog : values.vot
    Filtered Column Should Be    value    ${{sorted($expected)}}    40
    Sources Should Be At    ${positions}    ${{[24] * len($positions)}}
    [Teardown]    Teardown Load Image Test

Filters In Scientific Notation
    [Documentation]    An operator can be followed by a number in scientific notation, such as "<1e0" and ">1.5e1".
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${values}=    Evaluate    [index / 2 for index in range(40)]
    Load Sky Catalog    values.vot    ${GRID}    ${{['value double']}}    ${{[[value] for value in $values]}}
    # this notation works in a range
    FOR    ${filter}    ${condition}    IN
    ...    1e0...2.5e0    1 <= x <= 2.5
    ...    >1.5e1    x > 15
    ...    <1e0    x < 1
        ${expected}=    Evaluate    [x for x in $values if eval($condition, {'x': x})]
        Enter Column Filter    value    ${filter}
        Click Element    ${CATALOG_WIDGET_FILTER_BUTTON}
        Filtered Column Should Be    value    ${expected}    40
    END
    [Teardown]    Teardown Load Image Test

Text Filter After Filter Without Matches
    [Documentation]    This test fails because of an issue of CARTA: the second filter is not used, and the table stays empty until the filters are reset.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${names}=    Evaluate    [f'Source {index:02d}' for index in range(40)]
    Load Sky Catalog    names.vot    ${GRID}    ${{['name char']}}    ${{[[name] for name in $names]}}
    Enter Column Filter    name    Star
    Click Element    ${CATALOG_WIDGET_FILTER_BUTTON}
    Wait Until Element Contains    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 0 to 0
    Enter Column Filter    name    Source 1
    Click Element    ${CATALOG_WIDGET_FILTER_BUTTON}
    Filtered Column Should Be    name    ${{$names[10:20]}}    40
    [Teardown]    Teardown Load Image Test

Selected Sources Only
    [Documentation]    The switch "Selected only" hides the other sources in the table and on the image. It works together with a filter and a sorted column, and
    ...                it follows a new selection.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${values}=    Evaluate    [(7 * index) % 40 for index in range(40)]
    Load Sky Catalog    plot.vot    ${GRID}    ${{['value double', 'name char']}}    ${{[(value, f'Source {value}') for value in $values]}}
    Dock Catalog Widget
    Enter Column Filter    value    >=10
    Click Element    ${CATALOG_WIDGET_FILTER_BUTTON}
    Click Column Header    value
    Click Column Header    value
    Filtered Column Should Be    value    ${{list(range(39, 9, -1))}}    40
    Plot Catalog
    Select In Dropdown    catalog-rendering-type-dropdown    Histogram
    Select In Dropdown    catalog-rendering-column-x-dropdown    value
    Plot Catalog
    Wait Until Page Contains Element    ${HISTOGRAM_PLOT}
    Select In Dropdown    catalog-plot-widget-stat-dropdown    value
    Fill Input Field    data:testid:catalog-plot-widget-bin-input    3
    Click Element    css:[data-testid="catalog-plot-selected-only-switch"] + *
    # there is no selection yet
    Catalog Info Should Be    Showing 1 to 30 of 30 filtered entries. Total 40 entries
    # the bars have the values from 10 to 19, from 20 to 29, and from 30 to 39
    FOR    ${bar}    ${first}    ${color}    IN    1    20    ${BAR_COLOR}    0    10    ${UNSELECTED_BAR_COLOR}
        ${selected}=    Evaluate    [float(value) for value in range(${first} + 9, ${first} - 1, -1)]
        Hover Over Bin    ${bar}    3    ${color}
        Click Element At Mouse
        Catalog Info Should Be    Showing 1 to 10 of 30 filtered entries. Total 40 entries
        Catalog Column Should Be    value    @{selected}[:8]
        Catalog Column Should Be    name    @{{[f'Source {value:.0f}' for value in $selected[:8]]}}
        ${statistics}=    Get Column Statistics    ${selected}
        Wait Until Element Contains    data:testid:catalog-plot-info    value - ${statistics}
    END
    Close Catalog Plot
    ${positions}=    Evaluate    [position for position, value in zip($GRID, $values) if value in $selected]
    Sources Should Be At    ${{[]}}    minimum_size=7
    Sources Should Be At    ${positions}    color=${SELECTED_SOURCE_COLOR}
    # show the others again. The selection stays
    Plot Catalog
    Click Element    css:[data-testid="catalog-plot-selected-only-switch"] + *
    Catalog Info Should Be    Showing 1 to 30 of 30 filtered entries. Total 40 entries
    Close Catalog Plot
    Sources Should Be At    ${positions}    color=${SELECTED_SOURCE_COLOR}
    Sources Should Be At    ${{[position for position, value in zip($GRID, $values) if value >= 20]}}    minimum_size=7
    [Teardown]    Teardown Load Image Test

Catalogs Of Source Finders
    [Documentation]    The catalogs of Selavy, which ASKAP uses, and of SoFiA have the positions in several columns. The columns are found by their names, so the
    ...                sources can be plotted directly. The first catalog has 3180 radio sources of an ASKAP image.
    [Setup]    Setup Generated Image Test
    # a field with six elongated sources in pixels of 1 arcsec
    Load Sky Image    RADESYS='FK5'    CRVAL1=250.3058    CRVAL2=-46.1879    CDELT1=${{-1 / 3600}}    CDELT2=${{1 / 3600}}
    Open File Browser    Import Catalog
    Go To Folder In File Browser    ${ASKAP_FOLDER}
    Select Files    components    ${SELAVY_CATALOG}
    Click File Browser Button    Load catalog
    Wait Until Element Contains    ${CATALOG_TITLE}    ${SELAVY_CATALOG}
    Catalog Info Should Be    Showing 1 to 50 of total 3180 entries
    Element Text Should Be    data:testid:catalog-system-dropdown    FK5
    ${sources}=    Read VOTable    ${ASKAP_FOLDER}/${SELAVY_CATALOG}    ra_deg_cont    dec_deg_cont    maj_axis    min_axis    pos_ang
    ${positions}=    Create List
    ${ellipses}=    Create List
    FOR    ${source}    IN    @{{[row for row in $sources if abs(row[0] - 250.3058) < 0.0195 and abs(row[1] + 46.1879) < 0.0105]}}
        ${position}=    Get Position At Coordinates    ${TEST_FOLDER}/sky.fits    ${source}[0]    ${source}[1]
        Append To List    ${positions}    ${position}
        Append To List    ${ellipses}    ${source}[2:]
    END
    Length Should Be    ${positions}    6
    Dock Catalog Widget
    Plot Catalog
    # the text in hours has a precision of 1.5 arcsec
    ${column}=    Get Text    data:testid:catalog-rendering-column-x-dropdown
    Should Match Regexp    ${column}    ^ra_(deg|hms)_cont$
    ${zoom}=    Get Screen Positions    ${positions}
    Sources Should Be At    ${positions}    tolerance=${{1.5 + 1.1 * $zoom[1]}}
    Select In Dropdown    catalog-rendering-column-x-dropdown    ra_deg_cont
    Select In Dropdown    catalog-rendering-column-y-dropdown    dec_deg_cont
    Plot Catalog
    Sources Should Be At    ${positions}
    # the size and the orientation of the fitted sources. Only the columns that are displayed can be used
    Display Columns    14    15    16
    Open Marker Settings    size
    Click Element    ${SETTINGS_PANEL}//a[normalize-space()="Angular size"]
    Fill Input Field    data:testid:catalog-settings-thickness-input    4
    Select In Long Dropdown    data:testid:catalog-settings-major-size-column-dropdown    maj_axis
    Click Element    data:testid:catalog-settings-shape-dropdown
    Click Element    data:testid:catalog-settings-shape-ellipse-lined
    Select In Long Dropdown    ${SETTINGS_PANEL}//*[contains(@class, "bp6-form-group")][label[normalize-space()="Minor"]]//button    min_axis
    Click Element    data:testid:catalog-settings-orientation-tab-title
    Select In Long Dropdown    data:testid:catalog-settings-orientation-column-dropdown    pos_ang
    Close Marker Settings
    Markers Should Be Ellipses    ${ellipses}    ${positions}    pixel=1
    Click Element    ${CATALOG_WIDGET_CLOSE_BUTTON}
    # SoFiA 2 also has the positions in pixels and the ones of the peaks, and it does not write the coordinate system
    ${sky}=    Get Sky Positions    ${TEST_FOLDER}/sky.fits    ${WIDE_GRID}
    @{fields}=    Create List    name char    id int    x double pix    y double pix    z double pix    x_min int pix    x_max int pix    n_pix int    f_sum double Jy/beam*Hz
    ...    rel double    rms double Jy/beam    w20 double Hz    w50 double Hz    ell_maj double pix    ell_min double pix    ell_pa double deg    kin_pa double deg
    ...    ra double deg    dec double deg    freq double Hz    x_peak int pix    y_peak int pix    z_peak int pix    ra_peak double deg    dec_peak double deg    freq_peak double Hz
    ${rows}=    Evaluate    [[f'SoFiA J{i}', i, x, y, 5, x - 3, x + 3, 90, 2.5, 1, 0.1, 2e5, 1e5, 6, 4, 30, 200, ra, dec, 1.42e9, x + 2, y + 2, 5, ra + 0.001, dec + 0.001, 1.42e9] for i, ((x, y), (ra, dec)) in enumerate(zip($WIDE_GRID, $sky))]
    Create VOTable    ${TEST_FOLDER}/sofia_cat.xml    ${fields}    ${rows}    ${EMPTY}
    Open File Browser    Import Catalog
    Go To Folder In File Browser    ${TEST_FOLDER}
    Select Files    sofia_cat    sofia_cat.xml
    Click File Browser Button    Load catalog
    Wait Until Element Contains    ${CATALOG_TITLE}    sofia_cat.xml
    Element Text Should Be    data:testid:catalog-rendering-column-x-dropdown    ra
    Element Text Should Be    data:testid:catalog-rendering-column-y-dropdown    dec
    Plot Catalog
    Sources Should Be At    ${WIDE_GRID}
    [Teardown]    Teardown Load Image Test

Catalog And Regions Of PyBDSF
    [Documentation]    PyBDSF, the source finder of many surveys with MeerKAT, writes a FITS table with the sizes in degrees, and a DS9 file with an ellipse for each
    ...                source. Both must show the sources at the same places with the right sizes and position angles.
    [Setup]    Setup Region Test    RADESYS='FK5'
    # major axis, minor axis and position angle in arcsec and degrees. The DS9 file has a point for the first source
    ${ellipses}=    Create List    ${{(48, 48, 0)}}    ${{(60, 30, 0)}}    ${{(60, 30, 90)}}    ${{(60, 24, 30)}}    ${{(54, 27, 120)}}    ${{(36, 18, 45)}}
    ${sky}=    Get Sky Positions    ${TEST_FOLDER}/sky.fits    ${WIDE_GRID}
    # the DS9 file has the full axes, and the angle from the x axis
    ${lines}=    Evaluate    [f'ellipse({ra},{dec},{major}",{minor}",{angle + 90.0}) # text={{image_i{i}_s{i}_g{i}}}' for i, ((ra, dec), (major, minor, angle)) in enumerate(zip($sky, $ellipses))]
    ${point}=    Evaluate    f'point({$sky[0][0]},{$sky[0][1]}) # point=cross width=2 text={{image_i0_s0_g0}}'
    ${header}=    Set Variable    global color=green font="helvetica 10 normal" select=1 highlite=1 edit=1 move=1 delete=1 include=1 fixed=0 source
    Create File    ${TEST_FOLDER}/image.pybdsf.srl.reg    ${{'\n'.join(['# Region file format: DS9 version 4.0', $header, 'fk5', $point, *$lines[1:], ''])}}
    Import Region File    image.pybdsf.srl.reg
    ${expected}=    Evaluate    ['Point 20 20 0'] + [f'Ellipse {x} {y} {major / 3.6:.4f} {minor / 3.6:.4f} {angle}' for (x, y), (major, minor, angle) in list(zip($WIDE_GRID, $ellipses))[1:]]
    Regions Should Be    @{expected}
    Region Names Should Be    @{{[f'image_i{i}_s{i}_g{i}' for i in range(6)]}}
    # start again with the default layout, which has space for the catalog
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Set Test Variable    ${IS_FOLDER_OPEN}    ${False}
    Load Generated Image    sky.fits
    # the table with the columns of PyBDSF, which has the peaks at other positions
    @{fields}=    Create List    Source_id int    Isl_id int    RA double deg    E_RA double deg    DEC double deg    E_DEC double deg    Total_flux double Jy
    ...    E_Total_flux double Jy    Peak_flux double Jy/beam    E_Peak_flux double Jy/beam    RA_max double deg    E_RA_max double deg    DEC_max double deg    E_DEC_max double deg
    ...    Maj double deg    E_Maj double deg    Min double deg    E_Min double deg    PA double deg    E_PA double deg    DC_Maj double deg    DC_Min double deg    DC_PA double deg
    ...    Isl_rms double Jy/beam    S_Code char
    ${rows}=    Evaluate    [[i, i, ra, 1e-5, dec, 1e-5, 0.02, 1e-4, 0.01, 1e-4, ra + 0.004, 1e-5, dec + 0.004, 1e-5, major / 3600, 1e-5, minor / 3600, 1e-5, angle, 1.0, 0.0, 0.0, 0.0, 2e-5, 'S'] for i, ((ra, dec), (major, minor, angle)) in enumerate(zip($sky, $ellipses))]
    Create FITS Table    ${TEST_FOLDER}/image.pybdsf.srl.fits    ${fields}    ${rows}
    Load Generated Catalog    image.pybdsf.srl.fits
    Dock Catalog Widget
    Element Text Should Be    data:testid:catalog-rendering-column-x-dropdown    RA
    Element Text Should Be    data:testid:catalog-rendering-column-y-dropdown    DEC
    Plot Catalog
    Sources Should Be At    ${WIDE_GRID}
    # only the columns that are displayed can be used
    Display Columns    14    16    18
    Open Marker Settings    size
    Click Element    ${SETTINGS_PANEL}//a[normalize-space()="Angular size"]
    Fill Input Field    data:testid:catalog-settings-thickness-input    4
    Click Element    ${SETTINGS_PANEL}//*[contains(@class, "bp6-form-group")][label[normalize-space()="Unit"]]//button[normalize-space()="arcsec"]
    Click Element    //*[contains(@class, "bp6-popover-content")]//a[normalize-space()="deg" or normalize-space()="degree"]
    Select In Long Dropdown    data:testid:catalog-settings-major-size-column-dropdown    Maj
    Click Element    data:testid:catalog-settings-shape-dropdown
    Click Element    data:testid:catalog-settings-shape-ellipse-lined
    Select In Long Dropdown    ${SETTINGS_PANEL}//*[contains(@class, "bp6-form-group")][label[normalize-space()="Minor"]]//button    Min
    Click Element    data:testid:catalog-settings-orientation-tab-title
    Select In Long Dropdown    data:testid:catalog-settings-orientation-column-dropdown    PA
    Close Marker Settings
    Markers Should Be Ellipses    ${ellipses}
    Click Element    ${CATALOG_WIDGET_CLOSE_BUTTON}
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Enter Column Filter
    [Documentation]    Type a filter for a column. It is used after a click on "Apply filter".
    [Arguments]    ${column}    ${filter}
    ${index}=    Show Catalog Column    ${column}
    Clear Input Field    data:testid:filterable-table-filter-input-${index}
    Press Keys    None    ${filter}
    Textfield Value Should Be    data:testid:filterable-table-filter-input-${index}    ${filter}

Filtered Column Should Be
    [Documentation]    Check the number of filtered rows, and the first values of a column.
    [Arguments]    ${column}    ${values}    ${total}
    ${number}=    Get Length    ${values}
    Catalog Info Should Be    Showing 1 to ${number} of ${number} filtered entries. Total ${total} entries
    Catalog Column Should Be    ${column}    @{values}[:8]

Click Column Header
    [Arguments]    ${column}
    ${index}=    Show Catalog Column    ${column}
    Click Element    (//*[@data-testid="filterable-table-header-${index}"])[last()]

Click Catalog Row
    [Documentation]    The key is held during the click.
    [Arguments]    ${row}    ${key}=${EMPTY}
    ${press}=    Set Variable If    $key    .key_down('${key}')    ${EMPTY}
    ${release}=    Set Variable If    $key    .key_up('${key}')    ${EMPTY}
    Perform Mouse Actions    (//*[@data-testid="filterable-table-${row}-0"])[last()]    ${press}.move_to_element($element).click()${release}

Selected Sources Should Be
    [Documentation]    Check the colors of all sources of GRID on the image.
    [Arguments]    @{indices}
    ${indices}=    Evaluate    [int(index) for index in $indices]
    Sources Should Be At    ${{[$GRID[index] for index in $indices]}}    color=${SELECTED_SOURCE_COLOR}
    ${others}=    Evaluate    [position for index, position in enumerate($GRID) if index not in $indices]
    # the inner part of a selected marker, which has 5 pixels, keeps its color
    Sources Should Be At    ${others}    minimum_size=7

Click On Image
    [Arguments]    ${position}
    ${positions}    ${zoom}=    Get Screen Positions    ${{[$position]}}
    ${width}    ${height}=    Get Element Size    ${STAGE}
    Hover Over Image    ${{round($positions[0][0] - ${width} / 2)}}    ${{round($positions[0][1] - ${height} / 2)}}
    Click Element At Mouse

Click Element At Mouse
    Perform Mouse Actions    css:body    .click()

Close Catalog Plot
    [Documentation]    The floating plot covers the image. The image can be moved after a selection.
    # a click on a bar is used after a delay, because it could be a double click
    Sleep    1
    Click Element    data:testid:catalog-plot-0-header-close-button
    Zoom Image To Fit

Open Marker Settings
    [Documentation]    The tab is size, color or orientation.
    [Arguments]    ${tab}
    Click Element    data:testid:catalog-${tab}-button
    Wait Until Page Contains Element    ${SETTINGS_PANEL}

Display Columns
    [Documentation]    Turn on the switches in the table of the columns, which has only the visible rows on the page.
    [Arguments]    @{indices}
    FOR    ${index}    IN    @{indices}
        ${switch}=    Set Variable    css:[data-testid="catalog-header-table-switch-${index}"]
        Scroll Table Of Columns    0
        Wait Until Keyword Succeeds    50x    0s    Switch Should Be In Table    ${switch}
        Checkbox Should Not Be Selected    ${switch}
        Click Element    ${switch} + span
        Checkbox Should Be Selected    ${switch}
    END

Scroll Table Of Columns
    [Arguments]    ${position}
    Execute Javascript    const table = document.querySelector('[data-testid^="catalog-header-table-switch-"]').closest('.bp6-table-quadrant-scroll-container'); table.scrollTop = ${position};
    Sleep    0.1

Switch Should Be In Table
    [Documentation]    Scroll down by about two rows if the switch is not there.
    [Arguments]    ${switch}
    ${is_visible}=    Run Keyword And Return Status    Element Should Be Visible    ${switch} + span
    IF    not ${is_visible}    Scroll Table Of Columns    table.scrollTop + 50
    Should Be True    ${is_visible}

Select In Long Dropdown
    [Documentation]    Filter the menu before the selection, since only its first items are visible.
    [Arguments]    ${button}    ${item}
    ${entry}=    Set Variable    //a[contains(@class, "bp6-menu-item") and normalize-space()="${item}"]
    Click Element    ${button}
    Wait Until Element Is Visible    css:.catalog-select input
    Input Text    css:.catalog-select input    ${item}
    Wait Until Element Is Visible    ${entry}
    Click Element    ${entry}
    Wait Until Page Does Not Contain Element    ${entry}
    Element Text Should Be    ${button}    ${item}

Close Marker Settings
    Click Element    data:testid:catalog-overlay-component-0-floating-settings-0-header-close-button
    Wait Until Page Does Not Contain Element    ${SETTINGS_PANEL}

Fill Setting
    [Documentation]    Fill in the visible number field with the label.
    [Arguments]    ${label}    ${value}
    Fill Input Field    ${SETTINGS_PANEL}//*[contains(@class, "bp6-form-group")][label[normalize-space()="${label}"]]//input    ${value}

Select Setting
    [Arguments]    ${label}    ${item}
    ${group}=    Set Variable    ${SETTINGS_PANEL}//*[contains(@class, "bp6-form-group")][label[normalize-space()="${label}"]]
    Click Element    ${group}//button
    Click Element    //a[contains(@class, "bp6-menu-item") and normalize-space()="${item}"]
    Wait Until Element Contains    ${group}//button    ${item}

Capture Image
    [Documentation]    Capture the image without its toolbar.
    Mouse Over    data:testid:image-view-header-title
    Capture Element Screenshot    ${STAGE}    ${TEST_FOLDER}/image.png

Check Marker Shape
    [Arguments]    ${position}    ${shape}    ${size}    ${thickness}
    ${positions}    ${zoom}=    Get Screen Positions    ${{[$position]}}
    Capture Image
    Marker Should Have Shape    ${TEST_FOLDER}/image.png    ${{round($positions[0][0])}}    ${{round($positions[0][1])}}    ${SOURCE_COLOR}    ${shape}    ${size}    ${thickness}

Brightness Of Markers Should Be
    [Documentation]    Black is the minimum and white the maximum. The clip values are exchanged if the color map is inverted.
    [Arguments]    ${values}    ${minimum}    ${maximum}
    Wait Until Keyword Succeeds    6x    0.5s    Check Brightness Of Markers    ${values}    ${minimum}    ${maximum}

Check Brightness Of Markers
    [Arguments]    ${values}    ${minimum}    ${maximum}
    ${positions}    ${zoom}=    Get Screen Positions    ${WIDE_GRID}
    ${levels}=    Get Linear Scale    ${values}    ${${minimum}}    ${${maximum}}    0    255
    Capture Image
    FOR    ${position}    ${level}    IN ZIP    ${positions}    ${levels}
        ${level}=    Evaluate    round($level)
        Pixel Should Have RGBA    ${TEST_FOLDER}/image.png    ${{round($position[0])}}    ${{round($position[1])}}    ${level},${level},${level},255    tolerance=2
    END

Markers Should Be Ellipses
    [Documentation]    Each ellipse has a major axis, a minor axis and a position angle. The size of a pixel is in arcsec.
    [Arguments]    ${ellipses}    ${grid}=${WIDE_GRID}    ${pixel}=3.6
    Wait Until Keyword Succeeds    6x    0.5s    Check Ellipses    ${ellipses}    ${grid}    ${pixel}

Check Ellipses
    [Arguments]    ${ellipses}    ${grid}    ${pixel}
    ${positions}    ${zoom}=    Get Screen Positions    ${grid}
    ${paths}=    Create List
    FOR    ${position}    ${ellipse}    IN ZIP    ${positions}    ${ellipses}
        ${major}    ${minor}=    Evaluate    [axis / 2 / ${pixel} * ${zoom} - 2 for axis in $ellipse[:2]]
        # the angle of the keyword is from the right, and the y axis of the screenshot points down
        ${path}=    Get Ellipse Path    @{position}    ${major}    ${minor}    ${{-90 - $ellipse[2]}}
        Append To List    ${paths}    ${path}
    END
    Capture Image
    Color Should Follow Paths    ${TEST_FOLDER}/image.png    ${SOURCE_COLOR}    ${paths}    region=85,25,590,408    tolerance=4    color_tolerance=100

Exported Scatter Plot Should Be
    [Documentation]    Compare the exported text file with the data and their linear fit.
    [Arguments]    ${x}    ${y}
    Mouse Over    ${SCATTER_PLOT}
    Click Element    ${SCATTER_PLOT_EXPORT_BUTTON}
    Wait Until Keyword Succeeds    20x    0.5s    Number Of Downloads Should Be    1    *.tsv
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=*.tsv    absolute=True
    ${text}=    Get File    ${files}[0]
    ${rows}=    Evaluate    [[float(number) for number in line.split()] for line in $text.splitlines() if line and not line.startswith('#')]
    Numbers Should Be Close    ${{[row[0] for row in $rows]}}    ${x}    1e-9
    Numbers Should Be Close    ${{[row[1] for row in $rows]}}    ${y}    1e-9
    ${slope}    ${intercept}=    Evaluate    numpy.polyfit($x, $y, 1).tolist()    modules=numpy
    ${fit}=    Evaluate    [float(number) for number in re.search(r'# y = (\\S+) \\+ (\\S+) x', $text).groups()]    modules=re
    Numbers Should Be Close    ${fit}    ${{[$intercept, $slope]}}    1e-4

Drag In Plot
    [Documentation]    Drag the mouse between two points of the plot. Their coordinates are fractions of the plot area, from the lower left.
    [Arguments]    ${bounds}    ${start}    ${end}
    ${left}    ${top}    ${right}    ${bottom}=    Set Variable    ${bounds}
    ${width}    ${height}=    Get Element Size    ${SCATTER_PLOT}
    ${x1}    ${x2}=    Evaluate    [round(${left} + point[0] * (${right} - ${left}) - ${width} / 2) for point in ($start, $end)]
    ${y1}    ${y2}=    Evaluate    [round(${bottom} - point[1] * (${bottom} - ${top}) - ${height} / 2) for point in ($start, $end)]
    Perform Mouse Actions    ${SCATTER_PLOT}
    ...    .move_to_element_with_offset($element, ${x1}, ${y1}).click_and_hold().move_by_offset(5, -5).move_by_offset(${{${x2} - ${x1} - 5}}, ${{${y2} - ${y1} + 5}}).release()

Draw In Plot
    [Documentation]    Drag the mouse along the points. Their coordinates are fractions of the plot area, from the lower left.
    [Arguments]    ${bounds}    ${points}
    ${left}    ${top}    ${right}    ${bottom}=    Set Variable    ${bounds}
    ${width}    ${height}=    Get Element Size    ${SCATTER_PLOT}
    ${pixels}=    Evaluate    [(round(${left} + x * (${right} - ${left}) - ${width} / 2), round(${bottom} - y * (${bottom} - ${top}) - ${height} / 2)) for x, y in $points]
    ${moves}=    Evaluate    ''.join(f'.move_by_offset({b[0] - a[0]}, {b[1] - a[1]})' for a, b in zip($pixels, $pixels[1:]))
    Perform Mouse Actions    ${SCATTER_PLOT}    .move_to_element_with_offset($element, *${pixels}[0]).click_and_hold()${moves}.release()

Hover Over Bin
    [Documentation]    The bars fill the whole width of the plot area. The bars have another color if there is a selection.
    [Arguments]    ${bin}    ${number_of_bins}    ${color}=${BAR_COLOR}
    Mouse Over    ${CATALOG_WIDGET_FILTER_BUTTON}
    Capture Element Screenshot    ${HISTOGRAM_PLOT}    ${TEST_FOLDER}/plot.png
    ${bounds}=    Get Bounds Of Color    ${TEST_FOLDER}/plot.png    ${color}    color_tolerance=15
    Skip If    $bounds is None    The position of the bars is unknown without pixel testing.
    ${width}    ${height}=    Get Element Size    ${HISTOGRAM_PLOT}
    ${x}=    Evaluate    round($bounds[0] + (${bin} + 0.5) / ${number_of_bins} * ($bounds[2] - $bounds[0]) - ${width} / 2)
    Perform Mouse Actions    ${HISTOGRAM_PLOT}    .move_to_element_with_offset($element, ${{${x} - 3}}, ${{$bounds[3] - 5 - round(${height} / 2)}}).move_by_offset(3, 0)

Bins Of Histogram Should Be
    [Documentation]    Move the mouse over each bar, and check the center and the number of sources.
    [Arguments]    ${values}    ${number_of_bins}
    ${counts}    ${edges}=    Evaluate    numpy.histogram($values, bins=${number_of_bins})    modules=numpy
    FOR    ${bin}    IN RANGE    ${number_of_bins}
        # an empty bin has no bar
        IF    $counts[$bin] == 0    CONTINUE
        Hover Over Bin    ${bin}    ${number_of_bins}
        ${center}=    Evaluate    float($edges[$bin] + $edges[$bin + 1]) / 2
        Wait Until Keyword Succeeds    6x    0.3s    Check Bin    ${center}    ${counts}[${bin}]    ${{float($edges[1] - $edges[0])}}
    END

Check Bin
    [Arguments]    ${center}    ${count}    ${width}
    ${text}=    Get Text    data:testid:catalog-plot-info
    ${numbers}=    Evaluate    re.search(r'value: (\\S+), Count: (\\d+)', $text).groups()    modules=re
    Should Be Equal As Integers    ${numbers}[1]    ${count}
    ${offset}=    Evaluate    abs(float($numbers[0]) - ${center}) / ${width}
    Should Be True    ${offset} < 0.05
