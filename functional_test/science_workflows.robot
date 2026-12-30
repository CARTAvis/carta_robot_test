*** Settings ***
Documentation     Workflows with several widgets, as in papers with ALMA, ASKAP, VLA and MeerKAT data. The images are generated, so that the results are known.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/FittingLibrary.py
Library           ../utilities/PixelLibrary.py
Library           ../utilities/ProfileLibrary.py
Suite Setup       Use Private Download Folder
Suite Teardown    Remove Private Download Folder


*** Variables ***
# the area of a pixel of 3.6 x 3.6 arcsec in beams of 14.4 x 14.4 arcsec
${PIXELS_IN_BEAM}    ${{math.pi / 4 / math.log(2) * (14.4 / 3.6) ** 2}}
&{BEAM}    BMAJ=0.004    BMIN=0.004    BPA=0.0
# channels of 1 km/s from -20 to 20 km/s
&{VELOCITY_AXIS}    CTYPE3='VRAD'    CRVAL3=-20000.0    CRPIX3=1.0    CDELT3=1000.0    CUNIT3='m/s'    RESTFRQ=2.30538E11    SPECSYS='LSRK'


*** Test Cases ***
Flux Of Variable Source At Each Epoch
    [Documentation]    A region measures the flux of a source in images of several epochs, also when the source is not detected. The images have different
    ...                beams, and one has another field, so the region is at other pixels.
    [Setup]    Setup Generated Image Test
    # the peak in Jy/beam, the size of the beam in pixels, and the shift of the field in pixels
    @{epochs}=    Evaluate    [(0.02, 4, 0, 0), (0, 4.4, 0, 0), (0.08, 3.6, 0, 0), (0.001, 4, -12, 7), (0.045, 5, 0, 0)]
    FOR    ${index}    ${epoch}    IN ENUMERATE    @{epochs}
        ${peak}    ${beam}    ${dx}    ${dy}=    Set Variable    ${epoch}
        &{cards}=    Create Dictionary    &{SKY_IMAGE_HEADER}    CRPIX1=${{51.0 + ${dx}}}    CRPIX2=${{41.0 + ${dy}}}    DATE-OBS='2026-0${{${index} + 1}}-10T12:00:00'
        ...    BMAJ=${{${beam} * 0.001}}    BMIN=${{${beam} * 0.001}}    BPA=0.0
        Create FITS File    ${TEST_FOLDER}/epoch_${index}.fits    -32
        ...    ${peak} * np.exp(-4 * np.log(2) * ((x - 60 - ${dx}) ** 2 + (y - 30 - ${dy}) ** 2) / ${beam} ** 2) + np.random.default_rng(${index}).normal(0, 0.002, x.shape)
        ...    100    80    &{cards}
        Load Generated Image    epoch_${index}.fits    ${{'Append Image' if $index else 'Open Image'}}    ${{'Append' if $index else 'Load'}}
        IF    ${index}    Click Matching Button    ${index}    XY
    END
    Matching Should Be    XY=reference,matched,matched,matched,matched
    Select First Image
    # the source, and a part of the image without a source
    Create Rectangle Region    60    30    15    15
    Create Rectangle Region    30    50    21    11
    Click Element    id:StatisticsWidgetButton
    FOR    ${index}    ${epoch}    IN ENUMERATE    @{epochs}
        ${peak}    ${beam}    ${dx}    ${dy}=    Set Variable    ${epoch}
        ${factor}=    Evaluate    4 * math.log(2) / (math.pi * ${beam} ** 2)    modules=math
        Select From List By Value    css:[data-testid="stats-0-content"] [data-testid="image-dropdown"]    ${index}
        FOR    ${region}    ${x}    ${y}    ${width}    ${height}    IN    1    60    30    15    15    2    30    50    21    11
            Select In Statistics Widget    region    Region ${region}
            ${left}    ${bottom}=    Evaluate    ${x} + ${dx} - ${width} // 2, ${y} + ${dy} - ${height} // 2
            @{expected}=    Get Statistics Of Pixels    a[${bottom}:${bottom} + ${height}, ${left}:${left} + ${width}]    Jy/beam    flux_factor=${factor}
            ...    a=${TEST_FOLDER}/epoch_${index}.fits
            Run Keyword And Continue On Failure    Statistics Should Be    @{expected}    tolerance=1e-6
        END
    END
    [Teardown]    Teardown Load Image Test


