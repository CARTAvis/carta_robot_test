*** Settings ***
Documentation     Test region histogram widget functionality
...               The tests from "Histogram Of Image And Region" on use generated images, and compare all bins with a calculation.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/HistogramLibrary.py
Library           ../utilities/PixelLibrary.py
Suite Setup       Use Private Download Folder
Suite Teardown    Remove Private Download Folder


*** Variables ***
${IMAGE}    np.random.default_rng(1).normal(0, 1, x.shape) + x / 40
# the mean and the width of the histogram depend on the channel c and the polarization s
${CUBE}    (lambda s, c: np.random.default_rng(1).normal(0, 1, x.shape) * (1 + c) + 10 * (1 + s) * (1 + c))(*np.indices(x.shape)[:2])
# sky coordinates with pixels of 0.5 arcsec
&{HEADER}    CTYPE1='RA---SIN'    CRVAL1=150.0    CRPIX1=61.0    CDELT1=-0.000138888888889    CUNIT1='deg'
...    CTYPE2='DEC--SIN'    CRVAL2=40.0    CRPIX2=51.0    CDELT2=0.000138888888889    CUNIT2='deg'    BUNIT='Jy/beam'
&{CUBE_HEADER}    &{HEADER}    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E6    CUNIT3='Hz'
...    CTYPE4='STOKES'    CRVAL4=1.0    CRPIX4=1.0    CDELT4=1.0
${HISTOGRAM_SETTINGS}    //*[contains(@class, "histogram-settings-panel")]//*[@role="tabpanel" and not(@aria-hidden="true")]
# a row of the settings. Replace LABEL with the start of its label
${HISTOGRAM_SETTING}    ${HISTOGRAM_SETTINGS}//*[contains(@class, "bp6-form-group")][label[starts-with(normalize-space(), "LABEL")]]


*** Test Cases ***
Region Histogram Generation
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Load Region File    all_region_generated_with_carta.crtf
    Click Element    //*[contains(text(), "Region List")]
    Click Element    id:HistogramWidgetButton
    Mouse Over    ${HISTOGRAM_PLOT_CANVAS}
    # full image historgam
    Element Should Contain    ${HISTOGRAM_PLOT_CURSOR_INFO}    Cursor: 1.27003 Jy/beam.km/s, 13 Counts
    # rectangle region histogram
    Click Element    data:testid:region-list-table-row-4
    Mouse Over    ${HISTOGRAM_PLOT_CANVAS}
    Sleep    0.2
    Element Should Contain    ${HISTOGRAM_PLOT_CURSOR_INFO}    Cursor: 0.08037 Jy/beam.km/s, 60 Counts
    # ellipse region histogram
    Click Element    data:testid:region-list-table-row-5
    Mouse Over    ${HISTOGRAM_PLOT_CANVAS}
    Sleep    0.2
    Element Should Contain    ${HISTOGRAM_PLOT_CURSOR_INFO}    Cursor: 0.06522 Jy/beam.km/s, 39 Counts
    # polygon region histogram
    Click Element    data:testid:region-list-table-row-6
    Mouse Over    ${HISTOGRAM_PLOT_CANVAS}
    Sleep    0.2
    Element Should Contain    ${HISTOGRAM_PLOT_CURSOR_INFO}    Cursor: 0.11402 Jy/beam.km/s, 54 Counts
    # cursor region histogram -> full image histogram
    Click Element    data:testid:region-list-table-row-1
    Mouse Over    ${HISTOGRAM_PLOT_CANVAS}
    Sleep    0.2
    Element Should Contain    ${HISTOGRAM_PLOT_CURSOR_INFO}    Cursor: 1.27003 Jy/beam.km/s, 13 Counts
    # point region histogram -> full image histogram
    Click Element    data:testid:region-list-table-row-2
    Mouse Over    ${HISTOGRAM_PLOT_CANVAS}
    Sleep    0.2
    Element Should Contain    ${HISTOGRAM_PLOT_CURSOR_INFO}    Cursor: 1.27003 Jy/beam.km/s, 13 Counts
    # line region histogram -> full image histogram
    Click Element    data:testid:region-list-table-row-3
    Mouse Over    ${HISTOGRAM_PLOT_CANVAS}
    Sleep    0.2
    Element Should Contain    ${HISTOGRAM_PLOT_CURSOR_INFO}    Cursor: 1.27003 Jy/beam.km/s, 13 Counts
    # polyline region histogram -> full image histogram
    Click Element    data:testid:region-list-table-row-7
    Mouse Over    ${HISTOGRAM_PLOT_CANVAS}
    Sleep    0.2
    Element Should Contain    ${HISTOGRAM_PLOT_CURSOR_INFO}    Cursor: 1.27003 Jy/beam.km/s, 13 Counts
    [Teardown]    Kill carta_backend And Close Browser


