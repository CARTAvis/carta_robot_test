*** Settings ***
Documentation     Check cube histogram calculations
...               The tests from "Clip Values Of Cube Histogram" on use generated images, and compare the clip values with a calculation.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/HistogramLibrary.py


*** Variables ***
# the mean and the width of the histogram depend on the channel c and the polarization s
${CUBE}    (lambda s, c: np.random.default_rng(1).normal(0, 1, x.shape) * (1 + c) + 10 * (1 + s) * (1 + c))(*np.indices(x.shape)[:2])
# sky coordinates with pixels of 0.5 arcsec
&{HEADER}    CTYPE1='RA---SIN'    CRVAL1=150.0    CRPIX1=61.0    CDELT1=-0.000138888888889    CUNIT1='deg'
...    CTYPE2='DEC--SIN'    CRVAL2=40.0    CRPIX2=51.0    CDELT2=0.000138888888889    CUNIT2='deg'    BUNIT='Jy/beam'
&{CUBE_HEADER}    &{HEADER}    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E6    CUNIT3='Hz'
...    CTYPE4='STOKES'    CRVAL4=1.0    CRPIX4=1.0    CDELT4=1.0

*** Test Cases ***
Request Cube Histogram
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.fits
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.0950858666347767
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.6745078593480897
    Click Element    ${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}
    Click Element    //*[contains(text(), "Per-cube")]
    Click Element    //*[contains(text(), "OK")]
    Wait Until Page Does Not Contain    Calculating cube histogram    timeout=10
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -2.521146852663114
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    6.420911069399297
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    per-cube_histogram_${key}.png
    Click Element    ${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}
    Click Element    //*[contains(text(), "Per-channel")]
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.0950858666347767
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.6745078593480897
    Capture Element Screenshot    ${VIEWER_DIV}    per-channel_histogram_${key}.png
    PNG Images Should Be Different    per-cube_histogram_${key}.png    per-channel_histogram_${key}.png
    Click Element    ${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}
    Click Element    //*[contains(text(), "Per-cube")]
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -2.521146852663114
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    6.420911069399297            
    Remove Files    per-cube_histogram_${key}.png    per-channel_histogram_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Request Stokes Cube Histogram
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.fits
    Mouse Over    ${VIEWER_DIV}
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.0950858666347767
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.6745078593480897
    Click Element    ${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}
    Click Element    //*[contains(text(), "Per-cube")]
    Click Element    //*[contains(text(), "OK")]
    Wait Until Page Does Not Contain    Calculating cube histogram    timeout=10
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -2.521146852663114
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    6.420911069399297
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    per-cube_histogram_${key}.png
    Click Element    ${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}
    Click Element    //*[contains(text(), "Per-channel")]
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.0950858666347767
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.6745078593480897
    Capture Element Screenshot    ${VIEWER_DIV}    per-channel_histogram_${key}.png
    PNG Images Should Be Different    per-cube_histogram_${key}.png    per-channel_histogram_${key}.png
    Click Element    ${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}
    Click Element    //*[contains(text(), "Per-cube")]
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -2.521146852663114
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    6.420911069399297            
    Remove Files    per-cube_histogram_${key}.png    per-channel_histogram_${key}.png
    # test workspace snapshot
    Test Workspace Snapshot
    [Teardown]    Kill carta_backend And Close Browser