Outflow Lobes As Contours On Continuum
    [Documentation]    The moment 0 images of the blue and of the red wing of a line are shown as contours on the image of the dust continuum, which has other
    ...                pixels. The contours are at a half of the maximum, so they are circles with the size of the lobes.
    [Setup]    Setup Generated Image Test
    # thick contours on a gray image, so that their colors are not in the image
    Create File    ${PRIVATE_HOME}/${CONFIG}/preferences.json
    ...    {"version": 2, "telemetryConsentShown": true, "telemetryMode": "none", "colormap": "greys", "contourThickness": 3}
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    # the x and y of the center, the size in pixels and the first and the last channel of the lobes
    @{lobes}=    Evaluate    [(34, 50, 16, 2, 10), (66, 28, 12, 28, 38)]
    ${cube}=    Set Variable    0 * x
    FOR    ${x}    ${y}    ${size}    ${first}    ${last}    IN    @{{[value for lobe in $lobes for value in lobe]}}
        ${cube}=    Set Variable
        ...    ${cube} + 0.5 * (np.indices(x.shape)[0] >= ${first}) * (np.indices(x.shape)[0] <= ${last}) * np.exp(-4 * np.log(2) * ((x - ${x}) ** 2 + (y - ${y}) ** 2) / ${size} ** 2)
    END
    # the core has a line at the velocity of the system
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32
    ...    ${cube} + 5 * np.exp(-(np.indices(x.shape)[0] - 20.0) ** 2 / 4) * np.exp(-((x - 50) ** 2 + (y - 40) ** 2) / 30)
    ...    100    80    41    &{SKY_IMAGE_HEADER}    &{BEAM}    &{VELOCITY_AXIS}
    Create FITS File    ${TEST_FOLDER}/continuum.fits    -32    0.1 * np.exp(-((x - 100) ** 2 + (y - 80) ** 2) / 120)    200    160
    ...    &{SKY_IMAGE_HEADER}    &{BEAM}    CRPIX1=101.0    CRPIX2=81.0    CDELT1=-0.0005    CDELT2=0.0005
    Load Generated Image    cube.fits
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Dock Spectral Profiler
    Click Element    ${STAGE}
    # the ends of the ranges are in the middle between the velocities of two channels
    FOR    ${index}    ${lobe}    ${color}    IN    1    ${lobes}[0]    0000FF    2    ${lobes}[1]    FF0000
        ${x}    ${y}    ${size}    ${first}    ${last}=    Set Variable    ${lobe}
        Open Moment Generator
        Select Moments    integrated
        Set Moment Range    spectral    ${{${first} - 20}}    ${{${last} - 20}}
        IF    ${index} == 2    Click Element    ${KEEP_SWITCH}
        Generate Moments
        Wait Until Element Contains    ${VIEWER_TAB_TITLE}    cube.fits.moment.integrated
        ${maximum}=    Evaluate    0.5 * (${last} - ${first} + 1)
        ${row}    ${column}=    Get Values In Moment Image    ${TEST_FOLDER}/cube.fits    integrated    ${x}    ${y}    channels=${{[$first, $last]}}
        Numbers Should Be Close    ${{[$row[$x]]}}    ${{[$maximum]}}    0.01
        Create Point Region    ${x}    ${y}
        Profile Of Active Image Should Be    X    ${row}    1e-5
        Show Contours    ${{$maximum / 2}}    color=${color}
    END
    Load Generated Image    continuum.fits    Append Image    Append
    Click Matching Button    3    XY
    Delete All Regions
    Select First Image
    Zoom Image To Fit
    Select Image In List    3
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    continuum.fits
    # the images are matched, so the continuum image has the position and the size of the cube
    Mouse Over    data:testid:image-view-header-title
    Sleep    1
    Capture Element Screenshot    ${STAGE}    ${TEST_FOLDER}/lobes.png
    FOR    ${lobe}    ${color}    IN    ${lobes}[0]    0,0,255    ${lobes}[1]    255,0,0
        ${positions}    ${zoom}=    Get Screen Positions    ${{[$lobe[:2]]}}
        ${circle}=    Get Ellipse Path    @{positions}[0]    ${{$lobe[2] / 2 * $zoom}}    ${{$lobe[2] / 2 * $zoom}}
        Run Keyword And Continue On Failure    Color Should Follow Paths    ${TEST_FOLDER}/lobes.png    ${color}    ${{[$circle]}}    tolerance=3
    END
    [Teardown]    Teardown Load Image Test


