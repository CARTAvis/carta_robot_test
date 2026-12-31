*** Settings ***
Documentation     Check workspace features
...               The tests from "List Of Workspaces" on use images that they generate, and a private home folder with their workspaces.
Resource          ../resource.robot
Library           ../utilities/CatalogLibrary.py
Library           ../utilities/FitsLibrary.py
Library           ../utilities/PixelLibrary.py
Library           ../utilities/RegionLibrary.py


*** Variables ***
${WORKSPACES}    .carta/config/workspaces
${WORKSPACE_DIALOG}    //*[contains(@class, "workspace-dialog")]
${WORKSPACE_NAME_INPUT}    css:.workspace-name-input input
${WORKSPACE_ALERT}    //*[contains(@class, "bp6-alert") and contains(@class, "bp6-dialog")]
${RECOVERY_DIALOG}    css:.workspace-restore-dialog
${REPORT_DIALOG}    css:.workspace-restore-report-dialog
# the number of the widget is different after the workspace is opened
${RESTORED_CATALOG_TITLE}    css:[data-testid^="catalog-overlay-component-"][data-testid$="-header-title"]
${SHARE_BUTTON}    //a[.//*[@data-icon="share"]]
${SHARE_DIALOG}    //*[contains(@class, "share-workspace-dialog")]
# replace NAME with the name of the file
${WORKSPACE_FILE}    //*[@data-testid="workspace-info-file" and .//*[normalize-space(text())="NAME"]]
${ARITHMETIC_INPUT}    //input[@placeholder="Enter an image arithmetic expression"]
${SCALING_DROPDOWN}    //*[@data-testid="render-config-0-content"]//label[normalize-space()="Scaling"]/following-sibling::div//button
${DEFAULT_COLORMAP}    //*[@data-testid="preference-dialog"]//*[contains(@class, "bp6-form-group")][label[normalize-space()="Default colormap"]]//button
# the last colors of the colormaps of matplotlib
${MAGMA_COLOR}    252,253,191
${VIRIDIS_COLOR}    253,231,37
# replace LABEL with the label of the field in the open tab
${IMAGE_VIEW_SETTING}    //*[contains(@class, "image-view-settings")]//*[@role="tabpanel" and not(@aria-hidden="true")]//*[contains(@class, "bp6-form-group")][label[starts-with(normalize-space(), "LABEL")]]


*** Test Cases ***
Workspace - Image Viewer
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image   spire500_ext.fits
    # create a region
    Click Element    data:testid:rectangle-region-shortcut-button
    Drag And Drop By Offset    ${VIEWER_DIV}    100    100
    # append the same image but with a different HDU
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Append Image']
    Click Element    ${FILE_BROWSER_FILTER_MODE_BUTTON}
    Click Element    //*[normalize-space(text())='Fuzzy search']
    Input Text    ${FILE_FILTER}    spire500_ext.fits
    Wait Until Element Contains    ${FILE_LIST}   spire500_ext.fits
    Sleep    0.2
    Click Element    //*[normalize-space(text())='spire500_ext.fits']
    Wait Until Element Contains    ${FILE_INFO_TEXT}    Name
    Wait Until Element Is Enabled    //*[normalize-space(text())='Append']    timeout=2
    # select HDU
    Click Element    //*[normalize-space(text())='7: coverage']
    # append the image with a custom HDU
    Click Element    //*[normalize-space(text())='Append']

    # match them
    Click Element    data:testid:image-list-0-matching-xy
    Mouse Over    ${VIEWER_10_CANVAS}
    # generate contours
    Click Element    data:testid:contour-dialog-button
    Input Text    css:[data-testid="contour-config-level-input-form"] input    10
    Click Element    //*[contains(text(), "Styling")]
    Fill Input Field    data:testid:contour-thickness-input    5
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}

    # generate vector overlay
    Click Element    data:testid:vector-dialog-button
    Click Element    ${VECTOR_FIELD_RENDERING_THRESHOLD_TOGGLE}
    Press Keys    ${VECTOR_FIELD_RENDERING_THRESHOLD_INPUT}    DELETE
    Input Text    ${VECTOR_FIELD_RENDERING_THRESHOLD_INPUT}    16.5
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}

    Show Widget    region-list-0
    ${rows}=    Get Region List
    ${region}=    Set Variable    ${rows}[-1]
    Test Workspace Snapshot
    # the settings are the ones that were entered
    ${contours}=    Get Numbers In Dialog    data:testid:contour-dialog-button    contour-dialog
    Should Contain    ${contours}    ${10.0}    msg=The contour level is wrong
    Element Attribute Value Should Be    data:testid:contour-thickness-input    value    5
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    ${vectors}=    Get Numbers In Dialog    data:testid:vector-dialog-button    vector-overlay-dialog
    Should Contain    ${vectors}    ${16.5}    msg=The threshold of the vectors is wrong
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    # the images are still the ones of the two HDUs, and the region is at the same place
    Show Widget    region-list-0
    ${rows}=    Get Region List
    Should Be Equal    ${rows}[-1]    ${region}
    FOR    ${index}    ${hdu}    IN    0    1    1    7
        Select Image In List    ${index}
        Cursor Values Should Be    a    a=spire500_ext.fits[${hdu}]
    END
    [Teardown]    Kill carta_backend And Close Browser


Workspace - Multicolor Blending
    [Setup]    Setup carta_backend And Open Browser To CARTA

    Input Text    ${FILE_FILTER}    disk
    Wait Until Element Contains    ${FILE_LIST}   disk_0.fits
    Click Element    //*[contains(text(), "disk_0.fits")]
    Wait Until Element Contains    ${FILE_INFO_TEXT}    Name
    Wait Until Element Is Enabled    ${LOAD_BUTTON}    timeout=2
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    Click Element    //*[contains(text(), "disk_1.fits")]    modifier=COMMAND
    Click Element    //*[contains(text(), "disk_2.fits")]    modifier=COMMAND
    ELSE
    Click Element    //*[contains(text(), "disk_1.fits")]    modifier=CTRL
    Click Element    //*[contains(text(), "disk_2.fits")]    modifier=CTRL
    END
    # click the "Load with RGB blending" button
    Click Element    //a[contains(., "Load with RGB blending")]
    Sleep    2

    # change blue channel colormap
    Click Element    //*[@id="root"]/div/div[16]/div/div[6]/div/div/div/div[4]/div/span[2]/div/button
    Click Element    //*[normalize-space(text())='tab10']

    # change green channel opacity to 0.5
    Repeat Keyword    5    Click Element    //*[@id="root"]/div/div[16]/div/div[6]/div/div/div/div[3]/div/div/span[1]/div/div[2]/button[2]

    Mouse Over    ${VIEWER_11_CANVAS}
    Test Workspace Snapshot
    # the layers and their opacity
    ${layers}=    Execute Javascript    return [...document.querySelectorAll('.layer-config')].map(layer => layer.innerText.split('\\n').pop() + ' ' + layer.querySelector('input').value);
    Should Be Equal    ${layers}    ${{['disk_0.fits 1', 'disk_1.fits 0.5', 'disk_2.fits 1']}}
    [Teardown]    Kill carta_backend And Close Browser


