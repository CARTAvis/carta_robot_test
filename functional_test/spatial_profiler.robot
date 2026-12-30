*** Settings ***
Documentation     Check the features in the spatial profiler. The default layout has two of them: the widget 0 shows the X profile,
...               and the widget 1 shows the Y profile.
...               The expected values are computed from the pixel values in the image files.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/ProfileLibrary.py
Suite Setup       Use Private Download Folder
Suite Teardown    Remove Private Download Folder


*** Variables ***
# Set in the tests. The default is None instead of empty, so that a teardown after a failed setup does not match
# and remove files that were there before the test
${KEY}    ${None}

${SPATIAL_STAGE}    css:[data-testid="spatial-profiler-0-content"] .annotation-stage
${SPATIAL_SETTINGS}    //*[@data-testid="spatial-profiler-0-floating-settings-0-content"]

# match rate in percent and color tolerance for match_png.py. The tolerance ignores the anti-aliasing of the plots
${IDENTICAL_MATCH_RATE}    99.9 60
${DIFFERENT_MATCH_RATE}    99.7 60

# image_IQU.fits, Stokes I in the first channel: rows of pixels, and columns of pixels
@{ROW_3}    1.0571318120e-01    1.2419662625e-01    -2.4484349415e-02    -6.2679769471e-03    5.6145288050e-02    -6.3019946218e-02
...    2.6266146451e-02    5.7729672641e-02    6.4621351659e-02    -7.0561408065e-03    1.0978364944e-01
@{ROW_5}    -1.4668332040e-01    -2.0396034420e-01    1.4093056321e-01    1.2132687867e-01    -5.6332018226e-02    1.0031381607e+01
...    3.5262394696e-02    5.7570647448e-02    9.2645645142e-02    -2.0238518715e-01    -8.5329912603e-02
@{ROW_6}    -1.4496354759e-01    -9.9053002894e-02    1.1820640415e-01    9.8598673940e-02    -4.9762774259e-02    1.3872657716e-01
...    7.9687073827e-02    -9.7431473434e-02    7.1697473526e-02    -7.8726768494e-02    1.4197006822e-01
@{COLUMN_5}    1.1881642789e-01    2.1694421768e-02    3.2703112811e-02    -6.3019946218e-02    9.5770888031e-02    1.0031381607e+01
...    1.3872657716e-01    1.3642311096e-03    -1.5743140876e-01    -6.6177941859e-02    -8.9963056147e-02
@{COLUMN_8}    6.5743543208e-02    -8.1460289657e-02    1.0848541558e-01    6.4621351659e-02    -1.1668653786e-01    9.2645645142e-02
...    7.1697473526e-02    4.0446855128e-02    1.0689387470e-01    1.5154437721e-01    -3.5209368914e-02
# the column 5 in the other polarizations
@{COLUMN_5_Q}    8.2323076203e-03    2.2001553327e-02    4.1134264320e-02    -8.1410266459e-02    -4.1987229139e-02    7.5465911627e-01
...    -2.0721815526e-01    2.9089260846e-02    -9.0532302856e-02    -6.9814875722e-02    6.7640304565e-02
@{COLUMN_5_U}    1.6464805230e-02    -5.5996801704e-02    -1.7731238157e-02    3.7179566920e-02    -8.3974413574e-02    6.1499863863e-01
...    -1.1443624645e-01    1.5817852318e-01    -2.8106448054e-01    -3.9629697800e-02    3.5280752927e-02
@{COLUMN_5_PLINEAR}    1.8408169383e-02    6.0164027042e-02    4.4793130140e-02    8.9498333399e-02    9.3886258557e-02    9.7351615666e-01
...    2.3671716958e-01    1.6083106134e-01    2.9528518433e-01    8.0278451777e-02    7.6288546511e-02
@{COLUMN_5_PFLINEAR}    1.5492949679e+01    2.7732487035e+02    1.3696901087e+02    -1.4201588350e+02    9.8032147856e+01    9.7047066376e+00
...    1.7063577464e+02    1.1789136035e+04    -1.8756434097e+02    -1.2130696350e+02    -8.4799860941e+01
@{COLUMN_5_PANGLE}    3.1717606641e+01    -3.4274886562e+01    -1.1659413215e+01    7.7727056105e+01    -5.8282531689e+01    1.9588909774e+01
...    -7.5545160293e+01    3.9789826392e+01    -5.3927007253e+01    -7.5209516912e+01    1.3773129499e+01
# mean of the rows 4 to 6
@{ROW_5_WIDTH_3}    -6.2723383307e-02    -5.5429560443e-02    9.7685307264e-02    6.6223003591e-02    -8.7498078744e-02    3.4219596907e+00
...    1.2743203590e-02    -2.2634635369e-02    1.5885526935e-02    -7.6435327530e-02    -1.2667144338e-02
# mean of the columns 4 to 6
@{COLUMN_5_WIDTH_3}    2.2121161222e-02    8.3342662547e-02    -6.2844359626e-02    6.4638294280e-03    -4.5782804489e-02    3.3367706612e+00
...    5.6216958910e-02    1.9557478527e-02    -1.1596299832e-01    -7.3130767172e-03    4.5475212236e-02
# the row 3 in the second channel
@{ROW_3_CHANNEL_1}    -9.5093725249e-03    -2.1591806784e-02    -1.9111613929e-01    1.1320772022e-01    -1.1587724835e-01    -1.4546337724e-01
...    -4.3029786320e-04    6.9845817983e-02    2.0001879334e-01    2.1793118119e-01    -2.7278661728e-02
# the row 3 with smoothing. The pixels at the borders are left out, since the kernels are not complete there. The Gaussian
# kernel covers 4 sigma on each side, so only three pixels are left
@{ROW_3_BOXCAR_3}    6.8475152676e-02    3.1148099961e-02    8.4643205628e-03    -4.3808783715e-03    6.4638294280e-03    6.9919576248e-03
...    4.9539056917e-02    3.8431627831e-02    5.5782953432e-02
@{ROW_3_GAUSSIAN}    6.5583664575e-03    -2.2281484441e-03    1.5671304492e-02
@{ROW_3_HANNING}    8.2405521069e-02    1.7239987617e-02    4.7812461853e-03    1.0750663234e-02    -1.0907114483e-02    1.1810504831e-02
...    5.1586710848e-02    4.4979058788e-02    4.0073179873e-02
@{ROW_3_BINNING}    1.1495490372e-01    -1.5376163181e-02    -3.4373290837e-03    4.1997909546e-02    2.8782605426e-02
...    1.0978364944e-01
@{ROW_3_SAVITZKY_GOLAY}    5.1060553826e-02    1.7313928343e-02    -2.2721676156e-03    1.4170636795e-02    2.8348502517e-02    1.5708216745e-02
...    5.0268935878e-02