Line Flux From Moment Image And Spectral Fit
    [Documentation]    The flux of a line in Jy km/s is known. It must be the flux density of a region in the moment 0 image, and the integral of the Gaussian
    ...                fit to the spectrum of the same region.
    [Setup]    Setup Generated Image Test
    # a source of 10 x 10 pixels with 2 Jy/beam, and a line with the center 3 km/s and the FWHM 8 km/s
    Create FITS File    ${TEST_FOLDER}/line.fits    -32
    ...    2 * np.exp(-4 * np.log(2) * (((x - 50) ** 2 + (y - 40) ** 2) / 100 + (np.indices(x.shape)[0] - 23.0) ** 2 / 64))
    ...    100    80    41    &{SKY_IMAGE_HEADER}    &{BEAM}    &{VELOCITY_AXIS}
    ${gaussian}=    Evaluate    math.sqrt(math.pi / 4 / math.log(2))    modules=math
    ${flux}=    Evaluate    2 * (10 * ${gaussian}) ** 2 / ${PIXELS_IN_BEAM} * 8 * ${gaussian}
    Load Generated Image    line.fits
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Create Rectangle Region    50    40    41    41
    Dock Spectral Profiler
    Click Element    data:testid:spectral-profiler-statistic-dropdown
    Click Element    data:testid:spectral-profiler-statistic-dropdown-fluxdensity
    # the menu stays open
    Click Element    data:testid:spectral-profiler-statistic-dropdown
    Wait Until Page Does Not Contain Element    css:.spectral-profiler-dropdown
    Open Spectral Profiler Settings Beside Plot    Fitting
    Enter Initial Guess    2    ${{0.9 * ${flux} / (8 * ${gaussian})}}    6
    Click Element    ${PROFILE_FITTING_FIT_BUTTON}
    Fitted Component Should Be    Center=3    Amplitude=${{${flux} / (8 * ${gaussian})}}    FWHM=8    Integral=${flux}    rel_tol=1e-4
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Open Moment Generator
    Select Moments    integrated
    Generate Moments
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    line.fits.moment.integrated
    Click Element    id:StatisticsWidgetButton
    Select In Statistics Widget    region    Region 1
    # the first and the last channels do not have a part of the line of 1e-4
    ${cube}=    Set Variable    a[:, 20:61, 30:71].sum(axis=0)
    @{expected}=    Get Statistics Of Pixels    ${cube}    Jy/beam.km/s    flux_factor=${{1 / ${PIXELS_IN_BEAM}}}    flux_unit=Jy.km/s    a=${TEST_FOLDER}/line.fits
    Statistics Should Be    @{expected}    tolerance=1e-5
    ${statistics}=    Get Statistics
    Numbers Should Be Close    ${{[$statistics['FluxDensity'].split(' ')[0]]}}    ${{[${flux}]}}    1e-4
    [Teardown]    Teardown Load Image Test


Knot Motion Between Two Epochs
    [Documentation]    The motion of two knots relative to the core of a jet comes from the centers of 2D Gaussian fits to the images of two epochs. The
    ...                images have other pixels, and the center of the field of the second one is shifted. The offsets are in arcsec to the east and the north.
    [Setup]    Setup Generated Image Test
    # the core is at the same place. The knots move by (-0.062, 0.015) and (-0.131, -0.034) arcsec
    @{sources}=    Evaluate    [(0.4, 0.0), (0.0, 0.1), (-0.4, -0.1)], [(0.4, 0.0), (-0.062, 0.115), (-0.531, -0.134)]
    @{centers}=    Create List
    FOR    ${epoch}    ${size}    ${x_reference}    ${y_reference}    IN    0    0.02    51    41    1    0.025    46.4    37.8
        ${pixels}=    Evaluate    [(${x_reference} - 1 - east / ${size}, ${y_reference} - 1 + north / ${size}) for east, north in $sources[${epoch}]]
        ${image}=    Set Variable    np.random.default_rng(${epoch}).normal(0, 0.0005, x.shape)
        FOR    ${amplitude}    ${position}    IN    0.5    ${pixels}[0]    0.2    ${pixels}[1]    0.1    ${pixels}[2]
            ${image}=    Set Variable    ${image} + ${amplitude} * np.exp(-4 * np.log(2) * ((x - ${position}[0]) ** 2 + (y - ${position}[1]) ** 2) / (0.1 / ${size}) ** 2)
        END
        Create FITS File    ${TEST_FOLDER}/epoch_${epoch}.fits    -32    ${image}    100    80    &{SKY_IMAGE_HEADER}    CRPIX1=${x_reference}    CRPIX2=${y_reference}
        ...    CDELT1=${{-${size} / 3600}}    CDELT2=${{${size} / 3600}}    BMAJ=${{0.1 / 3600}}    BMIN=${{0.1 / 3600}}    BPA=0.0
        Load Generated Image    epoch_${epoch}.fits    ${{'Append Image' if ${epoch} else 'Open Image'}}    ${{'Append' if ${epoch} else 'Load'}}
        IF    ${epoch}
            Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
        ELSE
            Open Image Fitting
            Repeat Keyword    2    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
        END
        ${result}=    Fit Image
        Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
        ${components}    ${background}=    Get Fit Results    ${result}
        Length Should Be    ${components}    3
        # the core is the brightest component, and the inner knot the next one
        ${components}=    Evaluate    sorted($components, key=lambda component: -float(component['Amplitude'][0]))
        FOR    ${component}    IN    @{components}
            ${position}=    Get Position At Coordinates    ${TEST_FOLDER}/epoch_0.fits    ${component}[Center X][0]    ${component}[Center Y][0]
            Append To List    ${centers}    ${position}
        END
    END
    # from the pixels of the first image to arcsec
    ${offsets}=    Evaluate    [value for x, y in $centers for value in ((50 - x) * 0.02, (y - 40) * 0.02)]
    Values Should Match    ${offsets}    ${{[value for source in $sources[0] + $sources[1] for value in source]}}    0.0015
    [Teardown]    Teardown Load Image Test