Request HDF5 Cube Histogram
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.hdf5
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.02200994330457944
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.021808325930004945
    Click Element    ${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}
    Click Element    //*[contains(text(), "Per-cube")]
    Wait Until Page Does Not Contain    Calculating cube histogram    timeout=1
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.055519239840650936
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.12933487483421768
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    per-cube_histogram_${key}.png
    Click Element    ${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}
    Click Element    //*[contains(text(), "Per-channel")]
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.02200994330457944
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.021808325930004945
    Capture Element Screenshot    ${VIEWER_DIV}    per-channel_histogram_${key}.png
    PNG Images Should Be Different    per-cube_histogram_${key}.png    per-channel_histogram_${key}.png
    Click Element    ${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}
    Click Element    //*[contains(text(), "Per-cube")]
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.055519239840650936
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.12933487483421768          
    Remove Files    per-cube_histogram_${key}.png    per-channel_histogram_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Cancel Cube Histogram Request And Rerequest
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.fits
    Click Element    ${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}
    Click Element    //*[contains(text(), "Per-cube")]
    Click Element    //*[contains(text(), "OK")]
    Wait Until Page Contains    Calculating cube histogram    timeout=5
    Sleep    1
    Click Element    //*[contains(text(), "Cancel")]
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.0950858666347767
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.6745078593480897
    Click Element    ${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}
    Click Element    //*[contains(text(), "Per-cube")]
    Click Element    //*[contains(text(), "OK")]
    Wait Until Page Does Not Contain    Calculating cube histogram    timeout=10
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -2.521146852663114
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    6.420911069399297            
    [Teardown]    Kill carta_backend And Close Browser


Clip Values Of Cube Histogram
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    ${CUBE}    60    50    4    1    &{CUBE_HEADER}
    Load Generated Image    cube.fits
    Clip Values Should Be Percentiles    cube.fits    image[0, 0]
    # the question can be answered with no
    Select Histogram Mode    Per-cube    answer=Cancel
    Histogram Mode Should Be    Per-channel
    Clip Values Should Be Percentiles    cube.fits    image[0, 0]
    Select Histogram Mode    Per-cube    answer=OK
    FOR    ${percentage}    IN    90    99.5    99.9
        Click Element    data:testid:clip-button-${percentage}
        Clip Values Should Be Percentiles    cube.fits    image[0]    ${percentage}
    END
    # all channels have the same clip values
    Go To Channel    2
    Histogram Mode Should Be    Per-cube
    Clip Values Should Be Percentiles    cube.fits    image[0]
    # there is no question after the calculation
    Select Histogram Mode    Per-channel
    Clip Values Should Be Percentiles    cube.fits    image[0, 2]
    Select Histogram Mode    Per-cube
    Clip Values Should Be Percentiles    cube.fits    image[0]
    [Teardown]    Teardown Load Image Test

Cube Histogram After Polarization Change
    [Documentation]    The histogram is for one polarization, so another one starts with the histogram of the channel.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    ${CUBE}    60    50    4    2    &{CUBE_HEADER}
    Load Generated Image    cube.fits
    Select Histogram Mode    Per-cube    answer=OK
    Clip Values Should Be Percentiles    cube.fits    image[0]
    Show Widget    animator-0
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Clip Values Should Be Percentiles    cube.fits    image[1, 0]
    Histogram Mode Should Be    Per-channel
    Select Histogram Mode    Per-cube    answer=OK
    Clip Values Should Be Percentiles    cube.fits    image[1]
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    Clip Values Should Be Percentiles    cube.fits    image[0, 0]
    Histogram Mode Should Be    Per-channel
    Select Histogram Mode    Per-cube    answer=OK
    Clip Values Should Be Percentiles    cube.fits    image[0]
    [Teardown]    Teardown Load Image Test

Cube Histogram Of Special Images
    [Documentation]    One channel of the cube is empty. An image with one channel has no cube histogram.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/empty_channel.fits    -32    np.where(abs(np.indices(x.shape)[1] - 1) < 0.5, np.nan, ${CUBE})    60    50    4    1    &{CUBE_HEADER}
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    np.random.default_rng(1).normal(0, 1, x.shape)    60    50    &{HEADER}
    Load Generated Image    empty_channel.fits
    Select Histogram Mode    Per-cube    answer=OK
    Clip Values Should Be Percentiles    empty_channel.fits    image[0]
    Go To Channel    1
    Clip Values Should Be Percentiles    empty_channel.fits    image[0]
    Load Generated Image    image.fits
    Clip Values Should Be Percentiles    image.fits    image
    Page Should Not Contain Element    ${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}
    [Teardown]    Teardown Load Image Test