*** Test Cases ***
Cursor Spatial Profile
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Load Initial Image    M17_SWex.fits
    Mouse Over    ${VIEWER_DIV}
    Wait Until Keyword Succeeds    10s    0.2s    Spatial Info Should Match Image Cursor
    Capture Spatial Plot    initial
    # the profiles stay at the last position of the cursor
    Click Element At Coordinates    ${VIEWER_DIV}    20    20
    Wait Until Keyword Succeeds    10s    0.2s    Spatial Info Should Match Image Cursor
    Capture Spatial Plot    new_position
    Spatial Plots Should Be Different    initial    new_position
    ## move cursor on the spatial profile plot
    Mouse Over    ${SPATIAL_PROFILER_PLOT}
    Wait Until Element Contains    ${SPATIAL_PROFILER_CURSOR_INFO}    Cursor: (WCS:
    [Teardown]    Run Keywords    Remove Files    ${OUTPUT DIR}/spatial_*_${KEY}.png    AND    Kill carta_backend And Close Browser


Line Spatial Profile Fixed Pixel Width
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Select Region And Thicken Profile    row=2
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${SPATIAL_PROFILER_PLOT}    check_${key}.png
    Profile Should Be Drawn At    check_${key}.png    127,100    210,55    302,17    376,66    459,101
    Mouse Over    ${SPATIAL_PROFILER_PLOT}
    Element Should Contain    ${SPATIAL_PROFILER_CURSOR_INFO}    Cursor: (Offset: -5.00159e-1 deg, 4.58767e-2)
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Line Spatial Profile Fixed Angular Width
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Select Region And Thicken Profile    row=3
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${SPATIAL_PROFILER_PLOT}    check_${key}.png
    Profile Should Be Drawn At    check_${key}.png    111,104    174,104    230,104    295,18    385,17    477,16
    Mouse Over    ${SPATIAL_PROFILER_PLOT}
    Element Should Contain    ${SPATIAL_PROFILER_CURSOR_INFO}    Cursor: (Offset: -3.4 deg, -1.78843e-4)
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Polyline Spatial Profile Fixed Pixel Width
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Select Region And Thicken Profile    row=4
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${SPATIAL_PROFILER_PLOT}    check_${key}.png
    Profile Should Be Drawn At    check_${key}.png    127,85    186,25    296,106    410,14    494,95
    Mouse Over    ${SPATIAL_PROFILER_PLOT}
    Element Should Contain    ${SPATIAL_PROFILER_CURSOR_INFO}    Cursor: (Distance: 2.71699 deg, 1.28723e-2)
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Polyline Spatial Profile Fixed Angular Width
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Select Region And Thicken Profile    row=5
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${SPATIAL_PROFILER_PLOT}    check_${key}.png
    Profile Should Be Drawn At    check_${key}.png    124,17    200,15    299,104    398,16    475,17
    Mouse Over    ${SPATIAL_PROFILER_PLOT}
    Element Should Contain    ${SPATIAL_PROFILER_CURSOR_INFO}    Cursor: (Distance: 1.62e+1 deg, 3.59332e-4)
    Remove Files    check_${key}.png

    # test workspace snapshot
    Mouse Over    ${VIEWER_DIV}
    Test Workspace Snapshot
    [Teardown]    Kill carta_backend And Close Browser


X And Y Profiles Of Cursor
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    qa_xyProfiler.fits
    Spatial Profiler Title Should Be    X Profile: Cursor    widget=0
    Spatial Profiler Title Should Be    Y Profile: Cursor    widget=1
    # the pixels with a value of 1, which are at two corners and next to the center of the image. A pixel of the image has
    # 4.24 pixels on the screen
    FOR    ${pixel}    ${x_offset}    ${y_offset}    IN    0    -209    191    50    3    -21    99    209    -225
        Move Cursor On Image    ${x_offset}    ${y_offset}    Image: (${pixel}, ${pixel}); Value: 1.0
        FOR    ${widget}    ${axis}    IN    0    X    1    Y
            Wait Until Keyword Succeeds    10s    0.2s    Spatial Info Should Contain    Image: ${pixel} px, 1.0)    widget=${widget}
            ${expected}=    Evaluate    [int(i == ${pixel}) for i in range(100)]
            Spatial Export Should Be    qa_xyProfiler.fits ${axis} profile    ${expected}    widget=${widget}
        END
    END
    # the pixel on the left of the last one: only the Y profile has the bright pixel
    Move Cursor On Image    205    -225    Image: (98, 99); Value: 0.0
    Spatial Export Should Be    qa_xyProfiler.fits Y profile    ${{[0] * 100}}    widget=1
    Spatial Export Should Be    qa_xyProfiler.fits X profile    ${{[0] * 99 + [1]}}
    [Teardown]    Kill carta_backend And Close Browser


Profiles Of Point Region
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Create Point Region    5    3
    Spatial Profiler Title Should Be    X Profile: Region #1    widget=0
    Spatial Profiler Title Should Be    Y Profile: Region #1    widget=1
    Spatial Info Should Be    Data: (WCS: 0:00:00.0, Image: 5 px, -6.30199e-2)    widget=0
    Spatial Info Should Be    Data: (WCS: 29:59:58, Image: 3 px, -6.30199e-2)    widget=1
    Spatial Export Should Be    image_IQU.fits X profile    ${ROW_3}    x_label=X coordinate    y_label=Value (Jy/pixel)
    ...    comment=Point (pixel) [5.000000pix, 3.000000pix]
    Spatial Export Should Be    image_IQU.fits Y profile    ${COLUMN_5}    widget=1    x_label=Y coordinate    y_label=Value (Jy/pixel)
    ...    comment=Point (pixel) [5.000000pix, 3.000000pix]

    # the profiles follow the region
    Open Region Dialog From Region List    2
    Set Region Properties In Image Coordinate    X Coordinate=8    Y Coordinate=6
    Move Mouse Off The Plots
    Wait Until Keyword Succeeds    10s    0.2s    Spatial Info Should Contain    Image: 8 px, 7.16975e-2)    widget=0
    Wait Until Keyword Succeeds    10s    0.2s    Spatial Info Should Contain    Image: 6 px, 7.16975e-2)    widget=1
    Spatial Export Should Be    image_IQU.fits X profile    ${ROW_6}
    Spatial Export Should Be    image_IQU.fits Y profile    ${COLUMN_8}    widget=1

    # the cursor on the plot shows the nearest pixel, which also has the value in the exported data
    Move Cursor On Spatial Plot    60    0
    ${info}=    Get Spatial Info
    ${pixel}    ${value}=    Evaluate    re.fullmatch(r'Cursor: \\(WCS: \\S+, Image: (\\d+) px, (\\S+)\\)', $info).groups()    modules=re
    Should Be True    6 <= ${pixel} <= 9
    Should Be True    math.isclose(${value}, float($ROW_6[int($pixel)]), rel_tol=1e-5)    msg=The cursor shows ${value} at the pixel ${pixel}
    [Teardown]    Kill carta_backend And Close Browser