Custom Parameters for Histogram Generation
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Mouse Over    ${VIEWER_DIV}
    Load Region File    all_region_generated_with_carta.crtf
    Click Element    //*[contains(text(), "Region List")]
    Click Element    data:testid:region-list-table-row-4
    Click Element    id:HistogramWidgetButton    
    # enable the settings dialog
    Click Element    data:testid:histogram-0-header-settings-button
    # disable auto bound
    Click Element    ${HISTOGRAM_AUTO_BOUND_TOGGLE}
    # set min and max
    Input Text    ${HISTOGRAM_MANUAL_BOUND_MIN_INPUT}    0.02    clear=True
    Input Text    ${HISTOGRAM_MANUAL_BOUND_MAX_INPUT}    0.15    clear=True    
    # disable auto bins
    Click Element    ${HISTOGRAM_AUTO_BINS_TOGGLE}
    Input Text    ${HISTOGRAM_MANUAL_MAX_BINS_INPUT}    100
    # adjust bins slider
    Click Element    ${HISTOGRAM_MANUAL_BINS_SLIDER}
    # close the settings dialog
    Click Element    ${HISTOGRAM_SETTINGS_DIALOG_CLOSE_BUTTON}
    # verify the changes
    Mouse Over    ${HISTOGRAM_PLOT_CANVAS}
    Sleep    0.2
    Element Should Contain    ${HISTOGRAM_PLOT_CURSOR_INFO}    Cursor: 0.07480 Jy/beam.km/s, 73 Counts
    
    # test workspace snapshot
    Test Workspace Snapshot
    [Teardown]    Kill carta_backend And Close Browser

Manual Selection of Displayed Histogram
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HL_Tau_StokesIQUV_clean.pbcor.fits
    Append Image    HL_tau_Stokes_hypercube_IQU.pbcor.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Click Element    //*[contains(text(), "Spatial only")]
    Mouse Over    ${VIEWER_10_CANVAS}
    Load Region File    all_region_generated_with_carta_pix.crtf
    Click Element    id:HistogramWidgetButton
    # select target image
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[1]/div[1]/div
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[1]/div[1]/div/div/select/option[2]
    Click Element    ${HISTOGRAM_PLOT_CANVAS}
    # select region
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[1]/div[2]/div
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[1]/div[2]/div/div/select/option[5]
    Click Element    ${HISTOGRAM_PLOT_CANVAS}
    # select polarization # BUG: no histogram shown for polarization other than I
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[1]/div[3]/div
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[1]/div[3]/div/div/select/option[4]
    Click Element    ${HISTOGRAM_PLOT_CANVAS}
    # verify the changes
    Mouse Over    ${HISTOGRAM_PLOT_CANVAS}
    Sleep    0.2
    Element Should Contain    ${HISTOGRAM_PLOT_CURSOR_INFO}    Cursor: -0.00003 Jy/beam, 143 Counts

    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Histogram rendering styling
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    Mouse Over    ${VIEWER_DIV}
    # enable histogram widget and its settings dialog
    Click Element    id:HistogramWidgetButton
    Sleep    0.2
    ${key}=    Generate Random String    8
    Capture Element Screenshot    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[2]/div/div[1]/div/canvas    check_before_${key}.png
    Click Element    data:testid:histogram-0-header-settings-button

    # set styling 
    Click Element    //*[normalize-space(text())='Styling']
    # make line thicker
    Repeat Keyword    4    Click Element    data:testid:profiler-settings-line-width-input-increment-button
    # disable log mode
    Click Element    //*[@id="bp6-tab-panel_histogramSettingTabs_0"]/div/div[4]/div/label
    # enable mean/rms highlight
    Click Element    //*[@id="bp6-tab-panel_histogramSettingTabs_0"]/div/div[5]/div/label

    # close the settings dialog
    Click Element    data:testid:histogram-0-floating-settings-0-header-close-button

    Capture Element Screenshot    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[2]/div/div[1]/div/canvas    check_after_${key}.png

    PNG Images Should Be Different    check_before_${key}.png    check_after_${key}.png
    # the styling does not change the data
    Histogram Should Be    S255_CH3CN_subcube.fits    image[0, 0]    folder=${INITIAL_IMAGE_FOLDER}
    # check line
    PNG Pixel XY Should Match RGBA    check_after_${key}.png    337,99,33,93,176,255
    # check mean/rms marker
    PNG Pixel XY Should Match RGBA    check_after_${key}.png    300,30,203,220,212,255
 
    Remove Files    check_before_${key}.png    check_after_${key}.png

    # test workspace snapshot
    Test Workspace Snapshot    99.968    # due to anti-aliasing
    [Teardown]    Kill carta_backend And Close Browser