Workspace - Catalog
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    m51_151_MHz.fits
    Mouse Over    ${VIEWER_DIV}
    Change Raster Colormap    greys
    Load Catalog File    m51_simbad.xml
    # dock the catalog widget and close widgets to create more space
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${IMAGE_LIST_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0    
    # disable TYPED_ID column
    Click Element    //*[@id="root"]/div/div[16]/div/div[8]/div/div/div[2]/div[1]/div/div[1]/div[5]/div/div[2]/div[2]/div/div/div/div[3]/div/label
    Sleep    1
    # apply a filter 
    Input Text    data:testid:filterable-table-filter-input-0    50..100
    Click Element    data:testid:catalog-filter-button
    # enable catalog image overlay
    Click Element    data:testid:catalog-plot-button

    # set up size mapping
    # click the size button to launch the settings dialog
    Click Element    data:testid:catalog-size-button
    # click the shape dropdown menu to see its context
    Click Element    data:testid:catalog-settings-shape-dropdown
    # select the line segment shape
    Click Element    data:testid:catalog-settings-shape-ellipse-lined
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

    # enable scatter plot with x=ANG_DIST y=RA_d
    Click Element    ${CATALOG_WIDGET_RENDERING_TYPE_DROPDOWN}
    Click Element    //a[contains(., "2D scatter")]
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_X_DROPDOWN}
    Click Element    //a[contains(., "ANG_DIST")]
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_Y_DROPDOWN}
    Click Element    //a[contains(., "RA_d")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    # dock the scatter plot widget
    Drag And Drop    data:testid:catalog-plot-0-header-dock-button    data:testid:render-config-0-header-title

    # enable histogram plot
    Click Element    ${CATALOG_WIDGET_RENDERING_TYPE_DROPDOWN}
    Click Element    //a[contains(., "Histogram")]
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_X_DROPDOWN}
    Click Element    //a[contains(., "ANG_DIST")]
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    # relocate the histogram plot widget
    Drag And Drop By Offset    data:testid:catalog-plot-1-header-title    100    0
    # select sources in the histogram
    Click Element At Coordinates    data:testid:catalog-histogram-plot    -200    0

    # fetch sources from SIMBAD
    Click Element    data:testid:online-data-query-dialog-button
    # reset mirror site list to default order
    Click Element    data:testid:catalog-query-mirror-select-button
    Click Element    data:testid:catalog-query-reset-mirrors-button
    Mouse Out    data:testid:catalog-query-reset-mirrors-button
    Click Element    data:testid:catalog-query-use-mirror-url-1-button
    Click Element    data:testid:catalog-query-mirror-select-button
    # limit to <=100 sources
    Press Keys    data:testid:catalog-query-max-objects-input    DELETE
    Click Element    data:testid:catalog-query-query-button
    Wait Until Page Does Not Contain    Online Data Query    timeout=30 
    # enable catalog image overlay
    Click Element    data:testid:catalog-plot-button

    # make the catalog widget to display catalog 1
    Click Element    data:testid:catalog-file-dropdown
    Click Element    //*[@id="listbox-7"]/li[1]/a
    Sleep    2

    Test Workspace Snapshot    98.885    # due to anti-aliasing error
    [Teardown]    Kill carta_backend And Close Browser


Workspace - Stokes QU Visualization
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image   image_IQU.fits
    Mouse Over    ${VIEWER_DIV}
    # enable Stokes analysis widget
    Click Element    id:StokesAnalysisWidgetButton
    # make the line plot with thicker line
    Click Element    data:testid:stokes-0-header-settings-button
    Click Element    //*[contains(text(), "Line Plot Styling")]
    Repeat Keyword    4    Click Element    data:testid:profiler-settings-line-width-input-increment-button
    # apply binning smoothing 
    Click Element    //*[contains(text(), "Smoothing")]
    Click Element    data:testid:smoothing-settings-method-dropdown
    Click Element    //*[contains(text(), "Binning")]
    Repeat Keyword    2    Click Element    data:testid:smoothing-settings-binning-width-input-increment-button
    Click Element    data:testid:stokes-0-floating-settings-0-header-close-button
    # box-zoom the QU plot
    Drag And Drop By Offset    data:testid:profiler-plot    100    50

    Test Workspace Snapshot
    # the settings are the ones that were entered
    Click Element    css:[data-testid^="stokes-"][data-testid$="-header-settings-button"]
    Element Attribute Value Should Be    data:testid:profiler-settings-line-width-input    value    3
    List Selection Should Be    data:testid:smoothing-settings-method-dropdown    Binning
    Element Attribute Value Should Be    data:testid:smoothing-settings-binning-width-input    value    4
    [Teardown]    Kill carta_backend And Close Browser

Workspace - Custom Restfreq For Spectral Matching
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Copy Workspace Snapshot JSON    e2e_ws_snapshot_custom_restfreq.json
    Load Workspace    e2e_ws_snapshot_custom_restfreq
    Sleep    1
    Test Workspace Snapshot
    Delete Workspace    e2e_ws_snapshot_custom_restfreq
    [Teardown]    Kill carta_backend And Close Browser


Workspace - bandscan line identification
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Copy Workspace Snapshot JSON    e2e_ws_snapshot_bandscan_lineID.json
    Load Workspace    e2e_ws_snapshot_bandscan_lineID
    Sleep    1
    Test Workspace Snapshot
    Delete Workspace    e2e_ws_snapshot_bandscan_lineID
    [Teardown]    Kill carta_backend And Close Browser

Workspace - Stokes Line Cube Analysis
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Copy Workspace Snapshot JSON    e2e_ws_snapshot_stokes_line_cube.json
    Load Workspace    e2e_ws_snapshot_stokes_line_cube
    Sleep    1
    Test Workspace Snapshot
    Delete Workspace    e2e_ws_snapshot_stokes_line_cube
    [Teardown]    Kill carta_backend And Close Browser


List Of Workspaces
    [Documentation]    Sort and search the list, and use special characters in the names.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    Save Workspace As    beta
    # CARTA shows the date of the file
    FOR    ${name}    ${days}    IN    Alpha    3    gamma 1    1    alphabet    2
        Copy File    ${PRIVATE_HOME}/${WORKSPACES}/beta.json    ${PRIVATE_HOME}/${WORKSPACES}/${name}.json
        Evaluate    os.utime($PRIVATE_HOME + '/${WORKSPACES}/${name}.json', (time.time() - ${days} * 86400,) * 2)    modules=os,time
    END
    Open Workspace Dialog    Open
    Workspaces Should Be    beta    gamma 1    alphabet    Alpha
    Click Element    data:testid:workspace-sort-date
    Workspaces Should Be    Alpha    alphabet    gamma 1    beta
    Click Element    data:testid:workspace-sort-name
    Workspaces Should Be    Alpha    alphabet    beta    gamma 1
    Click Element    data:testid:workspace-sort-name
    Workspaces Should Be    gamma 1    beta    alphabet    Alpha
    Fill Workspace Name    ALPHA
    Workspaces Should Be    alphabet    Alpha
    Fill Workspace Name    delta
    Workspaces Should Be
    Element Should Contain    ${WORKSPACE_DIALOG}    No workspaces match "delta"
    Close Workspace Dialog
    # the workspaces with special characters have another image, so that it is clear which one is opened
    Load Sky Image    other.fits    Append Image    Append
    @{names}=    Create List    a%20b #1&é    q?"x'\\y    日本
    FOR    ${name}    IN    @{names}
        Save Workspace As    ${name}
        File Should Exist    ${{$PRIVATE_HOME + '/' + $WORKSPACES + '/' + $name + '.json'}}
    END
    # spaces around the name are removed
    Save Workspace As    ${SPACE}padded${SPACE}
    File Should Exist    ${PRIVATE_HOME}/${WORKSPACES}/padded.json
    # a name can't have a slash
    Open Workspace Dialog    Save
    Fill Workspace Name    a/b
    Click Element    data:testid:workspace-save-button
    Wait Until Page Contains    Error saving workspace.
    Close Workspace Dialog
    Open Workspace Dialog    Open
    Workspaces Should Be    @{names}    padded    beta    gamma 1    alphabet    Alpha    in_order=${False}
    Close Workspace Dialog
    FOR    ${name}    IN    @{names}
        Open Workspace    beta
        Images Should Be    sky.fits    active=sky.fits
        Open Workspace    ${name}
        Images Should Be    sky.fits    other.fits    active=other.fits
    END
    Go To Workspace    ${names}[0]
    Wait Until Images Are Loaded
    Images Should Be    sky.fits    other.fits    active=other.fits
    [Teardown]    Teardown Load Image Test