Rotation Measure From Q And U Cubes
    [Documentation]    The slope of the polarization angle against the square of the wavelength is the rotation measure. The files of Stokes Q and U are
    ...                generated, and loaded as a hypercube. The other cube is from the ASKAP survey POSSUM. It has a blank channel.
    [Setup]    Setup Generated Image Test
    # the angle is 30 deg without the rotation, and rotates by more than 360 deg in the band. The rotation measure is different at each x
    ${angle}=    Set Variable    2 * (np.radians(30) + (400 + x) * (299792458 / (1.1e9 + 5e6 * np.indices(x.shape)[1])) ** 2)
    &{axes}=    Create Dictionary    CTYPE3='FREQ'    CRVAL3=1.1E9    CRPIX3=1.0    CDELT3=5000000.0    CUNIT3='Hz'    CTYPE4='STOKES'    CRPIX4=1.0    CDELT4=1.0
    Create FITS File    ${TEST_FOLDER}/jet_Q.fits    -32    0.02 * np.cos(${angle})    100    80    64    1    &{SKY_IMAGE_HEADER}    &{axes}    CRVAL4=2.0
    Create FITS File    ${TEST_FOLDER}/jet_U.fits    -32    0.02 * np.sin(${angle})    100    80    64    1    &{SKY_IMAGE_HEADER}    &{axes}    CRVAL4=3.0
    Go To Folder In File Browser    ${TEST_FOLDER}
    Select Files    jet_    jet_Q.fits    jet_U.fits
    Click Element    //a[normalize-space()="Load as hypercube"]
    Wait Until Element Is Enabled    data:testid:load-hypercube-button
    Click Element    data:testid:load-hypercube-button
    Wait Until File Browser Is Closed
    ${frequencies}=    Evaluate    [1.1e9 + 5e6 * channel for channel in range(64)]
    ${q}=    Get Values In Image    ${TEST_FOLDER}/jet_Q.fits    image[0, :, 30, 40]
    ${u}=    Get Values In Image    ${TEST_FOLDER}/jet_U.fits    image[0, :, 30, 40]
    ${rotation_measure}=    Rotation Measure At Position Should Be    40    30    ${frequencies}    ${q}    ${u}
    Numbers Should Be Close    ${{[$rotation_measure]}}    ${{[440]}}    1e-5
    # the brightest polarized source in the cube
    ${cube}=    Set Variable    ${ASKAP_FOLDER}/POSSUM_hypercube_IQU_crop.fits
    ${q}=    Get Values In Image    ${cube}    image[:, 1, 36, 99]
    ${u}=    Get Values In Image    ${cube}    image[:, 2, 36, 99]
    Open File Browser    Open Image
    Load ASKAP Image    POSSUM    POSSUM_hypercube_IQU_crop.fits
    ${frequencies}=    Evaluate    [1295990740.741 + 1e6 * channel for channel in range(144)]
    ${rotation_measure}=    Rotation Measure At Position Should Be    99    36    ${frequencies}    ${q}    ${u}
    # it has an uncertainty of 3 rad/m^2
    Should Be True    -19 < ${rotation_measure} < -13
    [Teardown]    Teardown Load Image Test


Longitude-Velocity Diagram Of Galactic Mosaic
    [Documentation]    A cut along the Galactic plane through a mosaic that has blank edges and a blank hole. The longitude is 0 inside of the image, and the
    ...                velocity of the gas changes with the longitude.
    [Setup]    Setup Generated Image Test
    # the velocity goes from -15 to 15 km/s from the left to the right. The left and the right edge of the mosaic are not straight
    ${blank}=    Set Variable    (x < 8 + 3 * np.sin(y / 5)) | (x > 90 - 0.05 * y) | (abs(y - 40) > 34) | ((x - 62) ** 2 + (y - 42) ** 2 < 16)
    ${gas}=    Set Variable    (1 + 0.01 * x) * np.exp(-(np.indices(x.shape)[0] - 5 - 0.3 * x) ** 2 / 8) * np.exp(-(y - 40) ** 2 / 200)
    Create FITS File    ${TEST_FOLDER}/mosaic.fits    -32    np.where(${blank}, np.nan, ${gas})    100    80    41    &{SKY_IMAGE_HEADER}    &{BEAM}    &{VELOCITY_AXIS}
    ...    CTYPE1='GLON-CAR'    CRVAL1=0.0    CTYPE2='GLAT-CAR'    CRVAL2=0.0
    Load Generated Image    mosaic.fits
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Drag And Drop    id:PVGeneratorButton    data:testid:region-list-0-header-title
    Wait Until Page Contains Element    ${PV_WIDGET}
    Create Line Region    2    40    96    40
    Select PV Cut    Region 1
    Set Average Width    1
    Generate PV Image    mosaic_pv.fits
    # the first pixel is the end of the line
    ${diagram}=    Set Variable    image[:, 40, 96:1:-1]
    # a velocity of 0 km/s, and the column of the longitude 0
    PV Image Should Be    mosaic.fits    ${diagram}    46    20    folder=${TEST_FOLDER}
    # a column in the hole is blank in all channels
    ${column}=    Get Values In Image    ${TEST_FOLDER}/mosaic.fits    (${diagram})[:, 35]
    Should Be True    all(value != value for value in $column)
    Create Point Region    35    10
    Profile Of Active Image Should Be    Y    ${column}    1e-5
    # the velocity axis is written as the frequency of the line
    ${step}=    Evaluate    -2.30538e11 / 299792.458
    PV Header Should Be    NAXIS1=95    NAXIS2=41    CTYPE1=OFFSET    CDELT1=0.06    CUNIT1=arcmin    CTYPE2=FREQ    CRVAL2=${{2.30538e11 - 20 * $step}}    CDELT2=${step}
    ...    RESTFRQ=2.30538e11    BUNIT=Jy/beam
    [Teardown]    Teardown Load Image Test