Region Selection
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Load Region File    region_001.crtf
    Click Element    ${LINE_REGION_SHORTCUT_BUTTON}
    Drag And Drop By Offset    ${VIEWER_DIV}    60    60
    Create Polyline Region    0    100    -80    80    -20    60
    # a closed region has no spatial profile, so they are not options
    Click Element    //*[contains(text(), "Region List")]
    Options In Spatial Profiler Should Be    region    Active    Cursor    Region 1    Region 5    Region 6
    Selection In Spatial Profiler Should Be    region    Active

    # the default selection follows the active region
    Click Element    data:testid:region-list-table-row-2
    Spatial Profiler Title Should Be    X Profile: Region #1
    Wait Until Keyword Succeeds    10s    0.2s    Spatial Info Should Contain    Data: (WCS:
    Click Element    data:testid:region-list-table-row-6
    Spatial Profiler Title Should Be    Profile: Region #5
    Click Element    data:testid:region-list-table-row-7
    Spatial Profiler Title Should Be    Profile: Region #6
    # the plot is empty if the active region is a closed region
    Click Element    data:testid:region-list-table-row-3
    Spatial Profiler Title Should Be    X Profile: Region #2
    Spatial Info Should Be    ${EMPTY}

    # a fixed region stays when another one becomes active. The other widget still follows the active region
    Select In Spatial Profiler    region    Region 1
    Spatial Profiler Title Should Be    X Profile: Region #1
    Click Element    data:testid:region-list-table-row-7
    Spatial Profiler Title Should Be    Profile: Region #6    widget=1
    Spatial Profiler Title Should Be    X Profile: Region #1
    Wait Until Keyword Succeeds    10s    0.2s    Spatial Info Should Contain    Data: (WCS:

    # the widget follows the active region again after the fixed one is deleted
    Click Element    data:testid:region-list-table-row-2
    Press Keys    None    DELETE
    Wait Until Page Does Not Contain Element    data:testid:region-list-table-row-7
    Options In Spatial Profiler Should Be    region    Active    Cursor    Region 5    Region 6
    Selection In Spatial Profiler Should Be    region    Active
    [Teardown]    Kill carta_backend And Close Browser


Polarizations
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Create Point Region    5    3
    Options In Spatial Profiler Should Be    polarization    Current    Stokes I    Stokes Q    Stokes U    Plinear    PFlinear    Pangle    widget=1
    Selection In Spatial Profiler Should Be    polarization    Current    widget=1
    FOR    ${polarization}    ${unit}    ${expected}    IN
    ...    Current    Jy/pixel    ${COLUMN_5}
    ...    Stokes I    Jy/pixel    ${COLUMN_5}
    ...    Stokes Q    Jy/pixel    ${COLUMN_5_Q}
    ...    Stokes U    Jy/pixel    ${COLUMN_5_U}
    ...    Plinear    Jy/pixel    ${COLUMN_5_PLINEAR}
    ...    PFlinear    %    ${COLUMN_5_PFLINEAR}
    ...    Pangle    degree    ${COLUMN_5_PANGLE}
        Select In Spatial Profiler    polarization    ${polarization}    widget=1
        # CARTA calculates the last three with 32-bit values
        Spatial Export Should Be    image_IQU.fits Y profile    ${expected}    widget=1    y_label=Value (${unit})    rel_tol=1e-5
    END

    # the current polarization is the one of the image, and a fixed one stays
    Select In Spatial Profiler    polarization    Stokes U    widget=1
    Select In Spatial Profiler    polarization    Stokes I    widget=0
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes Q
    Spatial Export Should Be    image_IQU.fits Y profile    ${COLUMN_5_U}    widget=1
    Spatial Export Should Be    image_IQU.fits X profile    ${ROW_3}    widget=0
    Select In Spatial Profiler    polarization    Current    widget=1
    Spatial Export Should Be    image_IQU.fits Y profile    ${COLUMN_5_Q}    widget=1

    # another image resets the selection. An image without a polarization axis has no such selection
    Select In Spatial Profiler    polarization    Stokes U    widget=1
    Append Image    HH211_IQU.fits
    Selection In Spatial Profiler Should Be    polarization    Current    widget=1
    Append Image    minimal_header.fits
    Wait Until Page Does Not Contain Element    css:[data-testid="spatial-profiler-1-content"] [data-testid="polarization-dropdown"]
    [Teardown]    Kill carta_backend And Close Browser


Computation Width Of Line Region
    [Documentation]    The direction in which the pixels are averaged is checked in "Averaging Across Line Region".
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    # a horizontal line and a vertical line through the center of the image, from the first to the last pixel
    Create Line Region    0    5    10    5
    Spatial Profiler Title Should Be    Profile: Region #1
    Open Spatial Profiler Settings    Computation
    Textfield Value Should Be    data:testid:spatial-profiler-line-width-input    3
    ${width_3}=    Get Line Profile
    Enter Computation Width    1
    Line Export Should Be    ${ROW_5}
    Enter Computation Width    5
    ${width_5}=    Get Line Profile
    # the mean of more pixels has a lower peak
    Should Be True    max($width_5) < 0.7 * max($width_3) < 0.3 * 10.03
    # the limits of the width
    Enter Computation Width    20
    Click Element    data:testid:spatial-profiler-line-width-input-increment-button
    Textfield Value Should Be    data:testid:spatial-profiler-line-width-input    20
    Enter Computation Width    1
    Click Element    data:testid:spatial-profiler-line-width-input-decrement-button
    Textfield Value Should Be    data:testid:spatial-profiler-line-width-input    1
    Enter Computation Width    5
    Close Spatial Profiler Settings

    # another region has its own width
    Create Line Region    5    0    5    10
    Spatial Profiler Title Should Be    Profile: Region #2
    Open Spatial Profiler Settings    Computation
    Textfield Value Should Be    data:testid:spatial-profiler-line-width-input    3
    Enter Computation Width    1
    Line Export Should Be    ${COLUMN_5}
    Select In Spatial Profiler    region    Region 1
    Textfield Value Should Be    data:testid:spatial-profiler-line-width-input    5
    ${width_5_again}=    Get Line Profile
    Should Be Equal    ${width_5}    ${width_5_again}
    [Teardown]    Kill carta_backend And Close Browser


Line And Polyline Region Editing
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Create Line Region    0    5    10    5
    Set Computation Width    1
    Line Export Should Be    ${ROW_5}
    # turn the line by 90 degrees
    Open Region Dialog From Region List    2
    Set Line Coordinates    5    0    5    10
    Line Export Should Be    ${COLUMN_5}
    # a shorter line has a shorter profile. The offset is still zero at the center
    Open Region Dialog From Region List    2
    Set Line Coordinates    5    3    5    7
    Line Export Should Be    ${COLUMN_5}[3:8]

    # The axis of a polyline is the distance from its start
    Create Polyline Region    -100    100    0    0    100    100
    Spatial Profiler Title Should Be    Profile: Region #2
    ${before}=    Get Line Profile    x_label=Distance (arcsec)    first_x=0
    # move the polyline up by two pixels of the image
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, -50, 50).click_and_hold().move_by_offset(0, -38).move_by_offset(0, -38).release()
    Move Mouse Off The Plots
    ${after}=    Get Line Profile    x_label=Distance (arcsec)    first_x=0
    Should Be Equal    ${{len($before)}}    ${{len($after)}}
    Should Not Be Equal    ${before}    ${after}
    [Teardown]    Kill carta_backend And Close Browser


Data And Image Export
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Load Initial Image    image_IQU.fits
    Create Point Region    5    3
    # the smoothed profile has its own file, which has the parameters of the smoothing
    Open Spatial Profiler Settings    Smoothing
    Select From List By Label    data:testid:smoothing-settings-method-dropdown    Binning
    ${profiles}=    Export Spatial Profiles    n_files=2
    Exported Profile Should Be    ${profiles}    image_IQU.fits X profile    ${ROW_3}
    Exported Profile Should Be    ${profiles}    image_IQU.fits X profile-smoothed    ${ROW_3_BINNING}    x=${{[0.5, 2.5, 4.5, 6.5, 8.5, 10]}}
    ...    x_label=X coordinate    y_label=Value (Jy/pixel)    comment=smooth: Binning
    Exported Comment Should Be    ${profiles}    image_IQU.fits X profile-smoothed    bin width: 2
    Select From List By Label    data:testid:smoothing-settings-method-dropdown    None
    Close Spatial Profiler Settings

    # the image of the plot is the same as the one on the screen, except for the space around the plot
    Export Spatial Plot Image    point
    Create Line Region    0    5    10    5
    Set Computation Width    1
    Line Export Should Be    ${ROW_5}    y_label=Value (Jy/pixel)
    ...    comment=Line (pixel) [[0.000000pix, 5.000000pix], [10.000000pix, 5.000000pix]]
    Export Spatial Plot Image    line
    Spatial Plots Should Be Different    point    line
    [Teardown]    Run Keywords    Remove Files    ${OUTPUT DIR}/spatial_*_${KEY}.png    AND    Kill carta_backend And Close Browser


Plot Zoom And Ranges
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Create Point Region    320    400
    Wait Until Keyword Succeeds    10s    0.2s    Spatial Info Should Contain    Image: 320 px, -3.09508e-3)
    Open Spatial Profiler Settings    Styling
    Spatial Plot Range Should Be    X min    0
    Spatial Plot Range Should Be    X max    640
    ${full}=    Get Spatial Plot Ranges
    Reset Range Button Should Be Disabled    ${True}

    # drag horizontally, vertically and diagonally
    ${left}=    Get Cursor Pixel On Spatial Plot    -80
    ${right}=    Get Cursor Pixel On Spatial Plot    100
    Drag On Spatial Plot    -80    0    100    0
    # a pixel on the screen has about 1.5 pixels of the image
    Spatial Plot Range Should Be    X min    ${left}    tolerance=3
    Spatial Plot Range Should Be    X max    ${right}    tolerance=3
    Reset Range Button Should Be Disabled    ${False}
    Reset Spatial Plot Range By Double Click    ${full}
    Drag On Spatial Plot    0    -30    0    10
    Spatial Plot Range Should Be    X min    ${full}[0]
    Spatial Plot Range Should Be    X max    ${full}[1]
    ${ranges}=    Get Spatial Plot Ranges
    Should Be True    ${full}[2] < ${ranges}[2] < ${ranges}[3] < ${full}[3]
    Reset Spatial Plot Range By Double Click    ${full}
    Drag On Spatial Plot    -80    -30    100    10
    Spatial Plot Range Should Be    X min    ${left}    tolerance=3
    Spatial Plot Range Should Be    X max    ${right}    tolerance=3
    Spatial Plot Range Should Be    Y min    ${ranges}[2]
    Spatial Plot Range Should Be    Y max    ${ranges}[3]
    # drag with the shift key to pan: the range keeps its width
    ${before}=    Get Spatial Plot Ranges
    Drag On Spatial Plot    50    0    0    0    shift=${True}
    ${after}=    Get Spatial Plot Ranges
    Should Be True    ${after}[0] > ${before}[0] + 5
    Should Be True    abs((${after}[1] - ${after}[0]) - (${before}[1] - ${before}[0])) < 1e-6
    Reset Spatial Plot Range By Double Click    ${full}

    # one step of the wheel removes 30% of the range
    Scroll On Spatial Plot    -300
    ${zoomed}=    Get Spatial Plot Ranges
    Should Be True    abs((${zoomed}[1] - ${zoomed}[0]) / 640 - 0.7) < 1e-6
    Click Element    ${SPATIAL_SETTINGS}//button[contains(@class, "reset-range-button")]
    Spatial Plot Range Should Be    X min    0
    Spatial Plot Range Should Be    X max    640
    Reset Range Button Should Be Disabled    ${True}

    # type the ranges. The plot shows them, so the same position in the plot has another pixel
    Enter Spatial Plot Range    X min    200
    Enter Spatial Plot Range    X max    300
    Enter Spatial Plot Range    Y min    -0.004
    Enter Spatial Plot Range    Y max    0.003
    ${ranges}=    Get Spatial Plot Ranges
    Should Be Equal    ${ranges}    ${{[200, 300, -0.004, 0.003]}}
    ${left}=    Get Cursor Pixel On Spatial Plot    -80
    ${right}=    Get Cursor Pixel On Spatial Plot    100
    Should Be True    200 < ${left} < ${right} < 300
    # invalid ranges are replaced by the current ones
    Enter Spatial Plot Range    X min    400
    Enter Spatial Plot Range    X max    100
    Enter Spatial Plot Range    Y min    1
    Enter Spatial Plot Range    Y max    -1
    ${ranges}=    Get Spatial Plot Ranges
    Should Be Equal    ${ranges}    ${{[200, 300, -0.004, 0.003]}}
    Reset Spatial Plot Range By Double Click    ${full}
    [Teardown]    Kill carta_backend And Close Browser