Summary Of Workspace
    [Documentation]    The dialog shows what is in the workspace, before it is opened.
    [Setup]    Setup Region Test
    Load Sky Image    other.fits    Append Image    Append
    Create Sky Cube    cube.fits    x    4
    Load Generated Image    cube.fits    Append Image    Append
    Select Image In List    0
    Show Widget    region-list-0
    Import Regions    regions.reg    image    box(51,41,20,10,0)    box(26,26,10,10,0)
    Load Sky Catalog    sources.vot    ${{[(20, 20), (50, 40), (80, 60)]}}
    Move Catalog Widget Aside
    Mouse Over    data:testid:image-view-header-title
    Sleep    0.5
    Capture Page Screenshot    ${TEST_FOLDER}/page.png
    Save Workspace As    full
    Load Sky Image    single.fits
    Save Workspace As    small
    Reload CARTA
    Select Workspace    full
    Element Text Should Be    data:testid:workspace-info-counts    3 images · 1 catalog · 2 regions
    Files In Summary Should Be    sky.fits    other.fits    cube.fits    sources.vot
    File Status Should Be    sky.fits    Found    reference    2 regions
    File Status Should Be    cube.fits    Found    spectral reference
    # the picture has the screen from when the workspace was saved
    ${image}=    Set Variable    css:[data-testid="workspace-info-thumbnail"] img
    ${source}=    Get Element Attribute    ${image}    src
    Create Binary File    ${TEST_FOLDER}/thumbnail.png    ${{base64.b64decode($source.split(',')[1])}}
    ${page}    ${thumbnail}=    Evaluate    [numpy.asarray(PIL.Image.open(f'{$TEST_FOLDER}/{name}.png').convert('RGB').resize((320, 200))).astype(int) for name in ('page', 'thumbnail')]    modules=numpy,PIL.Image
    Should Be True    ${{abs($page - $thumbnail).mean()}} < 4
    Click Element    data:testid:workspace-info-thumbnail
    Wait Until Element Is Visible    data:testid:workspace-info-preview
    Sleep    0.5
    ${preview}=    Get Element Attribute    css:[data-testid="workspace-info-preview"] img    src
    Should Be Equal    ${preview}    ${source}
    ${width}    ${height}=    Get Element Size    ${image}
    ${large_width}    ${large_height}=    Get Element Size    css:[data-testid="workspace-info-preview"] img
    Should Be True    ${large_width} > 3 * ${width}
    Click Element    data:testid:workspace-info-preview
    Wait Until Page Does Not Contain Element    data:testid:workspace-info-preview
    Click Workspace    small
    Wait Until Element Contains    data:testid:workspace-info-counts    1 image · 0 catalogs · 0 regions
    Files In Summary Should Be    single.fits
    # nothing is opened yet
    Close Workspace Dialog
    Page Should Contain    No file loaded
    Open Workspace    full
    Images Should Be    sky.fits    other.fits    cube.fits    active=sky.fits
    Element Should Contain    ${RESTORED_CATALOG_TITLE}    sources.vot
    Show Widget    region-list-0
    Regions Should Be    Rectangle 50 40 20 10 0    Rectangle 25 25 10 10 0
    [Teardown]    Teardown Load Image Test


Replacing Workspace
    [Documentation]    CARTA asks before a workspace with the same name is replaced.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    Save Workspace As    session
    Load Sky Image    other.fits
    ${before}=    Get Binary File    ${PRIVATE_HOME}/${WORKSPACES}/session.json
    FOR    ${button}    IN    Cancel    OK
        Open Workspace Dialog    Save
        Fill Workspace Name    session
        Click Element    data:testid:workspace-save-button
        Wait Until Element Contains    ${WORKSPACE_ALERT}    A workspace named "session" already exists. Saving replaces it.
        Click Element    ${WORKSPACE_ALERT}//button[normalize-space()="${button}"]
        IF    $button == 'Cancel'
            Wait Until Page Does Not Contain Element    ${WORKSPACE_ALERT}
            Sleep    0.5
            ${after}=    Get Binary File    ${PRIVATE_HOME}/${WORKSPACES}/session.json
            Should Be Equal    ${after}    ${before}
            Element Should Be Visible    ${WORKSPACE_DIALOG}
            Close Workspace Dialog
        ELSE
            Dismiss Toast    Workspace saved
        END
    END
    ${files}=    Get Files In Workspace    session
    Should Be Equal    ${files}    ${{['other.fits']}}
    Reload CARTA
    Open Workspace    session
    Images Should Be    other.fits    active=other.fits
    [Teardown]    Teardown Load Image Test


Deleting Workspaces
    [Setup]    Setup Generated Image Test
    Load Sky Image
    Save Workspace As    w1
    FOR    ${index}    IN RANGE    2    7
        Copy File    ${PRIVATE_HOME}/${WORKSPACES}/w1.json    ${PRIVATE_HOME}/${WORKSPACES}/w${index}.json
    END
    Open Workspace Dialog    Open
    Click Element    data:testid:workspace-sort-name
    Workspaces Should Be    w1    w2    w3    w4    w5    w6
    # delete one of them, after canceling it
    Click Workspace    w6
    Delete Selected Workspaces    Delete the workspace    button=Cancel
    Workspaces Should Be    w1    w2    w3    w4    w5    w6
    Delete Selected Workspaces    Delete the workspace
    Workspaces Should Be    w1    w2    w3    w4    w5
    # select a range, and remove one from the selection
    Click Workspace    w1
    Click Workspace    w4    SHIFT
    Selected Workspaces Should Be    w1    w2    w3    w4
    Element Should Contain    data:testid:workspace-multi-selected    4 workspaces selected
    Click Workspace    w2    MODIFIER
    Selected Workspaces Should Be    w1    w3    w4
    # several workspaces can't be opened
    ${class}=    Get Element Attribute    data:testid:workspace-open-button    class
    Should Contain    ${class}    bp6-disabled
    Delete Selected Workspaces    Delete these 3 workspaces? This cannot be undone.
    Workspaces Should Be    w2    w5
    ${files}=    List Files In Directory    ${PRIVATE_HOME}/${WORKSPACES}
    Should Be Equal    ${files}    ${{['w2.json', 'w5.json']}}
    [Teardown]    Teardown Load Image Test


Opening Workspace By Double Click And Enter
    [Documentation]    The workspace replaces the images and regions that are open.
    [Setup]    Setup Region Test
    Import Regions    one.reg    image    box(51,41,20,10,0)
    Save Workspace As    first
    Load Sky Image    second.fits
    Load Sky Image    third.fits    Append Image    Append
    Show Widget    region-list-0
    Import Regions    two.reg    image    box(26,26,10,10,0)
    Save Workspace As    second
    Open Workspace Dialog    Open
    ${row}=    Get Workspace Row    first
    # the first click selects the workspace. CARTA only opens it after its files are checked
    Click Element    ${row}
    Wait Until Page Contains Element    data:testid:workspace-info-counts
    Sleep    0.5
    Double Click Element    ${row}
    Wait Until Workspace Is Open
    Images Should Be    sky.fits    active=sky.fits
    Show Widget    region-list-0
    Regions Should Be    Rectangle 50 40 20 10 0
    Open Workspace Dialog    Open
    Fill Workspace Name    second
    Press Keys    None    RETURN
    Wait Until Workspace Is Open
    Images Should Be    second.fits    third.fits    active=third.fits
    Show Widget    region-list-0
    Regions Should Be    Rectangle 25 25 10 10 0
    [Teardown]    Teardown Load Image Test


Restore Rendering And Overlays
    [Documentation]    Compare the settings and the image before and after the workspace is opened. The screenshot includes the title and the axes.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/gradient.fits    -32    x + 2.0 * y    100    80    &{SKY_IMAGE_HEADER}    BMAJ=0.01    BMIN=0.005    BPA=30.0
    Load Generated Image    gradient.fits
    Change Raster Colormap    viridis
    Click Element    css:[data-testid="render-config-invert-colormap-toggle"] + span
    Select Scaling Of Image    Squared
    Fill Input Field    ${RENDER_CONFIG_CLIP_MIN_CUBE}    20
    Fill Input Field    ${RENDER_CONFIG_CLIP_MAX_CUBE}    200
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Input Text    css:[data-testid="contour-config-level-input-form"] input    125
    Click Element    //*[contains(text(), "Styling")]
    Fill Input Field    data:testid:contour-thickness-input    4
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Wait Until Page Contains Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Toggle Image View Setting    Pan and Zoom    Offset coordinates
    Toggle Image View Setting    Title    Visible
    Toggle Image View Setting    Title    Custom text
    Fill Input Field    ${{$IMAGE_VIEW_SETTING.replace('LABEL', 'Text')}}//input    My title
    Open Image View Settings Tab    Beam
    Fill Input Field    ${{$IMAGE_VIEW_SETTING.replace('LABEL', 'Width')}}//input    5
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Click Toolbar Button    zoom-in-button
    Capture Image View    before.png    area=${VIEWER_DIV}
    Save Workspace And Reload Page    rendering
    Load Sky Image    # the workspace replaces it
    Open Workspace    rendering
    Images Should Be    gradient.fits    active=gradient.fits
    Show Widget    render-config-0
    Checkbox Should Be Selected    css:[data-testid="render-config-invert-colormap-toggle"]
    Element Text Should Be    ${SCALING_DROPDOWN}    Squared
    ${min}=    Get Value    ${RENDER_CONFIG_CLIP_MIN_CUBE}
    ${max}=    Get Value    ${RENDER_CONFIG_CLIP_MAX_CUBE}
    Numbers Should Be Close    ${{[$min, $max]}}    ${{[20, 200]}}
    Capture Image View    after.png    area=${VIEWER_DIV}
    Images Should Show The Same    ${TEST_FOLDER}/after.png    ${TEST_FOLDER}/before.png    tolerance=8    shift=0
    [Teardown]    Teardown Load Image Test