Polarization Computed Component Histogram Caching
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.fits
    # create an ellipse region
    Click Element    data:testid:ellipse-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    # switch to image Cooridnate and set a new center position and size for the region
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="Semi-major"]    DELETE
    Input Text    //input[@placeholder="Semi-major"]    250
    Press Keys    //input[@placeholder="Semi-minor"]    DELETE
    Input Text    //input[@placeholder="Semi-minor"]    250
    # click the image Cooridnate radio button again to apply changes
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button

    # enable the histogram widget
    Click Element    id:HistogramWidgetButton
    Wait Until Page Does Not Contain    No file loaded
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[1]/div[2]/div/div/select
    # select image as region
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[1]/div[2]/div/div/select/option[2]


    # enable the 2nd histogram widget
    Click Element    id:HistogramWidgetButton
    Wait Until Page Does Not Contain    No file loaded
    Click Element    //*[@id="root"]/div/div[17]/div[2]/div/div[2]/div/div/div[1]/div[2]/div/div/select
    # select region 1 as region
    Click Element    //*[@id="root"]/div/div[17]/div[2]/div/div[2]/div/div/div[1]/div[2]/div/div/select/option[3]
   
    # reposition the 2nd histogram widget
    Drag And Drop By Offset    data:testid:histogram-1-header-title    0    250

 
    # activate animator widget into view
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    # switch to Stokes V
    Repeat Keyword    3 times    Click Element    ${ANIMATOR_NEXT_BUTTON}

    # trigger channel animation for 3 seconds
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Sleep   3
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    # switch to channel 0
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    # switch to polarization Ptotal
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    # switch to channel 3
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    Repeat Keyword    3 times    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Sleep    1
    
    # take screenshot of the 1st histogram widget
    ${key}=    Generate Random String    8
    Capture Element Screenshot    //*[@id="root"]/div/div[17]/div[1]/div/div[2]/div/div/div[2]/div/div[1]/div/canvas    histogram_1_${key}.png
    Capture Element Screenshot    //*[@id="root"]/div/div[17]/div[2]/div/div[2]/div/div/div[2]/div/div[1]/div/canvas    histogram_2_${key}.png

    # screenshots should be the same
    PNG Pixel XY Should Match RGBA    histogram_1_${key}.png    582,95,140,170,212,255
    PNG Pixel XY Should Match RGBA    histogram_2_${key}.png    582,95,140,170,212,255
    # the region covers the whole image
    FOR    ${widget}    IN    0    1
        Histogram Should Be    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.fits    np.sqrt(image[1, 3] ** 2 + image[2, 3] ** 2 + image[3, 3] ** 2)
        ...    channel=3    widget=${widget}    folder=${INITIAL_IMAGE_FOLDER}
    END
    Remove Files    histogram_1_${key}.png    histogram_2_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Histogram Of Image And Region
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    ${IMAGE}    120    100    &{HEADER}
    Load Generated Image    image.fits
    Create Rectangle Region    40    50    31    21
    Open Histogram Widget
    Element Text Should Be    data:testid:histogram-0-header-title    Histogram: Region 1 (Active)
    Histogram Should Be    image.fits    image[40:61, 25:56]
    Move Region To    60    50
    Histogram Should Be    image.fits    image[40:61, 45:76]
    # only a quarter of the region is in the image
    Move Region To    0    0
    Histogram Should Be    image.fits    image[:11, :16]
    # one empty bin
    Move Region To    500    500
    Wait Until Keyword Succeeds    8s    0.3s    Histogram Should Be Empty
    Select Histogram Source    region    Image
    Element Text Should Be    data:testid:histogram-0-header-title    Histogram: Image
    Histogram Should Be    image.fits    image
    # the image is used instead of a deleted region
    Select Histogram Source    region    Region 1
    Move Region To    40    50
    Histogram Should Be    image.fits    image[40:61, 25:56]
    Open Region Dialog From Region List    2
    Click Element    data:testid:region-dialog-delete-button
    Wait Until Element Contains    data:testid:histogram-0-header-title    Histogram: Image
    Histogram Should Be    image.fits    image
    [Teardown]    Teardown Load Image Test

