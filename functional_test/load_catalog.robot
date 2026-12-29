*** Settings ***
Documentation     Catalog file loading, sorting, filtering, and rendering tests
Resource          ../resource.robot
#Library    XML
Library           ../utilities/FitsLibrary.py
Library           ../utilities/PixelLibrary.py
Library           ../utilities/CatalogLibrary.py

*** Variables ***
${MAGIC_INDEX}    17
${MAGIC_INDEX2}    18
# positions in the image of "Load Sky Image". No two of them have the same x or y, so an exchange or a reflection is found
@{POSITIONS}    ${{(20, 25)}}    ${{(50, 40)}}    ${{(80, 60)}}    ${{(35, 65)}}    ${{(60, 12)}}
${QUERY_DIALOG}    //*[contains(@class, "bp6-dialog") and .//*[@data-testid="catalog-query-search-radius-input"]]

*** Test Cases ***
Load Catalog File In VOTable Format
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
    Set Selenium Speed    0
    Element Should Contain    ${CATALOG_WIDGET_TITLE}    Catalog : cosmos_mega_simbad.xml
    Element Should Contain    ${CATALOG_WIDGET_SYSTEM_DROPDOWN_ACTIVE_CONTEXT}    ICRS
    
    # check the context of the upper table
    Element Should Contain    data:testid:catalog-header-table-0-0    TYPED_ID
    Element Should Contain    data:testid:catalog-header-table-0-1    ${EMPTY}
    Element Should Contain    data:testid:catalog-header-table-0-2    string
    Checkbox Should Be Selected    data:testid:catalog-header-table-switch-0
    Element Should Contain    data:testid:catalog-header-table-0-4    Raw identifier as typed in the query
   
    Element Should Contain    data:testid:catalog-header-table-1-0    ANG_DIST
    Element Should Contain    data:testid:catalog-header-table-1-1    arcsec
    Element Should Contain    data:testid:catalog-header-table-1-2    float
    Checkbox Should Be Selected    data:testid:catalog-header-table-switch-1
    Element Should Contain    data:testid:catalog-header-table-1-4    Angular distance from the center

    Element Should Contain    data:testid:catalog-header-table-4-0    RA_d
    Element Should Contain    data:testid:catalog-header-table-4-1    deg
    Element Should Contain    data:testid:catalog-header-table-4-2    double
    Checkbox Should Be Selected    data:testid:catalog-header-table-switch-4
    Element Should Contain    data:testid:catalog-header-table-4-4    Right ascension

    # check the context of the lower table
    Element Should Contain    data:testid:filterable-table-header-0    TYPED_ID
    Element Should Contain    data:testid:filterable-table-header-1    ANG_DIST
    Element Should Contain    data:testid:filterable-table-header-2    MAIN_ID
    Element Should Contain    data:testid:filterable-table-header-3    OTYPE_S
    
    Element Should Contain    data:testid:filterable-table-0-1    1.2400000095367432
    Element Should Contain    data:testid:filterable-table-0-2    ZFOURGE COSMOS 5366
    Element Should Contain    data:testid:filterable-table-0-3    Galaxy
    
    # check the context in the filtering info field
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of total 100000 entries
    [Teardown]    Kill carta_backend And Close Browser



