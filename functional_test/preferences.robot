*** Settings ***
Documentation     Check the settings of the preference dialog: what they change, when they take effect, and that they are kept. The tests use a private
...               home folder, so the preferences of the user do not change.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/PixelLibrary.py
Library           ../utilities/CatalogLibrary.py
Library           ../utilities/RegionLibrary.py


*** Variables ***
${PREFERENCE_DIALOG}    //*[@data-testid="preference-dialog"]
${VECTOR_DIALOG}    //*[contains(@class, "vector-overlay-dialog")]
${RENDER_CONFIG}    //*[contains(@class, "render-config-container")]

# ten columns of 10 pixels with the values 0 to 9. The five rows at the bottom are -10 and 20, and the ten rows at the top are NaN
${STEPS}    np.where(y >= 70, np.nan, np.where(y >= 5, x // 10, np.where(x < 50, -10, 20)))
# the colormap tab10 has ten constant colors, so the color shows in which tenth of the color range a pixel is
@{TAB10}    31,119,180    255,127,14    44,160,44    214,39,40    148,103,189    140,86,75    227,119,194    127,127,127
...    188,189,34    23,190,207


*** Test Cases ***
Preferences Kept After Reload
    [Documentation]    Change a setting in each tab, and check the file and the dialog after a reload. "Restore defaults" only changes the tab that is shown.
    [Setup]    Setup Generated Image Test
    Click Element    data:testid:file-browser-dialog-header-close-button
    # the tab, the label, the value in the dialog, and the name and the value in the file
    @{settings}=    Create List
    ...    ${{('Global', 'Spectral matching', 'Frequency', 'spectralMatchingType', 'FREQ')}}
    ...    ${{('Render Configuration', 'Default scaling', 'Log', 'scaling', 1)}}
    ...    ${{('Contour Configuration', 'Default contour levels', '7', 'contourNumLevels', 7)}}
    ...    ${{('Vector Overlay Configuration', 'Default pixel averaging', '6', 'vectorOverlayPixelAveraging', 6)}}
    ...    ${{('WCS and Image Overlay', 'Beam type', 'Solid', 'beamType', 'solid')}}
    ...    ${{('Catalog', 'Displayed columns', '5', 'catalogDisplayedColumnSize', 5)}}
    ...    ${{('Layout', 'Initial layout', 'Cube View', 'layout', 'Cube View')}}
    ...    ${{('Region', 'Paste offset', 'Image px', 'regionPasteOffsetUnit', 'imagePx')}}
    ...    ${{('Annotation', 'Point size', '12', 'pointAnnotationWidth', 12)}}
    ...    ${{('Performance', 'Low bandwidth mode', 'ON', 'lowBandwidthMode', True)}}
    ...    ${{('Compatibility', 'AIPS cube beam support', 'ON', 'compatibilityAipsBeamSupport', True)}}
    FOR    ${setting}    IN    @{settings}
        Set Preferences    ${setting}[0]    ${setting}[1]=${setting}[2]
    END
    Saved Preferences Should Be    ${settings}
    Reload Page
    Wait Until Page Contains Element    data:testid:file-browser-dialog-header-close-button    timeout=20
    Click Element    data:testid:file-browser-dialog-header-close-button
    Preferences Should Be Shown    ${settings}
    # the defaults of one tab
    Open Preferences    Contour Configuration
    Click Element    ${PREFERENCE_DIALOG}//a[normalize-space()="Restore defaults"]
    Click Element    data:testid:preference-dialog-header-close-button
    ${others}=    Evaluate    [setting for setting in $settings if setting[0] != 'Contour Configuration']
    ${expected}=    Evaluate    $others + [('Contour Configuration', 'Default contour levels', '5', 'contourNumLevels', None)]
    Saved Preferences Should Be    ${expected}
    Reload Page
    Wait Until Page Contains Element    data:testid:file-browser-dialog-header-close-button    timeout=20
    Click Element    data:testid:file-browser-dialog-header-close-button
    Preferences Should Be Shown    ${expected}
    [Teardown]    Teardown Load Image Test

Default Raster Rendering
    [Documentation]    The scaling, the colormap and the clip values of new images are the ones of the preferences. The images that are open do not change,
    ...                except the color of the NaN pixels, which is a setting of the image viewer.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/a.fits    -32    ${STEPS}    100    80
    Create FITS File    ${TEST_FOLDER}/b.fits    -32    ${STEPS}    100    80
    Load Generated Image    a.fits
    NaN Pixels Should Have Color    19,124,189
    ${before}=    Capture Steps
    Set Preferences    Render Configuration    Default scaling=Square root    Default colormap=tab10    Default percentile ranks=90%    NaN color=#FF8000
    NaN Pixels Should Have Color    255,128,0
    ${after}=    Capture Steps
    Images Should Show The Same    ${after}    ${before}    region=70,100,700,400    tolerance=3
    Raster Settings Should Be    Linear    99.9
    Load Generated Image    b.fits
    Raster Settings Should Be    Square root    90
    NaN Pixels Should Have Color    255,128,0
    # the clip values are correct within a bin of the histogram
    ${levels}    ${bin}=    Get Clip Levels Of Image    ${TEST_FOLDER}/b.fits    5    95
    ${min}=    Get Value    ${RENDER_CONFIG_CLIP_MIN_CUBE}
    ${max}=    Get Value    ${RENDER_CONFIG_CLIP_MAX_CUBE}
    Values Should Match    ${{[$min, $max]}}    ${levels}    ${bin}
    Steps Should Follow    sqrt(x)    ${min}    ${max}
    # an inverted colormap
    Set Preferences    Render Configuration    Default scaling=Linear    Default percentile ranks=100%    Invert colormap=ON
    Load Generated Image    a.fits
    Raster Settings Should Be    Linear    100
    ${min}=    Get Value    ${RENDER_CONFIG_CLIP_MIN_CUBE}
    ${max}=    Get Value    ${RENDER_CONFIG_CLIP_MAX_CUBE}
    Values Should Match    ${{[$min, $max]}}    ${{[-10, 20]}}    1e-5
    Fill Input Field    ${RENDER_CONFIG_CLIP_MIN_CUBE}    0
    Fill Input Field    ${RENDER_CONFIG_CLIP_MAX_CUBE}    9
    Steps Should Follow    1 - x    0    9
    [Teardown]    Teardown Load Image Test

Smoothed Bias And Contrast
    [Documentation]    The colors of an open image change with the switch. Without smoothing, the bias is subtracted, and then the contrast is applied around the
    ...                center of the color range.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/a.fits    -32    ${STEPS}    100    80
    Set Preferences    Render Configuration    Default colormap=tab10
    Load Generated Image    a.fits
    Fill Input Field    ${RENDER_CONFIG_CLIP_MIN_CUBE}    0
    Fill Input Field    ${RENDER_CONFIG_CLIP_MAX_CUBE}    9
    Steps Should Follow    x    0    9
    Click Element    ${RENDER_CONFIG}//button[contains(., "Bias / Contrast")]
    ${logistic}=    Set Variable    (1 / (1 + exp(-7.2 * ({} - 0.65))))
    ${smoothed}=    Evaluate    '({0} - {1}) / ({2} - {1})'.format($logistic.format('x'), $logistic.format('0'), $logistic.format('1'))
    FOR    ${bias}    ${contrast}    ${smoothed_formula}    ${formula}    IN
    ...    0.3    0.45    (x - 0.35) * 0.45 + 0.35    (max(x - 0.3, 0) - 0.5) * 0.45 + 0.5
    ...    0.3    1    x    x - 0.3
    ...    0.3    1.6    ${smoothed}    (max(x - 0.3, 0) - 0.5) * 1.6 + 0.5
        Fill Input Field    ${RENDER_CONFIG}//label[starts-with(normalize-space(), "Bias")]/following-sibling::div//input    ${bias}
        Fill Input Field    ${RENDER_CONFIG}//label[starts-with(normalize-space(), "Contrast")]/following-sibling::div//input    ${contrast}
        Steps Should Follow    ${smoothed_formula}    0    9
        Set Preferences    Render Configuration    Smoothed bias/contrast=OFF
        Steps Should Follow    ${formula}    0    9
        Set Preferences    Render Configuration    Smoothed bias/contrast=ON
        Steps Should Follow    ${smoothed_formula}    0    9
    END
    [Teardown]    Teardown Load Image Test

Default Contours And Vectors
    [Documentation]    Check the dialogs, and then the contours and the vectors that are drawn with the default settings.
    [Setup]    Setup Generated Image Test
    # the angle of the vectors is 30 degrees everywhere. The polarized fraction only changes with y, and the polarized intensity also with x.
    ${stokes}=    Set Variable    np.indices(x.shape)[0]
    ${fraction}=    Set Variable    (0.2 + y / 200)
    Create FITS File    ${TEST_FOLDER}/a.fits    -32    x * np.choose(${stokes}, [1, ${fraction} / 2, ${fraction} * np.sin(np.pi / 3)])    100    80    3
    ...    &{SKY_IMAGE_HEADER}    CTYPE3='STOKES'    CRVAL3=1.0    CRPIX3=1.0    CDELT3=1.0
    Set Preferences    Render Configuration    Default colormap=greys
    Set Preferences    Contour Configuration    Generator type=percentages-ref.value    Smoothing mode=Block    Default smoothing factor=3    Default contour levels=3
    ...    Thickness=3    Default color=#FF0000
    Set Preferences    Vector Overlay Configuration    Default pixel averaging=20    Use fractional intensity=ON    Thickness=2    Default color=#0000FF
    Load Generated Image    a.fits
    Click Element    data:testid:contour-dialog-button
    Element Text Should Be    ${CONTOUR_DIALOG}//label[normalize-space()="Generator"]/following-sibling::div//button    percentages-ref.value
    # three levels between 20 % and 100 % of the reference value
    Dialog Field Should Be    ${CONTOUR_DIALOG}    N    3
    Fill Dialog Field    ${CONTOUR_DIALOG}    Reference    80
    Click Element    ${CONTOUR_DIALOG}//button[normalize-space()="Generate"]
    ${tags}=    Get WebElements    css:[data-testid="contour-config-level-input-form"] [class*="-tag-input-values"] > [class*="-tag"]
    ${levels}=    Evaluate    [float(tag.text) for tag in $tags]
    Should Be Equal    ${levels}    ${{[16.0, 48.0, 80.0]}}
    Click Element    data:testid:contour-dailog-config-tab-title
    ${mode}=    Get Selected List Label    ${CONTOUR_DIALOG}//select[option[normalize-space()="Gaussian"]]
    Should Be Equal    ${mode}    Block
    Dialog Field Should Be    ${CONTOUR_DIALOG}    Smoothing factor    3
    Click Element    data:testid:contour-dailog-styling-tab-title
    Dialog Field Should Be    ${CONTOUR_DIALOG}    Thickness    3
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    Sleep    1    reason=wait for the contour data
    ${positions}    ${zoom}=    Get Screen Positions    ${{[(level, 45) for level in $levels]}}
    ${image}=    Capture Stage
    Color Should Cross Line At    ${image}    row ${{round($positions[0][1])}}    255,0,0    ${{[x for x, y in $positions]}}    100    700    width=3
    # vectors
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    Element Attribute Value Should Be    ${VECTOR_FIELD_RENDERING_AVERAGING_WIDTH_INPUT}    value    20
    Page Should Contain Element    ${VECTOR_DIALOG}//label[normalize-space()="Fractional"]//input[@checked]
    Click Element    ${VECTOR_FIELD_RENDERING_STYLING_TAB}
    Element Attribute Value Should Be    ${VECTOR_FIELD_RENDERING_LINE_THICKNESS_INPUT}    value    2
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    Sleep    1    reason=wait for the vector data
    # each 20 x 20 pixels have a vector in the center, which is longer for a larger fraction
    ${positions}    ${zoom}=    Get Screen Positions    ${{[(x, y) for x in (9.5, 29.5, 49.5, 69.5, 89.5) for y in (49.5, 69.5)]}}
    ${image}=    Capture Stage
    Vectors Should Have Angles    ${image}    0,0,255    ${{[(x, y, 30) for x, y in $positions]}}
    [Teardown]    Teardown Load Image Test

Default Overlay, Colorbar And Beam
    [Documentation]    The settings do not change the image that is open, but the next one that is loaded.
    [Setup]    Setup Generated Image Test
    # the beam has 40 x 20 arcsec and a position angle of 30 degrees
    FOR    ${name}    IN    a    b
        Create FITS File    ${TEST_FOLDER}/${name}.fits    -32    x    100    80    &{SKY_IMAGE_HEADER}    BMAJ=${{40 / 3600}}    BMIN=${{20 / 3600}}    BPA=30.0
    END
    Set Preferences    Render Configuration    Default colormap=greys
    Load Generated Image    a.fits
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    WCS: (10:00:00
    ${before}=    Capture Viewer Without Mouse    before.png
    Set Preferences    WCS and Image Overlay    Color=#008000    WCS grid visible=ON    Labels visible=OFF    WCS format=Degrees    Colorbar position=Top
    ...    Colorbar width=30    Beam color=#FF0000    Beam type=Solid
    ${after}=    Capture Viewer Without Mouse    after.png
    Images Should Show The Same    ${after}    ${before}    tolerance=3
    ${left}    ${top}=    Get Place Of Stage
    Load Generated Image    b.fits
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    WCS: (150.00
    ${image}=    Capture Viewer Without Mouse    new.png
    # there is more space for the image on the left side without the labels, and less at the top with the colorbar
    ${new_left}    ${new_top}=    Get Place Of Stage
    Should Be True    ${new_left} < ${left} - 10 and ${new_top} > ${top} + 30    msg=The image is at ${new_left}, ${new_top} instead of ${left}, ${top}
    ${bounds}=    Get Bounds Of Color    ${image}    0,128,0    600,20,680,${{int(${new_top}) - 2}}    20
    IF    $bounds    Should Be Equal As Integers    ${{$bounds[3] - $bounds[1]}}    30    msg=The colorbar has a wrong width
    # the grid has a line each 0.02 degrees in right ascension, and 0.01 degrees in declination
    @{columns}=    Create List
    FOR    ${longitude}    IN    150.04    150.02    150.00    149.98    149.96
        ${position}=    Get Position At Coordinates    ${TEST_FOLDER}/b.fits    ${longitude}    2.005
        Append To List    ${columns}    ${position}
    END
    @{rows}=    Create List
    FOR    ${latitude}    IN    1.98    1.99    2.00    2.01    2.02
        ${position}=    Get Position At Coordinates    ${TEST_FOLDER}/b.fits    150.01    ${latitude}
        Append To List    ${rows}    ${position}
    END
    ${column_positions}    ${zoom}=    Get Screen Positions    ${columns}
    ${row_positions}    ${zoom}=    Get Screen Positions    ${rows}
    Color Should Cross Line At    ${image}    row ${{round($new_top + $column_positions[0][1])}}    0,128,0    ${{[$new_left + x for x, y in $column_positions]}}
    ...    ${{$new_left + $column_positions[0][0] - 40}}    ${{$new_left + $column_positions[-1][0] + 40}}    width=1    color_tolerance=20
    Color Should Cross Line At    ${image}    column ${{round($new_left + $row_positions[0][0])}}    0,128,0    ${{[$new_top + y for x, y in $row_positions]}}
    ...    ${{$new_top + $row_positions[-1][1] - 20}}    ${{$new_top + $row_positions[0][1] + 20}}    width=1    color_tolerance=20
    ${ellipse}=    Get Ellipse Path    0    0    ${{10 / 3.6 * ${zoom}}}    ${{20 / 3.6 * ${zoom}}}    30
    ${box}=    Get Bounds Of Color    ${image}    255,0,0
    IF    $box
        ${size}=    Evaluate    [2 * max(point[axis] for point in $ellipse) for axis in (0, 1)]
        Values Should Match    ${{[$box[2] - $box[0] + 1, $box[3] - $box[1] + 1]}}    ${size}    2
        # the end of the major axis is on the left side at the top
        ${tip}=    Get Bounds Of Color    ${image}    255,0,0    ${{'{},{},{},{}'.format($box[0], $box[1], $box[2] + 1, $box[1] + 2)}}
        ${offset}=    Evaluate    max($ellipse.tolist(), key=lambda point: point[1])[0]
        Values Should Match    ${{[($tip[0] + $tip[2]) / 2 - ($box[0] + $box[2]) / 2]}}    ${{[$offset]}}    3
    END
    [Teardown]    Teardown Load Image Test

Default Regions And Annotations
    [Documentation]    The size of the region that a single click creates is in pixels of the screen.
    [Setup]    Setup Generated Image Test
    Set Preferences    Render Configuration    Default colormap=greys
    Set Preferences    Region    Color=#FF0000    Line width=4    Region type=Ellipse    Region size=60    Creation mode=Corner to corner
    Set Preferences    Annotation    Color=#0000FF    Line width=3    Point shape=plus    Point size=40
    Load Sky Image
    Enlarge Region List
    Zoom Image To Fit
    ${positions}    ${zoom}=    Get Screen Positions    ${{[(40, 30)]}}
    ${size}=    Evaluate    60 / ${zoom}
    # the key creates a region of the default type
    Press Keys    None    c
    Click Region On Image    40    30
    Regions Should Be    Ellipse 40 30 ${{${size} / 2}} ${{${size} / 2}} 0    tolerance=0.15
    ${image}=    Capture Stage
    ${x}    ${y}=    Set Variable    ${positions}[0]
    # the middle of the line has a distance of 26 pixels in the row that is 15 pixels above the center. The boxes at the ends of the axes are not there.
    Color Should Cross Line At    ${image}    row ${{round($y - 15)}}    255,0,0    ${{[$x - 26, $x + 26]}}    ${{$x - 50}}    ${{$x + 50}}    width=4
    Delete All Regions
    Click Element    data:testid:rectangle-region-shortcut-button
    Click Region On Image    40    30
    Regions Should Be    Rectangle 40 30 ${size} ${size} 0    tolerance=0.15
    Delete All Regions
    # the modifier key uses the other mode
    ${modifier}=    Evaluate    'COMMAND' if sys.platform == 'darwin' else 'CONTROL'    modules=sys
    FOR    ${keys}    ${region}    IN    ${{[]}}    Rectangle 48 34 16 8 0    ${{[$modifier]}}    Rectangle 40 30 32 16 0
        Click Element    data:testid:rectangle-region-shortcut-button
        Drag On Image    ${{(40, 30)}}    ${{(56, 38)}}    @{keys}
        Regions Should Be    ${region}    tolerance=0.5
        Delete All Regions
    END
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-point
    Click Region On Image    40    30
    ${image}=    Capture Stage
    ${paths}=    Get Point Shape    ${x}    ${y}    cross    40
    Color Should Follow Paths    ${image}    0,0,255    ${paths}    tolerance=2.5
    [Teardown]    Teardown Load Image Test

Zoom, Pan And Cursor
    [Documentation]    Check the first zoom, the fixed point of the mouse wheel, dragging with the mouse, and the cursor in the center of the image.
    [Setup]    Setup Generated Image Test
    Set Preferences    Global    Initial zoom level=Zoom to 1.0x    Zoom to=Current center    Enable drag-to-pan=OFF
    Load Sky Image
    Open Cursor Info
    View Should Be    1    1    49.5    39.5    x_offset=30    y_offset=20
    Turn Wheel    40    30
    ${view}=    Get View    x_offset=30    y_offset=20
    Should Be True    $view[0] > 1.1
    Values Should Match    ${view}[2:]    ${{[49.5, 39.5]}}    ${{0.51 / $view[0]}}
    # a click moves its position to the center, or without this setting, dragging moves the image
    Perform Mouse Actions    ${STAGE}    .move_to_element_with_offset($element, 30, 20).click()
    View Should Be    ${view}[0]    ${view}[1]    ${{$view[2] + 30 / $view[0]}}    ${{$view[3] - 20 / $view[1]}}    x_offset=30    y_offset=20
    Perform Mouse Actions    ${STAGE}    .move_to_element_with_offset($element, -30, -20).click()
    Set Preferences    Global    Zoom to=Cursor    Enable drag-to-pan=ON
    ${view}=    Get View    x_offset=30    y_offset=20
    Perform Mouse Actions    ${STAGE}    .move_to_element_with_offset($element, 30, 20).click()
    View Should Be    ${view}[0]    ${view}[1]    ${view}[2]    ${view}[3]    x_offset=30    y_offset=20
    Drag By    30    20
    View Should Be    ${view}[0]    ${view}[1]    ${{$view[2] - 30 / $view[0]}}    ${{$view[3] + 20 / $view[1]}}    x_offset=30    y_offset=20
    ${position}=    Get Cursor Position    40    30
    Turn Wheel    40    30
    ${new_position}=    Get Cursor Position    40    30
    Values Should Match    ${new_position}    ${position}    ${{0.51 / $view[0]}}
    # the cursor is at the center after a reload, until the key "f" is pressed
    Set Preferences    Global    Initial cursor position=Fixed    Initial zoom level=Zoom to fit
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Set Test Variable    ${IS_FOLDER_OPEN}    ${False}
    Load Generated Image    sky.fits
    Open Cursor Info
    ${position}=    Get Cursor Position    100    50
    Values Should Match    ${position}    ${{[50, 40]}}    0.51
    ${image}=    Capture Stage
    Press Keys    None    f
    ${positions}    ${zoom}=    Get Screen Positions    ${{[(0, 0)]}}
    View Should Be    ${zoom}    ${zoom}    49.5    39.5
    [Teardown]    Teardown Load Image Test

Start Of CARTA
    [Documentation]    CARTA starts without the file browser, and with the layout and the number of image panels that were used last.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/a.fits    -32    x    100    80
    Create FITS File    ${TEST_FOLDER}/b.fits    -32    x    100    80
    Set Preferences    Global    Auto-launch file browser=OFF
    Set Preferences    Layout    Initial layout=Cube View
    Load Generated Images    fits    a.fits    b.fits
    Image Panels Should Be    2
    Widgets Should Be    spatial-profiler=2    spectral-profiler=0
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Image Panels Should Be    1
    Reload Page
    Wait Until Page Contains    No image loaded    timeout=20
    Widgets Should Be    spatial-profiler=2    spectral-profiler=1
    Sleep    2    reason=the file browser would open after the connection to the backend
    Page Should Not Contain Element    data:testid:file-browser-dialog-header-close-button
    Set Test Variable    ${IS_FOLDER_OPEN}    ${False}
    Load Generated Images    fits    a.fits    b.fits
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    .fits
    Images Should Be    a.fits    b.fits    active=b.fits
    Image Panels Should Be    1
    # the file browser opens again after the next reload
    Set Preferences    Global    Auto-launch file browser=ON
    Reload Page
    Wait Until Page Contains Element    data:testid:file-browser-dialog-header-close-button    timeout=20
    [Teardown]    Teardown Load Image Test

Catalog Columns
    [Documentation]    A new catalog shows the first columns. The columns with the coordinates are added and selected for the plot, if this is switched on.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    ${fields}=    Evaluate    [f'c{index} float' for index in range(1, 13)] + ['ra double deg', 'dec double deg']
    ${rows}=    Evaluate    [[*range(row, row + 12), 150 + 0.01 * row, 2 - 0.01 * row] for row in range(3)]
    FOR    ${name}    IN    a    b    c
        Create VOTable    ${TEST_FOLDER}/${name}.vot    ${fields}    ${rows}
    END
    Load Generated Catalog    a.vot
    Shown Columns Should Be    ${{[f'c{index}' for index in range(1, 11)] + ['ra', 'dec']}}    ra    dec
    Click Element    data:testid:catalog-close-button
    Set Preferences    Catalog    Displayed columns=3
    Load Generated Catalog    b.vot
    Shown Columns Should Be    ${{['c1', 'c2', 'c3', 'ra', 'dec']}}    ra    dec
    Click Element    data:testid:catalog-close-button
    Set Preferences    Catalog    Auto-select image overlay columns=OFF
    Load Generated Catalog    c.vot
    Shown Columns Should Be    ${{['c1', 'c2', 'c3']}}    None    None
    [Teardown]    Teardown Load Image Test

AIPS Beam
    [Documentation]    Images of AIPS have the beam in the lines "HISTORY". CARTA only reads it if this is switched on. The last line counts, and a beam in the
    ...                header has priority.
    [Setup]    Setup Generated Image Test
    ${wrong}=    Set Variable    AIPS${SPACE * 3}CLEAN BMAJ\=${SPACE * 2}1.0000E-02 BMIN\=${SPACE * 2}1.0000E-02 BPA\=${SPACE * 3}0.00
    ${clean}=    Set Variable    AIPS${SPACE * 3}CLEAN BMAJ\=${SPACE * 2}5.0000E-03 BMIN\=${SPACE * 2}4.0000E-03 BPA\=${SPACE * 2}30.00
    ${restor}=    Set Variable    RESTOR Beam \=${SPACE * 2}2.000E+01 x${SPACE * 2}1.500E+01 arcsec, pa \=${SPACE * 2}8.000E+01 degrees
    Create Image With History    clean.fits    ${{[$wrong, $clean]}}
    Create Image With History    restor.fits    ${{[$wrong, $restor]}}
    Create Image With History    both.fits    ${{[$clean]}}    BMAJ=0.006    BMIN=0.003    BPA=10.0
    Load Generated Image    clean.fits
    Click Element    id:StatisticsWidgetButton
    Beam Should Be    None
    Set Preferences    Compatibility    AIPS cube beam support=ON
    # the image that is open does not change
    Beam Should Be    None
    FOR    ${name}    ${beam}    IN
    ...    clean.fits    ${{(18, 14.4, 30)}}
    ...    restor.fits    ${{(20, 15, 80)}}
    ...    both.fits    ${{(21.6, 10.8, 10)}}
        Load Generated Image    ${name}
        Beam Should Be    ${beam}
    END
    [Teardown]    Teardown Load Image Test

AIPS Beam Of Compressed Image
    [Documentation]    This test fails because of an issue of CARTA: the file browser shows the beam of a compressed image, but the image has no beam after it is
    ...                opened. The flux density is NaN then.
    [Setup]    Setup Generated Image Test
    Create Compressed Image With History    clean.fits.gz    AIPS CLEAN BMAJ\= 5.0000E-03 BMIN\= 4.0000E-03 BPA\= 30.00
    Set Preferences    Compatibility    AIPS cube beam support=ON
    Load Generated Image    clean.fits.gz
    Click Element    id:StatisticsWidgetButton
    Beam Should Be    ${{(18, 14.4, 30)}}
    [Teardown]    Teardown Load Image Test

Unknown Beam Of Compressed Image
    [Documentation]    This test fails because of an issue of CARTA: the backend crashes if a line "HISTORY" of a compressed image has the word "Beam", but not the
    ...                size of the beam.
    [Setup]    Setup Generated Image Test
    Create Compressed Image With History    fitted.fits.gz    Beam was fitted
    Set Preferences    Compatibility    AIPS cube beam support=ON
    Load Generated Image    fitted.fits.gz
    Click Element    id:StatisticsWidgetButton
    Beam Should Be    None
    [Teardown]    Teardown Load Image Test

*** Keywords ***
Set Preferences
    [Documentation]    Change settings in a tab of the preference dialog, which are given as "label=value". The value is ON or OFF for a switch, a color such as
    ...                "#FF0000", a number, or the text of an item in a list.
    [Arguments]    ${tab}    &{settings}
    Open Preferences    ${tab}
    FOR    ${label}    ${value}    IN    &{settings}
        ${setting}=    Get Preference Locator    ${label}
        ${type}=    Get Type Of Preference    ${setting}    ${value}
        Scroll Element Into View    ${setting}
        IF    $type == 'color'
            Set Color Preference    ${setting}    ${value}[1:]
        ELSE IF    $type == 'list'
            Select From List By Label    ${setting}//select    ${value}
        ELSE IF    $type == 'radio'
            Click Element    ${setting}//label[contains(@class, "bp6-radio") and normalize-space()="${value}"]
        ELSE IF    $type == 'switch'
            ${is_on}=    Run Keyword And Return Status    Checkbox Should Be Selected    ${setting}//input
            IF    ${is_on} != ${{$value == 'ON'}}    Click Element    ${setting}//*[contains(@class, "bp6-control-indicator")]
        ELSE IF    $type == 'number'
            Fill Input Field    ${setting}//input    ${value}
        ELSE
            Click Element    ${setting}//button
            ${item}=    Set Variable    //*[contains(@class, "bp6-popover-content")]//a[contains(@class, "bp6-menu-item") and (normalize-space()="${value}" or .//*[@data-icon="${value}"])]
            Wait Until Element Is Visible    ${item}
            Set Focus To Element    ${item}
            Wait Until Element Stops Moving    ${item}
            Click Element    ${item}
            Wait Until Page Does Not Contain Element    ${item}
        END
    END
    Click Element    data:testid:preference-dialog-header-close-button
    Wait Until Page Does Not Contain Element    data:testid:preference-dialog-header-close-button

Get Preference Locator
    [Documentation]    A label can have a unit after it, such as "Colorbar width (px)".
    [Arguments]    ${label}
    ${group}=    Set Variable    ${PREFERENCE_DIALOG}//*[@role="tabpanel" and not(@aria-hidden="true")]//*[contains(@class, "bp6-form-group")]
    RETURN    ${group}\[label[normalize-space()="${label}" or starts-with(normalize-space(), "${label} (")]]

Get Type Of Preference
    [Arguments]    ${setting}    ${value}=${EMPTY}
    IF    $value.startswith('#')    RETURN    color
    FOR    ${type}    ${element}    IN    list    select    radio    input[@type="radio"]    switch    input[@type="checkbox"]    number    input
        ${number}=    Get Element Count    ${setting}//${element}
        IF    ${number}    RETURN    ${type}
    END
    RETURN    menu

Set Color Preference
    [Documentation]    Some settings have a list of colors that follow the theme, with "Other" at the end.
    [Arguments]    ${setting}    ${color}
    ${n_lists}=    Get Element Count    ${setting}//button[contains(@class, "colorselect")]
    IF    ${n_lists}
        Click Element    ${setting}//button
        Select Color    //*[contains(@class, "custom-color")]//button    ${color}
        ${is_open}=    Run Keyword And Return Status    Page Should Contain Element    //*[contains(@class, "custom-color")]//button
        IF    ${is_open}    Press Keys    None    ESCAPE
        Wait Until Page Does Not Contain Element    //*[contains(@class, "custom-color")]//button
    ELSE
        Select Color    ${setting}//button    ${color}
    END

Saved Preferences Should Be
    [Documentation]    Check the file of the preferences. None is a setting that is not in the file.
    [Arguments]    ${settings}
    Wait Until Keyword Succeeds    5x    0.3s    Check Saved Preferences    ${settings}

Check Saved Preferences
    [Arguments]    ${settings}
    ${preferences}=    Evaluate    json.load(open($PRIVATE_HOME + '/${CONFIG}/preferences.json'))    modules=json
    FOR    ${setting}    IN    @{settings}
        Should Be Equal    ${{$preferences.get($setting[3])}}    ${setting}[4]    msg=The setting ${setting}[1] is wrong
    END

Preferences Should Be Shown
    [Documentation]    Check the values in the preference dialog.
    [Arguments]    ${settings}
    FOR    ${setting}    IN    @{settings}
        Open Preferences    ${setting}[0]
        ${locator}=    Get Preference Locator    ${setting}[1]
        ${type}=    Get Type Of Preference    ${locator}
        IF    $type == 'list'
            ${value}=    Get Selected List Label    ${locator}//select
        ELSE IF    $type == 'switch'
            ${value}=    Run Keyword And Return Status    Checkbox Should Be Selected    ${locator}//input
            ${value}=    Set Variable If    ${value}    ON    OFF
        ELSE IF    $type == 'number'
            ${value}=    Get Value    ${locator}//input
        ELSE
            ${value}=    Get Text    ${locator}//button
        END
        Should Be Equal    ${value}    ${setting}[2]    msg=The setting ${setting}[1] is wrong
        Click Element    data:testid:preference-dialog-header-close-button
        Wait Until Page Does Not Contain Element    data:testid:preference-dialog-header-close-button
    END

Capture Stage
    [Documentation]    Take a screenshot of the image without the toolbar, which is visible if the mouse is on the image. Return the path.
    Mouse Over    data:testid:image-view-header-title
    Sleep    0.7
    Capture Element Screenshot    ${STAGE}    ${TEST_FOLDER}/stage.png
    RETURN    ${TEST_FOLDER}/stage.png

Capture Viewer Without Mouse
    [Arguments]    ${name}
    Mouse Over    data:testid:image-view-header-title
    Sleep    0.7
    Capture Element Screenshot    ${VIEWER_DIV}    ${TEST_FOLDER}/${name}
    RETURN    ${TEST_FOLDER}/${name}

Capture Steps
    [Documentation]    Take a screenshot of the active image. Return the path.
    ${image}=    Capture Stage
    ${key}=    Generate Random String    8
    Move File    ${image}    ${TEST_FOLDER}/${key}.png
    RETURN    ${TEST_FOLDER}/${key}.png

NaN Pixels Should Have Color
    [Arguments]    ${color}
    ${positions}    ${zoom}=    Get Screen Positions    ${{[(x, 75) for x in (25, 50, 75)]}}
    ${image}=    Capture Stage
    ${xs}=    Evaluate    [x for x, y in $positions]
    ${colors}=    Evaluate    [$color] * 3
    Pixels In Row Should Have Colors    ${image}    ${{round($positions[0][1])}}    ${xs}    ${colors}    tolerance=1

Raster Settings Should Be
    [Documentation]    Check the scaling and the percentile of the active image in the render configuration.
    [Arguments]    ${scaling}    ${percentile}
    Element Text Should Be    ${RENDER_CONFIG}//label[normalize-space()="Scaling"]/following-sibling::div//button    ${scaling}
    Wait Until Page Contains Element    css:[data-testid="clip-button-${percentile}"].bp6-active

Steps Should Follow
    [Documentation]    Check the colors of the ten columns. The formula gives the position in the colormap for x, which is the pixel value normalized by the clip
    ...                values.
    [Arguments]    ${formula}    ${clip_min}    ${clip_max}
    ${indexes}=    Get Scaled Color Indexes    ${{list(range(10))}}    ${clip_min}    ${clip_max}    ${formula}    10
    ${colors}=    Evaluate    ['' if index is None else $TAB10[index] for index in $indexes]
    ${positions}    ${zoom}=    Get Screen Positions    ${{[(4.5 + 10 * index, 40) for index in range(10)]}}
    ${image}=    Capture Stage
    Pixels In Row Should Have Colors    ${image}    ${{round($positions[0][1])}}    ${{[x for x, y in $positions]}}    ${colors}

Dialog Field Should Be
    [Arguments]    ${dialog}    ${label}    ${expected}
    ${value}=    Get Value    ${dialog}//label[starts-with(normalize-space(), "${label}")]/following-sibling::div//input
    Should Be Equal As Numbers    ${value}    ${expected}

Fill Dialog Field
    [Arguments]    ${dialog}    ${label}    ${value}
    Fill Input Field    ${dialog}//label[starts-with(normalize-space(), "${label}")]/following-sibling::div//input    ${value}

Turn Wheel
    [Documentation]    Zoom in with the mouse at an offset from the center of the image.
    [Arguments]    ${x}    ${y}
    Hover Over Image    ${x}    ${y}
    Perform Mouse Actions    ${STAGE}    .scroll_from_origin(selenium.webdriver.common.actions.wheel_input.ScrollOrigin.from_element($element, ${x}, ${y}), 0, -240)
    Sleep    0.7

Drag By
    [Documentation]    Drag the image from the center. It moves from the place where the first step of the mouse starts dragging.
    [Arguments]    ${x}    ${y}
    Perform Mouse Actions    ${STAGE}    .move_to_element($element).click_and_hold().move_by_offset(5, 0).pause(0.2).move_by_offset(${x}, ${y}).pause(0.2).release()
    Sleep    0.7

Image Panels Should Be
    [Arguments]    ${number}
    Wait Until Keyword Succeeds    5s    0.3s    Page Should Contain Element    css:.image-panel-div    limit=${number}

Shown Columns Should Be
    [Documentation]    Check the columns in the table, and the columns for the plot.
    [Arguments]    ${columns}    ${x_column}    ${y_column}
    Wait Until Keyword Succeeds    8x    0.5s    Check Shown Columns    ${columns}
    Element Text Should Be    data:testid:catalog-rendering-column-x-dropdown    ${x_column}
    Element Text Should Be    data:testid:catalog-rendering-column-y-dropdown    ${y_column}

Check Shown Columns
    [Arguments]    ${expected}
    # the table only has the elements of the visible columns, and it gets wider while it is scrolled
    ${columns}=    Execute Async Javascript
    ...    const done = arguments[0];
    ...    (async () => {
    ...        const headers = () => [...document.querySelectorAll('[data-testid^="filterable-table-header-"]')];
    ...        const scroller = [...document.querySelectorAll('[data-testid^="catalog-overlay-"] .bp6-table-quadrant-main .bp6-table-quadrant-scroll-container')].pop();
    ...        const names = {};
    ...        const width = scroller.scrollWidth;
    ...        for (let left = 0; left < width; left += 100) {
    ...            scroller.scrollLeft = left;
    ...            await new Promise(resolve => setTimeout(resolve, 100));
    ...            headers().forEach(header => names[header.dataset.testid.split('-').pop()] = header.innerText.trim());
    ...        }
    ...        scroller.scrollLeft = 0;
    ...        done(Object.keys(names).map(Number).sort((a, b) => a - b).map(index => names[index]));
    ...    })();
    Should Be Equal    ${columns}    ${expected}

Create Image With History
    [Documentation]    Create an image in Jy/beam with the lines "HISTORY". The sum of the pixels is 404000.
    [Arguments]    ${name}    ${history}    &{header}
    Create FITS File    ${TEST_FOLDER}/${name}    -32    1 + x    100    80    &{SKY_IMAGE_HEADER}    &{header}    HISTORY=${history}

Create Compressed Image With History
    [Arguments]    ${name}    ${line}
    Create Image With History    image.fits    ${{[$line]}}
    Evaluate    pathlib.Path($TEST_FOLDER, $name).write_bytes(gzip.compress(pathlib.Path($TEST_FOLDER, 'image.fits').read_bytes()))    modules=gzip,pathlib

Beam Should Be
    [Documentation]    Check the file information of the active image, and its flux density, which is the sum divided by the area of the beam in pixels. The beam
    ...                is the major and the minor axis in arcsec, and the angle in degrees.
    [Arguments]    ${beam}
    Click Element    ${FILE_HEADER_DIALOG_BUTTON}
    Click Element    //*[@role="tab" and normalize-space()="File Information"]
    IF    $beam == 'None'
        Element Should Not Contain    ${FILE_INFO_TEXT}    beam \=
        ${flux}=    Set Variable    NaN
    ELSE
        Element Should Contain    ${FILE_INFO_TEXT}    Restoring beam \= ${beam}[0]" X ${beam}[1]", ${beam}[2] deg
        ${flux}=    Evaluate    '{:.12e} Jy'.format(404000 / (math.pi * $beam[0] * $beam[1] / (4 * math.log(2)) / 3.6 ** 2))
    END
    Click Element    ${FILE_HEADER_DIALOG_CLOSE_BUTTON}
    Statistics Should Be    Sum\=4.04e+5 Jy/beam    FluxDensity\=${flux}

Get Place Of Stage
    [Documentation]    Return the left and the top position of the image in a screenshot of the viewer.
    ${stage}=    Get WebElement    ${STAGE}
    ${viewer}=    Get WebElement    ${VIEWER_DIV}
    RETURN    ${{$stage.rect['x'] - $viewer.rect['x']}}    ${{$stage.rect['y'] - $viewer.rect['y']}}