Plot Range Follows Image View
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Create Point Region    320    400
    Open Spatial Profiler Settings    Styling    widget=1
    Spatial Plot Range Should Be    X min    0    widget=1
    Spatial Plot Range Should Be    X max    800    tolerance=1    widget=1
    Close Spatial Profiler Settings    widget=1
    # each click enlarges the image by a factor of 2
    Mouse Over    ${VIEWER_DIV}
    Repeat Keyword    2    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    FOR    ${widget}    ${size}    IN    0    640    1    800
        Open Spatial Profiler Settings    Styling    widget=${widget}
        Wait Until Keyword Succeeds    5s    0.2s    Spatial Plot Should Be Zoomed    ${size}    widget=${widget}
        Reset Range Button Should Be Disabled    ${True}    widget=${widget}
        Close Spatial Profiler Settings    widget=${widget}
    END
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_00_ZOOM_TO_FIT_BUTTON}
    Open Spatial Profiler Settings    Styling    widget=1
    Spatial Plot Range Should Be    X min    0    widget=1
    Spatial Plot Range Should Be    X max    800    tolerance=1    widget=1
    [Teardown]    Kill carta_backend And Close Browser


Mean And RMS
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Load Initial Image    M17_SWex.fits
    Create Point Region    320    400
    Mouse Over    ${VIEWER_DIV}
    Wait Until Keyword Succeeds    10s    0.2s    Spatial Info Should Contain    Image: 320 px, -3.09508e-3)
    ${info}=    Get Spatial Info
    Capture Spatial Plot    without
    Open Spatial Profiler Settings    Styling
    Toggle Spatial Setting    Show mean/RMS
    # the valid pixels in the row. The RMS is relative to the mean
    Spatial Info Should Be    ${info}, Mean/RMS: -6.01e-4 / 3.77e-3
    Capture Spatial Plot    with
    Spatial Plots Should Be Different    without    with    match_rate=99.0 10
    # only the pixels in the plot
    Enter Spatial Plot Range    X min    200
    Enter Spatial Plot Range    X max    300
    Spatial Info Should Be    ${info}, Mean/RMS: 1.52e-4 / 1.98e-3
    Click Element    ${SPATIAL_SETTINGS}//button[contains(@class, "reset-range-button")]
    Spatial Info Should Be    ${info}, Mean/RMS: -6.01e-4 / 3.77e-3
    Toggle Spatial Setting    Show mean/RMS
    Spatial Info Should Be    ${info}
    Close Spatial Profiler Settings
    # the other widget has its own setting
    Open Spatial Profiler Settings    Styling    widget=1
    Toggle Spatial Setting    Show mean/RMS    widget=1
    Wait Until Keyword Succeeds    10s    0.2s    Spatial Info Should Contain    , Mean/RMS: 1.39e-4 / 3.49e-3    widget=1
    Spatial Info Should Be    ${info}
    [Teardown]    Run Keywords    Remove Files    ${OUTPUT DIR}/spatial_*_${KEY}.png    AND    Kill carta_backend And Close Browser


Smoothing
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Load Initial Image    image_IQU.fits
    Create Point Region    5    3
    Spatial Info Should Be    Data: (WCS: 0:00:00.0, Image: 5 px, -6.30199e-2)
    Capture Spatial Plot    none
    Open Spatial Profiler Settings    Smoothing
    ${method}=    Set Variable    data:testid:smoothing-settings-method-dropdown
    ${methods}=    Get List Items    ${method}
    Should Be Equal    ${methods}    ${{['None', 'Boxcar', 'Gaussian', 'Hanning', 'Binning', 'Savitzky-Golay', 'Decimation']}}

    Select From List By Label    ${method}    Boxcar
    Click Element    data:testid:smoothing-settings-kernel-input-increment-button
    Smoothed Profile Should Be    ${ROW_3_BOXCAR_3}    smooth: Boxcar    kernel: 3
    # the smoothed profile replaces the original one, or is an overlay
    Spatial Info Should Be    Data: (Image: 5 px, 6.46383e-3)
    Capture Spatial Plot    boxcar
    Click Element    css:[data-testid="smoothing-settings-overlay-toggle"] + span
    Spatial Info Should Be    Data: (WCS: 0:00:00.0, Image: 5 px, -6.30199e-2, Smoothed: Image: 5 px, 6.46383e-3)
    Capture Spatial Plot    overlay
    Click Element    css:[data-testid="smoothing-settings-overlay-toggle"] + span
    Spatial Plots Should Be Different    none    boxcar
    Spatial Plots Should Be Different    boxcar    overlay
    Spatial Plots Should Be Different    none    overlay

    Select From List By Label    ${method}    Gaussian
    Smoothed Profile Should Be    ${ROW_3_GAUSSIAN}    smooth: Gaussian    sigma: 1
    Select From List By Label    ${method}    Hanning
    Smoothed Profile Should Be    ${ROW_3_HANNING}    smooth: Hanning    kernel: 3
    Select From List By Label    ${method}    Savitzky-Golay
    Smoothed Profile Should Be    ${ROW_3_SAVITZKY_GOLAY}    smooth: Savitzky-Golay    kernel: 5    order: 0
    Select From List By Label    ${method}    Decimation
    ${profiles}=    Export Spatial Profiles    n_files=2
    Exported Comment Should Be    ${profiles}    image_IQU.fits X profile-smoothed    decimation width: 3
    ${data}=    Get Exported Data    ${profiles}    image_IQU.fits X profile-smoothed
    Should Be True    0 < len($data) < 11
    # the minimum and the maximum stay
    Should Be True    math.isclose(max(y for x, y in $data), 1.2419662625e-01, rel_tol=1e-6)
    Should Be True    math.isclose(min(y for x, y in $data), -6.3019946218e-02, rel_tol=1e-6)
    Select From List By Label    ${method}    None
    Spatial Info Should Be    Data: (WCS: 0:00:00.0, Image: 5 px, -6.30199e-2)
    Capture Spatial Plot    none_again
    Spatial Plots Should Be Identical    none    none_again
    [Teardown]    Run Keywords    Remove Files    ${OUTPUT DIR}/spatial_*_${KEY}.png    AND    Kill carta_backend And Close Browser


Profiles With Blank Pixels
    [Documentation]    The mean and the RMS are of the valid pixels, and a smoothed profile has no value where the kernel has a blank pixel.
    [Setup]    Setup Generated Image Test
    # the row 30 has 5 blank pixels, and the column 20 has 1
    ${values}=    Set Variable    np.sin(x / 7.0) + 0.02 * x + 0.1 * y
    ${blank}=    Set Variable    np.isin(x, [40, 41, 42, 60, 99]) & np.isin(y, [30]) | np.isin(x, [20]) & np.isin(y, [50])
    Create FITS File    ${TEST_FOLDER}/blank.fits    -32    np.where(${blank}, np.nan, ${values})    100    80    &{SKY_IMAGE_HEADER}
    Load Generated Image    blank.fits
    Create Point Region    20    30
    ${row}=    Evaluate    [math.nan if x in (40, 41, 42, 60, 99) else math.sin(x / 7) + 0.02 * x + 3 for x in range(100)]    modules=math
    ${column}=    Evaluate    [math.nan if y == 50 else math.sin(20 / 7) + 0.4 + 0.1 * y for y in range(80)]    modules=math
    Spatial Profile Should Have Blanks    0    blank.fits X profile    ${row}
    Spatial Profile Should Have Blanks    1    blank.fits Y profile    ${column}
    FOR    ${widget}    ${profile}    IN    0    ${row}    1    ${column}
        Open Spatial Profiler Settings    Styling    ${widget}
        Toggle Spatial Setting    Show mean/RMS    ${widget}
        Close Spatial Profiler Settings    ${widget}
        ${mean}    ${rms}=    Evaluate    (numpy.nanmean($profile), numpy.nanstd($profile))    modules=numpy
        Wait Until Keyword Succeeds    10s    0.2s    Mean And RMS Should Be    ${mean}    ${rms}    ${widget}
    END
    # the size is the default of CARTA
    Open Spatial Profiler Settings    Smoothing
    FOR    ${method}    ${size}    ${order}    IN    Boxcar    2    0    Gaussian    1.0    0    Hanning    3    0    Savitzky-Golay    5    0
        Select From List By Label    data:testid:smoothing-settings-method-dropdown    ${method}
        ${profiles}=    Export Spatial Profiles    n_files=2
        ProfileLibrary.Smoothed Profile Should Be    ${profiles}[blank.fits X profile]    ${profiles}[blank.fits X profile-smoothed]    ${method}    ${size}    ${order}
    END
    [Teardown]    Teardown Load Image Test