Load Catalog File In FITS Format
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    cosmos_spitzer3.6micron.fits
    Load Catalog File    cosmos_mega_simbad.fits
    # dock the catalog widget and close widgets to create more space
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${IMAGE_LIST_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0
    Set Selenium Speed    0
    Element Should Contain    ${CATALOG_WIDGET_TITLE}    Catalog : cosmos_mega_simbad.fits
    Element Should Contain    ${CATALOG_WIDGET_SYSTEM_DROPDOWN_ACTIVE_CONTEXT}    ICRS

    # check the context of the upper table
    Element Should Contain    data:testid:catalog-header-table-0-0    TYPED_ID
    Element Should Contain    data:testid:catalog-header-table-0-1    ${EMPTY}
    Element Should Contain    data:testid:catalog-header-table-0-2    string
    Checkbox Should Be Selected    data:testid:catalog-header-table-switch-0
    Element Should Contain    data:testid:catalog-header-table-0-4    Raw identifier as typed in the query
   
    Element Should Contain    data:testid:catalog-header-table-1-0    ANG_DIST
    Element Should Contain    data:testid:catalog-header-table-1-1    arcsec
    Element Should Contain    data:testid:catalog-header-table-1-2    float
    Checkbox Should Be Selected    data:testid:catalog-header-table-switch-1
    Element Should Contain    data:testid:catalog-header-table-1-4    Angular distance from the center

    Element Should Contain    data:testid:catalog-header-table-4-0    RA_d
    Element Should Contain    data:testid:catalog-header-table-4-1    deg
    Element Should Contain    data:testid:catalog-header-table-4-2    double
    Checkbox Should Be Selected    data:testid:catalog-header-table-switch-4
    Element Should Contain    data:testid:catalog-header-table-4-4    Right ascension

    # check the context of the lower table
    Element Should Contain    data:testid:filterable-table-header-0    TYPED_ID
    Element Should Contain    data:testid:filterable-table-header-1    ANG_DIST
    Element Should Contain    data:testid:filterable-table-header-2    MAIN_ID
    Element Should Contain    data:testid:filterable-table-header-3    OTYPE_S
    
    Element Should Contain    data:testid:filterable-table-0-1    1.2400000095367432
    Element Should Contain    data:testid:filterable-table-0-2    ZFOURGE COSMOS 5366
    Element Should Contain    data:testid:filterable-table-0-3    Galaxy
    
    # check the context in the filtering info field
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of total 100000 entries
    [Teardown]    Kill carta_backend And Close Browser


Load And Manage Two Catalog Files
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    cosmos_spitzer3.6micron.fits
    Mouse Over    ${VIEWER_DIV}
    Load Catalog File    cosmos_mega_simbad.xml
    # dock the catalog widget and close widgets to create more space
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${IMAGE_LIST_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    Element Should Contain    ${CATALOG_WIDGET_TITLE}    Catalog : cosmos_mega_simbad.xml 
    Element Should Contain    ${CATALOG_WIDGET_FILE_DROPDOWN}    1
    Element Should Contain    ${CATALOG_WIDGET_SYSTEM_DROPDOWN_ACTIVE_CONTEXT}    ICRS
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of total 100000 entries
    
    Load Catalog File    cosmos_0_simbad.xml
    Element Should Contain    ${CATALOG_WIDGET_TITLE}    Catalog : cosmos_0_simbad.xml 
    Element Should Contain    ${CATALOG_WIDGET_FILE_DROPDOWN}    2
    Element Should Contain    ${CATALOG_WIDGET_SYSTEM_DROPDOWN_ACTIVE_CONTEXT}    ICRS
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of total 20000 entries    

    Click Element    ${CATALOG_WIDGET_FILE_DROPDOWN}
    Click Element At Coordinates    ${CATALOG_WIDGET_FILE_DROPDOWN}    0    30
    Element Should Contain    ${CATALOG_WIDGET_TITLE}    Catalog : cosmos_mega_simbad.xml
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of total 100000 entries    
    Click Element    ${CATALOG_WIDGET_CLOSE_BUTTON}
    Element Should Contain    ${CATALOG_WIDGET_TITLE}    Catalog : cosmos_0_simbad.xml
    Element Should Contain    ${CATALOG_WIDGET_FILE_DROPDOWN}    2
    Element Should Contain    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    Showing 1 to 50 of total 20000 entries    
    Click Element    ${CATALOG_WIDGET_CLOSE_BUTTON}
    # check for the non-ideal state of the catalog widget 
    Element Should Contain    data:testid:catalog-overlay-component-0-content    No catalog file loaded
    
    [Teardown]    Kill carta_backend And Close Browser


Fetch VizieR Catalog And Visualize
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    m51_151_MHz.fits
    Mouse Over    ${VIEWER_DIV}
    # enable catalog query dialog
    Click Element    data:testid:online-data-query-dialog-button
    # switch to VizieR catalog
    Click Element    //button[contains(., "SIMBAD")]
    Click Element    //*[contains(text(), "VizieR")]
    # reset mirror site list to default order
    Click Element    data:testid:catalog-query-mirror-select-button
    Click Element    data:testid:catalog-query-reset-mirrors-button
    Mouse Out    data:testid:catalog-query-reset-mirrors-button
    # use harvard mirror
    Click Element    data:testid:catalog-query-use-mirror-url-5-button
    Click Element    data:testid:catalog-query-mirror-select-button
    # set up keyword for query
    Input Text    data:testid:catalog-query-keyword-input    SDSS
    # make query
    Click Element    //a[contains(., "Query")]
    Wait Until Element Does Not Contain    data:testid:catalog-query-info    Querying VizieR    timeout=60
    # select a catalog
    Click Element    //input[@placeholder="Please select catalog tables"]
    # 4. Sloan Digital Sky Surveys (SDSS), Release 16 (DR16) (Ahumada+, 2020) * output of the SDSS photometric catalog
    # the list can be drawn again while it opens
    Wait Until Keyword Succeeds    5s    0.2s    Click Element    //a[contains(., "V/154/sdss16")]
    # retrive 
    Click Element   //a[contains(., "Load selected")]
    Wait Until Page Does Not Contain    Online Data Query    timeout=90
    Wait Until Page Contains Element    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    timeout=30
    # enable catalog image overlay
    # workaround for element not found issue [TODO: investigate this]
    Set Selenium Speed    0.2
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_X_DROPDOWN}
    Click Element    //a[contains(., "RA_ICRS")]
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_Y_DROPDOWN}
    Click Element    //a[contains(., "DE_ICRS")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    Set Selenium Speed    ${DELAY}
    # enable scatter plot
    Click Element    ${CATALOG_WIDGET_RENDERING_TYPE_DROPDOWN}
    Click Element    //a[contains(., "2D scatter")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    data:testid:catalog-scatter-plot    scatter_${key}.png
    Click Element    data:testid:catalog-plot-0-header-close-button
    # enable histogram plot
    Click Element    ${CATALOG_WIDGET_RENDERING_TYPE_DROPDOWN}
    Click Element    //a[contains(., "Histogram")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    Capture Element Screenshot    data:testid:catalog-histogram-plot    histogram_${key}.png
    Click Element    data:testid:catalog-plot-0-header-close-button
    # close catalog widget
    Click Element    data:testid:catalog-overlay-component-0-header-close-button
    
    Capture Element Screenshot    ${VIEWER_DIV}    image_${key}.png
    # check png images
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    image_${key}.png    375,245,232,213
    PNG Two Pixels Should Have Matched RGBA    scatter_${key}.png    366,184,591,150
    PNG Two Pixels Should Have Matched RGBA    histogram_${key}.png    242,98,655,72
    Remove Files    image_${key}.png    scatter_${key}.png    histogram_${key}.png

    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser



Fetch SIMBAD Catalog And Visualize
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    spire500_ext.fits
    Mouse Over    ${VIEWER_DIV}
    Repeat Keyword    2    Click Element    data:testid:zoom-in-button
    Mouse Out    ${VIEWER_DIV}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    image_before_${key}.png
    # enable catalog query dialog
    Click Element    data:testid:online-data-query-dialog-button
    # reset mirror site list to default order
    Click Element    data:testid:catalog-query-mirror-select-button
    Click Element    data:testid:catalog-query-reset-mirrors-button
    Mouse Out    data:testid:catalog-query-reset-mirrors-button
    # use harvard mirror
    Click Element    data:testid:catalog-query-use-mirror-url-1-button
    Click Element    data:testid:catalog-query-mirror-select-button
    # set search radius
    Click Element    //button[contains(., "Set to viewer")]
    # the largest distance on the sky from the center of the view to its corners
    Element Attribute Value Should Be    data:testid:catalog-query-search-radius-input    value    0.7947135770010112
    # set search center
    Click Element    data:testid:catalog-query-reset-center-button
    Element Attribute Value Should Be    data:testid:catalog-query-center-x-input    value    7:08:30.8601970197
    Element Attribute Value Should Be    data:testid:catalog-query-center-y-input    value    -10:33:15.4199949321
    # make query
    Click Element    //a[contains(., "Query")]
    Wait Until Page Does Not Contain    Online Data Query    timeout=30    
    # enable catalog image overlay
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_X_DROPDOWN}
    Click Element    //a[contains(., "ra")]
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_Y_DROPDOWN}
    Click Element    //a[contains(., "dec")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    # enable scatter plot
    Click Element    ${CATALOG_WIDGET_RENDERING_TYPE_DROPDOWN}
    Click Element    //a[contains(., "2D scatter")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    Capture Element Screenshot    data:testid:catalog-scatter-plot    scatter_${key}.png
    Click Element    data:testid:catalog-plot-0-header-close-button
    # enable histogram plot
    Click Element    ${CATALOG_WIDGET_RENDERING_TYPE_DROPDOWN}
    Click Element    //a[contains(., "Histogram")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    Capture Element Screenshot    data:testid:catalog-histogram-plot    histogram_${key}.png
    Click Element    data:testid:catalog-plot-0-header-close-button
    # close catalog widget
    Click Element    data:testid:catalog-overlay-component-0-header-close-button
    
    Capture Element Screenshot    ${VIEWER_DIV}    image_after_${key}.png
    
    # check png images
    Set Selenium Speed    0
    PNG Images Should Be Different    image_before_${key}.png    image_after_${key}.png
    #PNG Two Pixels Should Have Matched RGBA    scatter_${key}.png    200,162,572,61
    #PNG Two Pixels Should Have Matched RGBA    scatter_${key}.png    200,162,565,63
    PNG Two Pixels Should Have Matched RGBA    scatter_${key}.png    157,189,574,54
    PNG Two Pixels Should Have Matched RGBA    histogram_${key}.png    136,140,584,100
    Remove Files    image_before_${key}.png    image_after_${key}.png    scatter_${key}.png    histogram_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


SIMBAD and VizieR Mirror Sites
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    m51_151_MHz.fits
    # enable catalog query dialog
    Click Element    data:testid:online-data-query-dialog-button
    # check SIMBAD mirror sites
    Click Element    data:testid:catalog-query-mirror-select-button
    Element Should Contain    data:testid:catalog-query-use-mirror-url-0-button    simbad.u-strasbg.fr
    Element Should Contain    data:testid:catalog-query-use-mirror-url-1-button    simbad.cfa.harvard.edu
    Element Should Contain    data:testid:catalog-query-use-mirror-url-2-button    simbad.idia.ac.za
    # switch to VizieR and check mirror sites
    Click Element    //button[contains(., "SIMBAD")]
    Click Element    //*[contains(text(), "VizieR")]
    Click Element    data:testid:catalog-query-mirror-select-button
    # reset list to default order
    Click Element    data:testid:catalog-query-reset-mirrors-button
    Mouse Out    data:testid:catalog-query-reset-mirrors-button
    Element Should Contain    data:testid:catalog-query-use-mirror-url-0-button    vizier.cds.unistra.fr
    Element Should Contain    data:testid:catalog-query-use-mirror-url-1-button    vizier.nao.ac.jp
    Element Should Contain    data:testid:catalog-query-use-mirror-url-2-button    vizier.iucaa.in    
    Element Should Contain    data:testid:catalog-query-use-mirror-url-3-button    vizier.inasan.ru
    Element Should Contain    data:testid:catalog-query-use-mirror-url-4-button    vizier.china-vo.org
    Element Should Contain    data:testid:catalog-query-use-mirror-url-5-button    vizier.cfa.harvard.edu
    Element Should Contain    data:testid:catalog-query-use-mirror-url-6-button    vizier.idia.ac.za
    # disable vizier.inasan.ru (a workaround is applied due to an unknown issue, something blocks the toggle)
    Click Element At Coordinates    data:testid:catalog-query-use-mirror-url-3-button    -100    0

    # perform speed test
    Click Element    data:testid:catalog-query-test-mirror-speed-button
    Sleep    2
    # cancel the speed test
    Click Element    data:testid:catalog-query-test-mirror-speed-button
    # perform speed test again
    Click Element    data:testid:catalog-query-test-mirror-speed-button
    Wait Until Page Contains    Test speed    timeout=30
    # the sites are sorted by the measured times. The fastest site depends on the network
    Mirror Sites Should Be Sorted By Time
    ${fastest_mirror}=    Get Text    data:testid:catalog-query-use-mirror-url-0-button
    # check the last mirror site which is disabled (vizier.inasan.ru in our test environment)
    Element Should Contain    data:testid:catalog-query-use-mirror-url-6-button    vizier.inasan.ru
    # load catalog from the fastest mirror site
    Click Element    data:testid:catalog-query-mirror-select-button
    # set up keyword for query
    Input Text    data:testid:catalog-query-keyword-input    SDSS
    # make query
    Click Element    //a[contains(., "Query")]
    Wait Until Element Does Not Contain    data:testid:catalog-query-info    Querying VizieR    timeout=60
    # select a catalog
    Click Element    //input[@placeholder="Please select catalog tables"]
    # 4. Sloan Digital Sky Surveys (SDSS), Release 16 (DR16) (Ahumada+, 2020) * output of the SDSS photometric catalog
    # the list can be drawn again while it opens
    Wait Until Keyword Succeeds    5s    0.2s    Click Element    //a[contains(., "V/154/sdss16")]
    # retrive 
    Click Element   //a[contains(., "Load selected")]
    Wait Until Page Does Not Contain    Online Data Query    timeout=90
    Wait Until Page Contains Element    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    timeout=30
    # close the catalog widget
    Click Element    data:testid:catalog-overlay-component-0-header-close-button    
    # load a new image
    Load Image    m51_151_MHz.fits
    # check the mirror site list order to see if it is persistent
    Click Element    data:testid:online-data-query-dialog-button
    Click Element    data:testid:catalog-query-mirror-select-button
    Element Text Should Be    data:testid:catalog-query-use-mirror-url-0-button    ${fastest_mirror}
    Element Should Contain    data:testid:catalog-query-use-mirror-url-6-button    vizier.inasan.ru
    # reset list to default order
    Click Element    data:testid:catalog-query-reset-mirrors-button
    [Teardown]    Kill carta_backend And Close Browser