HI Contours From Source Mask On Optical Image
    [Documentation]    A source finder gives a cube with the number of the source in each pixel. The moment 0 image of one source comes from the pixels with its
    ...                number, and is shown as contours on an optical image. The optical image is rotated and has other pixels.
    [Setup]    Setup Generated Image Test
    # thick contours on a gray image, so that their color is not in the image
    Create File    ${PRIVATE_HOME}/${CONFIG}/preferences.json
    ...    {"version": 2, "telemetryConsentShown": true, "telemetryMode": "none", "colormap": "greys", "contourThickness": 3}
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    # the galaxy 2 is 24 x 14 pixels large, and has a brighter neighbor with the number 1. The noise is outside of the masks too
    ${galaxy}=    Set Variable    (((x - 56) / 12) ** 2 + ((y - 36) / 7) ** 2)
    ${neighbor}=    Set Variable    ((x - 25) ** 2 + (y - 60) ** 2) / 36
    ${channel}=    Set Variable    np.indices(x.shape)[0]
    Create FITS File    ${TEST_FOLDER}/hi.fits    -32
    ...    0.01 * (np.exp(-np.log(2) * ${galaxy}) + 3 * np.exp(-np.log(2) * ${neighbor})) * (abs(${channel} - 20) < 8) + np.random.default_rng(1).normal(0, 1E-5, x.shape)
    ...    100    80    41    &{SKY_IMAGE_HEADER}    &{BEAM}    &{VELOCITY_AXIS}
    Create FITS File    ${TEST_FOLDER}/mask.fits    16    (abs(${channel} - 20) < 8) * (2 * (${galaxy} < 4) + (${neighbor} < 4))
    ...    100    80    41    &{SKY_IMAGE_HEADER}    &{VELOCITY_AXIS}    BUNIT=' '
    # the optical image is rotated by 30 deg, and its pixels are 1.25 times larger
    ${cos}    ${sin}=    Evaluate    math.cos(math.radians(30)), math.sin(math.radians(30))    modules=math
    Create FITS File    ${TEST_FOLDER}/optical.fits    -32    np.exp(-((x - 50) ** 2 + (y - 40) ** 2) / 90)    100    80    &{SKY_IMAGE_HEADER}    CTYPE1='RA---TAN'
    ...    CTYPE2='DEC--TAN'    CDELT1=-0.00125    CDELT2=0.00125    PC1_1=${cos}    PC1_2=${{-${sin}}}    PC2_1=${sin}    PC2_2=${cos}    BUNIT='counts'
    Load Generated Image    mask.fits
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Go To Channel    20
    Cursor Values Should Be    a[20]    folder=${TEST_FOLDER}    a=mask.fits
    Click Element    id:StatisticsWidgetButton
    ${expected}=    Get Statistics Of Pixels    a[20]    ${EMPTY}    a=${TEST_FOLDER}/mask.fits
    Statistics Should Have Numbers    @{expected}
    Click Element    data:testid:stats-0-header-close-button
    # only the pixels with the number of the galaxy
    Load Expression    "hi.fits"["mask.fits"==2]
    Dock Spectral Profiler
    Click Element    ${STAGE}
    Open Moment Generator
    Select Moments    integrated
    Generate Moments
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    .moment.integrated
    Click Element    id:StatisticsWidgetButton
    # the channels are 1 km/s wide
    ${flux}=    Set Variable    np.where((mask == 2).any(axis=0), np.where(mask == 2, hi, 0).sum(axis=0), np.nan)
    ${expected}=    Get Statistics Of Pixels    ${flux}    ${EMPTY}    hi=${TEST_FOLDER}/hi.fits    mask=${TEST_FOLDER}/mask.fits
    Statistics Should Have Numbers    @{expected}
    Click Element    data:testid:stats-0-header-close-button
    # a half of the maximum is on an ellipse with the size of the galaxy
    Show Contours    0.075    color=0000FF
    Load Generated Image    optical.fits    Append Image    Append
    Set Matching Reference    2    Set as spatial reference
    # the other images stay matched, but now to the optical image
    Matching Should Be    XY=-,matched,reference
    Select Image In List    2
    Zoom Image To Fit
    Mouse Over    data:testid:image-view-header-title
    Sleep    1
    Capture Element Screenshot    ${STAGE}    ${TEST_FOLDER}/galaxy.png
    # the center of the galaxy in pixels of the optical image
    ${center}=    Evaluate    [(50 + 0.8 * (${cos} * 6 - ${sin} * 4), 40 + 0.8 * (-${sin} * 6 - ${cos} * 4))]
    ${positions}    ${zoom}=    Get Screen Positions    ${center}
    # clockwise, since the y axis of the screenshot points down
    ${ellipse}=    Get Ellipse Path    @{positions}[0]    ${{12 * 0.8 * $zoom}}    ${{7 * 0.8 * $zoom}}    30
    Color Should Follow Paths    ${TEST_FOLDER}/galaxy.png    0,0,255    ${{[$ellipse]}}    tolerance=3
    [Teardown]    Teardown Load Image Test