Cube Histogram Of Several Images And Workspace
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/first.fits    -32    ${CUBE}    60    50    4    1    &{CUBE_HEADER}
    Create FITS File    ${TEST_FOLDER}/second.fits    -32    -2 * (${CUBE})    50    40    3    1    &{CUBE_HEADER}
    Load Generated Image    first.fits
    Select Histogram Mode    Per-cube    answer=OK
    Click Element    data:testid:clip-button-99
    Clip Values Should Be Percentiles    first.fits    image[0]    99
    Load Generated Image    second.fits    item=Append Image    button=Append
    Select Image In List    1
    Images Have Their Own Histogram Mode
    Save Workspace And Reload Page    tmp_cube_histogram
    Load Generated Image    first.fits
    Load Workspace    cube_histogram
    Images Should Be    first.fits    second.fits    active=first.fits
    Images Have Their Own Histogram Mode
    [Teardown]    Teardown Load Image Test

Clip Values Of All Pixels
    [Documentation]    With 100%, the clip values are the minimum and the maximum of the pixels.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    ${CUBE}    60    50    4    1    &{CUBE_HEADER}
    Load Generated Image    cube.fits
    Click Element    data:testid:clip-button-100
    Run Keyword And Continue On Failure    Clip Values Should Be Percentiles    cube.fits    image[0, 0]    100
    Select Histogram Mode    Per-cube    answer=OK
    Clip Values Should Be Percentiles    cube.fits    image[0]    100
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Select Histogram Mode
    [Documentation]    Select "Per-cube" or "Per-channel". Without an answer, there must not be a question.
    [Arguments]    ${mode}    ${answer}=${None}
    Click Element    ${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}
    Click Element    //*[contains(@class, "bp6-menu")]//*[normalize-space(text())="${mode}"]
    ${alert}=    Set Variable    //*[contains(@class, "bp6-alert") and contains(., "Calculating a cube histogram may take a long time")]
    IF    $answer
        Wait Until Page Contains Element    ${alert}
        Sleep    0.3
        Click Element    ${alert}//button[normalize-space()="${answer}"]
    ELSE
        Sleep    0.5
    END
    Wait Until Page Does Not Contain Element    ${alert}

Histogram Mode Should Be
    [Arguments]    ${mode}
    Element Text Should Be    ${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}    ${mode}

Clip Values Should Be Percentiles
    [Documentation]    Compare the clip values with the percentiles of the histogram of the pixels.
    [Arguments]    ${file}    ${pixels}    ${percentage}=99.9
    Wait Until Keyword Succeeds    8s    0.3s    Clip Values Should Be Now    ${TEST_FOLDER}/${file}    ${pixels}    ${percentage}

Clip Values Should Be Now
    [Arguments]    ${path}    ${pixels}    ${percentage}
    ${minimum}=    Get Value    ${RENDER_CONFIG_CLIP_MIN_CUBE}
    ${maximum}=    Get Value    ${RENDER_CONFIG_CLIP_MAX_CUBE}
    Clip Values Should Be    ${{[$minimum, $maximum]}}    ${path}    ${pixels}    ${percentage}

Go To Channel
    [Documentation]    Go from the first channel to another one.
    [Arguments]    ${channel}
    Show Widget    animator-0
    Repeat Keyword    ${channel}    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10

Images Have Their Own Histogram Mode
    [Documentation]    The first image uses the histogram of the cube, and the second one that of the channel.
    Select Image In List    1
    Clip Values Should Be Percentiles    second.fits    image[0, 0]
    Histogram Mode Should Be    Per-channel
    Select Image In List    0
    Clip Values Should Be Percentiles    first.fits    image[0]    99
    Histogram Mode Should Be    Per-cube