Restore Different Kinds Of Images
    [Documentation]    Compare the values at the cursor with the files after the workspace is opened.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/iqu.fits    -32    np.choose(np.arange(3).reshape(-1, 1, 1, 1), [x + 5.0, 3 + 0.1 * x, 4 + 0.1 * y])    100    80    1    3    &{SKY_IMAGE_HEADER}
    ...    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E9    CUNIT3='Hz'    CTYPE4='STOKES'    CRVAL4=1.0    CRPIX4=1.0    CDELT4=1.0
    Create FITS File    ${TEST_FOLDER}/i.fits    -32    x + 1.0    100    80    &{SKY_IMAGE_HEADER}
    Create FITS File    ${TEST_FOLDER}/q.fits    -32    y + 1000.0    100    80    &{SKY_IMAGE_HEADER}
    Evaluate    astropy.io.fits.HDUList([astropy.io.fits.PrimaryHDU(), astropy.io.fits.ImageHDU(numpy.ones((80, 100), 'f4'), name='one'), astropy.io.fits.ImageHDU(numpy.arange(8000).reshape(80, 100).astype('f4'), name='two')]).writeto($TEST_FOLDER + '/multi.fits')    modules=astropy.io.fits,numpy
    Load Generated Image    iqu.fits
    Go To Next Polarization    3
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Plinear
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Open File Browser    Append Image
    Select Files    multi    multi.fits
    Select From List By Value    css:[data-testid="file-info"] select    2
    Wait Until Element Contains    ${FILE_INFO_TEXT}    TWO
    Click File Browser Button    Append
    Open File Browser    Append Image
    Click Element    //*[contains(@class, "file-browser-dialog")]//button[normalize-space()="Filter"]
    Click Element    //*[normalize-space(text())='Image arithmetic']
    Input Text    ${ARITHMETIC_INPUT}    2*"i.fits"+"q.fits"
    Sleep    1
    Click File Browser Button    Append expression
    Open File Browser    Append Image
    Select Files    .fits    i.fits    q.fits
    Click Element    //a[normalize-space()="Load as hypercube"]
    Wait Until Page Contains Element    css:[data-testid="load-hypercube-button"]:not(.bp6-disabled)
    Click Element    data:testid:load-hypercube-button
    Wait Until File Browser Is Closed
    @{names}=    Create List    iqu.fits    multi.fits.HDU_2_TWO    2*"i.fits"+"q.fits"    hypercube_IQ.fits
    Images Should Be    @{names}    active=hypercube_IQ.fits
    Select Image In List    0
    Capture Image View    before.png
    Save Workspace And Reload Page    kinds
    Open Workspace    kinds
    Images Should Be    @{names}    active=iqu.fits
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Plinear
    Capture Image View    after.png
    Images Should Show The Same    ${TEST_FOLDER}/after.png    ${TEST_FOLDER}/before.png    tolerance=8    shift=0
    Cursor Values Should Be    np.hypot(a[1], a[2])    folder=${TEST_FOLDER}    a=iqu.fits
    Select Image In List    1
    Cursor Values Should Be    a    folder=${TEST_FOLDER}    a=multi.fits[2]
    Select Image In List    2
    Cursor Values Should Be    2 * a + b    folder=${TEST_FOLDER}    a=i.fits    b=q.fits
    Select Image In List    3
    Cursor Values Should Be    a    folder=${TEST_FOLDER}    a=i.fits
    Show Widget    animator-0
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes Q
    Cursor Values Should Be    a    folder=${TEST_FOLDER}    a=q.fits
    [Teardown]    Teardown Load Image Test


Restore Matching And Color Blending
    [Setup]    Setup Generated Image Test
    FOR    ${name}    ${expression}    IN    a.fits    x    b.fits    y    c.fits    x + y
        Create Sky Cube    ${name}    ${expression}    6
        IF    $name == 'a.fits'
            Load Generated Image    ${name}
        ELSE
            Load Generated Image    ${name}    Append Image    Append
        END
    END
    Click Matching Button    1    XY
    Click Matching Button    2    XY
    Click Matching Button    1    Z
    Click Matching Button    2    R
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Multi-Color Blending']
    ${layers}=    Set Variable    //*[@data-testid="render-config-0-content"]//*[text()="b.fits" or text()="c.fits"]
    Wait Until Page Contains Element    ${layers}    limit=2
    Select Image In List    0
    Show Widget    animator-0
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    Repeat Keyword    3    Click Element    ${ANIMATOR_NEXT_BUTTON}
    # the four images are shown together
    FOR    ${panel}    IN    0-0    1-0    0-1    1-1
        Wait Until Page Contains Element    css:#image-panel-${panel} .region-stage
    END
    Open Cursor Info
    Hover Over Image    10    15    css:#image-panel-0-0 .region-stage
    Press Keys    None    f
    Hover Over Image    -20    -25    css:#image-panel-0-0 .region-stage
    ${cursor}=    Get Text    css:[data-testid^="cursor-info-"][data-testid$="-content"]
    ${channels}=    Get Channels Of Images    3
    Should Be Equal    ${channels}    ${{[3, 3, 0]}}
    Capture Panels    before
    Save Workspace And Reload Page    matching
    Open Workspace    matching
    Matching Should Be    XY=reference,matched,matched    Z=reference,matched,-    R=reference,-,matched
    ${channels}=    Get Channels Of Images    3
    Should Be Equal    ${channels}    ${{[3, 3, 0]}}
    # the cursor is still frozen
    Hover Over Image    -30    -5    css:#image-panel-0-0 .region-stage
    Wait Until Element Contains    css:[data-testid^="cursor-info-"][data-testid$="-content"]    ${cursor}
    Capture Panels    after
    FOR    ${panel}    IN    0-0    1-0    0-1    1-1
        Images Should Show The Same    ${TEST_FOLDER}/after_${panel}.png    ${TEST_FOLDER}/before_${panel}.png    tolerance=8    shift=0
    END
    [Teardown]    Teardown Load Image Test


Preferences Of Workspace
    [Documentation]    The preferences in the workspace are used in this session. They do not replace the preferences of the user.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/gradient.fits    -32    x    100    80    &{SKY_IMAGE_HEADER}
    Load Sky Image
    Set Default Colormap    magma
    Save Workspace As    magma
    Set Default Colormap    viridis
    Reload CARTA
    Load Generated Image    gradient.fits
    Highest Color Should Be    ${VIRIDIS_COLOR}
    Open Workspace    magma
    Load Generated Image    gradient.fits    Append Image    Append
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Highest Color Should Be    ${MAGMA_COLOR}
    Default Colormap In File Should Be    viridis
    Reload CARTA
    Load Generated Image    gradient.fits
    Highest Color Should Be    ${VIRIDIS_COLOR}
    [Teardown]    Teardown Load Image Test


Window Of Different Size
    [Documentation]    The zoom is changed so that the same part of the image is visible.
    [Setup]    Setup Region Test
    Import Regions    box.reg    image    box(51,41,20,16,0) # color=red
    Click Toolbar Button    zoom-in-button
    Capture Regions    before.png
    ${bounds}=    Get Bounds Of Color    ${TEST_FOLDER}/before.png    255,0,0
    ${width}    ${height}=    Get Element Size    ${STAGE}
    Save Workspace As    window
    ${window_width}    ${window_height}=    Get Inner Size Of Window
    Set Window Size    1000    700
    Sleep    1
    ${new_window_width}    ${new_window_height}=    Get Inner Size Of Window
    Select Workspace    window
    Element Should Contain    data:testid:workspace-info    Saved ${window_width}×${window_height} · now ${new_window_width}×${new_window_height}
    Element Should Contain    data:testid:workspace-info    Different
    Open Selected Workspace
    ${new_width}    ${new_height}=    Get Element Size    ${STAGE}
    Should Be True    ${new_height} < 0.8 * ${height}
    ${ratio}=    Evaluate    min(${new_width} / ${width}, ${new_height} / ${height})
    Capture Regions    after.png
    ${expected}=    Evaluate    [size / 2 + (value + 0.5 - old / 2) * ${ratio} - 0.5 for value, size, old in zip($bounds, (${new_width}, ${new_height}) * 2, (${width}, ${height}) * 2)]
    Color Should Have Bounds    ${TEST_FOLDER}/after.png    255,0,0    ${expected}    tolerance=2.5
    Select Workspace    window
    Element Text Should Be    data:testid:workspace-open-window-button    Open in ${window_width}×${window_height} window
    Click Element    data:testid:workspace-open-window-button
    Switch Window    NEW    timeout=10s
    Location Should Contain    workspace=window
    Wait Until Images Are Loaded
    # there is a report if the browser could not make a window of this size
    ${has_report}=    Run Keyword And Return Status    Page Should Contain Element    ${REPORT_DIALOG}
    IF    ${has_report}    Close Report
    Images Should Be    sky.fits    active=sky.fits
    Show Widget    region-list-0
    Element Should Contain    data:testid:region-list-0-content    Rectangle
    [Teardown]    Teardown Load Image Test