Histogram Of Channel And Polarization
    [Documentation]    The histogram is for the current channel. The polarization can be the current one or another one.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    ${CUBE}    60    50    4    3    &{CUBE_HEADER}
    Load Generated Image    cube.fits
    Open Histogram Widget
    Histogram Should Be    cube.fits    image[0, 0]
    Show Widget    animator-0
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Histogram Should Be    cube.fits    image[1, 0]
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    Repeat Keyword    2    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Histogram Should Be    cube.fits    image[1, 2]    channel=2
    FOR    ${polarization}    ${pixels}    ${unit}    IN
    ...    Stokes I    image[0, 2]    Jy/beam
    ...    Stokes U    image[2, 2]    Jy/beam
    ...    Plinear    np.hypot(image[1, 2], image[2, 2])    Jy/beam
    ...    PFlinear    100 * np.hypot(image[1, 2], image[2, 2]) / image[0, 2]    %
    ...    Pangle    np.degrees(np.arctan2(image[2, 2], image[1, 2])) / 2    degree
    ...    Current    image[1, 2]    Jy/beam
        Select Histogram Source    polarization    ${polarization}
        Histogram Should Be    cube.fits    ${pixels}    channel=2    unit=${unit}
    END
    # a selected polarization does not change with the image, but the channel does
    Select Histogram Source    polarization    Stokes I
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Histogram Should Be    cube.fits    image[0, 3]    channel=3
    [Teardown]    Teardown Load Image Test

Histogram Of Other Images
    [Documentation]    The second image is shifted by 10 pixels, so a region has another position in it when the images are matched.
    [Setup]    Setup Generated Image Test
    &{shifted}=    Copy Dictionary    ${HEADER}
    Set To Dictionary    ${shifted}    CRPIX1=51.0
    Create FITS File    ${TEST_FOLDER}/first.fits    -32    ${IMAGE}    120    100    &{HEADER}
    Create FITS File    ${TEST_FOLDER}/second.fits    -32    np.random.default_rng(2).normal(5, 2, x.shape)    90    80    &{shifted}
    Load Generated Image    first.fits
    Create Rectangle Region    40    50    31    21
    Load Generated Image    second.fits    item=Append Image    button=Append
    Open Histogram Widget
    Histogram Should Be    second.fits    image
    Select Histogram Source    image    0: first.fits
    Select Histogram Source    region    Region 1
    Histogram Should Be    first.fits    image[40:61, 25:56]
    Click Element    data:testid:histogram-0-header-close-button
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Click Element    //*[contains(text(), "Spatial only")]
    Select Image In List    0
    Open Histogram Widget
    Select Histogram Source    image    1: second.fits
    Select Histogram Source    region    Region 1
    Histogram Should Be    second.fits    image[40:61, 15:46]
    Select Histogram Source    region    Image
    Histogram Should Be    second.fits    image
    # each image has its own selection. The first one uses the active region
    Select Histogram Source    image    0: first.fits
    List Selection Should Be    css:.histogram-widget [data-testid="region-dropdown"]    Active
    Histogram Should Be    first.fits    image[40:61, 25:56]
    Select Histogram Source    region    Image
    Histogram Should Be    first.fits    image
    [Teardown]    Teardown Load Image Test

Pixel Bounds And Bins
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    ${IMAGE}    120    100    &{HEADER}
    Load Generated Image    image.fits
    Open Histogram Widget
    Open Histogram Settings    Configuration
    Toggle Histogram Setting    Auto pixel bounds
    Fill Histogram Setting    X min    -1
    Fill Histogram Setting    X max    2.5
    Histogram Should Be    image.fits    image    minimum=-1    maximum=2.5
    Toggle Histogram Setting    Auto bins
    Fill Histogram Setting    Max number of bins    60
    ${slider}=    Set Variable    ${{$HISTOGRAM_SETTING.replace('LABEL', 'Number of bins')}}//*[@role="slider"]
    Click Element    ${slider}
    Repeat Keyword    4    Press Keys    None    ARROW_LEFT
    ${bins}=    Get Element Attribute    ${slider}    aria-valuenow
    Should Be True    50 < ${bins} < 60
    Histogram Should Be    image.fits    image    bins=${bins}    minimum=-1    maximum=2.5
    # the histogram stays the same with an invalid range
    Fill Histogram Setting    X min    3
    Page Should Contain Element    ${{$HISTOGRAM_SETTING.replace('LABEL', 'X min')}}//*[contains(@class, "bp6-intent-danger")]
    Histogram Should Be    image.fits    image    bins=${bins}    minimum=-1    maximum=2.5
    Fill Histogram Setting    X min    1
    Page Should Not Contain Element    ${{$HISTOGRAM_SETTING.replace('LABEL', 'X min')}}//*[contains(@class, "bp6-intent-danger")]
    Histogram Should Be    image.fits    image    bins=${bins}    minimum=1    maximum=2.5
    Click Element    ${HISTOGRAM_SETTINGS}//button[normalize-space()="Reset config"]
    Histogram Should Be    image.fits    image
    [Teardown]    Teardown Load Image Test

