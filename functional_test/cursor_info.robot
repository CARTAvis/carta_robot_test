*** Settings ***
Documentation     Check the features in the cursor info widget
Resource          ../resource.robot

Library    ../utilities/FitsLibrary.py
Library    ../utilities/ConversionLibrary.py
Library    ../utilities/PixelLibrary.py

*** Variables ***
${MAGIC_INDEX}    17
# the columns of the widget
@{COLUMNS}    image    value    system    world    xy    z    channel    polarization
# the coordinates are 150, 40 at the pixel 60, 50, and a pixel is 0.5 arcsec wide
&{SKY_HEADER}    CTYPE1='RA---SIN'    CRVAL1=150.0    CRPIX1=61.0    CDELT1=-0.000138888888889    CUNIT1='deg'
...    CTYPE2='DEC--SIN'    CRVAL2=40.0    CRPIX2=51.0    CDELT2=0.000138888888889    CUNIT2='deg'    RADESYS='ICRS'    BUNIT='Jy/beam'
# the same place with pixels that are half as large
&{FINE_HEADER}    CTYPE1='RA---SIN'    CRVAL1=150.0    CRPIX1=121.0    CDELT1=-0.0000694444444445    CUNIT1='deg'
...    CTYPE2='DEC--SIN'    CRVAL2=40.0    CRPIX2=101.0    CDELT2=0.0000694444444445    CUNIT2='deg'    RADESYS='ICRS'    BUNIT='Jy/beam'
# the frequency is along the x axis: 100 GHz at the pixel 0 with steps of 0.1 GHz
&{SWAPPED_HEADER}    CTYPE1='FREQ'    CRVAL1=1E11    CRPIX1=1.0    CDELT1=1E8    CUNIT1='Hz'    RESTFRQ=1.02E11    SPECSYS='LSRK'
...    CTYPE2='DEC--SIN'    CRVAL2=40.0    CRPIX2=26.0    CDELT2=0.0001    CUNIT2='deg'
...    CTYPE3='RA---SIN'    CRVAL3=150.0    CRPIX3=2.0    CDELT3=-0.0001    CUNIT3='deg'    RADESYS='ICRS'    BUNIT='Jy/beam'
# the index of the channel in the expression of a cube
${CHANNEL}    np.arange(4).reshape(-1, 1, 1)
${SETTING}    //*[contains(@class, "image-view-settings")]//*[@role="tabpanel" and not(@aria-hidden="true")]//*[contains(@class, "bp6-form-group")][label[starts-with(normalize-space(), "LABEL")]]


*** Test Cases ***
Cursor Info For Matched And Unmatched Images
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image   HD163296_13CO_2-1_subimage.fits
    Append Image    HD163296_C18O_2-1_subimage.fits
    Append Image    HD163296_CO_2_1_subimage.fits
    # enable the cursor info widget and dock to the panel with render config widget
    Drag And Drop    CursorInfoWidgetButton    data:testid:render-config-0-header-title
    # click the bottom-left panel with an offset to make HD163296_CO_2_1_subimage.fits active
    Click Element At Coordinates    css:#image-panel-0-1 .region-stage    0    10
    Set Selenium Speed    0
    Element Should Contain    data:testid:simple-table-0-0    HD163296_13CO_2-1_subimage.fits
    Element Should Contain    data:testid:simple-table-0-1    -
    Element Should Contain    data:testid:simple-table-0-2    -
    Element Should Contain    data:testid:simple-table-0-3    -
    Element Should Contain    data:testid:simple-table-0-4    -
    Element Should Contain    data:testid:simple-table-0-5    LSRK 220.4009 GHz\n-2.9720 km/s
    Element Text Should Be    data:testid:simple-table-0-6    0
    Element Should Contain    data:testid:simple-table-0-7    Stokes I
    Element Should Contain    data:testid:simple-table-1-0    HD163296_C18O_2-1_subimage.fits
    Element Should Contain    data:testid:simple-table-1-1    -
    Element Should Contain    data:testid:simple-table-1-2    -
    Element Should Contain    data:testid:simple-table-1-3    -
    Element Should Contain    data:testid:simple-table-1-4    -
    Element Should Contain    data:testid:simple-table-1-5    LSRK 219.5708 GHz\n-14.3044 km/s
    Element Text Should Be    data:testid:simple-table-1-6    0
    Element Should Contain    data:testid:simple-table-1-7    Stokes I
    Element Should Contain    data:testid:simple-table-2-0    HD163296_CO_2_1_subimage.fits
    Element Should Contain    data:testid:simple-table-2-1    -4.95158e-3\nJy/beam
    Element Should Contain    data:testid:simple-table-2-2    FK5
    Element Should Contain    data:testid:simple-table-2-3    17:56:21.218\n-21:57:22.06
    Element Should Contain    data:testid:simple-table-2-4    161.500\n124.980
    Element Should Contain    data:testid:simple-table-2-5    LSRK 230.5121 GHz\n33.7063 km/s
    Element Text Should Be    data:testid:simple-table-2-6    0
    Element Should Contain    data:testid:simple-table-2-7    Stokes I
    Set Selenium Speed    ${DELAY}
    # click the top-right panel to make HD163296_C18O_2-1_subimage.fits
    Click Element    image-panel-1-0
    # click the matching button and trigger spatial+spectral matching
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Click Element    //*[contains(text(), "Spectral (VRAD) and spatial")]
    # mouse over the top-left panel, ie HD163296_13CO_2-1_subimage.fits
    Mouse Over    image-panel-0-0
    Set Selenium Speed    0
    Element Should Contain    data:testid:simple-table-0-0    HD163296_13CO_2-1_subimage.fits
    Element Should Contain    data:testid:simple-table-0-1    -5.81883e-3\nJy/beam
    Element Should Contain    data:testid:simple-table-0-2    FK5
    Element Should Contain    data:testid:simple-table-0-3    17:56:21.385\n-21:57:23.05
    Element Should Contain    data:testid:simple-table-0-4    114.044\n88.243
    Element Should Contain    data:testid:simple-table-0-5    LSRK 220.4009 GHz\n-2.9720 km/s
    Element Text Should Be    data:testid:simple-table-0-6    0
    Element Should Contain    data:testid:simple-table-0-7    Stokes I
    Element Should Contain    data:testid:simple-table-1-0    HD163296_C18O_2-1_subimage.fits
    Element Should Contain    data:testid:simple-table-1-1    -2.48593e-3\nJy/beam
    Element Should Contain    data:testid:simple-table-1-2    FK5
    Element Should Contain    data:testid:simple-table-1-3    17:56:21.385\n-21:57:23.05
    Element Should Contain    data:testid:simple-table-1-4    71.044\n86.243
    Element Should Contain    data:testid:simple-table-1-5    LSRK 219.5625 GHz\n-2.9710 km/s
    Element Text Should Be    data:testid:simple-table-1-6    34
    Element Should Contain    data:testid:simple-table-1-7    Stokes I
    Element Should Contain    data:testid:simple-table-2-0    HD163296_CO_2_1_subimage.fits
    Element Should Contain    data:testid:simple-table-2-1    -
    Element Should Contain    data:testid:simple-table-2-2    -
    Element Should Contain    data:testid:simple-table-2-3    -
    Element Should Contain    data:testid:simple-table-2-4    -
    Element Should Contain    data:testid:simple-table-2-5    LSRK 230.5121 GHz\n33.7063 km/s
    Element Text Should Be    data:testid:simple-table-2-6    0
    Element Should Contain    data:testid:simple-table-2-7    Stokes I
    # test workspace snapshot
    Test Workspace Snapshot
    [Teardown]    Kill carta_backend And Close Browser