Opening Workspace Without Missing Files
    [Documentation]    The dialog shows the missing files before the workspace is opened, and a report shows what was left out.
    [Setup]    Setup Region Test
    Load Sky Image    lost.fits    Append Image    Append
    Select Image In List    0
    Show Widget    region-list-0
    Import Regions    box.reg    image    box(51,41,20,10,0)
    Load Sky Catalog    lost.vot    ${{[(20, 20), (50, 40)]}}
    Move Catalog Widget Aside
    Save Workspace As    session
    Remove Files    ${TEST_FOLDER}/lost.fits    ${TEST_FOLDER}/lost.vot
    Reload CARTA
    Select Workspace    session
    File Status Should Be    sky.fits    Found
    File Status Should Be    lost.fits    Missing
    File Status Should Be    lost.vot    Missing
    Element Text Should Be    data:testid:workspace-open-button    Open without 2 items
    Open Selected Workspace    has_report=${True}
    Report Should Contain    Not restored    The image lost.fits    The catalog lost.vot    missing when the workspace was opened
    Close Report
    Images Should Be    sky.fits    active=sky.fits
    Show Widget    region-list-0
    Regions Should Be    Rectangle 50 40 20 10 0
    # the workspace still has all files, so nothing is lost if they are found again
    ${files}=    Get Files In Workspace    session
    Should Be Equal    ${files}    ${{['sky.fits', 'lost.fits']}}
    [Teardown]    Teardown Load Image Test


Locating Moved Files
    [Documentation]    One file is selected in the new folder. CARTA can find the other one there, and save the new folder.
    [Setup]    Setup Region Test
    Load Sky Image    moved.fits    Append Image    Append
    Load Sky Catalog    moved.vot    ${{[(20, 20), (50, 40)]}}
    Move Catalog Widget Aside
    Save Workspace As    session
    Create Directory    ${TEST_FOLDER}/new
    Move File    ${TEST_FOLDER}/moved.fits    ${TEST_FOLDER}/new/moved.fits
    Move File    ${TEST_FOLDER}/moved.vot    ${TEST_FOLDER}/new/moved.vot
    Reload CARTA
    FOR    ${button}    IN    Only this file    Move 1 more
        Select Workspace    session
        File Status Should Be    moved.fits    Missing
        Click Element    ${{$WORKSPACE_FILE.replace('NAME', 'moved.fits')}}//*[@data-testid="workspace-info-locate-button"]
        Choose File    ${TEST_FOLDER}/new    moved.fits
        Wait Until Element Contains    ${WORKSPACE_ALERT}    1 other missing file is under the same folder. Move it the same way?
        Click Element    ${WORKSPACE_ALERT}//button[normalize-space()="${button}"]
        Wait Until Page Does Not Contain Element    ${WORKSPACE_ALERT}
        File Status Should Be    moved.fits    New location
        File Status Should Be    moved.vot    ${{'Missing' if $button == 'Only this file' else 'New location'}}
        IF    $button == 'Only this file'
            Element Text Should Be    data:testid:workspace-open-button    Open without 1 item
            # the changes are not saved
            Close Workspace Dialog
            Reload CARTA
        END
    END
    Element Text Should Be    data:testid:workspace-open-button    Open
    Click Element    data:testid:workspace-info-save-button
    Wait Until Keyword Succeeds    5s    0.2s    Folders In Workspace Should Be    session    ${TEST_FOLDER}    ${TEST_FOLDER}/new
    Close Workspace Dialog
    Reload CARTA
    Open Workspace    session
    Images Should Be    sky.fits    moved.fits    active=moved.fits
    Element Should Contain    ${RESTORED_CATALOG_TITLE}    moved.vot
    [Teardown]    Teardown Load Image Test


Missing Reference Image
    [Documentation]    Other images, a color blending and an image arithmetic need the missing image.
    [Setup]    Setup Generated Image Test
    Load Sky Image    ref.fits
    Load Sky Image    a.fits    Append Image    Append
    Load Sky Image    b.fits    Append Image    Append
    Click Matching Button    1    XY
    Click Matching Button    2    XY
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Multi-Color Blending']
    Wait Until Page Contains Element    //*[@data-testid="render-config-0-content"]//*[text()="b.fits"]
    Open File Browser    Append Image
    Click Element    //*[contains(@class, "file-browser-dialog")]//button[normalize-space()="Filter"]
    Click Element    //*[normalize-space(text())='Image arithmetic']
    Input Text    ${ARITHMETIC_INPUT}    "ref.fits"+"a.fits"
    Sleep    1
    Click File Browser Button    Append expression
    Select Image In List    1
    Save Workspace As    session
    # without the reference image
    Move File    ${TEST_FOLDER}/ref.fits    ${TEST_FOLDER}/hidden.fits
    Reload CARTA
    Select Workspace    session
    File Status Should Be    ref.fits    Missing    reference
    Element Text Should Be    data:testid:workspace-open-button    Open without 2 items
    Open Selected Workspace    has_report=${True}
    Report Should Contain    The image ref.fits    The image "ref.fits"+"a.fits"    The color-blended image
    Close Report
    Images Should Be    a.fits    b.fits    active=a.fits
    Matching Should Be    XY=reference,-
    # without a layer of the color blending
    Move File    ${TEST_FOLDER}/hidden.fits    ${TEST_FOLDER}/ref.fits
    Remove File    ${TEST_FOLDER}/a.fits
    Reload CARTA
    Select Workspace    session
    File Status Should Be    a.fits    Missing
    Open Selected Workspace    has_report=${True}
    Report Should Contain    The image a.fits    The image "ref.fits"+"a.fits"    The layer a.fits of the color-blended image
    Close Report
    Show Widget    layer-list-0
    Wait Until Element Contains    data:testid:layer-list-0-content    Color Blending 1
    Element Should Contain    data:testid:layer-list-0-content    ref.fits
    Element Should Not Contain    data:testid:layer-list-0-content    a.fits
    Element Should Contain    data:testid:layer-list-0-content    b.fits
    Matching Should Be    XY=reference,matched
    [Teardown]    Teardown Load Image Test


Opening Workspace From URL With Missing File
    [Documentation]    CARTA asks what to do with the missing file. It can be skipped, or the new file can be saved in the workspace.
    [Setup]    Setup Region Test
    Load Sky Image    moved.fits
    Load Sky Image    other.fits    Append Image    Append
    Select Image In List    0
    Show Widget    region-list-0
    Import Regions    box.reg    image    box(51,41,20,10,0)
    Save Workspace As    session
    Create Directory    ${TEST_FOLDER}/new
    Move File    ${TEST_FOLDER}/moved.fits    ${TEST_FOLDER}/new/moved.fits
    # cancel
    Go To Workspace    session
    Wait For Recovery
    Element Should Contain    ${RECOVERY_DIALOG}    moved.fits
    Click Element    data:testid:workspace-restore-cancel-button
    Wait Until Page Contains    Cancelled opening workspace "session"
    Page Should Contain    No file loaded
    # skip
    Go To Workspace    session
    Wait For Recovery
    Click Element    data:testid:workspace-recovery-skip-button
    Wait Until Element Contains    ${RECOVERY_DIALOG}    Skipping it also leaves out 1 region.
    Click Element    data:testid:workspace-recovery-continue-button
    Report Should Contain    Not restored    The image moved.fits
    Close Report
    Images Should Be    other.fits    active=other.fits
    # choose the new file
    Go To Workspace    session
    Wait For Recovery
    Click Element    data:testid:workspace-recovery-repoint-button
    Choose File    ${TEST_FOLDER}/new    moved.fits
    Click Element    css:[data-testid="workspace-recovery-continue-button"]:not(.bp6-disabled)
    Report Should Contain    Opened from new locations    moved.fits
    Folders In Workspace Should Be    session    ${TEST_FOLDER}
    Click Element    data:testid:workspace-restore-report-write-back-button
    Wait Until Page Contains    Saved the new locations in workspace "session"
    Folders In Workspace Should Be    session    ${TEST_FOLDER}    ${TEST_FOLDER}/new
    Close Report
    Images Should Be    moved.fits    other.fits    active=moved.fits
    Show Widget    region-list-0
    Regions Should Be    Rectangle 50 40 20 10 0    image=new/moved.fits
    # nothing is missing now
    Go To Workspace    session
    Wait Until Images Are Loaded
    Images Should Be    moved.fits    other.fits    active=moved.fits
    # there is no such workspace
    Go To Workspace    unknown
    Wait Until Page Contains    Could not load workspace "unknown"    timeout=20
    Page Should Contain    No file loaded
    [Teardown]    Teardown Load Image Test