Pixel Bounds Of Faint Image
    [Documentation]    This test fails because of an issue of CARTA: bounds that differ by less than 1e-6 are taken as the same, so the new
    ...                bounds are ignored. With values that are 1000 times larger, the bounds are used.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/faint.fits    -32    1e-7 * (${IMAGE})    120    100    &{HEADER}
    Load Generated Image    faint.fits
    Open Histogram Widget
    Histogram Should Be    faint.fits    image
    Open Histogram Settings    Configuration
    Toggle Histogram Setting    Auto pixel bounds
    Fill Histogram Setting    X min    -1e-7
    Fill Histogram Setting    X max    2e-7
    Histogram Should Be    faint.fits    image    minimum=-1e-7    maximum=2e-7
    [Teardown]    Teardown Load Image Test

Manual Pixel Bounds Of Zoomed Plot
    [Documentation]    The range of the plot is not related to the pixels in the histogram, so it must not become the bounds.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    ${IMAGE}    120    100    &{HEADER}
    Load Generated Image    image.fits
    Open Histogram Widget
    Open Histogram Settings    Styling
    Fill Histogram Setting    X min    0
    Fill Histogram Setting    X max    1
    Histogram Should Be    image.fits    image    x_min=0    x_max=1
    Select Histogram Settings Tab    Configuration
    Toggle Histogram Setting    Auto pixel bounds
    ${minimum}=    Get Histogram Setting    X min
    ${maximum}=    Get Histogram Setting    X max
    ${mean}    ${deviation}    ${first}    ${last}=    Get Mean And Deviation    ${TEST_FOLDER}/image.fits    image
    Values Should Match    ${{[$minimum, $maximum]}}    ${{[$first, $last]}}    0.1
    [Teardown]    Teardown Load Image Test

Exported Empty Bins
    [Documentation]    Empty bins have no counts in the exported file. The scale of the plot does not matter.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    ${IMAGE}    120    100    &{HEADER}
    Load Generated Image    image.fits
    Click Element    id:HistogramWidgetButton
    Wait Until Page Contains Element    data:testid:histogram-0-plot
    ${data}=    Export Histogram    image.fits
    ${counts}=    Evaluate    sorted(set(y for x, y in $data))[:3]
    Should Be Equal    ${counts}    ${{[0.0, 1.0, 2.0]}}
    [Teardown]    Teardown Load Image Test

Two Widgets With Different Bins
    [Documentation]    Both widgets have to change with the channel.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    ${CUBE}    60    50    4    1    &{CUBE_HEADER}
    Load Generated Image    cube.fits
    Open Histogram Widget
    Open Histogram Widget    1
    Open Histogram Settings    Configuration    1
    Toggle Histogram Setting    Auto bins
    Fill Histogram Setting    Max number of bins    20
    ${slider}=    Set Variable    ${{$HISTOGRAM_SETTING.replace('LABEL', 'Number of bins')}}//*[@role="slider"]
    Click Element    ${slider}
    Press Keys    None    ARROW_LEFT
    ${bins}=    Get Element Attribute    ${slider}    aria-valuenow
    Close Histogram Settings    1
    Drag And Drop By Offset    data:testid:histogram-1-header-title    0    250
    Histogram Should Be    cube.fits    image[0, 0]
    Histogram Should Be    cube.fits    image[0, 0]    widget=1    bins=${bins}
    Show Widget    animator-0
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Histogram Should Be    cube.fits    image[0, 1]    channel=1
    Histogram Should Be    cube.fits    image[0, 1]    channel=1    widget=1    bins=${bins}
    [Teardown]    Teardown Load Image Test