Values And Positions
    [Documentation]    Compare the widget and the text on the image with the file at several places, including the borders. The text on the
    ...                image covers its upper left corner, so the mouse cannot be there.
    [Setup]    Setup Generated Image Test
    Create Test Image    image.fits
    Load Generated Image    image.fits
    Open Cursor Info
    FOR    ${x}    ${y}    IN    60    50    33    71    87    12    0    0    119    0    0    90    119    99
        Hover Over Pixel    ${x}    ${y}
        Cursor Should Be At Pixel    0    image.fits    ${x}    ${y}
        ${value}=    Evaluate    ${x} + 1000.0 * ${y}
        Cursor Value Should Be    0    ${value}    Jy/beam
        ${text}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
        Should Contain    ${text}    Image: (${x}, ${y});
        Numbers Should Be Close    ${{[$text.split('Value:')[1].split()[0]]}}    ${{[$value]}}
        Row Should Be    0    image=image.fits    system=ICRS    z=NaN    channel=0
    END
    [Teardown]    Teardown Load Image Test


Special Values
    [Documentation]    The image has bands with special values, which are ten pixels wide.
    [Setup]    Setup Generated Image Test
    ${expression}=    Set Variable    np.array([0, np.nan, np.inf, -np.inf, 1.234567e30, -1.234567e-30, -120000, 1e10, 7, 0.5, 123456.7, -3.25e-5])[x // 10]
    Create FITS File    ${TEST_FOLDER}/bands.fits    -32    ${expression}    120    100    &{SKY_HEADER}
    Load Generated Image    bands.fits
    Open Cursor Info
    @{texts}=    Create List    0.0    NaN    Infinity    -Infinity    1.23457e+30    -1.23457e-30    -1.2e+5    1.0e+10    7.0    5.0e-1    1.23457e+5    -3.25e-5
    FOR    ${index}    ${text}    IN ENUMERATE    @{texts}
        # the first movement can be lost while the widget opens
        Wait Until Keyword Succeeds    10s    0.2s    Pixel Should Have Value    ${{10 * ${index} + 5}}    40    ${text} Jy/beam
        ${shown}=    Set Variable If    $text == 'NaN'    NaN    Value: ${text} Jy/beam
        Bar Should Contain    ${shown}
    END
    # a percentage has one decimal place
    Create Test Image    percent.fits    x + 0.26    BUNIT='%'
    Load Generated Image    percent.fits
    Hover Over Pixel    64    40
    Row Should Be    0    value=64.3 %
    Bar Should Contain    Value: 64.3 %
    &{no_unit}=    Evaluate    {key: value for key, value in $SKY_HEADER.items() if key != 'BUNIT'}
    Create FITS File    ${TEST_FOLDER}/no_unit.fits    -32    x * 1.0    120    100    &{no_unit}
    Load Generated Image    no_unit.fits
    Hover Over Pixel    64    40
    Row Should Be    0    value=6.4e+1
    [Teardown]    Teardown Load Image Test


Cursor Outside Image
    [Documentation]    There is no value beside the image, but the position continues.
    [Setup]    Setup Generated Image Test
    Create Test Image    image.fits
    Create FITS File    ${TEST_FOLDER}/wide.fits    -32    x + 1000.0 * y    120    40    &{SKY_HEADER}
    Load Generated Image    image.fits
    Open Cursor Info
    FOR    ${x}    ${y}    ${is_inside}    IN    -1    50    ${False}    0    50    ${True}    -12    50    ${False}    119    50    ${True}    120    50    ${False}    130    50    ${False}
        Hover Over Pixel    ${x}    ${y}
        Cursor Should Be At Pixel    0    image.fits    ${x}    ${y}
        IF    ${is_inside}    Cursor Value Should Be    0    ${{${x} + 1000.0 * ${y}}}    Jy/beam    ELSE    Row Should Be    0    value=-
    END
    Load Generated Image    wide.fits
    FOR    ${y}    ${is_inside}    IN    -1    ${False}    0    ${True}    39    ${True}    40    ${False}    47    ${False}
        Hover Over Pixel    60    ${y}    120    40
        Cursor Should Be At Pixel    0    wide.fits    60    ${y}
        IF    ${is_inside}    Cursor Value Should Be    0    ${{60 + 1000.0 * ${y}}}    Jy/beam    ELSE    Row Should Be    0    value=-
    END
    [Teardown]    Teardown Load Image Test


Coordinate Systems And Formats
    [Documentation]    The coordinates follow the settings of the image viewer. Galactic and ecliptic coordinates are in degrees.
    [Setup]    Setup Generated Image Test
    Create Test Image    image.fits
    Load Generated Image    image.fits
    Open Cursor Info
    Hover Over Pixel    33    71
    FOR    ${system}    IN    FK5    FK4    Galactic    Ecliptic    ICRS
        Select Viewer Setting    Global    Coordinate system    ${system}
        Row Should Be    0    system=${system.upper()}
        Cursor Should Be At Pixel    0    image.fits    33    71    system=${system}
        ${world}=    Get Cell    0    world
        ${bar}=    Set Variable    WCS: (${{$world.replace(' ', ', ')}})
        Bar Should Contain    ${bar}
        IF    $system in ('Galactic', 'Ecliptic')    Should Not Contain    ${world}    :    ELSE    Should Match Regexp    ${world}    ^\\d+:\\d\\d:\\d\\d\\.\\d+ \\d+:\\d\\d:\\d\\d\\.\\d+$
    END
    Open Viewer Settings Tab    Numbers
    Click Element    ${{$SETTING.replace('LABEL', 'Custom format')}}//label[contains(@class, "bp6-switch")]
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Select Viewer Setting    Numbers    Format (X)    Degrees
    ${world}=    Get Cell    0    world
    Should Match Regexp    ${world}    ^150\\.\\d+ 40:00:\\d\\d\\.\\d+$
    Select Viewer Setting    Numbers    Format (Y)    Degrees
    ${world}=    Get Cell    0    world
    Should Match Regexp    ${world}    ^150\\.\\d+ 40\\.\\d+$
    Cursor Should Be At Pixel    0    image.fits    33    71
    [Teardown]    Teardown Load Image Test


Coordinates Near The Pole In All Projections
    [Documentation]    Compare the coordinates with the formulas of the FITS standard. The images are rotated by 30 degrees, and have pixels of
    ...                0.1 x 0.15 degrees, so that the projections differ by more than a pixel. The pole is in the images with the declination 85 degrees.
    [Setup]    Setup Generated Image Test
    &{cards}=    Create Dictionary    CDELT1=-0.1    CDELT2=0.15    PC1_1=0.866025403784    PC1_2=-0.5    PC2_1=0.5    PC2_2=0.866025403784
    FOR    ${projection}    ${latitude}    IN    SIN    85    TAN    85    ZEA    85    ARC    85    NCP    85    SFL    40    CAR    40
        Coordinates In Projection Should Match Header    ${projection}    ${latitude}    5    &{cards}
    END
    [Teardown]    Teardown Load Image Test


Coordinates In All-Sky Projections
    [Documentation]    Compare the coordinates with the formulas of the FITS standard. The images cover the sky with pixels of 2.5 x 2.5 degrees. The
    ...                position is only known within 0.0005 pixels, which are 5 arcsec.
    [Setup]    Setup Generated Image Test
    FOR    ${projection}    ${latitude}    IN    SFL    0    CAR    0    MOL    0    AIT    0    HPX    0    ZEA    90
        Coordinates In Projection Should Match Header    ${projection}    ${latitude}    15    CDELT1=-2.5    CDELT2=2.5
    END
    [Teardown]    Teardown Load Image Test


Images Without Sky Coordinates
    [Documentation]    An image without coordinates, a position-velocity image, and a cube with a linear axis.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/plain.fits    -32    x + 1000.0 * y    120    100    BUNIT='Jy/beam'
    Create FITS File    ${TEST_FOLDER}/pv.fits    -32    x + 1000.0 * y    120    100    BUNIT='Jy/beam'
    ...    CTYPE1='OFFSET'    CRVAL1=0.0    CRPIX1=1.0    CDELT1=0.001    CUNIT1='deg'
    ...    CTYPE2='FREQ'    CRVAL2=1E11    CRPIX2=1.0    CDELT2=1E8    CUNIT2='Hz'    RESTFRQ=1.02E11    SPECSYS='LSRK'
    Create FITS File    ${TEST_FOLDER}/linear.fits    -32    x + 1000.0 * y    120    100    4    &{SKY_HEADER}    CTYPE3='LINEAR'    CRVAL3=5.0    CRPIX3=1.0    CDELT3=2.0
    Load Generated Image    plain.fits
    Open Cursor Info
    Hover Over Pixel    33    71
    Row Should Be    0    system=-    world=-
    Cursor Value Should Be    0    71033    Jy/beam
    ${bar}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
    Should Start With    ${bar}    Image: (33, 71);
    Load Generated Image    pv.fits
    Hover Over Pixel    33    71    is_stretched=${True}
    Row Should Be    0    system=-
    Cursor Value Should Be    0    71033    Jy/beam
    ${x}    ${y}=    Get Cursor Position    0
    ${world}=    Get Cell    0    world
    # the offset in degrees and the radio velocity in km/s
    ${velocity}=    Evaluate    299792.458 * (1 - (100 + 0.1 * ${y}) / 102)
    Values Should Match    ${world.split()}[:1]    ${{[0.001 * ${x}]}}    0.00001
    Values Should Match    ${world.split()}[1:]    ${{[$velocity]}}    0.5
    Load Generated Image    linear.fits
    Hover Over Pixel    33    71
    Row Should Be    0    z=LINEAR: 5.0000    channel=0
    Show Channel    2
    Row Should Be    0    z=LINEAR: 9.0000    channel=2
    [Teardown]    Teardown Load Image Test


Unmatched Images
    [Documentation]    Only the image under the mouse has a position and a value, even if another one is active.
    [Setup]    Setup Generated Image Test
    Create Test Image    a.fits
    Create Test Image    b.fits    2.0 * (x + 1000 * y)
    Create Test Image    c.fits    3.0 * (x + 1000 * y)
    Load Images Of Test    a.fits    b.fits    c.fits
    Select Image In List    0
    FOR    ${row}    ${panel}    IN    0    0-0    1    1-0    2    0-1
        Hover Over Pixel    33    45    panel=${panel}
        FOR    ${index}    ${name}    IN ENUMERATE    a.fits    b.fits    c.fits
            IF    ${index} == ${row}
                Row Should Be    ${index}    image=${name}    system=ICRS    z=NaN    channel=0
                Cursor Values Should Match Image    ${index}    ${name}    ${{${index} + 1}} * (x + 1000 * y)
            ELSE
                Row Should Be    ${index}    image=${name}    value=-    system=-    world=-    xy=-    z=NaN    channel=0
            END
        END
        Element Text Should Be    ${VIEWER_TAB_TITLE}    a.fits
    END
    [Teardown]    Teardown Load Image Test


Spatially Matched Images
    [Documentation]    The pixels of the second image are half as large, and the third one only covers a small part of the first one.
    [Setup]    Setup Generated Image Test
    Create Test Image    a.fits
    Create FITS File    ${TEST_FOLDER}/fine.fits    -32    x + 1000.0 * y    240    200    &{FINE_HEADER}
    # the pixel 0, 0 of the third image is at 50, 40 in the first one
    &{small}=    Evaluate    {**$SKY_HEADER, 'CRPIX1': '11.0', 'CRPIX2': '11.0'}
    Create FITS File    ${TEST_FOLDER}/small.fits    -32    x + 1000.0 * y    30    20    &{small}
    Load Images Of Test    a.fits    fine.fits    small.fits
    Select Image In List    0
    Click Matching Button    1    XY
    Click Matching Button    2    XY
    Matching Should Be    XY=reference,matched,matched
    FOR    ${panel}    IN    0-0    1-0    0-1
        FOR    ${x}    ${y}    ${is_inside}    IN    57    52    ${True}    72    44    ${True}    35    45    ${False}
            Hover Over Pixel    ${x}    ${y}    panel=${panel}
            Cursor Should Be At Pixel    0    a.fits    ${x}    ${y}    tolerance=1
            ${x_shown}    ${y_shown}=    Get Cursor Position    0
            Cursor Should Be At Pixel    1    fine.fits    ${{2 * ${x_shown}}}    ${{2 * ${y_shown}}}    tolerance=0.01
            Cursor Should Be At Pixel    2    small.fits    ${{${x_shown} - 50}}    ${{${y_shown} - 40}}    tolerance=0.01
            Cursor Values Should Match Image    0    a.fits    x + 1000 * y
            Cursor Values Should Match Image    1    fine.fits    x + 1000 * y
            IF    ${is_inside}    Cursor Values Should Match Image    2    small.fits    x + 1000 * y    ELSE    Row Should Be    2    value=-
        END
    END
    Click Matching Button    1    XY
    Hover Over Pixel    57    52
    Row Should Be    1    value=-    system=-    world=-    xy=-
    Cursor Values Should Match Image    2    small.fits    x + 1000 * y
    [Teardown]    Teardown Load Image Test


Matched Image With Rotation
    [Documentation]    The second image is rotated by 30 degrees, and has pixels of 0.72 arcsec. The images are at a declination of 80 degrees. The
    ...                positions in both images must have the same sky coordinates. CARTA does not match images with pixels that are not square.
    [Setup]    Setup Generated Image Test
    Create Test Image    a.fits    CRVAL2=80.0
    Create Test Image    rotated.fits    CRVAL2=80.0    CDELT1=-0.0002    CDELT2=0.0002    PC1_1=0.866025403784    PC1_2=-0.5    PC2_1=0.5    PC2_2=0.866025403784
    Create Test Image    wide.fits    CRVAL2=80.0    CDELT2=0.000208333333333
    Load Images Of Test    a.fits    rotated.fits    wide.fits
    Select Image In List    0
    Click Matching Button    1    XY
    Click Matching Button    2    XY
    Matching Should Be    XY=reference,matched,-
    FOR    ${x}    ${y}    IN    57    52    72    44    45    65    80    60
        Hover Over Pixel    ${x}    ${y}
        Cursor Should Be At Pixel    0    a.fits    ${x}    ${y}    tolerance=1
        Cursor Values Should Match Image    0    a.fits    x + 1000 * y
        Cursor Values Should Match Image    1    rotated.fits    x + 1000 * y
        ${position}=    Get Cursor Position    0
        ${other_position}=    Get Cursor Position    1
        ${expected}=    Get Coordinates At Position    ${TEST_FOLDER}/a.fits    @{position}
        ${actual}=    Get Coordinates At Position    ${TEST_FOLDER}/rotated.fits    @{other_position}
        ${distance}=    Evaluate    3600 * math.hypot(($actual[0] - $expected[0]) * math.cos(math.radians(80)), $actual[1] - $expected[1])    modules=math
        Should Be True    ${distance} < 0.05    msg=The positions ${position} and ${other_position} are ${distance} arcsec apart
    END
    [Teardown]    Teardown Load Image Test


Channels Of Matched Cubes
    [Documentation]    The value follows the channel while the mouse does not move. The second cube has no channel at the first frequency of the first
    ...                one, so it stays at its first channel.
    [Setup]    Setup Generated Image Test
    Create Cube    a.fits    x + 1000 * y + 100 * ${CHANNEL}    4    CRVAL3=1E11
    Create Cube    b.fits    x + 1000 * y + 200 * ${CHANNEL}    3    CRVAL3=1.01E11
    Load Images Of Test    a.fits    b.fits
    Select Image In List    0
    Click Matching Button    1    XY
    Click Matching Button    1    Z
    Hover Over Pixel    22    31    60    50
    FOR    ${channel}    ${matched}    IN    0    0    1    0    2    1    3    2
        IF    ${channel}    Show Channel    ${channel}
        Spectral Cells Should Be    0    ${channel}    ${{100 + ${channel}}}    102
        Spectral Cells Should Be    1    ${matched}    ${{101 + ${matched}}}    102
        Cursor Should Be At Pixel    0    a.fits    22    31
        Cursor Values Should Match Image    0    a.fits    x + 1000 * y + 100 * ${channel}
        Cursor Values Should Match Image    1    b.fits    x + 1000 * y + 200 * ${matched}
    END
    [Teardown]    Teardown Load Image Test


Rest Frequency
    [Documentation]    The velocity follows the rest frequency in the settings of the image list.
    [Setup]    Setup Generated Image Test
    Create Cube    cube.fits    x + 1000 * y    4    CRVAL3=1E11
    Load Generated Image    cube.fits
    Open Cursor Info
    Spectral Cells Should Be    0    0    100    102
    Show Widget    layer-list-0
    Open Context Menu    data:testid:image-list-0-image-name
    Click Element    //*[normalize-space(text())="Set rest frequency"]
    Fill Input Field    css:.layer-list-settings-panel input[type="text"]    103
    Click Element    data:testid:layer-list-0-floating-settings-0-header-close-button
    Spectral Cells Should Be    0    0    100    103
    Show Channel    2
    Spectral Cells Should Be    0    2    102    103
    [Teardown]    Teardown Load Image Test


Polarizations
    [Documentation]    The value of a computed polarization has its own unit.
    [Setup]    Setup Generated Image Test
    # I, Q and U
    ${values}=    Set Variable    np.stack([100.0 + x[0], 3.0 + 0 * x[0], 4.0 + 0.1 * y[0]])
    Create FITS File    ${TEST_FOLDER}/iqu.fits    -32    ${values}    60    50    1    3    &{SKY_HEADER}    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E9    CUNIT3='Hz'
    ...    CTYPE4='STOKES'    CRVAL4=1.0    CRPIX4=1.0    CDELT4=1.0
    Load Generated Image    iqu.fits
    Open Cursor Info
    Hover Over Pixel    22    31    60    50
    ${i}    ${q}    ${u}=    Set Variable    ${122}    ${3}    ${7.1}
    &{expected}=    Evaluate    {'Stokes I': (${i}, 'Jy/beam'), 'Stokes Q': (${q}, 'Jy/beam'), 'Stokes U': (${u}, 'Jy/beam'), 'Plinear': (math.hypot(${q}, ${u}), 'Jy/beam'), 'PFlinear': (100 * math.hypot(${q}, ${u}) / ${i}, '%'), 'Pangle': (math.degrees(math.atan2(${u}, ${q})) / 2, 'degree')}    modules=math
    FOR    ${index}    ${name}    IN ENUMERATE    @{expected}
        IF    ${index}    Go To Next Polarization    1
        Row Should Be    0    polarization=${name}
        ${value}    ${unit}=    Set Variable    ${expected}[${name}]
        # a percentage has one decimal place
        Cursor Value Should Be    0    ${value}    ${unit}    ${{0.01 if $unit == '%' else 6e-6}}
        Bar Should Contain    Polarization: ${name}
    END
    [Teardown]    Teardown Load Image Test


Frozen Cursor
    [Documentation]    The key "f" freezes the position, but the value follows the channel.
    [Setup]    Setup Generated Image Test
    Create Cube    a.fits    x + 1000 * y + 100 * ${CHANNEL}    4    CRVAL3=1E11
    Create Cube    b.fits    x + 1000 * y + 200 * ${CHANNEL}    4    CRVAL3=1E11
    Load Images Of Test    a.fits    b.fits
    Select Image In List    0
    Click Matching Button    1    XY
    Hover Over Pixel    22    31    60    50
    Press Keys    None    f
    ${position}=    Get Cell    0    xy
    FOR    ${panel}    IN    0-0    1-0
        Hover Over Pixel    40    12    60    50    panel=${panel}
        Row Should Be    0    xy=${position}
        Cursor Values Should Match Image    0    a.fits    x + 1000 * y
        Cursor Values Should Match Image    1    b.fits    x + 1000 * y
    END
    Show Channel    1
    Row Should Be    0    xy=${position}    channel=1
    Row Should Be    1    xy=${position}    channel=0
    Cursor Values Should Match Image    0    a.fits    x + 1000 * y + 100
    Cursor Values Should Match Image    1    b.fits    x + 1000 * y
    Press Keys    None    f
    Hover Over Pixel    40    12    60    50
    Cursor Should Be At Pixel    0    a.fits    40    12
    Cursor Values Should Match Image    0    a.fits    x + 1000 * y + 100
    [Teardown]    Teardown Load Image Test


Mirrored Cursor
    [Documentation]    The key "g" shows a marker at the same place of the sky in all matched images. The second image has smaller pixels and is rotated. The third
    ...                one is not matched, so it only has a marker while it is the active image.
    [Setup]    Setup Generated Image Test
    # black images
    Create Test Image    a.fits    0 * x
    Create Test Image    b.fits    0 * x    CDELT1=-0.0000694444444445    CDELT2=0.0000694444444445    PC1_1=0.866025403784    PC1_2=-0.5    PC2_1=0.5    PC2_2=0.866025403784
    Create Test Image    c.fits    0 * x    CRVAL2=80.0
    Load Images Of Test    a.fits    b.fits    c.fits
    Select Image In List    0
    Click Matching Button    1    XY
    Hover Over Image    60    -40    css:#image-panel-0-0 .region-stage
    FOR    ${panel}    IN    0-0    1-0    0-1
        Marker Should Be    ${panel}    ${None}
    END
    Press Keys    None    g
    # the toolbar covers the lower part of a panel
    FOR    ${mouse}    ${x}    ${y}    IN    0-0    60    -40    1-0    0    -12
        Hover Over Image    ${x}    ${y}    css:#image-panel-${mouse} .region-stage
        Marker Should Be    0-0    ${{(${x}, ${y})}}
        Marker Should Be    1-0    ${{(${x}, ${y})}}
        Marker Should Be    0-1    ${None}
    END
    # the marker of a frozen cursor is white, and it stays at its place
    Press Keys    None    f
    Hover Over Image    40    10    css:#image-panel-0-0 .region-stage
    FOR    ${panel}    IN    0-0    1-0
        Marker Should Be    ${panel}    ${None}
        Marker Should Be    ${panel}    ${{(0, -12)}}    color=255,255,255
    END
    Press Keys    None    f
    # the active image has a marker, also if it is not matched
    Select Image In List    2
    Hover Over Image    20    -30    css:#image-panel-0-1 .region-stage
    Marker Should Be    0-1    ${{(20, -30)}}
    Press Keys    None    g
    FOR    ${panel}    IN    0-0    1-0    0-1
        Marker Should Be    ${panel}    ${None}
    END
    [Teardown]    Teardown Load Image Test


Rows Follow Image List
    [Documentation]    Change the order of the images, add a color blended image, and close the images. The row of the active image is bold.
    [Setup]    Setup Generated Image Test
    Create Test Image    a.fits
    Create Test Image    b.fits    2.0 * (x + 1000 * y)
    Create Test Image    c.fits    3.0 * (x + 1000 * y)
    Load Images Of Test    a.fits    b.fits    c.fits
    Select Image In List    0
    Image Rows Should Be    a.fits    b.fits    c.fits    active=0
    # move the first image to the end
    ${handle}=    Set Variable    css:.layer-list-widget .bp6-table-row-headers .bp6-table-cell-row-0 .bp6-table-row-name
    # a transparent copy of the table is above the header, so an ordinary click is refused
    Perform Mouse Actions    ${handle}    .move_to_element($element).click()
    Perform Mouse Actions    ${handle}    .move_to_element($element).click_and_hold().move_by_offset(0, 20).move_by_offset(0, 30).move_by_offset(0, 20).release()
    Image Rows Should Be    b.fits    c.fits    a.fits
    Select Image In List    2
    Image Rows Should Be    b.fits    c.fits    a.fits    active=2
    Hover Over Pixel    33    45
    Cursor Values Should Match Image    0    b.fits    2 * (x + 1000 * y)
    Click Matching Button    0    XY
    Click Matching Button    1    XY
    Matching Should Be    XY=matched,matched,reference
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Multi-Color Blending']
    Wait Until Page Contains Element    data:testid:image-list-3-image-name
    Row Should Be    3    image=Color Blending 1    value=-    system=-    world=-    xy=-    z=-    channel=-    polarization=-
    # the panel of the color blended image shows the values of its layers
    Hover Over Pixel    33    45    panel=1-1
    Row Should Be    3    value=-    xy=-
    Cursor Values Should Match Image    0    b.fits    2 * (x + 1000 * y)
    Cursor Values Should Match Image    1    c.fits    3 * (x + 1000 * y)
    Cursor Values Should Match Image    2    a.fits    x + 1000 * y
    Select From Image Menu    3    Close image
    Image Rows Should Be    b.fits    c.fits    a.fits
    Select From Image Menu    0    Close image
    Image Rows Should Be    c.fits    a.fits
    Select From Image Menu    0    Close all images
    Wait Until Element Contains    data:testid:cursor-info-0-content    No file loaded
    Page Should Not Contain Element    data:testid:simple-table-0-0
    [Teardown]    Teardown Load Image Test


Visibility Of Cursor Info On Images
    [Documentation]    The preference "Cursor info visible" selects the images with the text. The widget does not depend on it.
    [Setup]    Setup Generated Image Test
    Create Test Image    a.fits
    Create Test Image    b.fits    2.0 * (x + 1000 * y)
    Load Images Of Test    a.fits    b.fits
    Select Image In List    0
    # the numbers of panels with the text: with both images, and with a single one
    FOR    ${visibility}    ${panels}    ${is_visible_in_single}    IN
    ...    Always    ${{['0-0', '1-0']}}    ${True}
    ...    Active image only    ${{['0-0']}}    ${True}
    ...    Hide when tiled    ${{[]}}    ${True}
    ...    Never    ${{[]}}    ${False}
        Select Cursor Info Visibility    ${visibility}
        Hover Over Pixel    33    71
        Bars Should Be In Panels    ${panels}
        Cursor Values Should Match Image    0    a.fits    x + 1000 * y
        Click Element    ${MULTIPANEL_VIEW_SWITCH}
        Sleep    0.5
        Bars Should Be In Panels    ${{['0-0'] if ${is_visible_in_single} else []}}
        Click Element    ${MULTIPANEL_VIEW_SWITCH}
        Sleep    0.5
    END
    # the text is on the active image, not on the first one
    Select Cursor Info Visibility    Active image only
    Select Image In List    1
    Bars Should Be In Panels    ${{['1-0']}}
    [Teardown]    Teardown Load Image Test


Frequency Along Image Axis
    [Documentation]    This test fails because of an issue of CARTA: it shows "undefined Hz" if the number of the pixel along the frequency axis is
    ...                larger than the depth of the cube.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/deep.fits    -32    x + 1000.0 * y    60    50    64    &{SWAPPED_HEADER}
    Load Generated Image    deep.fits
    Open Cursor Info
    Frequency Should Follow Cursor
    Create FITS File    ${TEST_FOLDER}/thin.fits    -32    x + 1000.0 * y    60    50    4    &{SWAPPED_HEADER}
    Load Generated Image    thin.fits
    Frequency Should Follow Cursor
    [Teardown]    Teardown Load Image Test


Value After Matching Without Mouse Movement
    [Documentation]    This test fails because of an issue of CARTA: the image that is matched keeps its old value, such as "NaN*", until the mouse moves.
    ...                If the cursor is frozen, the value is never updated.
    [Setup]    Setup Generated Image Test
    Create Test Image    a.fits
    Create Test Image    b.fits    2.0 * (x + 1000 * y)
    Load Images Of Test    a.fits    b.fits
    Select Image In List    0
    Hover Over Pixel    33    71
    Press Keys    None    f
    Click Matching Button    1    XY
    Matching Should Be    XY=reference,matched
    Cursor Should Be At Pixel    1    b.fits    33    71
    Cursor Values Should Match Image    0    a.fits    x + 1000 * y
    Cursor Values Should Match Image    1    b.fits    2 * (x + 1000 * y)
    [Teardown]    Teardown Load Image Test


Polarization On Inactive Images
    [Documentation]    The text on each image has the polarization of that image, also on an inactive one.
    [Setup]    Setup Generated Image Test
    FOR    ${name}    IN    a.fits    b.fits
        Create FITS File    ${TEST_FOLDER}/${name}    -32    x + 1000.0 * y    60    50    3    &{SKY_HEADER}    CTYPE3='STOKES'    CRVAL3=1.0    CRPIX3=1.0    CDELT3=1.0
    END
    Load Images Of Test    a.fits    b.fits
    Select Cursor Info Visibility    Always
    Go To Next Polarization    1
    Hover Over Pixel    22    31    60    50
    Row Should Be    0    polarization=Stokes Q
    Row Should Be    1    polarization=Stokes I
    Bar Should Contain    Polarization: Stokes Q    0-0
    Bar Should Contain    Polarization: Stokes I    1-0
    [Teardown]    Teardown Load Image Test


Sky Axes In Arcsec
    [Documentation]    The unit of the sky axes can be arcsec, as in images of the Sun, which have helioprojective coordinates. The coordinates, the beam area and the
    ...                flux density must be the same as for a header in degrees. This test fails because of an issue of CARTA: the unit is ignored, so that
    ...                arcsec are used as degrees.
    [Setup]    Setup Generated Image Test
    # the center of the Sun is at the pixel 60, 50, and a pixel has 2.5 arcsec. The other image has pixels of 0.5 arcsec
    @{images}=    Evaluate    [('solar', 'HPLN-TAN', 'HPLT-TAN', 0.0, 0.0, 2.5, 2.5), ('sky', 'RA---SIN', 'DEC--SIN', 150.0, 40.0, -0.5, 0.5)]
    FOR    ${name}    ${x_type}    ${y_type}    ${x_center}    ${y_center}    ${width}    ${height}    IN    @{{[value for image in $images for value in image]}}
        # FITS has the beam always in degrees
        &{cards}=    Create Dictionary    CTYPE1='${x_type}'    CTYPE2='${y_type}'    BMAJ=${{abs($width) * 6 / 3600}}    BMIN=${{abs($width) * 4 / 3600}}    BPA=0.0
        Create Test Image    ${name}_deg.fits    x + 1000.0 * y    &{cards}    CRVAL1=${x_center}    CRVAL2=${y_center}
        ...    CDELT1=${{$width / 3600}}    CDELT2=${{$height / 3600}}
        Create Test Image    ${name}_arcsec.fits    x + 1000.0 * y    &{cards}    CRVAL1=${{$x_center * 3600}}    CRVAL2=${{$y_center * 3600}}    CDELT1=${width}
        ...    CDELT2=${height}    CUNIT1='arcsec'    CUNIT2='arcsec'
        Load Generated Image    ${name}_deg.fits
        IF    $name == 'solar'    Open Cursor Info
        Hover Over Pixel    33    71
        ${x}    ${y}=    Get Cursor Position    0
        Values Should Match    ${{[$x, $y]}}    ${{[33, 71]}}    0.4
        ${world}=    Get Cell    0    world
        ${sky}=    Get Coordinates At Position    ${TEST_FOLDER}/${name}_deg.fits    ${x}    ${y}
        IF    $name == 'solar'
            # the text in degrees has three decimal places for 359.981
            Sky Coordinates Should Be Close    @{world.split()}    ${sky}    2
        ELSE
            Sky Coordinates Should Be Close    @{world.split()}    ${sky}    0.3
        END
        Load Generated Image    ${name}_arcsec.fits
        Hover Over Pixel    33    71
        Run Keyword And Continue On Failure    Row Should Be    0    world=${world}
        Click Element    id:StatisticsWidgetButton
        ${area}=    Evaluate    math.pi / 4 / math.log(2) * 24    modules=math
        @{expected}=    Get Statistics Of Pixels    a    Jy/beam    flux_factor=${{1 / $area}}    a=${TEST_FOLDER}/${name}_arcsec.fits
        Run Keyword And Continue On Failure    Statistics Should Be    BeamAreaPixels=${{f'{$area:.12e}'}} pixel(s)    @{expected}    tolerance=1e-6
        Click Element    data:testid:stats-0-header-close-button
    END
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Create Test Image
    [Documentation]    The image has 120 x 100 pixels. The names in the header replace the ones of SKY_HEADER.
    [Arguments]    ${name}    ${expression}=x + 1000.0 * y    &{cards}
    Create FITS File    ${TEST_FOLDER}/${name}    -32    ${expression}    120    100    &{{{**$SKY_HEADER, **$cards}}}

Create Cube
    [Documentation]    The cube has 60 x 50 pixels, and the channels have a distance of 1 GHz.
    [Arguments]    ${name}    ${expression}    ${channels}    &{cards}
    ${expression}=    Evaluate    $expression.replace('arange(4)', 'arange(${channels})')
    Create FITS File    ${TEST_FOLDER}/${name}    -32    ${expression}    60    50    ${channels}    &{SKY_HEADER}
    ...    CTYPE3='FREQ'    CRPIX3=1.0    CDELT3=1E9    CUNIT3='Hz'    RESTFRQ=1.02E11    SPECSYS='LSRK'    &{cards}

Load Images Of Test
    [Documentation]    Load the images one after another, and open the widget.
    [Arguments]    ${first}    @{others}
    Load Generated Image    ${first}
    FOR    ${name}    IN    @{others}
        Load Generated Image    ${name}    Append Image    Append
    END
    Open Cursor Info
    Wait Until Page Contains Element    data:testid:simple-table-0-0
    # an image keeps the zoom that it has as the only one
    FOR    ${panel}    IN    @{{['0-0', '1-0', '0-1'][:len($others) + 1]}}
        Mouse Over    css:#image-panel-${panel} .region-stage
        Click Element    css:#image-panel-${panel} [data-testid="zoom-to-fit-button"]
    END

Hover Over Pixel
    [Documentation]    Move the mouse to the center of a pixel. The panel must show the whole image. The pixels are not square if an axis is
    ...                not on the sky, and the image is stretched to the size of the panel then.
    [Arguments]    ${x}    ${y}    ${width}=120    ${height}=100    ${panel}=0-0    ${is_stretched}=${False}
    ${stage}=    Set Variable    css:#image-panel-${panel} .region-stage
    ${stage_width}    ${stage_height}=    Get Element Size    ${stage}
    ${zooms}=    Evaluate    [${stage_width} / ${width}, ${stage_height} / ${height}]
    IF    not ${is_stretched}    VAR    ${zooms}    ${{[min($zooms)] * 2}}
    Hover Over Image    ${{round((${x} - (${width} - 1) / 2) * $zooms[0])}}    ${{round(((${height} - 1) / 2 - ${y}) * $zooms[1])}}    ${stage}

Pixel Should Have Value
    [Arguments]    ${x}    ${y}    ${value}
    Hover Over Pixel    ${x}    ${y}
    Row Should Be Now    0    value=${value}

Get Cell
    [Documentation]    Return the text of a cell in one line.
    [Arguments]    ${row}    ${column}
    ${text}=    Get Text    data:testid:simple-table-${row}-${{$COLUMNS.index($column)}}
    RETURN    ${{' '.join($text.split())}}

Marker Should Be
    [Documentation]    Check the place of the marker, as an offset from the center of the panel in screen pixels. The marker is a cross with a size of about 24 pixels.
    [Arguments]    ${panel}    ${offset}    ${color}=255,255,0
    ${stage}=    Set Variable    css:#image-panel-${panel} .region-stage
    ${image}=    Set Variable    ${TEST_FOLDER}/panel.png
    Sleep    0.3
    Capture Element Screenshot    ${stage}    ${image}
    IF    $offset is None
        ${count}=    Get Number Of Pixels With Color    ${image}    ${color}    20
        Should Be True    $count is None or $count == 0    msg=There is a marker in the panel ${panel}
    ELSE
        ${width}    ${height}=    Get Element Size    ${stage}
        ${x}=    Evaluate    ${width} / 2 + ${offset}[0]
        ${y}=    Evaluate    ${height} / 2 + ${offset}[1]
        ${region}=    Evaluate    ','.join(str(round(value)) for value in (${x} - 20, ${y} - 20, ${x} + 20, ${y} + 20))
        ${bounds}=    Get Bounds Of Color    ${image}    ${color}    ${region}
        # the marker is rotated with the image
        IF    $bounds
            Values Should Match    ${{[($bounds[0] + $bounds[2]) / 2, ($bounds[1] + $bounds[3]) / 2]}}    ${{[${x}, ${y}]}}    2
            Values Should Match    ${{[$bounds[2] - $bounds[0], $bounds[3] - $bounds[1]]}}    ${{[24, 24]}}    4
        END
    END

Row Should Be
    [Documentation]    Compare the texts of cells. The arguments are the names in COLUMNS.
    [Arguments]    ${row}    &{expected}
    Wait Until Keyword Succeeds    5s    0.2s    Row Should Be Now    ${row}    &{expected}

Row Should Be Now
    [Arguments]    ${row}    &{expected}
    FOR    ${column}    ${text}    IN    &{expected}
        ${actual}=    Get Cell    ${row}    ${column}
        Should Be Equal    ${actual}    ${text}    msg=${column} in the row ${row}
    END

Get Cursor Position
    [Documentation]    Return the position in the image from a row.
    [Arguments]    ${row}
    ${text}=    Get Cell    ${row}    xy
    RETURN    ${{[float(value) for value in $text.split()]}}

Cursor Should Be At Pixel
    [Documentation]    Check the position in the image, and compare the sky coordinates with the ones of this position in the file.
    [Arguments]    ${row}    ${file}    ${x}    ${y}    ${tolerance}=0.4    ${system}=ICRS
    ${position}=    Get Cursor Position    ${row}
    Values Should Match    ${position}    ${{[${x}, ${y}]}}    ${tolerance}
    ${sky}=    Get Coordinates At Position    ${TEST_FOLDER}/${file}    @{position}
    ${sky}=    Convert Sky Coordinates    @{sky}    ICRS    ${system}
    ${world}=    Get Cell    ${row}    world
    # the last digit is 0.36 arcsec for degrees
    Sky Coordinates Should Be Close    @{world.split()}    ${sky}    0.3

Coordinates In Projection Should Match Header
    [Documentation]    Create an image, and compare the coordinates at four places. The tolerance is in arcsec.
    [Arguments]    ${projection}    ${latitude}    ${tolerance}    &{cards}
    ${name}=    Set Variable    ${projection}.fits
    Create Test Image    ${name}    CTYPE1='RA---${projection}'    CTYPE2='DEC--${projection}'    CRVAL2=${latitude}.0    &{cards}
    Load Generated Image    ${name}
    ${is_open}=    Run Keyword And Return Status    Page Should Contain Element    data:testid:simple-table-0-0
    IF    not ${is_open}    Open Cursor Info
    FOR    ${x}    ${y}    IN    64    47    45    60    80    62    72    33
        Hover Over Pixel    ${x}    ${y}
        # it is another position if the pixels are not square, but the value and the coordinates belong to it
        Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    3s    0.3s    Coordinates Should Match Header    ${name}    ${tolerance}
    END

Coordinates Should Match Header
    [Documentation]    Compare the value and the sky coordinates with the ones of the position in the same row.
    [Arguments]    ${name}    ${tolerance}
    Cursor Values Should Match Image    0    ${name}    x + 1000 * y
    ${position}=    Get Cursor Position    0
    ${expected}=    Get Coordinates At Position    ${TEST_FOLDER}/${name}    @{position}
    ${world}=    Get Cell    0    world
    TRY
        Sky Coordinates Should Be Close    @{world.split()}    ${expected}    ${tolerance}
    EXCEPT    AS    ${error}
        Fail    ${name} at ${position}: ${error}
    END

Cursor Value Should Be
    [Documentation]    Compare a value and its unit. A "*" after an old value is an error. The widget shows six digits.
    [Arguments]    ${row}    ${value}    ${unit}    ${tolerance}=6e-6
    Wait Until Keyword Succeeds    5s    0.2s    Cursor Value Should Be Now    ${row}    ${value}    ${unit}    ${tolerance}

Cursor Value Should Be Now
    [Arguments]    ${row}    ${value}    ${unit}    ${tolerance}
    ${text}=    Get Cell    ${row}    value
    ${actual}    ${actual_unit}=    Split String    ${text}
    Should Be Equal    ${actual_unit}    ${unit}
    Should Not Contain    ${actual}    *    msg=The value ${actual} in the row ${row} is not updated
    Numbers Should Be Close    ${{[$actual]}}    ${{[$value]}}    ${tolerance}

Cursor Values Should Match Image
    [Documentation]    The value has to be the one of the pixel at the position in the same row. The expression is a formula with its indices x and y.
    [Arguments]    ${row}    ${name}    ${expression}
    Row Should Be    ${row}    image=${name}
    ${position}=    Get Cursor Position    ${row}
    # the position has three decimal places, so both pixels are possible if it is exactly at their border
    ${values}=    Evaluate    [(lambda x, y: ${expression})(math.floor($position[0] + 0.5 + dx), math.floor($position[1] + 0.5 + dy)) for dx in (0.0006, -0.0006) for dy in (0.0006, -0.0006)]    modules=math
    Wait Until Keyword Succeeds    5s    0.2s    Cursor Value Should Be One Of    ${row}    ${values}

Cursor Value Should Be One Of
    [Arguments]    ${row}    ${values}
    ${text}=    Get Cell    ${row}    value
    Should Not Contain    ${text}    *    msg=The value ${text} in the row ${row} is not updated
    ${actual}    ${unit}=    Split String    ${text}
    Should Be Equal    ${unit}    Jy/beam
    Should Be True    min(abs(${actual} / value - 1) for value in $values) < 6e-6    msg=The value in the row ${row} is ${text} instead of ${values}[0]

Spectral Cells Should Be
    [Documentation]    Check the channel, the frequency and the radio velocity. The frequencies are in GHz.
    [Arguments]    ${row}    ${channel}    ${frequency}    ${rest_frequency}
    ${velocity}=    Evaluate    f'{299792.458 * (1 - ${frequency} / ${rest_frequency}):.4f}'
    Row Should Be    ${row}    channel=${channel}    z=LSRK ${{f'{${frequency}:.4f}'}} GHz ${velocity} km/s

Frequency Should Follow Cursor
    [Documentation]    The frequency is the one of the pixel under the mouse.
    FOR    ${x}    IN    2    30    57
        Hover Over Pixel    ${x}    31    60    50    is_stretched=${True}
        Cursor Value Should Be    0    ${{${x} + 31000}}    Jy/beam
        ${z}=    Get Cell    0    z
        Should Start With    ${z}    LSRK ${{f'{100 + 0.1 * ${x}:.4f}'}} GHz
    END

Bar Should Contain
    [Documentation]    Check the text on the image. There is an extra space in front of a positive value.
    [Arguments]    ${expected}    ${panel}=0-0
    ${text}=    Get Text    css:#image-panel-${panel} [data-testid="viewer-cursor-info-bar"]
    Should Contain    ${{' '.join($text.split())}}    ${expected}

Bars Should Be In Panels
    [Arguments]    ${expected}
    ${panels}=    Create List
    FOR    ${panel}    IN    0-0    1-0
        ${count}=    Get Element Count    css:#image-panel-${panel} [data-testid="viewer-cursor-info-bar"]
        IF    ${count}    Append To List    ${panels}    ${panel}
    END
    Should Be Equal    ${panels}    ${expected}

Image Rows Should Be
    [Documentation]    Check the names, the number of the rows, and which row is bold.
    [Arguments]    @{names}    ${active}=${None}
    FOR    ${index}    ${name}    IN ENUMERATE    @{names}
        Row Should Be    ${index}    image=${name}
        IF    $active is not None
            ${cell}=    Get WebElement    data:testid:simple-table-${index}-0
            ${weight}=    Evaluate    int($cell.value_of_css_property('font-weight'))
            Should Be Equal    ${{$weight > 500}}    ${{${index} == ${active}}}    msg=The row ${index} has the font weight ${weight}
        END
    END
    Page Should Not Contain Element    data:testid:simple-table-${{len($names)}}-0

Show Channel
    [Documentation]    Go to the channel of the active image, which is the next one or a later one. The mouse leaves the image.
    [Arguments]    ${channel}
    Show Widget    animator-0
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    ${current}=    Get Cell    0    channel
    Repeat Keyword    ${{${channel} - int($current)}}    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Row Should Be    0    channel=${channel}

Select From Image Menu
    [Arguments]    ${index}    ${item}
    Show Widget    layer-list-0
    Open Context Menu    data:testid:image-list-${index}-image-name
    Click Element    //a[contains(@class, "bp6-menu-item") and normalize-space()="${item}"]
    Wait Until Page Does Not Contain Element    //a[contains(@class, "bp6-menu-item") and normalize-space()="${item}"]

Select Cursor Info Visibility
    [Arguments]    ${visibility}
    ${dialog}=    Set Variable    //*[@data-testid="preference-dialog"]
    Click Element    data:testid:preference-dialog-button
    Click Element    ${dialog}//*[@role="tab" and normalize-space()="WCS and Image Overlay"]
    Select From List By Label    ${dialog}//*[contains(@class, "bp6-form-group")][label[starts-with(normalize-space(), "Cursor info visible")]]//select    ${visibility}
    Click Element    data:testid:preference-dialog-header-close-button
    Wait Until Page Does Not Contain Element    ${dialog}

Select Viewer Setting
    [Documentation]    Select a value from a list in the settings of the image viewer, and close the dialog.
    [Arguments]    ${tab}    ${label}    ${value}
    Open Viewer Settings Tab    ${tab}
    ${select}=    Set Variable    ${{$SETTING.replace('LABEL', $label)}}//select
    Scroll Element Into View    ${select}
    Select From List By Label    ${select}    ${value}
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Sleep    0.5

Open Viewer Settings Tab
    [Arguments]    ${tab}
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Click Element    //*[@role="tab" and normalize-space()="${tab}"]
    Sleep    0.3