Sharing Workspace
    [Documentation]    A server that can share workspaces gives them an id, and returns a key for the link. carta_backend does neither of them, so the
    ...                test writes an id to the file, and answers the request for the key in the browser.
    [Setup]    Setup Region Test
    Save Workspace As    session
    Page Should Not Contain Element    ${SHARE_BUTTON}
    ${text}=    Get File    ${PRIVATE_HOME}/${WORKSPACES}/session.json
    Create Changed Workspace    session    ${text}    id=id-1    editable=${True}
    Go To Workspace    session
    Wait Until Images Are Loaded
    Click Element    ${SHARE_BUTTON}
    Wait Until Element Contains    ${SHARE_DIALOG}    Share Workspace: session
    Click Element    ${SHARE_DIALOG}//a[normalize-space()="Generate link"]
    Wait Until Page Contains    Could not generate a sharing link.
    Page Should Not Contain Element    ${SHARE_DIALOG}//input[@readonly]
    Click Element    ${SHARE_DIALOG}//button[@aria-label="Close"]
    Wait Until Page Does Not Contain Element    ${SHARE_DIALOG}
    # the regions that are new in the session are in the file, if it is saved before
    Show Widget    region-list-0
    Create Region File    ${TEST_FOLDER}/box.reg    image    box(51,41,20,10,0)
    Open File Browser    Import Regions
    Go To Folder In File Browser    ${TEST_FOLDER}
    Select Files    box.reg    box.reg
    Click File Browser Button    Load region
    Answer Request For Key    key-1
    Click Element    ${SHARE_BUTTON}
    Click Element    ${SHARE_DIALOG}//label[contains(., "Save workspace before sharing")]
    Click Element    ${SHARE_DIALOG}//a[normalize-space()="Generate link"]
    Wait Until Page Contains Element    ${SHARE_DIALOG}//input[@readonly]
    ${link}=    Get Value    ${SHARE_DIALOG}//input[@readonly]
    Should Be Equal    ${link}    ${LOGIN URL}/?key=key-1
    ${request}=    Execute Javascript    return window.requestForKey
    Should Be Equal    ${request}    POST /api/database/share/workspace/id-1
    ${workspace}=    Get Workspace From File    session
    ${regions}=    Evaluate    [region['id'] for file in $workspace['files'] for region in file.get('regionsSet', {}).get('regions', []) if region['id'] > 0]
    Length Should Be    ${regions}    1
    [Teardown]    Teardown Load Image Test

Files Changed After Saving Workspace
    [Setup]    Setup Generated Image Test
    Load Sky Image
    Create Sky Cube    cube.fits    x    6
    Load Generated Image    cube.fits
    Show Widget    animator-0
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    Repeat Keyword    5    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Load Sky Catalog    sources.vot    ${{[(20, 20), (50, 40), (80, 60)]}}
    Move Catalog Widget Aside
    Save Workspace As    session
    # the cube has fewer channels, and the catalog has fewer rows
    Create Sky Cube    cube.fits    x    3
    ${sky}=    Get Sky Positions    ${TEST_FOLDER}/sky.fits    ${{[(20, 20), (50, 40)]}}
    Create VOTable    ${TEST_FOLDER}/sources.vot    ${{['ra double deg', 'dec double deg']}}    ${sky}
    Reload CARTA
    Open Workspace    session    has_report=${True}
    Report Should Contain    Restored with changes    The catalog sources.vot now has 2 rows instead of 3
    Close Report
    Images Should Be    cube.fits    active=cube.fits
    # the last channel
    ${channels}=    Get Channels Of Images    1
    Should Be Equal    ${channels}    ${{[2]}}
    # the file is not an image any more
    Create File    ${TEST_FOLDER}/cube.fits    text
    Reload CARTA
    Select Workspace    session
    File Status Should Be    cube.fits    Missing
    Open Selected Workspace    has_report=${True}
    Report Should Contain    The image cube.fits
    [Teardown]    Teardown Load Image Test


Workspaces Of Other Versions And Broken Workspaces
    [Documentation]    The open session is kept if a workspace can't be opened.
    [Setup]    Setup Generated Image Test
    Load Sky Image    saved.fits
    Save Workspace As    saved
    ${text}=    Get File    ${PRIVATE_HOME}/${WORKSPACES}/saved.json
    ${workspace}=    Evaluate    json.loads($text)    modules=json
    ${version}=    Set Variable    ${workspace}[workspaceVersion]
    ${new}=    Evaluate    ${version} + 1
    Create Changed Workspace    newer    ${text}    workspaceVersion=${new}
    Create Changed Workspace    unreadable    ${text}    workspaceVersion=${new}    files=text
    Create Changed Workspace    older    ${text}    workspaceVersion=${1}
    Create Changed Workspace    invalid    ${text}    files=text
    Create File    ${PRIVATE_HOME}/${WORKSPACES}/broken.json    {"files":
    Create File    ${PRIVATE_HOME}/${WORKSPACES}/empty.json
    Load Sky Image    open.fits
    ${message}=    Set Variable    A newer version of CARTA saved this workspace, with workspace version ${new}.
    FOR    ${name}    ${summary}    IN
    ...    unreadable    ${message} This version of CARTA cannot read it.
    ...    invalid    Could not read the workspace
    ...    broken    Could not read the workspace
    ...    empty    Could not read the workspace
        Open Workspace Dialog    Open
        Click Workspace    ${name}
        Wait Until Element Contains    ${WORKSPACE_DIALOG}    ${summary}
        Click Element    data:testid:workspace-open-button
        Wait Until Page Contains    Could not load workspace "${name}"
        ${is_open}=    Run Keyword And Return Status    Page Should Contain Element    ${WORKSPACE_DIALOG}
        IF    ${is_open}    Close Workspace Dialog
        Images Should Be    open.fits    active=open.fits
    END
    Open Workspace    older
    Images Should Be    saved.fits    active=saved.fits
    Load Sky Image    open.fits
    Select Workspace    newer
    Element Should Contain    ${WORKSPACE_DIALOG}    ${message} This version of CARTA reads workspace version ${version}, so it may not restore every setting.
    Open Selected Workspace    has_report=${True}
    Report Should Contain    ${message}
    Close Report
    Images Should Be    saved.fits    active=saved.fits
    [Teardown]    Teardown Load Image Test


Items That Workspace Can Not Save
    [Setup]    Setup Generated Image Test
    Load Sky Image
    Create FITS File    ${TEST_FOLDER}/source.fits    -32    10 * np.exp(-((x - 50)**2 + (y - 40)**2) / 50)    100    80    &{SKY_IMAGE_HEADER}
    Load Generated Image    source.fits    Append Image    Append
    # the residual image needs the image that was fitted
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Element Contains    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1    timeout=20
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    Show Widget    layer-list-0
    Wait Until Element Contains    data:testid:layer-list-0-content    source_residual.fits
    Open Context Menu    data:testid:image-list-1-image-name
    Click Element    //a[contains(@class, "bp6-menu-item") and normalize-space()="Close image"]
    Wait Until Page Does Not Contain Element    //*[@data-testid="layer-list-0-content"]//*[text()="source.fits"]
    Open Workspace Dialog    Save
    Fill Workspace Name    session
    Wait Until Element Contains    ${WORKSPACE_DIALOG}    Will not be saved (1)
    Element Should Contain    ${WORKSPACE_DIALOG}    Could not save the image fitting images of source.fits: the image it was made from is closed
    Element Text Should Be    data:testid:workspace-save-button    Save without 1 item
    Click Element    data:testid:workspace-save-button
    Wait Until Page Contains    1 item(s) could not be saved in workspace "session".
    Click Element    css:.bp6-toast button[aria-label="Close"]
    # nothing can be saved while the image view is in another window
    Click Element    data:testid:image-view-header-popout-button
    Sleep    1
    Switch Window    MAIN
    Open Workspace Dialog    Save
    Element Should Contain    data:testid:workspace-save-blocker    Cannot save workspace while an image view is popped out. Please dock it first.
    Fill Workspace Name    blocked
    ${class}=    Get Element Attribute    data:testid:workspace-save-button    class
    Should Contain    ${class}    bp6-disabled
    File Should Not Exist    ${PRIVATE_HOME}/${WORKSPACES}/blocked.json
    Reload CARTA
    Open Workspace    session
    Images Should Be    sky.fits    active=sky.fits
    [Teardown]    Teardown Load Image Test


Message If Workspace Can Not Be Written
    [Documentation]    This test fails because of an issue of CARTA: the message is "Workspace saved", although no file was written. The backend
    ...    does not check if the file could be opened.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    # file systems allow names of 255 characters
    ${name}=    Evaluate    'n' * 260
    Run Keyword And Continue On Failure    Message Should Match Saved File    ${name}
    Create Directory    ${PRIVATE_HOME}/${WORKSPACES}
    Evaluate    os.chmod($PRIVATE_HOME + '/' + $WORKSPACES, 0o555)    modules=os
    Run Keyword And Continue On Failure    Message Should Match Saved File    session
    [Teardown]    Run Keywords    Run Keyword And Ignore Error    Evaluate    os.chmod($PRIVATE_HOME + '/' + $WORKSPACES, 0o755)    modules=os
    ...    AND    Teardown Load Image Test


*** Keywords ***
Open Workspace Dialog
    [Documentation]    The mode is "Open" or "Save".
    [Arguments]    ${mode}
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='${mode} Workspace']
    Wait Until Element Is Visible    ${WORKSPACE_NAME_INPUT}
    Sleep    0.5