Plot Styling And Coordinate
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Load Initial Image    image_IQU.fits
    Create Point Region    5    3
    Spatial Info Should Be    Data: (WCS: 0:00:00.0, Image: 5 px, -6.30199e-2)
    Capture Spatial Plot    steps
    Open Spatial Profiler Settings    Styling
    Element Text Should Be    data:testid:spatial-profiler-0-floating-settings-0-header-title    X Spatial Profile Settings: Region #1

    # line styles. The point size is only available for points, and the line width is only available for lines
    ${line_width}=    Spatial Settings Field    Line width
    ${point_size}=    Spatial Settings Field    Point size
    Element Should Be Enabled    ${line_width}//input
    Element Should Be Disabled    ${point_size}//input
    Repeat Keyword    4    Click Element    ${line_width}//button[@aria-label="increment"]
    Capture Spatial Plot    thick_steps
    Repeat Keyword    4    Click Element    ${line_width}//button[@aria-label="decrement"]
    Click Element    ${SPATIAL_SETTINGS}//*[@data-icon="timeline-line-chart"]
    Capture Spatial Plot    lines
    Click Element    ${SPATIAL_SETTINGS}//*[@data-icon="scatter-plot"]
    Element Should Be Disabled    ${line_width}//input
    Element Should Be Enabled    ${point_size}//input
    Capture Spatial Plot    points
    Click Element    ${SPATIAL_SETTINGS}//*[@data-icon="step-chart"]
    Capture Spatial Plot    steps_again
    Spatial Plots Should Be Different    steps    thick_steps
    Spatial Plots Should Be Different    steps    lines
    Spatial Plots Should Be Different    steps    points
    Spatial Plots Should Be Different    lines    points
    Spatial Plots Should Be Identical    steps    steps_again
    # color of the line
    Click Element    ${SPATIAL_SETTINGS}//button[contains(@class, "colorselect")]
    Click Element    //ul[.//*[contains(@class, "custom-color")]]/li[4]/a
    Capture Spatial Plot    color
    Spatial Plots Should Be Different    steps    color
    # labels of the upper axis
    Toggle Spatial Setting    Show WCS axis
    Capture Spatial Plot    no_wcs
    Spatial Plots Should Be Different    color    no_wcs

    # change to the Y profile
    ${coordinate}=    Spatial Settings Field    Coordinate
    Select From List By Label    ${coordinate}//select    Y
    Spatial Profiler Title Should Be    Y Profile: Region #1
    Element Text Should Be    data:testid:spatial-profiler-0-floating-settings-0-header-title    Y Spatial Profile Settings: Region #1
    Spatial Info Should Be    Data: (WCS: 29:59:58, Image: 3 px, -6.30199e-2)
    Spatial Export Should Be    image_IQU.fits Y profile    ${COLUMN_5}

    # the profile of a line has no WCS axis
    ${wcs_axis}=    Spatial Settings Field    Show WCS axis
    Element Should Be Enabled    ${wcs_axis}//input
    Close Spatial Profiler Settings
    Create Line Region    0    5    10    5
    Open Spatial Profiler Settings    Styling
    Element Should Be Disabled    ${wcs_axis}//input
    [Teardown]    Run Keywords    Remove Files    ${OUTPUT DIR}/spatial_*_${KEY}.png    AND    Kill carta_backend And Close Browser


Several Images
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Append Image    M17_SWex-channel0-addOneGaussian.fits
    Options In Spatial Profiler Should Be    image    Active    0: M17_SWex.fits    1: M17_SWex-channel0-addOneGaussian.fits
    Selection In Spatial Profiler Should Be    image    Active
    # one widget has a fixed image, and the other one follows the active image
    Select In Spatial Profiler    image    0: M17_SWex.fits
    Click Element    data:testid:image-list-1-matching-xy

    # the cursor on one of the matched images also updates the profile of the other one
    FOR    ${canvas}    IN    ${VIEWER_00_CANVAS}    ${VIEWER_10_CANVAS}
        Click Element    ${canvas}
        Wait Until Keyword Succeeds    10s    0.2s    Matched Profiles Should Be At Same Pixel
    END
    ${pixel}=    Matched Profiles Should Be At Same Pixel

    # without matching, the fixed image keeps its cursor
    Click Element    data:testid:image-list-1-matching-xy
    ${info}=    Get Spatial Info    widget=0
    Perform Mouse Actions    ${VIEWER_10_CANVAS}    .move_to_element_with_offset($element, 30, 10)
    Wait Until Keyword Succeeds    10s    0.2s    Spatial Info Should Not Contain    Image: ${pixel} px    widget=1
    Spatial Info Should Be    ${info}

    # the widget shows the active image after the fixed one is closed
    Click Element    ${IMAGE_LIST_FIRST_IMAGE_NAME}
    Close Image
    Wait Until Page Does Not Contain Element    ${IMAGE_LIST_SECOND_IMAGE_NAME}
    Options In Spatial Profiler Should Be    image    Active    0: M17_SWex-channel0-addOneGaussian.fits
    Mouse Over    ${VIEWER_DIV}
    Spatial Export Name Should Be    M17_SWex-channel0-addOneGaussian.fits X profile
    [Teardown]    Kill carta_backend And Close Browser


Channel Change And Image Without WCS
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Create Point Region    5    3
    Mouse Over    ${VIEWER_DIV}
    Spatial Export Should Be    image_IQU.fits X profile    ${ROW_3}
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Spatial Info Should Be    Data: (WCS: 0:00:00.0, Image: 5 px, -1.45463e-1)
    Spatial Export Should Be    image_IQU.fits X profile    ${ROW_3_CHANNEL_1}
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    Spatial Info Should Be    Data: (WCS: 0:00:00.0, Image: 5 px, -6.30199e-2)
    Spatial Export Should Be    image_IQU.fits X profile    ${ROW_3}

    # the header has no coordinates and no unit
    Load Image    minimal_header.fits
    Create Point Region    3    5
    Spatial Info Should Be    Data: (Image: 3 px, -1.02866)
    ${expected}=    Create List    -1.5123035325e-01    6.7894569800e-01    -2.0346064497e+00    -1.0286588582e+00    8.7867345049e-01
    ...    -4.5589868104e-01    2.4321172490e-01    -3.6148322608e-01    8.8274519287e-01    8.9535683195e-01
    Spatial Export Should Be    minimal_header.fits X profile    ${expected}    y_label=Value
    # without any image, the widget is empty
    Close Image
    Spatial Info Should Be    ${EMPTY}
    Spatial Profiler Title Should Be    X Profile: Cursor
    [Teardown]    Kill carta_backend And Close Browser


Two Widgets Restored From Workspace
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Load Initial Image    image_IQU.fits
    Create Point Region    5    3
    Create Line Region    0    5    10    5
    # the first widget has the point with another polarization, smoothing and a range
    Select In Spatial Profiler    region    Region 1
    Select In Spatial Profiler    polarization    Stokes Q
    Open Spatial Profiler Settings    Smoothing
    Select From List By Label    data:testid:smoothing-settings-method-dropdown    Hanning
    Click Element    ${SPATIAL_SETTINGS}//*[@role="tab" and normalize-space()="Styling"]
    Enter Spatial Plot Range    X min    2
    Enter Spatial Plot Range    X max    8
    Close Spatial Profiler Settings
    # the second widget has the line with another computation width
    Select In Spatial Profiler    region    Region 2    widget=1
    Open Spatial Profiler Settings    Computation    widget=1
    Enter Computation Width    1
    Close Spatial Profiler Settings    widget=1
    Two Widgets Should Have Their Own Settings

    # save the workspace with a unique name
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Save Workspace']
    Input Text    //input[@placeholder="Enter workspace name"]    tmp_${KEY}
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Save']
    Dismiss Toast    Workspace saved
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Load Initial Image    image_IQU.fits
    Selection In Spatial Profiler Should Be    region    Active
    Load Workspace    ${KEY}
    Two Widgets Should Have Their Own Settings
    [Teardown]    Run Keywords    Kill carta_backend And Close Browser    AND    Remove Saved Workspace    ${KEY}


Smoothed Value Of Point Region In Y Profile
    [Documentation]    The smoothed value should be the one at the Y coordinate of the region, not at its X coordinate.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Create Point Region    5    3
    Mouse Over    ${VIEWER_DIV}
    Open Spatial Profiler Settings    Smoothing    widget=1
    Select From List By Label    data:testid:smoothing-settings-method-dropdown    Boxcar
    # the mean of the pixels 3 and 4 of the column
    Spatial Info Should Be    Data: (Image: 3 px, 1.63755e-2)    widget=1
    [Teardown]    Kill carta_backend And Close Browser