Magnetic Field Vectors On Rotated Optical Image
    [Documentation]    The magnetic field is perpendicular to the polarization, so its vectors have an offset of 90 degrees. They are drawn with contours of the total
    ...                intensity, first on the radio image, and then on an optical image that is rotated by 30 degrees. This test fails because of an issue of
    ...                CARTA: the vectors do not turn with the image.
    [Setup]    Setup Generated Image Test
    # thick lines on a gray image, so that their colors are not in the image
    Create File    ${PRIVATE_HOME}/${CONFIG}/preferences.json
    ...    {"version": 2, "telemetryConsentShown": true, "telemetryMode": "none", "colormap": "greys", "contourThickness": 3, "vectorOverlayThickness": 3, "vectorOverlayColor": "#FF0000"}
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    # the galaxy is elongated, and the polarization angle is 5, 15, 25 ... degrees in blocks of 10 columns
    ${intensity}=    Set Variable    np.exp(-np.log(2) * (((x - 50) / 30) ** 2 + ((y - 40) / 16) ** 2))
    ${angle}=    Set Variable    2 * np.radians(5 + x // 10 * 10)
    ${stokes}=    Set Variable    np.indices(x.shape)[0]
    Create FITS File    ${TEST_FOLDER}/radio.fits    -32    ${intensity} * np.choose(${stokes}, [1, 0.3 * np.cos(${angle}), 0.3 * np.sin(${angle})])    100    80    3
    ...    &{SKY_IMAGE_HEADER}    &{BEAM}    CTYPE3='STOKES'    CRVAL3=1.0    CRPIX3=1.0    CDELT3=1.0
    # the optical image has pixels that are 1.25 times larger
    ${cos}    ${sin}=    Evaluate    math.cos(math.radians(30)), math.sin(math.radians(30))    modules=math
    Create FITS File    ${TEST_FOLDER}/optical.fits    -32    np.exp(-((x - 50) ** 2 + (y - 40) ** 2) / 90)    100    80    &{SKY_IMAGE_HEADER}    CTYPE1='RA---TAN'
    ...    CTYPE2='DEC--TAN'    CDELT1=-0.00125    CDELT2=0.00125    PC1_1=${cos}    PC1_2=${{-${sin}}}    PC2_1=${sin}    PC2_2=${cos}    BUNIT='counts'
    Load Generated Image    radio.fits
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    # a half of the maximum is on an ellipse with the radii 30 and 16 pixels
    Show Contours    0.5    color=0000FF
    Click Element    ${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}
    # vectors with the same length
    Click Element    ${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN}
    Click Element    ${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN_NONE}
    Fill Input Field    ${VECTOR_FIELD_RENDERING_AVERAGING_WIDTH_INPUT}    10
    Click Element    ${VECTOR_FIELD_RENDERING_STYLING_TAB}
    Fill Input Field    ${VECTOR_FIELD_RENDERING_ROTATION_OFFSET_INPUT}    90
    Click Element    ${VECTOR_FIELD_RENDERING_APPLY_BUTTON}
    Click Element    ${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}
    # the blocks inside of the contour, and the angle of the magnetic field from the north through the east
    ${vectors}=    Evaluate    [(x, y, 95 + x // 10 * 10) for x in range(4, 100, 10) for y in range(4, 80, 10) if ((x - 49.5) / 30) ** 2 + ((y - 39.5) / 16) ** 2 < 0.65]
    ${positions}    ${zoom}=    Get Screen Positions    ${{[(x + 0.5, y + 0.5) for x, y, angle in $vectors]}}
    ${center}    ${zoom}=    Get Screen Positions    ${{[(50, 40)]}}
    Overlays Should Be Drawn    radio    ${positions}    ${{[angle for x, y, angle in $vectors]}}    ${center}[0]    ${{30 * $zoom}}    ${{16 * $zoom}}    0
    Load Generated Image    optical.fits    Append Image    Append
    Set Matching Reference    1    Set as spatial reference
    Click Matching Button    0    XY
    Zoom Image To Fit
    # the north is 30 degrees to the right in the optical image
    ${pixels}=    Evaluate    [(50 + 0.8 * ($cos * (x - 49.5) + $sin * (y - 39.5)), 40 + 0.8 * (-$sin * (x - 49.5) + $cos * (y - 39.5))) for x, y, angle in $vectors]
    ${positions}    ${zoom}=    Get Screen Positions    ${pixels}
    ${center}    ${zoom}=    Get Screen Positions    ${{[(50, 40)]}}
    Overlays Should Be Drawn    optical    ${positions}    ${{[angle - 30 for x, y, angle in $vectors]}}    ${center}[0]    ${{24 * $zoom}}    ${{12.8 * $zoom}}    30
    [Teardown]    Teardown Load Image Test


HI Column Density From Moment Image
    [Documentation]    The column density of neutral hydrogen comes from a moment 0 image that is saved and multiplied by a large constant in image arithmetic. Its
    ...                values are close to 1E21 per cm^2. The contours of 1E20 and 1E21 are ellipses.
    [Setup]    Setup Generated Image Test
    Create File    ${PRIVATE_HOME}/${CONFIG}/preferences.json
    ...    {"version": 2, "telemetryConsentShown": true, "telemetryMode": "none", "colormap": "greys", "contourThickness": 3}
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    # the maximum of the integral is 0.4 Jy/beam km/s, and a half of it is on an ellipse with the radii 20 and 12 pixels
    ${galaxy}=    Set Variable    np.exp(-np.log(2) * (((x - 50) / 20) ** 2 + ((y - 40) / 12) ** 2))
    Create FITS File    ${TEST_FOLDER}/hi.fits    -32    0.04 * (abs(np.indices(x.shape)[0] - 19.5) < 5) * ${galaxy}    100    80    41    &{SKY_IMAGE_HEADER}    &{BEAM}
    ...    &{{{**$VELOCITY_AXIS, 'RESTFRQ': 1420405751.768}}}
    Load Generated Image    hi.fits
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Dock Spectral Profiler
    Click Element    ${STAGE}
    Open Moment Generator
    Select Moments    integrated
    Generate Moments
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    hi.fits.moment.integrated
    Open File Browser    Save Image
    Save Image    mom0.fits
    # the factor for Jy/beam km/s and a beam in arcsec
    Load Expression    1.106E24*"mom0.fits"/(14.4*14.4)
    ${density}=    Set Variable    1.106e24 / 14.4 ** 2 * a.astype(float).sum(axis=0)
    Cursor Values Should Be    ${density}    folder=${TEST_FOLDER}    a=hi.fits
    Click Element    id:StatisticsWidgetButton
    ${expected}=    Get Statistics Of Pixels    ${density}    ${EMPTY}    a=${TEST_FOLDER}/hi.fits
    Statistics Should Have Numbers    @{expected}
    Click Element    data:testid:stats-0-header-close-button
    Show Contours    1E20,1E21    color=0000FF
    Zoom Image To Fit
    Mouse Over    data:testid:image-view-header-title
    Sleep    1
    Capture Element Screenshot    ${STAGE}    ${TEST_FOLDER}/density.png
    ${center}    ${zoom}=    Get Screen Positions    ${{[(50, 40)]}}
    @{ellipses}=    Create List
    FOR    ${level}    IN    1E20    1E21
        ${radius}=    Evaluate    math.sqrt(math.log2(1.106e24 / 14.4 ** 2 * 0.4 / ${level}))    modules=math
        ${ellipse}=    Get Ellipse Path    @{center}[0]    ${{20 * $radius * $zoom}}    ${{12 * $radius * $zoom}}
        Append To List    ${ellipses}    ${ellipse}
    END
    Color Should Follow Paths    ${TEST_FOLDER}/density.png    0,0,255    ${ellipses}    tolerance=3
    [Teardown]    Teardown Load Image Test


Velocity Contours On Integrated Intensity
    [Documentation]    The moments 0 and 1 of a rotating disk are generated for a range of velocities, which leaves out a cloud in front of it. The contours of the
    ...                velocity field are drawn on the image of the integrated intensity.
    [Setup]    Setup Generated Image Test
    Create File    ${PRIVATE_HOME}/${CONFIG}/preferences.json
    ...    {"version": 2, "telemetryConsentShown": true, "telemetryMode": "none", "colormap": "greys", "contourThickness": 3}
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    # the velocity is 1000 km/s at x = 50 and changes by 0.2 km/s per pixel. The cloud is brighter, and has 1035 km/s
    ${channel}=    Set Variable    np.indices(x.shape)[0]
    ${disk}=    Set Variable    np.exp(-(${channel} - 20 - 0.2 * (x - 50)) ** 2 / 8) * np.exp(-((x - 50) ** 2 + (y - 40) ** 2) / 900)
    Create FITS File    ${TEST_FOLDER}/disk.fits    -32    0.01 * ${disk} + 0.1 * np.exp(-(${channel} - 55) ** 2 / 4) * np.exp(-((x - 35) ** 2 + (y - 45) ** 2) / 200)
    ...    100    80    61    &{SKY_IMAGE_HEADER}    &{BEAM}    &{{{**$VELOCITY_AXIS, 'CRVAL3': 980000.0, 'RESTFRQ': 1420405751.768}}}
    Load Generated Image    disk.fits
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Dock Spectral Profiler
    Click Element    ${STAGE}
    Open Moment Generator
    Select Moments    integrated    weighted_coord
    Set Moment Range    spectral    980    1020
    Generate Moments
    Matching Should Be    XY=reference,matched,matched
    FOR    ${index}    ${moment}    IN    1    integrated    2    weighted_coord
        Select Image In List    ${index}
        Wait Until Element Contains    ${VIEWER_TAB_TITLE}    disk.fits.moment.${moment}
        ${row}    ${column}=    Get Values In Moment Image    ${TEST_FOLDER}/disk.fits    ${moment}    35    45    channels=${{[0, 40]}}
        Create Point Region    35    45
        Profile Of Active Image Should Be    X    ${row}    ${{0.01 if $moment == 'weighted_coord' else 1e-5}}
        Delete All Regions
    END
    Show Contours    994,1000,1006    color=0000FF
    Select Image In List    1
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    disk.fits.moment.integrated
    Zoom Image To Fit
    Mouse Over    data:testid:image-view-header-title
    Sleep    1
    Capture Element Screenshot    ${STAGE}    ${TEST_FOLDER}/disk.png
    # the lines of the same velocity are vertical
    ${lines}    ${zoom}=    Get Screen Positions    ${{[(x, y) for y in (25, 40, 55) for x in (20, 50, 80, 0, 99)]}}
    FOR    ${line}    IN    ${lines}[:5]    ${lines}[5:10]    ${lines}[10:]
        Color Should Cross Line At    ${TEST_FOLDER}/disk.png    row ${{round($line[0][1])}}    0,0,255    ${{[x for x, y in $line[:3]]}}    ${line}[3][0]    ${line}[4][0]
        ...    width=3
    END
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Dock Spectral Profiler
    [Documentation]    Dock the widget next to the region list, so that it does not cover the image.
    Drag And Drop    id:SpectralProfilerButton    data:testid:region-list-0-header-title
    Wait Until Page Contains Element    ${SPECTRAL_PROFILER_PLOT}

Rotation Measure At Position Should Be
    [Documentation]    Compare the polarization angles of the first hypercube with the ones from the values of Q and U. Return the slope of the angle against the
    ...                square of the wavelength in rad/m^2.
    [Arguments]    ${x}    ${y}    ${frequencies}    ${q}    ${u}
    Create Point Region    ${x}    ${y}
    Click Element    id:StokesAnalysisWidgetButton
    Wait Until Page Contains Element    ${STOKES_TITLE}
    Click Element    ${STOKES_SETTINGS_BUTTON}
    Select From List By Label    ${STOKES_COORDINATE_DROPDOWN}    Vacuum wavelength (m^2)
    Click Element    ${STOKES_SETTINGS_CLOSE_BUTTON}
    ${squares}    ${angles}=    Wait Until Keyword Succeeds    15s    0.5s    Exported Polarization Angles Should Be    ${frequencies}    ${q}    ${u}
    ${rotation_measure}=    Get Rotation Measure    ${squares}    ${angles}
    Click Element    data:testid:stokes-0-header-close-button
    RETURN    ${rotation_measure}

Exported Polarization Angles Should Be
    [Arguments]    ${frequencies}    ${q}    ${u}
    Empty Directory    ${DOWNLOAD_FOLDER}
    Export Data Of Stokes Plot    pa
    ${files}=    Wait Until Keyword Succeeds    5s    0.2s    Number Of Downloads Should Be    1    *.tsv
    ${content}=    Get File    ${DOWNLOAD_FOLDER}/${files}[0]
    Log    ${content}
    ${data}=    Evaluate    [[float(value) for value in line.split('\\t')] for line in $content.splitlines() if not line.startswith('#')]
    ${squares}    ${angles}=    Evaluate    [row[0] for row in $data], [row[1] for row in $data]
    Numbers Should Be Close    ${squares}    ${{[(299792458 / frequency) ** 2 for frequency in $frequencies]}}    1e-6
    Values Should Match    ${angles}    ${{[math.degrees(math.atan2(*pair)) / 2 for pair in zip($u, $q)]}}    0.001
    RETURN    ${squares}    ${angles}

Overlays Should Be Drawn
    [Documentation]    Check the directions of the red vectors at positions in pixels of the screen, and that the blue contour is an ellipse. The angles of the
    ...                vectors are counterclockwise from the top, and the one of the ellipse is clockwise. The vectors cover small parts of the contour.
    [Arguments]    ${name}    ${positions}    ${angles}    ${center}    ${radius_x}    ${radius_y}    ${ellipse_angle}
    Mouse Over    data:testid:image-view-header-title
    Sleep    1
    Capture Element Screenshot    ${STAGE}    ${TEST_FOLDER}/${name}.png
    ${ellipse}=    Get Ellipse Path    @{center}    ${radius_x}    ${radius_y}    ${ellipse_angle}
    Run Keyword And Continue On Failure    Color Should Follow Paths    ${TEST_FOLDER}/${name}.png    0,0,255    ${{[$ellipse]}}    tolerance=4
    ${vectors}=    Evaluate    [(*position, angle) for position, angle in zip($positions, $angles)]
    Run Keyword And Continue On Failure    Vectors Should Have Angles    ${TEST_FOLDER}/${name}.png    255,0,0    ${vectors}    tolerance=5