Close Workspace Dialog
    Click Element    data:testid:workspace-dialog-header-close-button
    Wait Until Page Does Not Contain Element    ${WORKSPACE_DIALOG}

Fill Workspace Name
    [Documentation]    The name also filters the list.
    [Arguments]    ${name}
    # letters can get lost if the dialog is drawn again at the same time
    Wait Until Keyword Succeeds    5x    0.2s    Enter Workspace Name    ${name}
    Sleep    0.5

Enter Workspace Name
    [Arguments]    ${name}
    Clear Input Field    ${WORKSPACE_NAME_INPUT}
    IF    len($name) > 50
        # Selenium loses letters of a long text, so it is entered at once as if it was pasted
        ${input}=    Get WebElement    ${WORKSPACE_NAME_INPUT}
        Execute Javascript    Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set.call(arguments[0], arguments[1]);
        ...    arguments[0].dispatchEvent(new Event('input', {bubbles: true}));    ARGUMENTS    ${input}    ${name}
    ELSE
        Input Text    ${WORKSPACE_NAME_INPUT}    ${name}
    END
    ${value}=    Get Value    ${WORKSPACE_NAME_INPUT}
    Should Be Equal    ${value}    ${name}

Save Workspace As
    [Arguments]    ${name}
    Open Workspace Dialog    Save
    Fill Workspace Name    ${name}
    Click Element    data:testid:workspace-save-button
    Dismiss Toast    Workspace saved

Reload CARTA
    Reload Page
    Set Test Variable    ${IS_FOLDER_OPEN}    ${False}
    Wait Until Page Contains    No file selected.    timeout=20

Go To Workspace
    [Documentation]    Open CARTA with the name of the workspace in the URL.
    [Arguments]    ${name}
    Go To    ${LOGIN URL}/?workspace=${{urllib.parse.quote($name)}}

Get Workspace Row
    [Arguments]    ${name}
    ${rows}=    Get WebElements    data:testid:workspace-list-row
    ${row}=    Evaluate    [row for row in $rows if row.text.splitlines()[0] == $name][0]
    RETURN    ${row}

Click Workspace
    [Documentation]    The key SHIFT selects a range. MODIFIER, which is the command key on macOS or the control key, selects one more.
    [Arguments]    ${name}    ${key}=${False}
    ${modifier}=    Evaluate    ('COMMAND' if sys.platform == 'darwin' else 'CTRL') if $key == 'MODIFIER' else $key    modules=sys
    ${row}=    Wait Until Keyword Succeeds    5s    0.2s    Get Workspace Row    ${name}
    Click Element    ${row}    modifier=${modifier}
    Sleep    0.3

Select Workspace
    [Documentation]    Select the workspace in the dialog, and wait for its summary.
    [Arguments]    ${name}
    Open Workspace Dialog    Open
    Click Workspace    ${name}
    Wait Until Page Contains Element    data:testid:workspace-info-counts
    Wait Until Page Contains Element    css:[data-testid="workspace-open-button"]:not(.bp6-disabled)

Open Workspace
    [Arguments]    ${name}    ${has_report}=${False}
    Select Workspace    ${name}
    Open Selected Workspace    ${has_report}

Open Selected Workspace
    [Arguments]    ${has_report}=${False}
    Click Element    data:testid:workspace-open-button
    Wait Until Workspace Is Open    ${has_report}

Wait Until Workspace Is Open
    [Documentation]    CARTA only shows a report if something could not be restored.
    [Arguments]    ${has_report}=${False}
    Dismiss Toast    Workspace loaded    appear_timeout=30
    IF    ${has_report}
        Wait Until Element Is Visible    ${REPORT_DIALOG}
    ELSE
        Page Should Not Contain Element    ${REPORT_DIALOG}
    END

Wait Until Images Are Loaded
    [Documentation]    Wait for a workspace from the URL. There is no message after it is opened.
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    .fits    timeout=30
    Wait Until Page Does Not Contain    Opening workspace    timeout=30
    Sleep    1

Report Should Contain
    [Arguments]    @{texts}
    Wait Until Element Is Visible    ${REPORT_DIALOG}    timeout=30
    FOR    ${text}    IN    @{texts}
        Element Should Contain    ${REPORT_DIALOG}    ${text}
    END

Close Report
    Click Element    data:testid:workspace-restore-report-close-button
    Wait Until Page Does Not Contain Element    ${REPORT_DIALOG}

Wait For Recovery
    Wait Until Page Contains Element    data:testid:workspace-recovery-skip-button    timeout=30
    Page Should Contain Element    css:[data-testid="workspace-recovery-continue-button"].bp6-disabled

Workspaces Should Be
    [Documentation]    Check the names in the list.
    [Arguments]    @{names}    ${in_order}=${True}
    Wait Until Keyword Succeeds    5s    0.2s    Workspaces Should Be Now    ${names}    ${in_order}

Workspaces Should Be Now
    [Arguments]    ${names}    ${in_order}
    ${rows}=    Get WebElements    data:testid:workspace-list-row
    ${actual}=    Evaluate    [row.text.splitlines()[0] for row in $rows]
    IF    not ${in_order}
        ${actual}    ${names}=    Evaluate    [sorted($actual), sorted($names)]
    END
    Should Be Equal    ${actual}    ${names}

Selected Workspaces Should Be
    [Arguments]    @{names}
    ${rows}=    Get WebElements    css:[data-testid="workspace-list-row"][aria-selected="true"]
    ${actual}=    Evaluate    [row.text.splitlines()[0] for row in $rows]
    Should Be Equal    ${actual}    ${names}

Delete Selected Workspaces
    [Documentation]    Check the question, and answer it.
    [Arguments]    ${question}    ${button}=OK
    Click Element    ${WORKSPACE_DIALOG}//a[normalize-space()="Delete"]
    Wait Until Element Contains    ${WORKSPACE_ALERT}    ${question}
    Click Element    ${WORKSPACE_ALERT}//button[normalize-space()="${button}"]
    Wait Until Page Does Not Contain Element    ${WORKSPACE_ALERT}

Files In Summary Should Be
    [Arguments]    @{names}
    Expand Summary
    ${elements}=    Get WebElements    data:testid:workspace-info-file
    ${actual}=    Evaluate    [element.text.splitlines()[0] for element in $elements]
    Should Be Equal    ${actual}    ${names}

Expand Summary
    [Documentation]    Show the files of the images and the catalogs. They are hidden if all of them are found.
    FOR    ${group}    IN    Images    Catalogs
        ${caret}=    Set Variable    //*[@data-testid="workspace-info"]//*[contains(@class, "bp6-tree-node-content") and contains(., "${group}")]//*[contains(@class, "bp6-tree-node-caret-closed")]
        ${is_closed}=    Run Keyword And Return Status    Page Should Contain Element    ${caret}
        IF    ${is_closed}    Click Element    ${caret}
    END
    Sleep    0.4