Mean And RMS Of Zoomed Y Profile
    [Documentation]    Only the pixels in the plot should count. The image has 640 x 800 pixels, and the plot is zoomed to pixels above 640.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Create Point Region    267    660
    Open Spatial Profiler Settings    Styling    widget=1
    Toggle Spatial Setting    Show mean/RMS    widget=1
    Enter Spatial Plot Range    X max    690    widget=1
    Enter Spatial Plot Range    X min    650    widget=1
    Wait Until Keyword Succeeds    10s    0.2s    Spatial Info Should Contain    , Mean/RMS: 1.29e-3 / 4.04e-3    widget=1
    [Teardown]    Kill carta_backend And Close Browser


Unit Of Selected Polarization Of Line Region
    [Documentation]    The unit should be the same as for a point region, not the unit of the image.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Create Line Region    0    5    10    5
    FOR    ${polarization}    ${unit}    IN    Stokes Q    Jy/pixel    PFlinear    %    Pangle    degree
        Select In Spatial Profiler    polarization    ${polarization}
        Wait Until Keyword Succeeds    5s    0.5s    Spatial Export Comment Should Be    image_IQU.fits profile    yLabel: Value (${unit})
    END
    [Teardown]    Kill carta_backend And Close Browser


Export Profile Of Fixed Image
    [Documentation]    The file should name the image of the profile, not the active image.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Create Point Region    5    3
    Append Image    minimal_header.fits
    Select In Spatial Profiler    image    0: image_IQU.fits
    Select In Spatial Profiler    region    Region 1
    Wait Until Keyword Succeeds    10s    0.2s    Spatial Info Should Contain    Image: 5 px, -6.30199e-2)
    Spatial Export Name Should Be    image_IQU.fits X profile
    [Teardown]    Kill carta_backend And Close Browser


Values Of Point Region In Different Polarizations
    [Documentation]    Each widget should show the value in its own profile. CARTA shows the same value in both widgets instead.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Create Point Region    5    3
    Select In Spatial Profiler    polarization    Stokes Q    widget=0
    Select In Spatial Profiler    polarization    Stokes U    widget=1
    Spatial Info Should Be    Data: (WCS: 0:00:00.0, Image: 5 px, -8.14103e-2)    widget=0
    Spatial Info Should Be    Data: (WCS: 29:59:58, Image: 3 px, 3.71796e-2)    widget=1
    [Teardown]    Kill carta_backend And Close Browser


Averaging Across Line Region
    [Documentation]    The default width of 3 should average the pixels across the line. CARTA averages the pixels along the line instead.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Create Line Region    0    5    10    5
    # the means of the rows 4 to 6, and of the columns 4 to 6
    Line Export Should Be    ${ROW_5_WIDTH_3}
    Open Region Dialog From Region List    2
    Set Line Coordinates    5    0    5    10
    Line Export Should Be    ${COLUMN_5_WIDTH_3}
    [Teardown]    Kill carta_backend And Close Browser


Intensity And Spectral Index Across Filaments
    [Documentation]    A line region crosses the filaments of the Galactic center in a mosaic of MeerKAT. The image of the spectral index has blank pixels, no beam and no
    ...                unit, and its grid is shifted by 0.2 pixels. Its profile and its statistics must be at the same places on the sky.
    [Setup]    Setup Generated Image Test
    ${intensity}=    Set Variable    MeerKAT_Galactic_Centre_I_cutout.fits
    ${index}=    Set Variable    MeerKAT_Galactic_Centre_alpha_cutout.fits
    Load Image From Folder    ${MEERKAT_FOLDER}    _I_    ${intensity}
    Load Image From Folder    ${MEERKAT_FOLDER}    alpha    ${index}    Append Image    Append
    Click Matching Button    1    XY
    Matching Should Be    XY=reference,matched
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Select First Image
    Create Line Region    100    60    100    240
    Set Computation Width    1
    Create Rectangle Region    100    200    41    61
    Click Element    id:StatisticsWidgetButton
    Select In Statistics Widget    region    Region 2
    FOR    ${number}    ${name}    ${unit}    IN    0    ${intensity}    Jy/beam    1    ${index}    ${EMPTY}
        ${file}=    Set Variable    ${MEERKAT_FOLDER}/${name}
        # the selection of a region also selects the image
        Select From List By Value    css:[data-testid="spatial-profiler-0-content"] [data-testid="image-dropdown"]    ${number}
        Select In Spatial Profiler    region    Region 1
        ${expected}=    Get Values At Positions    ${{[(100, y) for y in range(60, 241)]}}    a    a=${file}
        Wait Until Keyword Succeeds    8s    0.5s    Line Profile Of Mosaic Should Be    ${name}    ${expected}
        Select From List By Value    css:[data-testid="stats-0-content"] [data-testid="image-dropdown"]    ${number}
        Select In Statistics Widget    region    Region 2
        @{expected}=    Get Statistics Of Pixels    a[170:231, 80:121]    ${unit}    a=${file}
        IF    $unit    Statistics Should Be    @{expected}    tolerance=1e-6    ELSE    Statistics Should Have Numbers    @{expected}
    END
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Select Region And Thicken Profile
    [Documentation]    Load a wide image with regions, and select one of them. Then draw its profile with a thicker line, so
    ...                that its color can be checked. This does not change the width that is used to compute the profile.
    [Arguments]    ${row}
    Load Initial Image    Gaussian_array_wide.fits
    Load Region File    region_002.crtf
    Click Element    //*[contains(text(), "Region List")]
    Click Element    data:testid:region-list-table-row-${row}
    Click Element    ${SPATIAL_PROFILER_SETTINGS_DIALOG_BUTTON}
    Repeat Keyword    6    Click Element    data:testid:profiler-settings-line-width-input-increment-button
    Click Element    ${SPATIAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}

Profile Should Be Drawn At
    [Documentation]    Check that the pixels in the screenshot have the color of the profile. A pixel is given as "x,y".
    [Arguments]    ${image}    ${first_pixel}    @{other_pixels}
    PNG Pixel XY Should Match RGBA    ${image}    ${first_pixel},33,93,176,255
    FOR    ${pixel}    IN    @{other_pixels}
        PNG Two Pixels Should Have Matched RGBA    ${image}    ${first_pixel},${pixel}
    END

Select In Spatial Profiler
    [Documentation]    Select an option of the "image", "region" or "polarization" dropdown.
    [Arguments]    ${category}    ${option}    ${widget}=0
    Select From List By Label    css:[data-testid="spatial-profiler-${widget}-content"] [data-testid="${category}-dropdown"]    ${option}

Selection In Spatial Profiler Should Be
    [Arguments]    ${category}    ${expected}    ${widget}=0
    Wait Until Keyword Succeeds    10s    0.2s    List Selection Should Be    css:[data-testid="spatial-profiler-${widget}-content"] [data-testid="${category}-dropdown"]    ${expected}

Options In Spatial Profiler Should Be
    [Arguments]    ${category}    @{expected}    ${widget}=0
    Wait Until Keyword Succeeds    10s    0.2s    Options In Spatial Profiler Should Match    ${category}    ${expected}    ${widget}

Options In Spatial Profiler Should Match
    [Arguments]    ${category}    ${expected}    ${widget}
    ${options}=    Get List Items    css:[data-testid="spatial-profiler-${widget}-content"] [data-testid="${category}-dropdown"]
    Lists Should Be Equal    ${options}    ${expected}

Spatial Profiler Title Should Be
    [Arguments]    ${expected}    ${widget}=0
    Wait Until Keyword Succeeds    10s    0.2s    Element Text Should Be    data:testid:spatial-profiler-${widget}-header-title    ${expected}

Get Spatial Info
    [Documentation]    Return the text below the plot.
    [Arguments]    ${widget}=0
    ${info}=    Get Text    css:[data-testid="spatial-profiler-${widget}-content"] .profiler-info
    RETURN    ${info}

Spatial Info Should Be
    [Documentation]    Wait until the text below the plot is the given one.
    [Arguments]    ${expected}    ${widget}=0
    Wait Until Keyword Succeeds    10s    0.2s    Element Text Should Be    css:[data-testid="spatial-profiler-${widget}-content"] .profiler-info    ${expected}

Spatial Info Should Contain
    [Arguments]    ${expected}    ${widget}=0
    ${info}=    Get Spatial Info    ${widget}
    Should Contain    ${info}    ${expected}

Spatial Info Should Not Contain
    [Arguments]    ${unexpected}    ${widget}=0
    ${info}=    Get Spatial Info    ${widget}
    Should Not Contain    ${info}    ${unexpected}

Spatial Info Should Match Image Cursor
    [Documentation]    Both widgets should show the pixel and the value of the cursor on the image.
    ${cursor}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
    ${x}    ${y}    ${value}=    Evaluate    re.search(r'Image: \\((\\d+), (\\d+)\\);\\s+Value:\\s+(\\S+) ', $cursor).groups()    modules=re
    Spatial Info Should Contain    Image: ${x} px, ${value})    widget=0
    Spatial Info Should Contain    Image: ${y} px, ${value})    widget=1