Range Of Histogram Plot
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    ${IMAGE}    120    100    &{HEADER}
    Load Generated Image    image.fits
    Open Histogram Widget
    ${mean}    ${deviation}    ${first}    ${last}=    Get Mean And Deviation    ${TEST_FOLDER}/image.fits    image
    Open Histogram Settings    Styling
    Histogram Range Should Be    ${first}    ${last}
    Fill Histogram Setting    X min    0
    Fill Histogram Setting    X max    1
    Histogram Should Be    image.fits    image    x_min=0    x_max=1
    # invalid values are replaced by the previous ones
    Fill Histogram Setting    X min    2
    Fill Histogram Setting    X max    abc
    Histogram Range Should Be    0    1
    Fill Histogram Setting    Y min    10
    Fill Histogram Setting    Y max    100
    Click Element    ${HISTOGRAM_SETTINGS}//button[normalize-space()="Reset range"]
    Histogram Range Should Be    ${first}    ${last}
    ${y_min}=    Get Histogram Setting    Y min
    Should Be Equal As Numbers    ${y_min}    0
    # zoom in with the mouse
    ${plot}=    Set Variable    css:[data-testid="histogram-0-plot"] canvas
    Perform Mouse Actions    ${plot}    .move_to_element_with_offset($element, -60, -40).click_and_hold().pause(0.2).move_by_offset(40, 2).pause(0.2).move_by_offset(60, 2).pause(0.2).release()
    Sleep    0.3
    ${x_min}=    Get Histogram Setting    X min
    ${x_max}=    Get Histogram Setting    X max
    Should Be True    ${first} + 1 < ${x_min} < ${x_max} - 1 < ${last} - 2
    Histogram Should Be    image.fits    image    x_min=${x_min}    x_max=${x_max}
    Perform Mouse Actions    ${plot}    .move_to_element_with_offset($element, 0, -40).click().pause(0.05).click()
    Sleep    0.3
    Histogram Range Should Be    ${first}    ${last}
    [Teardown]    Teardown Load Image Test

Styling Of Histogram Plot
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    ${IMAGE}    120    100    &{HEADER}
    Load Generated Image    image.fits
    Open Histogram Widget
    ${steps}=    Get Line Pixels Of Histogram    steps
    Open Histogram Settings    Styling
    Click Element    ${{$HISTOGRAM_SETTING.replace('LABEL', 'Line width')}}//*[@data-testid="profiler-settings-line-width-input-increment-button"]
    ${wide}=    Get Line Pixels Of Histogram    wide
    Fill Histogram Setting    Line width    1
    ${styles}=    Get WebElements    ${{$HISTOGRAM_SETTING.replace('LABEL', 'Line style')}}//*[contains(@class, "bp6-button") and not(contains(@class, "bp6-button-group")) and not(contains(@class, "bp6-button-text"))]
    Click Element    ${styles}[1]
    ${line}=    Get Line Pixels Of Histogram    line
    Click Element    ${styles}[2]
    ${points}=    Get Line Pixels Of Histogram    points
    IF    $steps is not None
        Should Be True    ${wide} > 1.5 * ${steps}
        Should Be True    ${line} < 0.8 * ${steps}
        Should Be True    ${line} < 0.95 * ${points} < 0.9 * ${steps}
    END
    # the marker is from the mean minus the standard deviation to the mean plus the standard deviation
    Click Element    ${styles}[0]
    Toggle Histogram Setting    Show mean/RMS
    ${file}=    Take Screenshot Of Histogram    marker
    ${mean}    ${deviation}    ${first}    ${last}=    Get Mean And Deviation    ${TEST_FOLDER}/image.fits    image
    # the grid lines at the sides of the plot are at the first and the last bin. A row between the horizontal lines does not have the ticks
    ${plot}=    Get Bounds Of Color    ${file}    211,216,222    region=0,30,641,31    color_tolerance=2
    IF    $plot is not None
        ${scale}=    Evaluate    (${plot}[2] - ${plot}[0]) / (${last} - ${first})
        ${left}    ${right}=    Evaluate    [$plot[0] + $scale * (value - $first) for value in ($mean - $deviation, $mean + $deviation)]
        Color Should Have Bounds    ${file}    203,220,212    ${{[$left, None, $right, None]}}    tolerance=3    color_tolerance=6
    END
    [Teardown]    Teardown Load Image Test

Histogram Of HDF5 Image
    [Documentation]    The HDF5 image has a stored histogram. The FITS image has the same pixels.
    [Setup]    Setup Generated Image Test
    Select Files    M17_SWex    M17_SWex.hdf5
    Click File Browser Button    Load
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    M17_SWex.hdf5
    Open Histogram Widget
    ${options}=    Create Dictionary    folder=${INITIAL_IMAGE_FOLDER}    name=M17_SWex.hdf5
    Histogram Should Be    M17_SWex.fits    image[..., 0, :, :].squeeze()    &{options}
    Show Widget    animator-0
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Histogram Should Be    M17_SWex.fits    image[..., 1, :, :].squeeze()    channel=1    &{options}
    # it is calculated with other bounds
    Open Histogram Settings    Configuration
    Toggle Histogram Setting    Auto pixel bounds
    Fill Histogram Setting    X min    -0.01
    Fill Histogram Setting    X max    0.02
    Histogram Should Be    M17_SWex.fits    image[..., 1, :, :].squeeze()    channel=1    minimum=-0.01    maximum=0.02    &{options}
    Click Element    ${HISTOGRAM_SETTINGS}//button[normalize-space()="Reset config"]
    Histogram Should Be    M17_SWex.fits    image[..., 1, :, :].squeeze()    channel=1    &{options}
    [Teardown]    Teardown Load Image Test