File Status Should Be
    [Documentation]    The status is "Found", "Missing" or "New location". The other texts, such as "2 regions", are below the name of the file.
    [Arguments]    ${name}    ${status}    @{texts}
    ${file}=    Set Variable    ${{$WORKSPACE_FILE.replace('NAME', $name)}}
    Expand Summary
    Wait Until Element Contains    ${file}    ${status}
    FOR    ${text}    IN    @{texts}
        Element Should Contain    ${file}    ${text}
    END

Choose File
    [Documentation]    Select a file in the file browser, which was opened to find a missing file.
    [Arguments]    ${folder}    ${name}
    Wait Until Page Contains Element    ${FILE_LIST}
    Sleep    0.5
    Go To Folder In File Browser    ${folder}
    Select Files    ${name}    ${name}
    Click File Browser Button    Choose

Get Workspace From File
    [Arguments]    ${name}
    ${text}=    Get File    ${PRIVATE_HOME}/${WORKSPACES}/${name}.json
    ${workspace}=    Evaluate    json.loads($text)    modules=json
    RETURN    ${workspace}

Get Files In Workspace
    [Documentation]    Return the names of the images in the file of the workspace.
    [Arguments]    ${name}
    ${workspace}=    Get Workspace From File    ${name}
    RETURN    ${{[file['source']['filename'] for file in $workspace['files']]}}

Folders In Workspace Should Be
    [Documentation]    Check which folders the images and the catalogs of the workspace are in.
    [Arguments]    ${name}    @{folders}
    ${workspace}=    Get Workspace From File    ${name}
    ${actual}=    Evaluate    {'/' + item['source']['directory'].strip('/') for item in $workspace['files'] + $workspace['catalogs']}
    Should Be Equal    ${actual}    ${{set($folders)}}

Create Changed Workspace
    [Documentation]    Create a workspace from the text of another one with other values.
    [Arguments]    ${name}    ${text}    &{values}
    ${changed}=    Evaluate    json.dumps({**json.loads($text), **$values})    modules=json
    Create File    ${PRIVATE_HOME}/${WORKSPACES}/${name}.json    ${changed}

Message Should Match Saved File
    [Documentation]    Save a workspace. The message has to be an error if there is no file.
    [Arguments]    ${name}
    Open Workspace Dialog    Save
    Fill Workspace Name    ${name}
    Click Element    data:testid:workspace-save-button
    Wait Until Page Contains Element    css:.bp6-toast
    ${message}=    Get Text    css:.bp6-toast
    ${is_open}=    Run Keyword And Return Status    Page Should Contain Element    ${WORKSPACE_DIALOG}
    IF    ${is_open}    Close Workspace Dialog
    Wait Until Page Does Not Contain Element    css:.bp6-toast    timeout=10
    ${files}=    List Files In Directory    ${PRIVATE_HOME}/${WORKSPACES}
    ${is_saved}=    Evaluate    $name + '.json' in $files
    Should Be Equal    ${{'Workspace saved' in $message}}    ${is_saved}    The message is "${message}", but the file exists: ${is_saved}    values=False

Answer Request For Key
    [Documentation]    Answer the request for the key of a shared workspace in the browser. The method and the path are kept in window.requestForKey.
    [Arguments]    ${key}
    Execute Javascript
    ...    const open = XMLHttpRequest.prototype.open;
    ...    const answer = URL.createObjectURL(new Blob([JSON.stringify({success: true, shareKey: arguments[0]})], {type: 'application/json'}));
    ...    XMLHttpRequest.prototype.open = function (method, url, ...options) {
    ...        if (!url.includes('/share/workspace/')) return open.call(this, method, url, ...options);
    ...        window.requestForKey = method.toUpperCase() + ' ' + url;
    ...        return open.call(this, 'GET', answer, ...options);
    ...    };
    ...    ARGUMENTS    ${key}

Create Sky Cube
    [Documentation]    Create a cube with the sky coordinates of "Load Sky Image".
    [Arguments]    ${name}    ${expression}    ${channels}
    Create FITS File    ${TEST_FOLDER}/${name}    -32    ${expression}    100    80    ${channels}    &{SKY_IMAGE_HEADER}
    ...    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E9    CUNIT3='Hz'    RESTFRQ=1E11    SPECSYS='LSRK'

Select Scaling Of Image
    [Arguments]    ${scaling}
    Click Element    ${SCALING_DROPDOWN}
    Click Element    //*[contains(@class, "colormap-select-popover")]//a[normalize-space()="${scaling}"]
    Wait Until Page Does Not Contain Element    //*[contains(@class, "colormap-select-popover")]

Open Image View Settings Tab
    [Arguments]    ${tab}
    Click Element    //*[@role="tab" and normalize-space()="${tab}"]
    Sleep    0.3

Toggle Image View Setting
    [Arguments]    ${tab}    ${label}
    Open Image View Settings Tab    ${tab}
    Click Element    ${{$IMAGE_VIEW_SETTING.replace('LABEL', $label)}}//label[contains(@class, "bp6-switch")]
    Sleep    0.3

Capture Image View
    [Documentation]    Take a screenshot of an image. The mouse was on the image before, so that the cursor information is visible.
    [Arguments]    ${name}    ${stage}=${STAGE}    ${area}=${stage}
    Hover Over Image    10    15    ${stage}
    # the toolbar of the image is only visible if the mouse is on the image
    Mouse Over    data:testid:image-view-header-title
    Sleep    1
    Capture Element Screenshot    ${area}    ${TEST_FOLDER}/${name}

Capture Panels
    [Documentation]    Take a screenshot of each of the four images.
    [Arguments]    ${name}
    FOR    ${panel}    IN    0-0    1-0    0-1    1-1
        Capture Image View    ${name}_${panel}.png    css:#image-panel-${panel} .region-stage
    END

Get Numbers In Dialog
    [Documentation]    Open a dialog, and return the numbers in its input fields and tags.
    [Arguments]    ${button}    ${class}
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${button}
    Wait Until Page Contains Element    css:.${class} input
    ${texts}=    Execute Javascript    return [...document.querySelectorAll('.${class} input, .${class} .bp6-tag')].map(field => field.value || field.innerText);
    ${numbers}=    Evaluate    [float(text) for text in $texts if re.fullmatch(r'[-+.\\de]+', text)]    modules=re
    RETURN    ${numbers}

Get Channels Of Images
    [Documentation]    Return the channels in the image list.
    [Arguments]    ${n_images}
    Show Widget    layer-list-0
    Sleep    0.5
    @{channels}=    Create List
    FOR    ${index}    IN RANGE    ${n_images}
        ${channel}=    Get Text    css:[data-testid="layer-list-0-content"] .bp6-table-cell-row-${index}.bp6-table-cell-col-3
        Append To List    ${channels}    ${{int($channel)}}
    END
    RETURN    ${channels}

Set Default Colormap
    [Documentation]    Change the preference, which is used for the next images.
    [Arguments]    ${name}
    Click Element    data:testid:preference-dialog-button
    Click Element    //*[@data-testid="preference-dialog"]//*[@role="tab" and normalize-space()="Render Configuration"]
    Click Element    ${DEFAULT_COLORMAP}
    Click Element    //*[contains(@class, "bp6-popover")]//*[normalize-space(text())='${name}']
    Click Element    data:testid:preference-dialog-header-close-button
    Wait Until Keyword Succeeds    5s    0.2s    Default Colormap In File Should Be    ${name}

Default Colormap In File Should Be
    [Arguments]    ${name}
    ${text}=    Get File    ${PRIVATE_HOME}/.carta/config/preferences.json
    Should Be Equal    ${{json.loads($text)['colormap']}}    ${name}

Get Inner Size Of Window
    ${size}=    Execute Javascript    return [window.innerWidth, window.innerHeight]
    RETURN    ${size}

Highest Color Should Be
    [Documentation]    Check the color of the last column of the active image, which has the highest value.
    [Arguments]    ${color}
    Capture Image View    colors.png
    ${positions}    ${zoom}=    Get Screen Positions    ${{[(99, 20)]}}
    Pixel Should Have RGBA    ${TEST_FOLDER}/colors.png    @{positions}[0]    ${color},255    3

Move Catalog Widget Aside
    [Documentation]    Move the widget down, since it covers the image and the image list.
    Perform Mouse Actions    ${CATALOG_TITLE}    .drag_and_drop_by_offset($element, -100, 500)
    Sleep    0.3