Matched Profiles Should Be At Same Pixel
    [Documentation]    Check that the X profile and the Y profile of two matched images are at the cursor. Return the Y
    ...                coordinate.
    ${cursor}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
    ${x}    ${y}=    Evaluate    re.search(r'Image: \\((\\d+), (\\d+)\\)', $cursor).groups()    modules=re
    Spatial Info Should Contain    Image: ${x} px    widget=0
    Spatial Info Should Contain    Image: ${y} px    widget=1
    RETURN    ${y}

Exported Comment Should Be
    [Arguments]    ${profiles}    ${title}    ${comment}
    Dictionary Should Contain Key    ${profiles}    ${title}
    ${is_found}=    Evaluate    '# ' + $comment in [line.strip() for line in $profiles[$title]]
    Should Be True    ${is_found}    msg=${title}: there is no comment "${comment}" in ${{$profiles[$title][:8]}}

Exported Profile Should Be
    [Documentation]    Check all values and their positions, which are one pixel apart unless they are given as a list. The default tolerance is the precision of the 32-bit pixel values.
    [Arguments]    ${profiles}    ${title}    ${expected}    ${first_x}=0    ${x}=${None}    ${x_label}=${None}    ${y_label}=${None}    ${comment}=${None}    ${rel_tol}=2e-7
    ${data}=    Get Exported Data    ${profiles}    ${title}
    Length Should Be    ${data}    ${{len($expected)}}
    ${x}=    Evaluate    $x or [float($first_x) + i for i in range(len($expected))]
    ${errors}=    Evaluate
    ...    [(i, point) for i, (point, x, y) in enumerate(zip($data, $x, $expected)) if abs(point[0] - x) > 1e-5 or not math.isclose(point[1], float(y), rel_tol=float($rel_tol), abs_tol=1e-12)]
    ...    modules=math
    Should Be Empty    ${errors}    msg=${title}: wrong points ${errors} instead of ${expected}
    IF    $x_label    Exported Comment Should Be    ${profiles}    ${title}    xLabel: ${x_label}
    IF    $y_label    Exported Comment Should Be    ${profiles}    ${title}    yLabel: ${y_label}
    IF    $comment    Exported Comment Should Be    ${profiles}    ${title}    ${comment}

Spatial Export Should Be
    [Documentation]    Wait until the exported data of the plot is the given one. See "Exported Profile Should Be" for the options.
    [Arguments]    ${title}    ${expected}    ${widget}=0    &{options}
    Wait Until Keyword Succeeds    10s    0.5s    Spatial Export Should Match    ${title}    ${expected}    ${widget}    &{options}

Spatial Export Should Match
    [Arguments]    ${title}    ${expected}    ${widget}    &{options}
    ${profiles}=    Export Spatial Profiles    ${widget}
    Exported Profile Should Be    ${profiles}    ${title}    ${expected}    &{options}

Spatial Export Comment Should Be
    [Arguments]    ${title}    ${comment}
    ${profiles}=    Export Spatial Profiles
    Exported Comment Should Be    ${profiles}    ${title}    ${comment}

Spatial Export Name Should Be
    [Arguments]    ${expected}
    ${profiles}=    Export Spatial Profiles
    Should Be Equal    ${{list($profiles)}}    ${{[$expected]}}

Line Export Should Be
    [Documentation]    Check the profile of a line region in image_IQU.fits, in which a pixel has 1 arcsec. Pass the values from
    ...                the start to the end of the line. The offset is zero at the center, and it is negative towards the end.
    [Arguments]    ${expected}    &{options}
    ${first_x}=    Evaluate    -(len($expected) - 1) / 2
    # the mean of several pixels has rounding errors
    Spatial Export Should Be    image_IQU.fits profile    ${{$expected[::-1]}}    first_x=${first_x}    x_label=Offset (arcsec)    rel_tol=1e-5    &{options}

Get Line Profile
    [Documentation]    Return the values in the profile of a line region or a polyline region in image_IQU.fits.
    [Arguments]    ${x_label}=Offset (arcsec)    ${first_x}=-5
    # wait for the profile of the latest region and width
    Sleep    1
    ${profiles}=    Export Spatial Profiles
    Exported Comment Should Be    ${profiles}    image_IQU.fits profile    xLabel: ${x_label}
    ${data}=    Get Exported Data    ${profiles}    image_IQU.fits profile
    Should Be Equal As Numbers    ${data}[0][0]    ${first_x}    precision=4
    Should Be True    len($data) >= 5
    RETURN    ${{[y for x, y in $data]}}

Smoothed Profile Should Be
    [Documentation]    Check the pixels of the smoothed profile that are not at the border, and the parameters in the file.
    [Arguments]    ${expected}    @{comments}
    ${profiles}=    Export Spatial Profiles    n_files=2
    ${title}=    Set Variable    image_IQU.fits X profile-smoothed
    ${data}=    Get Exported Data    ${profiles}    ${title}
    Length Should Be    ${data}    11
    ${border}=    Evaluate    (11 - len($expected)) // 2
    ${errors}=    Evaluate    [(point, y) for point, y in zip($data[$border:], $expected) if not math.isclose(point[1], float(y), rel_tol=1e-5)]    modules=math
    Should Be Empty    ${errors}    msg=wrong points: ${errors}
    FOR    ${comment}    IN    @{comments}
        Exported Comment Should Be    ${profiles}    ${title}    ${comment}
    END

Spatial Profile Should Have Blanks
    [Documentation]    Compare all pixels with the expected values. A blank pixel is NaN, or it is not in the file.
    [Arguments]    ${widget}    ${title}    ${expected}
    Wait Until Keyword Succeeds    10s    0.5s    Exported Values Should Be    ${widget}    ${title}    ${expected}

Exported Values Should Be
    [Arguments]    ${widget}    ${title}    ${expected}
    ${profiles}=    Export Spatial Profiles    ${widget}
    ${data}=    Get Exported Data    ${profiles}    ${title}
    ${actual}=    Evaluate    {round(x): y for x, y in $data if y == y}
    ${valid}=    Evaluate    {x: y for x, y in enumerate($expected) if y == y}
    Should Be Equal    ${{sorted($actual)}}    ${{sorted($valid)}}    msg=other pixels are blank
    ${errors}=    Evaluate    [(x, $actual[x], y) for x, y in $valid.items() if abs($actual[x] - y) > 1e-5]
    Should Be Empty    ${errors}    msg=wrong pixels: ${errors}

Mean And RMS Should Be
    [Documentation]    CARTA shows them with 3 digits.
    [Arguments]    ${mean}    ${rms}    ${widget}
    ${info}=    Get Spatial Info    ${widget}
    ${actual}=    Evaluate    [float(value) for value in re.search(r'Mean/RMS: (\\S+) / ([^\\s)]+)', $info).groups()]    modules=re
    ${is_close}=    Evaluate    all(abs(value - expected) < 0.006 * abs(expected) for value, expected in zip($actual, [${mean}, ${rms}]))
    Should Be True    ${is_close}    msg=The mean and the RMS are ${actual} instead of ${mean} and ${rms}

Export Spatial Plot Image
    [Documentation]    Export the plot as a PNG image, and move it to the output folder for "Spatial Plots Should Be ...".
    [Arguments]    ${label}
    Empty Directory    ${DOWNLOAD_FOLDER}
    Mouse Over    css:[data-testid="spatial-profiler-0-content"] .annotation-stage
    Click Element    css:[data-testid="spatial-profiler-0-content"] .profiler-toolbar [data-icon="floppy-disk"]
    Mouse Over    ${X_SPATIAL_PROFILER_TAB}
    ${files}=    Wait Until Keyword Succeeds    10s    0.2s    Number Of Downloads Should Be    1    *.png
    Should Match    ${files}[0]    image_IQU.fits-*profile-20*.png
    Move File    ${DOWNLOAD_FOLDER}/${files}[0]    ${OUTPUT DIR}/spatial_${label}_${KEY}.png

Capture Spatial Plot
    [Arguments]    ${label}
    # no cursor on the plot
    Mouse Over    ${X_SPATIAL_PROFILER_TAB}
    Sleep    0.5
    Capture Element Screenshot    ${SPATIAL_PROFILER_PLOT}    spatial_${label}_${KEY}.png

Spatial Plots Should Be Different
    [Arguments]    ${label_1}    ${label_2}    ${match_rate}=${DIFFERENT_MATCH_RATE}
    PNG Images Should Be Different    ${OUTPUT DIR}/spatial_${label_1}_${KEY}.png    ${OUTPUT DIR}/spatial_${label_2}_${KEY}.png    ${match_rate}

Spatial Plots Should Be Identical
    [Arguments]    ${label_1}    ${label_2}    ${match_rate}=${IDENTICAL_MATCH_RATE}
    PNG Images Should Be Identical    ${OUTPUT DIR}/spatial_${label_1}_${KEY}.png    ${OUTPUT DIR}/spatial_${label_2}_${KEY}.png    ${match_rate}