Restore Histogram Widget From Workspace
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    ${CUBE}    60    50    2    2    &{CUBE_HEADER}
    Load Generated Image    cube.fits
    Open Histogram Widget
    Select Histogram Source    polarization    Stokes Q
    Open Histogram Settings    Configuration
    Toggle Histogram Setting    Auto pixel bounds
    Fill Histogram Setting    X min    18
    Fill Histogram Setting    X max    22
    Toggle Histogram Setting    Auto bins
    Fill Histogram Setting    Max number of bins    20
    ${slider}=    Set Variable    ${{$HISTOGRAM_SETTING.replace('LABEL', 'Number of bins')}}//*[@role="slider"]
    Click Element    ${slider}
    Press Keys    None    ARROW_LEFT
    ${bins}=    Get Element Attribute    ${slider}    aria-valuenow
    Select Histogram Settings Tab    Styling
    Fill Histogram Setting    X min    19
    Fill Histogram Setting    X max    21
    &{options}=    Create Dictionary    bins=${bins}    minimum=18    maximum=22    x_min=19    x_max=21
    Histogram Should Be    cube.fits    image[1, 0]    &{options}
    Close Histogram Settings
    Save Workspace And Reload Page    tmp_histogram
    Click Element    css:.file-browser-dialog .bp6-dialog-close-button
    Load Workspace    histogram
    List Selection Should Be    css:.histogram-widget [data-testid="polarization-dropdown"]    Stokes Q
    Histogram Should Be    cube.fits    image[1, 0]    &{options}
    Open Histogram Settings    Styling
    Checkbox Should Not Be Selected    ${{$HISTOGRAM_SETTING.replace('LABEL', 'Log scale')}}//input
    Click Element    ${HISTOGRAM_SETTINGS}//button[normalize-space()="Reset range"]
    Histogram Should Be    cube.fits    image[1, 0]    bins=${bins}    minimum=18    maximum=22
    [Teardown]    Teardown Load Image Test

Histogram Settings After Opening Workspace
    [Documentation]    An image is already loaded when the workspace is opened. The page must not become blank with the settings.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    ${IMAGE}    120    100    &{HEADER}
    Load Generated Image    image.fits
    Open Histogram Widget
    Open Histogram Settings    Configuration
    Toggle Histogram Setting    Auto bins
    Close Histogram Settings
    Save Workspace And Reload Page    tmp_histogram_bins
    Load Generated Image    image.fits
    Load Workspace    histogram_bins
    Histogram Should Be    image.fits    image
    Click Element    data:testid:histogram-0-header-settings-button
    Sleep    1
    Page Should Contain Element    ${VIEWER_DIV}
    Select Histogram Settings Tab    Configuration
    Checkbox Should Not Be Selected    ${{$HISTOGRAM_SETTING.replace('LABEL', 'Auto bins')}}//input
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Open Histogram Widget
    [Documentation]    Open a new widget, and turn off the log scale, because the exported counts of empty bins are wrong with it. See the
    ...                test "Exported Empty Bins".
    [Arguments]    ${widget}=0
    Click Element    id:HistogramWidgetButton
    Wait Until Page Contains Element    data:testid:histogram-${widget}-plot
    Open Histogram Settings    Styling    ${widget}
    Toggle Histogram Setting    Log scale
    Close Histogram Settings    ${widget}

Open Histogram Settings
    [Documentation]    Open the dialog, and move it away from the plot.
    [Arguments]    ${tab}    ${widget}=0
    Click Element    data:testid:histogram-${widget}-header-settings-button
    Wait Until Element Is Visible    css:.histogram-settings-panel
    Drag And Drop By Offset    data:testid:histogram-${widget}-floating-settings-0-header-title    0    245
    Select Histogram Settings Tab    ${tab}

Close Histogram Settings
    [Arguments]    ${widget}=0
    Click Element    data:testid:histogram-${widget}-floating-settings-0-header-close-button
    Wait Until Page Does Not Contain Element    css:.histogram-settings-panel

Select Histogram Settings Tab
    [Arguments]    ${tab}
    Click Element    //*[contains(@class, "histogram-settings-panel")]//*[@role="tab" and normalize-space()="${tab}"]
    Sleep    0.3

Toggle Histogram Setting
    [Arguments]    ${label}
    ${switch}=    Set Variable    ${{$HISTOGRAM_SETTING.replace('LABEL', $label)}}//label[contains(@class, "bp6-switch")]
    Scroll Element Into View    ${switch}
    Click Element    ${switch}
    Sleep    0.3