Load Catalogs With Various Spatial Column Formats
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    mosaic_SCI.fits
    Load Catalog File    00_baseline_decimal_deg.vot
    # dock the catalog widget and close widgets to create more space
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${IMAGE_LIST_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:zoom-to-fit-button
    Mouse Out    ${VIEWER_DIV}
    Sleep    2

    # take a screenshot of the viewer without catalog overlay
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_no_overlay_${key}.png

    # render the catalog overlay and take a screenshot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_00_baseline_decimal_deg_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_00_baseline_decimal_deg_${key}.png
    Remove Files    check_00_baseline_decimal_deg_${key}.png

    # 01_sexagesimal_colon_units.vot
    Load Catalog File    01_sexagesimal_colon_units.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_01_sexagesimal_colon_units_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_01_sexagesimal_colon_units_${key}.png
    Remove Files    check_01_sexagesimal_colon_units_${key}.png

    # 02_sexagesimal_colon_nounits.vot
    Load Catalog File    02_sexagesimal_colon_nounits.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_02_sexagesimal_colon_nounits_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_02_sexagesimal_colon_nounits_${key}.png
    Remove Files    check_02_sexagesimal_colon_nounits_${key}.png

    # 03_sexagesimal_letters.vot
    Load Catalog File    03_sexagesimal_letters.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_03_sexagesimal_letters_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_03_sexagesimal_letters_${key}.png
    Remove Files    check_03_sexagesimal_letters_${key}.png
    # 04_sexagesimal_space.vot
    Load Catalog File    04_sexagesimal_space.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_04_sexagesimal_space_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_04_sexagesimal_space_${key}.png
    Remove Files    check_04_sexagesimal_space_${key}.png
    # 05_compact_hhmmss.vot
    Load Catalog File    05_compact_hhmmss.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_05_compact_hhmmss_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_05_compact_hhmmss_${key}.png
    Remove Files    check_05_compact_hhmmss_${key}.png
    # 06_decimal_hours.vot
    Load Catalog File    06_decimal_hours.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_06_decimal_hours_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_06_decimal_hours_${key}.png
    Remove Files    check_06_decimal_hours_${key}.png
    # 07_radians.vot
    Load Catalog File    07_radians.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_07_radians_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_07_radians_${key}.png
    Remove Files    check_07_radians_${key}.png
    # 08_unicode_dms.vot
    Load Catalog File    08_unicode_dms.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_08_unicode_dms_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_08_unicode_dms_${key}.png
    Remove Files    check_08_unicode_dms_${key}.png
    # 09_casa_dot_dec.vot
    Load Catalog File    09_casa_dot_dec.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_09_casa_dot_dec_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_09_casa_dot_dec_${key}.png
    Remove Files    check_09_casa_dot_dec_${key}.png
    # 10_numeric_hours.vot
    Load Catalog File    10_numeric_hours.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_10_numeric_hours_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_10_numeric_hours_${key}.png
    Remove Files    check_10_numeric_hours_${key}.png
    # 11_numeric_radians.vot
    Load Catalog File    11_numeric_radians.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_11_numeric_radians_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_11_numeric_radians_${key}.png
    Remove Files    check_11_numeric_radians_${key}.png
    # 12_unicode_minus.vot
    Load Catalog File    12_unicode_minus.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_12_unicode_minus_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Identical    check_no_overlay_${key}.png    check_12_unicode_minus_${key}.png
    Remove Files    check_12_unicode_minus_${key}.png
    # 20_FAIL_compact_no_units.vot
    Load Catalog File    20_FAIL_compact_no_units.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_20_FAIL_compact_no_units_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Identical    check_no_overlay_${key}.png    check_20_FAIL_compact_no_units_${key}.png
    Remove Files    check_20_FAIL_compact_no_units_${key}.png
    # 21_PARTIAL_out_of_range_lat.vot
    Load Catalog File    21_PARTIAL_out_of_range_lat.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_21_PARTIAL_out_of_range_lat_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_21_PARTIAL_out_of_range_lat_${key}.png
    Remove Files    check_21_PARTIAL_out_of_range_lat_${key}.png
    # 22_PARTIAL_unparseable_rows.vot
    Load Catalog File    22_PARTIAL_unparseable_rows.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_22_PARTIAL_unparseable_rows_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_22_PARTIAL_unparseable_rows_${key}.png
    Remove Files    check_22_PARTIAL_unparseable_rows_${key}.png
    # 30_coords_past_display_cut.vot
    Load Catalog File    30_coords_past_display_cut.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_30_coords_past_display_cut_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_30_coords_past_display_cut_${key}.png
    Remove Files    check_30_coords_past_display_cut_${key}.png
    # 31_coords_past_display_cut_string_nounits.vot
    Load Catalog File    31_coords_past_display_cut_string_nounits.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_31_coords_past_display_cut_string_nounits_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_31_coords_past_display_cut_string_nounits_${key}.png
    Remove Files    check_31_coords_past_display_cut_string_nounits_${key}.png
    # 32_decoy_error_columns.vot
    Load Catalog File    32_decoy_error_columns.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_32_decoy_error_columns_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_32_decoy_error_columns_${key}.png
    Remove Files    check_32_decoy_error_columns_${key}.png
    # 33_swapped_names.vot
    Load Catalog File    33_swapped_names.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_33_swapped_names_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Identical    check_no_overlay_${key}.png    check_33_swapped_names_${key}.png
    Remove Files    check_33_swapped_names_${key}.png
    # 34_no_coordinate_names.vot
    Load Catalog File    34_no_coordinate_names.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_34_no_coordinate_names_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Identical    check_no_overlay_${key}.png    check_34_no_coordinate_names_${key}.png
    Remove Files    check_34_no_coordinate_names_${key}.png
    # 35_system_priority_icrs.vot
    Load Catalog File    35_system_priority_icrs.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_35_system_priority_icrs_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_35_system_priority_icrs_${key}.png
    Remove Files    check_35_system_priority_icrs_${key}.png
    # 36_system_priority_fk4.vot
    Load Catalog File    36_system_priority_fk4.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_36_system_priority_fk4_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_36_system_priority_fk4_${key}.png
    Remove Files    check_36_system_priority_fk4_${key}.png
    # 40_galactic_decimal.vot
    Load Catalog File    40_galactic_decimal.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_40_galactic_decimal_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_40_galactic_decimal_${key}.png
    Remove Files    check_40_galactic_decimal_${key}.png
    # 41_galactic_sexagesimal.vot
    Load Catalog File    41_galactic_sexagesimal.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_41_galactic_sexagesimal_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_41_galactic_sexagesimal_${key}.png
    Remove Files    check_41_galactic_sexagesimal_${key}.png
    # 42_ecliptic_decimal.vot
    Load Catalog File    42_ecliptic_decimal.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_42_ecliptic_decimal_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_42_ecliptic_decimal_${key}.png
    Remove Files    check_42_ecliptic_decimal_${key}.png
    # 43_ecliptic_sexagesimal.vot
    Load Catalog File    43_ecliptic_sexagesimal.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_43_ecliptic_sexagesimal_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_43_ecliptic_sexagesimal_${key}.png
    Remove Files    check_43_ecliptic_sexagesimal_${key}.png
    # 44_ecliptic_fk4.vot
    Load Catalog File    44_ecliptic_fk4.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_44_ecliptic_fk4_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_44_ecliptic_fk4_${key}.png
    Remove Files    check_44_ecliptic_fk4_${key}.png
    # 45_fk4_b1900.vot
    Load Catalog File    45_fk4_b1900.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_45_fk4_b1900_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_45_fk4_b1900_${key}.png
    Remove Files    check_45_fk4_b1900_${key}.png
    # 50_pixel0_numeric.vot
    Load Catalog File    50_pixel0_numeric.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_50_pixel0_numeric_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_50_pixel0_numeric_${key}.png
    Remove Files    check_50_pixel0_numeric_${key}.png
    # 51_pixel0_string_nounits.vot
    Load Catalog File    51_pixel0_string_nounits.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_51_pixel0_string_nounits_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_51_pixel0_string_nounits_${key}.png
    Remove Files    check_51_pixel0_string_nounits_${key}.png
    # 52_pixel1_numeric.vot
    Load Catalog File    52_pixel1_numeric.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_52_pixel1_numeric_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_52_pixel1_numeric_${key}.png
    Remove Files    check_52_pixel1_numeric_${key}.png
    # 53_pixel0_angular_decoy.vot
    Load Catalog File    53_pixel0_angular_decoy.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_53_pixel0_angular_decoy_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_53_pixel0_angular_decoy_${key}.png
    Remove Files    check_53_pixel0_angular_decoy_${key}.png
    # 60_stream_late_string_format.vot
    Load Catalog File    60_stream_late_string_format.vot
    Click Element    data:testid:catalog-plot-button
    Mouse Out    ${VIEWER_DIV}
    Capture Element Screenshot    ${VIEWER_DIV}    check_60_stream_late_string_format_${key}.png
    Click Element    data:testid:catalog-close-button
    PNG Images Should Be Different    check_no_overlay_${key}.png    check_60_stream_late_string_format_${key}.png
    Remove Files    check_60_stream_late_string_format_${key}.png

    Remove Files    check_no_overlay_${key}.png
    [Teardown]    Kill carta_backend And Close Browser

Catalog Data In VOTable Format
    [Documentation]    Check the columns, the units, the data types, the descriptions and the values of all data types.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    @{fields}=    Create List    ra double deg    dec double deg    flux float mJy    name char    count int    delta short    flag boolean    byte unsignedByte
    @{rows}=    Evaluate    [[150.01, 1.99, 2.5, 'NGC 1068', 123456789, -32000, 'T', 255], [149.99, 2.02, 'NaN', 'a < b & "c"', -7, 5, 'F', 0], [150, 2, -1.25e-7, 'Å α', 0, 0, 'T', 7]]
    Create VOTable    ${TEST_FOLDER}/data.vot    ${fields}    ${rows}
    Load Generated Catalog    data.vot
    Element Text Should Be    data:testid:catalog-system-dropdown    ICRS
    Element Text Should Be    data:testid:catalog-rendering-column-x-dropdown    ra
    Element Text Should Be    data:testid:catalog-rendering-column-y-dropdown    dec
    Catalog Info Should Be    Showing 1 to 3 of total 3 entries
    Header Table Should Be    ra|deg|double    dec|deg|double    flux|mJy|float    name||string    count||int    delta||short    flag||bool    byte||unsigned byte
    Catalog Column Should Be    ra    ${{150.01}}    ${{149.99}}    ${{150}}
    Catalog Column Should Be    dec    ${{1.99}}    ${{2.02}}    ${{2}}
    Catalog Column Should Be    flux    ${{2.5}}    ${{float('nan')}}    ${{-1.25e-7}}
    Catalog Column Should Be    name    NGC 1068    a < b & "c"    Å α
    Catalog Column Should Be    count    ${{123456789}}    ${{-7}}    ${{0}}
    Catalog Column Should Be    delta    ${{-32000}}    ${{5}}    ${{0}}
    Catalog Column Should Be    flag    true    false    true
    Catalog Column Should Be    byte    ${{255}}    ${{0}}    ${{7}}
    [Teardown]    Teardown Load Image Test

Catalog Data In FITS Format
    [Documentation]    Check the columns, the units, the data types and the values of a binary table, and that its sources are plotted.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    @{sky}=    Get Sky Positions    ${TEST_FOLDER}/sky.fits    ${POSITIONS}
    @{fields}=    Create List    RA double deg    DEC double deg    FLUX float mJy    NAME char    COUNT int    DELTA short
    ${rows}=    Evaluate    [[*position, flux, f'source {index}', -7 * 10**index, index - 2] for index, (position, flux) in enumerate(zip($sky, [2.5, float('nan'), -1.25e-7, 0, 3e10]))]
    Create FITS Table    ${TEST_FOLDER}/data.fits    ${fields}    ${rows}
    Load Generated Catalog    data.fits
    Element Text Should Be    data:testid:catalog-system-dropdown    ICRS
    Catalog Info Should Be    Showing 1 to 5 of total 5 entries
    Header Table Should Be    RA|deg|double    DEC|deg|double    FLUX|mJy|float    NAME||string    COUNT||int    DELTA||short
    Catalog Column Should Be    RA    @{{[position[0] for position in $sky]}}
    Catalog Column Should Be    DEC    @{{[position[1] for position in $sky]}}
    Catalog Column Should Be    FLUX    ${{2.5}}    ${{float('nan')}}    ${{-1.25e-7}}    ${{0}}    ${{3e10}}
    Catalog Column Should Be    NAME    @{{[row[3] for row in $rows]}}
    Catalog Column Should Be    COUNT    ${{-7}}    ${{-70}}    ${{-700}}    ${{-7000}}    ${{-70000}}
    Catalog Column Should Be    DELTA    ${{-2}}    ${{-1}}    ${{0}}    ${{1}}    ${{2}}
    Dock Catalog Widget
    Plot Catalog
    Sources Should Be At    ${POSITIONS}
    [Teardown]    Teardown Load Image Test

Catalogs In Coordinate Systems
    [Documentation]    The system in the file is used, and the sources are at the right positions of an ICRS image. The coordinates are
    ...    converted by the test.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${is_docked}=    Set Variable    ${False}
    # name in the file, name in CARTA, name of the test keyword, and columns
    FOR    ${system}    ${label}    ${name}    ${x}    ${y}    IN
    ...    ICRS    ICRS    ICRS    ra    dec
    ...    eq_FK5    FK5    FK5    ra    dec
    ...    eq_FK4    FK4    FK4    ra    dec
    ...    galactic    GALACTIC    Galactic    glon    glat
    ...    ecl_FK5    ECLIPTIC    Ecliptic    elon    elat
        ${sky}=    Get Sky Positions    ${TEST_FOLDER}/sky.fits    ${POSITIONS}    ${name}
        Create VOTable    ${TEST_FOLDER}/${label}.vot    ${{[$x + ' double deg', $y + ' double deg']}}    ${sky}    ${system}
        Load Generated Catalog    ${label}.vot
        IF    not ${is_docked}    Dock Catalog Widget
        ${is_docked}=    Set Variable    ${True}
        Element Text Should Be    data:testid:catalog-system-dropdown    ${label}
        Element Text Should Be    data:testid:catalog-rendering-column-x-dropdown    ${x}
        Element Text Should Be    data:testid:catalog-rendering-column-y-dropdown    ${y}
        Plot Catalog
        Sources Should Be At    ${POSITIONS}
        Click Element    ${CATALOG_WIDGET_CLOSE_BUTTON}
        Sources Should Be At    ${{[]}}
        # the empty widget is still there
        Element Should Contain    ${CATALOG_TITLE}    Catalog
    END
    [Teardown]    Teardown Load Image Test

Catalogs In Pixel Coordinates
    [Documentation]    The first pixel is 0 in the system PIX0, and 1 in PIX1. The system is selected in the widget, because the file has none.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    Create VOTable    ${TEST_FOLDER}/pixels.vot    ${{['x double', 'y double', 'x_image double', 'y_image double']}}
    ...    ${{[[x, y, x + 1, y + 1] for x, y in $POSITIONS]}}    ${EMPTY}
    Load Generated Catalog    pixels.vot
    Dock Catalog Widget
    Page Should Contain Element    css:[data-testid="catalog-plot-button"].bp6-disabled
    # the columns are selected by their names
    Select In Dropdown    catalog-system-dropdown    PIX0
    Element Text Should Be    data:testid:catalog-rendering-column-x-dropdown    x
    Element Text Should Be    data:testid:catalog-rendering-column-y-dropdown    y
    Plot Catalog
    Sources Should Be At    ${POSITIONS}
    Select In Dropdown    catalog-system-dropdown    PIX1
    Element Text Should Be    data:testid:catalog-rendering-column-x-dropdown    x_image
    Element Text Should Be    data:testid:catalog-rendering-column-y-dropdown    y_image
    Element Text Should Be    ${CATALOG_WIDGET_PLOT_BUTTON}    Update plot
    Plot Catalog
    Sources Should Be At    ${POSITIONS}
    # the same numbers are one pixel further to the lower left
    Select In Dropdown    catalog-rendering-column-x-dropdown    x
    Select In Dropdown    catalog-rendering-column-y-dropdown    y
    Plot Catalog
    Sources Should Be At    ${{[(x - 1, y - 1) for x, y in $POSITIONS]}}
    [Teardown]    Teardown Load Image Test

Positions In Coordinate Formats
    [Documentation]    The sources are at the right positions for all formats of the coordinates.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${sky}=    Get Sky Positions    ${TEST_FOLDER}/sky.fits    ${POSITIONS}
    ${is_docked}=    Set Variable    ${False}
    # name, data type, units, and expressions for the longitude and the latitude in degrees, or styles of "Format Angle"
    FOR    ${name}    ${type}    ${x_unit}    ${y_unit}    ${x_format}    ${y_format}    IN
    ...    degrees    double    deg    deg    {}    {}
    ...    arcseconds    double    arcsec    arcmin    {} * 3600    {} * 60
    ...    hours    double    h    deg    {} / 15    {}
    ...    radians    double    rad    rad    math.radians({})    math.radians({})
    ...    colons    char    h:m:s    d:m:s    h:m:s    d:m:s
    ...    letters    char    ${EMPTY}    ${EMPTY}    hms    dms
    ...    spaces    char    h:m:s    d:m:s    h m s    d m s
        IF    '${type}' == 'char'
            ${rows}=    Create List
            FOR    ${position}    IN    @{sky}
                ${x}=    Format Angle    ${position}[0]    ${x_format}
                ${y}=    Format Angle    ${position}[1]    ${y_format}
                Append To List    ${rows}    ${{[$x, $y]}}
            END
        ELSE
            ${rows}=    Evaluate    [[eval($x_format.format(x), {'math': math}), eval($y_format.format(y), {'math': math})] for x, y in $sky]
        END
        Create VOTable    ${TEST_FOLDER}/${name}.vot    ${{[f'ra {$type} {$x_unit}'.strip(), f'dec {$type} {$y_unit}'.strip()]}}    ${rows}
        Load Generated Catalog    ${name}.vot
        IF    not ${is_docked}    Dock Catalog Widget
        ${is_docked}=    Set Variable    ${True}
        Plot Catalog
        Sources Should Be At    ${POSITIONS}
        Click Element    ${CATALOG_WIDGET_CLOSE_BUTTON}
        Sources Should Be At    ${{[]}}
    END
    [Teardown]    Teardown Load Image Test

Broken And Empty Catalog Files
    [Documentation]    A broken file cannot be loaded, and there is an error message for a file without rows. The loaded catalog is kept.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    Load Sky Catalog    good.vot    ${POSITIONS}
    Dock Catalog Widget
    Plot Catalog
    ${load_button}=    Set Variable    //*[contains(@class, "file-browser-dialog")]//a[normalize-space()="Load catalog"]
    # the file ends in the middle of a tag
    Create File    ${TEST_FOLDER}/broken.vot    <?xml version="1.0"?><VOTABLE version="1.3"><RESOURCE><TABLE><FIELD name="ra"
    Open File Browser    Import Catalog
    Select Files    good.vot    good.vot
    Wait Until Page Contains Element    ${load_button}\[not(contains(@class, "bp6-disabled"))]
    Select Files    broken.vot    broken.vot
    Wait Until Page Contains Element    ${load_button}\[contains(@class, "bp6-disabled")]
    Create VOTable    ${TEST_FOLDER}/empty.vot    ${{['ra double deg', 'dec double deg']}}    ${{[]}}
    Click Element    css:.file-browser-dialog [aria-label="Close"]
    Wait Until File Browser Is Closed
    Open File Browser    Import Catalog
    Select Files    empty.vot    empty.vot
    Click Element    ${load_button}
    Wait Until Page Contains Element    css:.bp6-alert
    Element Should Contain    css:.bp6-alert    Error loading catalogs
    Click Element    //*[contains(@class, "bp6-alert")]//button[normalize-space()="OK"]
    Wait Until Page Does Not Contain Element    css:.bp6-alert
    Run Keyword And Ignore Error    Click Element    css:.file-browser-dialog [aria-label="Close"]
    Wait Until File Browser Is Closed
    Element Should Contain    ${CATALOG_TITLE}    good.vot
    Catalog Info Should Be    Showing 1 to 5 of total 5 entries
    Sources Should Be At    ${POSITIONS}
    [Teardown]    Teardown Load Image Test

Catalogs Of Several Images
    [Documentation]    A catalog belongs to the image that was active. A matched image shows it, too. It is closed together with its image.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    Load Sky Catalog    first.vot    ${POSITIONS}
    Dock Catalog Widget
    Plot Catalog
    Load Sky Image    shifted.fits    Append Image    Append    CRPIX1=61.0
    # the second image has no catalog
    Element Should Contain    css:.catalog-overlay    No catalog file loaded
    ${panels}=    Create List    css:[id="image-panel-0-0"] .region-stage    css:[id="image-panel-1-0"] .region-stage
    Select Image In List    0
    Catalog Info Should Be    Showing 1 to 5 of total 5 entries
    Mouse Over    ${panels}[0]
    Click Element    css:[id="image-panel-0-0"] [data-testid="zoom-to-fit-button"]
    Sources Should Be At    ${POSITIONS}    stage=${panels}[0]
    Sources Should Be At    ${{[]}}    stage=${panels}[1]
    # in the view of the first image, the sources of a matched image are at the same positions
    Click Matching Button    1    XY
    Sources Should Be At    ${POSITIONS}    stage=${panels}[0]
    Sources Should Be At    ${POSITIONS}    stage=${panels}[1]
    # close the image with the catalog
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Close Image']
    ${is_asked}=    Run Keyword And Return Status    Wait Until Page Contains Element    css:.bp6-alert    timeout=2
    IF    ${is_asked}    Click Element    //*[contains(@class, "bp6-alert")]//button[normalize-space()="OK"]
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    shifted.fits
    Element Should Contain    css:.catalog-overlay    No catalog file loaded
    Sources Should Be At    ${{[]}}
    [Teardown]    Teardown Load Image Test

SIMBAD Query With Simulated Server
    [Documentation]    The answer comes from the test, so the test needs no internet. Check the request, the table and the sources.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${sky}=    Get Sky Positions    ${TEST_FOLDER}/sky.fits    ${POSITIONS}
    ${metadata}=    Evaluate    [{'name': name, 'datatype': kind, 'unit': unit, 'description': name} for name, kind, unit in [('main_id', 'char', None), ('ra', 'double', 'deg'), ('dec', 'double', 'deg')]]
    ${reply}=    Evaluate    json.dumps({'metadata': $metadata, 'data': [[f'Object {index}', *position] for index, position in enumerate($sky)]})    modules=json
    Simulate Online Servers    ${reply}
    Open Query Dialog
    Fill Input Field    data:testid:catalog-query-center-x-input    10:00:02
    Fill Input Field    data:testid:catalog-query-center-y-input    2:01:30
    Fill Input Field    data:testid:catalog-query-search-radius-input    0.05
    Fill Input Field    data:testid:catalog-query-max-objects-input    25
    Click Element    ${QUERY_DIALOG}//a[normalize-space()="Query"]
    Wait Until Page Does Not Contain Element    ${QUERY_DIALOG}
    ${request}=    Get Last Online Request
    Should Contain    ${request}    simbad
    Should Contain    ${request}    Top 25
    ${circle}=    Evaluate    [float(number) for number in re.search(r"CIRCLE\\('ICRS',([^)]*)\\)", $request).group(1).split(',')]    modules=re
    Numbers Should Be Close    ${circle}    ${{[150 + 2 / 240, 2.025, 0.05]}}    1e-7
    Element Should Contain    ${CATALOG_TITLE}    SIMBAD_ICRS
    Catalog Info Should Be    Showing 1 to 5 of total 5 entries
    Catalog Column Should Be    main_id    Object 0    Object 1    Object 2    Object 3    Object 4
    Catalog Column Should Be    ra    @{{[position[0] for position in $sky]}}
    Dock Catalog Widget
    Plot Catalog
    Sources Should Be At    ${POSITIONS}
    # an empty answer
    ${reply}=    Evaluate    json.dumps({'metadata': $metadata, 'data': []})    modules=json
    Simulate Online Servers    ${reply}
    Open Query Dialog
    Click Element    ${QUERY_DIALOG}//a[normalize-space()="Query"]
    Wait Until Element Contains    ${QUERY_DIALOG}    No objects found
    [Teardown]    Teardown Load Image Test

VizieR Query With Simulated Server
    [Documentation]    The answer comes from the test, so the test needs no internet. The first request gives the names of the tables, and the
    ...    second one the data of the selected table.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${sky}=    Get Sky Positions    ${TEST_FOLDER}/sky.fits    ${POSITIONS}
    ${fields}=    Create List    _RAJ2000 double deg    _DEJ2000 double deg    Name char    Vmag float mag
    ${reply}=    Get VOTable    ${fields}    ${{[[*position, f'Star {index}', index + 0.5] for index, position in enumerate($sky)]}}    ${EMPTY}    J/test/table1
    Simulate Online Servers    ${reply}
    Open Query Dialog
    Select In Dropdown    catalog-query-database-select-button    VizieR
    Fill Input Field    data:testid:catalog-query-center-x-input    10:00:02
    Fill Input Field    data:testid:catalog-query-center-y-input    2:01:30
    Fill Input Field    data:testid:catalog-query-search-radius-input    0.05
    Fill Input Field    data:testid:catalog-query-max-objects-input    25
    Click Element    ${QUERY_DIALOG}//a[normalize-space()="Query"]
    ${table_input}=    Set Variable    ${QUERY_DIALOG}//input[@placeholder="Please select catalog tables"]
    Wait Until Page Contains Element    ${table_input}
    # the coordinates are FK5 (J2000), which is within 0.03 arcsec of ICRS
    Request Should Have VizieR Parameters    ${{[150 + 2 / 240, 2.025]}}    0.05
    Click Element    ${table_input}
    Click Element    //a[contains(@class, "bp6-menu-item") and contains(., "Description of J/test/table1")]
    Press Keys    None    ESCAPE
    Click Element    ${QUERY_DIALOG}//a[normalize-space()="Load selected"]
    Wait Until Page Does Not Contain Element    ${QUERY_DIALOG}
    ${request}=    Request Should Have VizieR Parameters    ${{[150 + 2 / 240, 2.025]}}    0.05
    Should Be Equal    ${request}[-source]    J/test/table1,
    Should Be Equal    ${request}[-out.max]    25
    Element Should Contain    ${CATALOG_TITLE}    J/test/table1
    Element Text Should Be    data:testid:catalog-system-dropdown    FK5
    Catalog Info Should Be    Showing 1 to 5 of total 5 entries
    Catalog Column Should Be    Name    Star 0    Star 1    Star 2    Star 3    Star 4
    Dock Catalog Widget
    Plot Catalog
    Sources Should Be At    ${POSITIONS}
    [Teardown]    Teardown Load Image Test

*** Keywords ***
Header Table Should Be
    [Documentation]    Each row is "name|unit|type". The description is always "Description of name" in a VOTable.
    [Arguments]    @{rows}
    # the table only has the elements of the visible rows
    ${actual}=    Execute Async Javascript
    ...    const done = arguments[0];
    ...    (async () => {
    ...        const cell = (row, column) => document.querySelector(`[data-testid="catalog-header-table-\${row}-\${column}"]`);
    ...        const table = cell(0, 0).closest('.bp6-table-container');
    ...        const scroller = table.querySelector('.bp6-table-quadrant-main .bp6-table-quadrant-scroll-container');
    ...        const rows = [];
    ...        for (let top = 0; top < scroller.scrollHeight; top += 60) {
    ...            scroller.scrollTop = top;
    ...            await new Promise(resolve => setTimeout(resolve, 100));
    ...            while (cell(rows.length, 0)) rows.push([0, 1, 2].map(column => cell(rows.length, column).innerText).join('|'));
    ...        }
    ...        done(rows);
    ...    })();
    Lists Should Be Equal    ${actual}    ${rows}

Open Query Dialog
    Click Element    data:testid:online-data-query-dialog-button
    Wait Until Page Contains Element    ${QUERY_DIALOG}

Simulate Online Servers
    [Documentation]    Answer all requests to SIMBAD and VizieR with a text, instead of sending them.
    [Arguments]    ${reply}
    Execute Javascript
    ...    window.onlineReply = arguments[0];
    ...    if (!window.onlineRequests) {
    ...        window.onlineRequests = [];
    ...        const open = XMLHttpRequest.prototype.open;
    ...        XMLHttpRequest.prototype.open = function (method, url, ...others) {
    ...            if (/simbad|vizier/i.test(url)) {
    ...                window.onlineRequests.push(String(url));
    ...                url = URL.createObjectURL(new Blob([window.onlineReply]));
    ...            }
    ...            return open.call(this, method, url, ...others);
    ...        };
    ...    }
    ...    ARGUMENTS    ${reply}

Get Last Online Request
    ${url}=    Execute Javascript    return window.onlineRequests.at(-1);
    ${url}=    Evaluate    urllib.parse.unquote_plus($url)    modules=urllib.parse
    RETURN    ${url}

Request Should Have VizieR Parameters
    [Arguments]    ${center}    ${radius}
    ${url}=    Get Last Online Request
    Should Contain    ${url}    vizier    ignore_case=True
    ${parameters}=    Evaluate    dict(part.split('=', 1) for part in $url.split('?', 1)[1].split('&') if '=' in part)
    Numbers Should Be Close    ${{$parameters['-c'].split()}}    ${center}    1e-5
    Numbers Should Be Close    ${{[$parameters['-c.rd']]}}    ${{[${radius}]}}    1e-9
    RETURN    ${parameters}

Mirror Sites Should Be Sorted By Time
    [Documentation]    The measured sites are first, from the fastest to the slowest. Then follow the ones that did not answer, and the disabled ones.
    ${sites}=    Execute Javascript    return [...document.querySelectorAll('.mirror-manager__item')].map(item => {
    ...    const result = item.querySelector('.mirror-manager__result');
    ...    return [['is-ok', 'is-fail', 'is-disabled'].findIndex(name => result.classList.contains(name)), result.textContent.trim()]})
    Log    ${sites}
    # a time is shown such as "850ms" or "1.25s"
    ${order}=    Evaluate    [[status, (float(text[:-2]) / 1000 if text.endswith('ms') else float(text[:-1])) if status == 0 else 0] for status, text in $sites]
    Should Be Equal As Integers    ${order}[0][0]    0    msg=No mirror site answered
    Should Be Equal    ${order}    ${{sorted($order)}}    msg=The mirror sites are not sorted by time