Open Spatial Profiler Settings
    [Arguments]    ${tab}    ${widget}=0
    Click Element    data:testid:spatial-profiler-${widget}-header-settings-button
    Click Element    //*[@data-testid="spatial-profiler-${widget}-floating-settings-0-content"]//*[@role="tab" and normalize-space()="${tab}"]

Close Spatial Profiler Settings
    [Arguments]    ${widget}=0
    Click Element    data:testid:spatial-profiler-${widget}-floating-settings-0-header-close-button

Spatial Settings Field
    [Documentation]    Return the locator of the form group with the given label in the settings dialog.
    [Arguments]    ${label}    ${widget}=0
    RETURN    //*[@data-testid="spatial-profiler-${widget}-floating-settings-0-content"]//*[contains(@class, "form-group") and label[starts-with(normalize-space(), "${label}")]]

Toggle Spatial Setting
    [Arguments]    ${label}    ${widget}=0
    ${field}=    Spatial Settings Field    ${label}    ${widget}
    Click Element    ${field}//span[contains(@class, "control-indicator")]

Enter Computation Width
    [Arguments]    ${width}
    ${input}=    Set Variable    data:testid:spatial-profiler-line-width-input
    Clear Input Field    ${input}
    Press Keys    None    ${width}    TAB
    Textfield Value Should Be    ${input}    ${width}

Set Computation Width
    [Arguments]    ${width}
    Open Spatial Profiler Settings    Computation
    Enter Computation Width    ${width}
    Close Spatial Profiler Settings
    Move Mouse Off The Plots

Get Spatial Plot Ranges
    [Documentation]    Return X min, X max, Y min and Y max in the settings dialog.
    [Arguments]    ${widget}=0
    ${ranges}=    Create List
    FOR    ${label}    IN    X min    X max    Y min    Y max
        ${field}=    Spatial Settings Field    ${label}    ${widget}
        ${value}=    Get Value    ${field}//input
        Append To List    ${ranges}    ${{float($value)}}
    END
    RETURN    ${ranges}

Spatial Plot Range Should Be
    [Arguments]    ${label}    ${expected}    ${tolerance}=1e-9    ${widget}=0
    Wait Until Keyword Succeeds    5s    0.2s    Spatial Plot Range Should Match    ${label}    ${expected}    ${tolerance}    ${widget}

Spatial Plot Range Should Match
    [Arguments]    ${label}    ${expected}    ${tolerance}    ${widget}
    ${field}=    Spatial Settings Field    ${label}    ${widget}
    ${value}=    Get Value    ${field}//input
    Should Be True    abs(${value} - ${expected}) <= ${tolerance}    msg=${label} is ${value} instead of ${expected}

Spatial Plot Should Be Zoomed
    [Documentation]    Check that the plot shows less than half of the pixels, around the center of the image.
    [Arguments]    ${size}    ${widget}
    ${ranges}=    Get Spatial Plot Ranges    ${widget}
    Should Be True    0 < ${ranges}[0] < ${size} / 2 < ${ranges}[1] < ${size}
    Should Be True    ${ranges}[1] - ${ranges}[0] < 0.6 * ${size}

Enter Spatial Plot Range
    [Arguments]    ${label}    ${value}    ${widget}=0
    ${field}=    Spatial Settings Field    ${label}    ${widget}
    # clearing the field without key presses would put the current value back before the new one is typed
    Clear Input Field    ${field}//input
    Press Keys    None    ${value}    RETURN

Reset Range Button Should Be Disabled
    [Arguments]    ${disabled}    ${widget}=0
    ${button}=    Set Variable    //*[@data-testid="spatial-profiler-${widget}-floating-settings-0-content"]//button[contains(@class, "reset-range-button")]
    IF    ${disabled}
        Wait Until Keyword Succeeds    5s    0.2s    Element Should Be Disabled    ${button}
    ELSE
        Wait Until Element Is Enabled    ${button}
    END

Reset Spatial Plot Range By Double Click
    [Arguments]    ${full}
    Double Click Element    ${SPATIAL_STAGE}
    Mouse Over    ${X_SPATIAL_PROFILER_TAB}
    FOR    ${label}    ${value}    IN ZIP    ${{['X min', 'X max', 'Y min', 'Y max']}}    ${full}
        Spatial Plot Range Should Be    ${label}    ${value}
    END

Move Cursor On Spatial Plot
    [Documentation]    Move the mouse on the X profile. The offset is from the center of the plot in screen pixels.
    [Arguments]    ${x_offset}    ${y_offset}
    Perform Mouse Actions    ${SPATIAL_STAGE}    .move_to_element_with_offset($element, ${x_offset}, ${y_offset})
    # the widget updates the cursor at most every 33 ms
    Sleep    0.2

Get Cursor Pixel On Spatial Plot
    [Documentation]    Move the mouse on the X profile, and return the nearest pixel of the image.
    [Arguments]    ${x_offset}
    Move Cursor On Spatial Plot    ${x_offset}    0
    ${info}=    Get Spatial Info
    ${pixel}=    Evaluate    int(re.search(r'Cursor: .*Image: (\\d+) px', $info).group(1))    modules=re
    RETURN    ${pixel}

Drag On Spatial Plot
    [Documentation]    Drag the mouse on the X profile. The offsets are from the center of the plot area.
    [Arguments]    ${x_start}    ${y_start}    ${x_end}    ${y_end}    ${shift}=${False}
    ${dx}=    Evaluate    (int($x_end) - int($x_start)) // 2
    ${dy}=    Evaluate    (int($y_end) - int($y_start)) // 2
    ${press}=    Set Variable If    ${shift}    .key_down('\\ue008')    ${EMPTY}
    ${release}=    Set Variable If    ${shift}    .key_up('\\ue008')    ${EMPTY}
    Perform Mouse Actions    ${SPATIAL_STAGE}
    ...    .move_to_element_with_offset($element, ${x_start}, ${y_start}).pause(0.2)${press}.click_and_hold().move_by_offset(${dx}, ${dy}).move_by_offset(${dx}, ${dy}).pause(0.2).release()${release}
    Mouse Over    ${X_SPATIAL_PROFILER_TAB}

Scroll On Spatial Plot
    [Arguments]    ${delta}
    ${element}=    Get WebElement    ${SPATIAL_STAGE}
    ${driver}=    Evaluate    $element.parent
    ${origin}=    Evaluate    selenium.webdriver.common.actions.wheel_input.ScrollOrigin.from_element($element)    modules=selenium.webdriver.common.actions.wheel_input
    Evaluate    selenium.webdriver.ActionChains($driver).move_to_element($element).scroll_from_origin($origin, 0, ${delta}).perform()    modules=selenium.webdriver

Two Widgets Should Have Their Own Settings
    Selection In Spatial Profiler Should Be    region    Region 1    widget=0
    Selection In Spatial Profiler Should Be    polarization    Stokes Q    widget=0
    Selection In Spatial Profiler Should Be    region    Region 2    widget=1
    Selection In Spatial Profiler Should Be    polarization    Current    widget=1
    Spatial Profiler Title Should Be    X Profile: Region #1    widget=0
    Spatial Profiler Title Should Be    Profile: Region #2    widget=1
    Open Spatial Profiler Settings    Smoothing
    List Selection Should Be    data:testid:smoothing-settings-method-dropdown    Hanning
    Click Element    ${SPATIAL_SETTINGS}//*[@role="tab" and normalize-space()="Styling"]
    Spatial Plot Range Should Be    X min    2
    Spatial Plot Range Should Be    X max    8
    Close Spatial Profiler Settings
    Open Spatial Profiler Settings    Computation    widget=1
    Textfield Value Should Be    data:testid:spatial-profiler-line-width-input    1
    Close Spatial Profiler Settings    widget=1
    Line Export Should Be    ${ROW_5}    widget=1

Line Profile Of Mosaic Should Be
    [Documentation]    Check the values from the start to the end of a line with a length of 180 pixels of 1.1 arcsec. A blank pixel is not a number, or it is
    ...                not in the file. The offset is zero at the center, and negative towards the end.
    [Arguments]    ${name}    ${expected}
    ${profiles}=    Export Spatial Profiles
    ${data}=    Get Exported Data    ${profiles}    ${name} profile
    # CARTA selects the unit
    ${pixel}=    Evaluate    1.1 / 60 if any('arcmin' in line for line in $profiles[$name + ' profile']) else 1.1
    ${actual}=    Evaluate    {90 - round(offset / $pixel): value for offset, value in $data if value == value}
    ${valid}=    Evaluate    {position: value for position, value in enumerate($expected) if value == value}
    Should Be Equal    ${{sorted($actual)}}    ${{sorted($valid)}}    msg=other pixels are blank
    Numbers Should Be Close    ${{[$actual[position] for position in $valid]}}    ${{list($valid.values())}}    1e-5