Fill Histogram Setting
    [Arguments]    ${label}    ${value}
    ${input}=    Get WebElement    ${{$HISTOGRAM_SETTING.replace('LABEL', $label)}}//input
    # replace the selected value. If it is deleted first, the value is 0 for a moment, and CARTA uses it
    Execute Javascript    arguments[0].scrollIntoView(); arguments[0].focus(); arguments[0].select();    ARGUMENTS    ${input}
    Press Keys    None    ${value}    TAB
    Sleep    0.3

Get Histogram Setting
    [Arguments]    ${label}
    ${value}=    Get Value    ${{$HISTOGRAM_SETTING.replace('LABEL', $label)}}//input
    RETURN    ${{float($value)}}

Histogram Range Should Be
    [Documentation]    Compare the range of the plot in the settings.
    [Arguments]    ${x_min}    ${x_max}
    ${actual_min}=    Get Histogram Setting    X min
    ${actual_max}=    Get Histogram Setting    X max
    Values Should Match    ${{[$actual_min, $actual_max]}}    ${{[$x_min, $x_max]}}    1e-4

Select Histogram Source
    [Documentation]    Select the "image", the "region" or the "polarization" of the first widget.
    [Arguments]    ${source}    ${label}
    Select From List By Label    css:.histogram-widget [data-testid="${source}-dropdown"]    ${label}
    Sleep    0.3

Move Region To
    [Arguments]    ${x}    ${y}
    Open Region Dialog From Region List    2
    Fill Region Fields    X Coordinate=${x}    Y Coordinate=${y}

Export Histogram
    [Documentation]    Export the data of the plot. Return them as a list of (x, count).
    [Arguments]    ${name}    ${channel}=0    ${unit}=Jy/beam    ${widget}=0
    Empty Directory    ${DOWNLOAD_FOLDER}
    # the toolbar shows up when the mouse is on the plot
    Perform Mouse Actions    data:testid:histogram-${widget}-plot    .move_to_element_with_offset($element, 200, 0)
    ${button}=    Set Variable    //*[@data-testid="histogram-${widget}-plot"]/ancestor-or-self::*[contains(@class, "histogram-plot")]//*[@data-icon="th"]
    Click Element    ${button}
    Mouse Over    data:testid:histogram-${widget}-header-title
    ${files}=    Wait Until Keyword Succeeds    10s    0.2s    Number Of Downloads Should Be    1    *.tsv
    Should Match    ${files}[0]    ${name}-channel-${channel}-histogram-20??-??-??-??-??-??*.tsv
    ${content}=    Get File    ${DOWNLOAD_FOLDER}/${files}[0]
    @{lines}=    Split To Lines    ${content}
    Should Be Equal    ${{$lines[:3]}}    ${{['# $name channel $channel histogram'.replace('$name', $name).replace('$channel', str($channel)), f'# xLabel: Value ({$unit})', '# yLabel: Count']}}
    ${data}=    Evaluate    [tuple(float(value) for value in line.split()) for line in $lines if not line.startswith('#')]
    RETURN    ${data}

Histogram Should Be
    [Documentation]    Compare the exported histogram with the one of the pixels in a file. See HistogramLibrary.py for the other options.
    [Arguments]    ${file}    ${pixels}    ${channel}=0    ${unit}=Jy/beam    ${widget}=0    ${folder}=${TEST_FOLDER}    ${name}=${file}    &{options}
    Wait Until Keyword Succeeds    8s    0.3s    Histogram Should Be Now    ${folder}/${file}    ${pixels}    ${{[$name, $channel, $unit, $widget]}}    &{options}

Histogram Should Be Now
    [Arguments]    ${path}    ${pixels}    ${plot}    &{options}
    ${data}=    Export Histogram    @{plot}
    HistogramLibrary.Histogram Should Be    ${data}    ${path}    ${pixels}    &{options}

Histogram Should Be Empty
    ${data}=    Export Histogram    image.fits
    Should Be Equal    ${data}    ${{[(0.0, 0.0)]}}

Take Screenshot Of Histogram
    [Arguments]    ${name}
    Mouse Over    data:testid:histogram-0-header-title
    Sleep    0.5
    ${file}=    Set Variable    ${OUTPUT_DIR}/histogram_${name}.png
    Capture Element Screenshot    css:[data-testid="histogram-0-plot"] canvas    ${file}
    RETURN    ${file}

Get Line Pixels Of Histogram
    [Arguments]    ${name}
    ${file}=    Take Screenshot Of Histogram    ${name}
    ${count}=    Get Number Of Pixels With Color    ${file}    33,93,176    tolerance=60
    RETURN    ${count}
