*** Settings ***
Documentation     Fit single or multiple 2D Gaussian functions to an image
...               The tests from "Fit Known Gaussians" on use generated images, and compare the results with the known parameters.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/FittingLibrary.py
Suite Setup       Use Private Download Folder
Suite Teardown    Remove Private Download Folder


*** Variables ***
# x and y of the center, amplitude, FWHM of the major and the minor axis, and the position angle
@{GAUSSIAN}    ${{[50.3, 60.7, 2, 20, 10, 30]}}
# a row of the dialog. Replace LABEL with the start of its label
${FITTING_ROW}    //*[contains(@class, "fitting-dialog")]//*[contains(@class, "bp6-form-group")][label[starts-with(normalize-space(), "LABEL")]]
${FITTING_REGION}    ${{$FITTING_ROW.replace('LABEL', 'Region')}}//select
${BACKGROUND_LOCK}    ${{$FITTING_ROW.replace('LABEL', 'Background')}}//a[contains(@class, "lock-button")]
${DELETE_COMPONENT}    ${{$FITTING_ROW.replace('LABEL', 'Components')}}//*[@data-icon="trash"]/..


*** Test Cases ***
Single Gaussian Fitting With Smart Angular Unit
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    small_gaussian.fits
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    # manual fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    11.42
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    12.46
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    0.5
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    4
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    5
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    0
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10

    Set Selenium Speed    0
    ${result}=    Get Text    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}
    ${log}=    Get Fitting Log
    # the pixels are 2 arcmin wide, and the image has no noise
    Fit Should Be    ${result}    ${INITIAL_IMAGE_FOLDER}/small_gaussian.fits    ${{[[12, 12, 1, 5, 5, 0]]}}    x_size=120    y_size=120    beam=25    tolerance=0.001
    ...    distance=0.01
    Fit Should Be Least Squares    ${log}    ${INITIAL_IMAGE_FOLDER}/small_gaussian.fits    ${{[[11.42, 12.46, 0.5, 4, 5, 0]]}}
    Fitting Result Should Have Units    ${result}    s    arcsec    Jy/beam    arcmin    arcmin    deg    Jy
    Should Contain    ${result}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    FOR    ${text}    IN    Image: small_gaussian.fits    Region: entire image    Gaussian fitting with 1 component(s)
    ...    summary from method 'trust-region/levenberg-marquardt':    Jacobian evaluations \= 0    reason for stopping  \= small step size
    ...    Background${SPACE*6}\= 0.000000000000e+0 (Jy/beam) (fixed)
        Should Contain    ${log}    ${text}
    END
    Should Match Regexp    ${log}    number of iterations = [1-9]\\d*\nfunction evaluations = [1-9]\\d*\n

    [Teardown]    Kill carta_backend And Close Browser

Triple Gaussian Fitting
    [Documentation]    This test fails because of an issue of CARTA: the backend rounds the residuals to 32-bit numbers, so the fit stops too early.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    Gaussian_triple.fits
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    # manual fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    128
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    129
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    0.01
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    10
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    6
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    36
    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    135
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    135
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    0.01
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    4
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    9
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    40
    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    139
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    120
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    0.01
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    9
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    9
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    0    
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    ${log}=    Get Fitting Log
    @{start}=    Evaluate    [[128, 129, 0.01, 10, 6, 36], [135, 135, 0.01, 4, 9, 40], [139, 120, 0.01, 9, 9, 0]]
    Run Keyword And Continue On Failure    Fit Should Be Least Squares    ${log}    ${INITIAL_IMAGE_FOLDER}/Gaussian_triple.fits    ${start}
    # generate fitting results as ellipse regions
    Mouse Over    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}
    Click Element    //*[@id="bp6-tab-panel_fittingResultTabs_0"]/pre/div[2]/span[1]/a
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    ${components}=    Get Logged Results    ${log}
    Regions Of Fit Should Be    ${{[[value for value, _ in component] for component in $components]}}    0.01    0.01
    # deselect the region
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Click Element At Coordinates    ${VIEWER_DIV}    0    100
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Sleep    1

    # test workspace snapshot
    Test Workspace Snapshot
    
    [Teardown]    Kill carta_backend And Close Browser

FOV Image Fitting
    [Documentation]    This test fails because of an issue of CARTA: the backend rounds the residuals to 32-bit numbers, so the fit stops too early.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    double.miriad
    # zoom in the image with the zoom in button
    Mouse Over    ${VIEWER_DIV}
    Repeat Keyword    3    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    # manual fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    487
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    520
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    6
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    20
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    14
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    0
    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    499
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    527
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    10
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    20
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    8
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    38
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    ${result}=    Get Text    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}
    ${log}=    Get Fitting Log
    @{start}=    Evaluate    [[487, 520, 6, 20, 14, 0], [499, 527, 10, 20, 8, 38]]
    Run Keyword And Continue On Failure    Fit Should Be Least Squares    ${log}    ${INITIAL_IMAGE_FOLDER}/double.miriad    ${start}    box=${{[511.5, 511.5, 203.650118, 128, 0]}}
    # the result is the same in world coordinates
    ${components}=    Get Logged Results    ${log}
    Fit Should Be    ${result}    ${INITIAL_IMAGE_FOLDER}/double.miriad    ${{[[value for value, _ in component] for component in $components]}}    x_size=0.4    y_size=0.4    beam=0
    Fitting Result Should Have Units    ${result}    s    arcsec    Jy/pixel    arcsec    arcsec    deg    Jy
    Click Element    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB_TITLE}
    Sleep    1
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Image: double.miriad
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Region: field of view
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    rotbox[[511.500000pix, 511.500000pix], [203.650118pix, 128.000000pix], 0.000000deg]
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    rotbox(wcs:FK5)[[0:00:00.0153959990, 29:59:59.7999999385], [81.4600472813", 51.2000000000"], 0.000000deg]
    [Teardown]    Kill carta_backend And Close Browser


FOV Matched Image Fitting
    [Documentation]    This test fails because of an issue of CARTA: the backend rounds the residuals to 32-bit numbers, so the fit stops too early.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    double.miriad
    Append Image    double_bin2_gal.miriad
    # match double_bin2_gal.miriad to double.miriad with the XY button in the image list widget
    Click Element    ${IMAGE_LIST_SECOND_MATCHING_XY}
    # zoom in the image with the zoom in button
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    ${VIEWER_10_ZOOM_TO_FIT_BUTTON}
    Repeat Keyword    3    Click Element    ${VIEWER_10_ZOOM_IN_BUTTON}
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    # manual fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    243
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    257
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    7
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    7
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    5
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    0
    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    248
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    261
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    10
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    10
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    4
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    44
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    ${result}=    Get Text    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}
    ${log}=    Get Fitting Log
    @{start}=    Evaluate    [[243, 257, 7, 7, 5, 0], [248, 261, 10, 10, 4, 44]]
    Run Keyword And Continue On Failure    Fit Should Be Least Squares    ${log}    ${INITIAL_IMAGE_FOLDER}/double_bin2_gal.miriad    ${start}    box=${{[255.5, 255.5, 77.124482, 110.964816, 13.442261]}}
    # the result is the same in world coordinates
    ${components}=    Get Logged Results    ${log}
    Fit Should Be    ${result}    ${INITIAL_IMAGE_FOLDER}/double_bin2_gal.miriad    ${{[[value for value, _ in component] for component in $components]}}    x_size=0.8    y_size=0.8    beam=0
    Fitting Result Should Have Units    ${result}    arcsec    arcsec    Jy/pixel    arcsec    arcsec    deg    Jy
    Click Element    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB_TITLE}
    Sleep    1
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Image: double_bin2_gal.miriad
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Region: field of view
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    rotbox[[255.500000pix, 255.500000pix], [77.124482pix, 110.964816pix], 13.442261deg]
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    rotbox(wcs:GALACTIC)[[109.8581469935deg, -31.5624932445deg], [61.6995858783", 88.7718531514"], 13.442261deg]
    
    Scroll Element Into View    //*[@id="root"]/div/div[15]/div/div[1]/div[3]/div/div[3]/div[1]/div/div[1]/div/div/div[1]/div/div

    # test workspace snapshot
    Test Workspace Snapshot
    [Teardown]    Kill carta_backend And Close Browser


Generation Of Model And Residual Images After Fitting
    [Documentation]    This test fails because of an issue of CARTA: the backend rounds the residuals to 32-bit numbers, so the fit stops too early.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    cluster_00512.fits
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    # manual fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    256
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    256
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    1
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    100
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    100
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    0
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    ${log}=    Get Fitting Log
    Run Keyword And Continue On Failure    Fit Should Be Least Squares    ${log}    ${INITIAL_IMAGE_FOLDER}/cluster_00512.fits    ${{[[256, 256, 1, 100, 100, 0]]}}
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    # check the filenames of appended model and residule images
    Element Should Contain    ${IMAGE_LIST_FIRST_IMAGE_NAME}    cluster_00512.fits
    Element Should Contain    ${IMAGE_LIST_SECOND_IMAGE_NAME}    cluster_00512_model.fits
    Element Should Contain    ${IMAGE_LIST_THIRD_IMAGE_NAME}    cluster_00512_residual.fits
    # model and residual images are automatically matched to the reference image
    # zoom in and move the mouse to the center of a pixel, since the images could have different pixels at a border
    Mouse Over    css:#image-panel-0-0 .region-stage
    Repeat Keyword    3    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Perform Mouse Actions    css:#image-panel-0-0 .region-stage    .move_to_element_with_offset($element, 22, 9).move_by_offset(1, 0)
    Sleep    0.5
    Click Element    ${CURSOR_INFO_WIDGET_BUTTON}
    ${positions}=    Create List
    ${values}=    Create List
    FOR    ${row}    IN RANGE    3
        ${value}=    Get Text    data:testid:simple-table-${row}-1
        ${position}=    Get Text    data:testid:simple-table-${row}-4
        Append To List    ${values}    ${{float($value.split()[0])}}
        Append To List    ${positions}    ${{[round(float(number)) for number in re.findall(r'-?[0-9.]+', $position)[:2]]}}
    END
    Should Be Equal    ${positions}[1]    ${positions}[0]
    Should Be Equal    ${positions}[2]    ${positions}[0]
    ${data}=    Get Values At Positions    ${positions}[:1]    a    a=${INITIAL_IMAGE_FOLDER}/cluster_00512.fits
    Numbers Should Be Close    ${values}[:1]    ${data}
    ${components}=    Get Logged Results    ${log}
    ${model}=    Gaussian    ${{[[value for value, _ in $components[0]]]}}
    ${expected}=    Evaluate    eval($model, {'np': numpy, 'x': $positions[0][0], 'y': $positions[0][1]})    modules=numpy
    Numbers Should Be Close    ${values}[1:2]    ${{[$expected]}}
    Values Should Match    ${values}[2:]    ${{[$data[0] - $expected]}}    2e-4
    Click Element    ${CURSOR_INFO_WIDGET_CLOSE_BUTTON}
    # with a model image only
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    Click Element    ${IMAGE_FITTING_DIALOG_RESIDUAL_TOGGLE}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    # check the filename of the appended model image
    Element Should Contain    ${IMAGE_LIST_SECOND_IMAGE_NAME}    cluster_00512_model.fits
    Page Should Not Contain Element    ${IMAGE_LIST_THIRD_IMAGE_NAME}
    # with a residual image only
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    Click Element    ${IMAGE_FITTING_DIALOG_RESIDUAL_TOGGLE}
    Click Element    ${IMAGE_FITTING_DIALOG_MODEL_TOGGLE}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    # check the filename of the appended residual image
    Element Should Contain    ${IMAGE_LIST_SECOND_IMAGE_NAME}    cluster_00512_residual.fits
    Page Should Not Contain Element    ${IMAGE_LIST_THIRD_IMAGE_NAME}
    # without generated model and residual images
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    Click Element    ${IMAGE_FITTING_DIALOG_RESIDUAL_TOGGLE}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    # check the filename of loaded images
    Element Should Contain    ${IMAGE_LIST_FIRST_IMAGE_NAME}    cluster_00512.fits
    Page Should Not Contain Element    ${IMAGE_LIST_SECOND_IMAGE_NAME}
    Page Should Not Contain Element    ${IMAGE_LIST_THIRD_IMAGE_NAME}
    [Teardown]    Kill carta_backend And Close Browser


Fitting With Cancellation
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    spire500_ext.fits
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    # manual fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    361
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    454
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    100
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    100
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    100
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    0
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Contains    Image fitting processing
    Sleep    0.02
    Click Element    //*[contains(text(), "Cancel")]
    Element Should Be Enabled    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    # try to fit again and cancel again
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Contains    Image fitting processing
    Sleep    0.02
    Click Element    //*[contains(text(), "Cancel")]
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    # check entries in the image list widget
    Element Should Contain    ${IMAGE_LIST_FIRST_IMAGE_NAME}    spire500_ext.fits
    Page Should Not Contain Element    ${IMAGE_LIST_SECOND_IMAGE_NAME}
    # try to fit again and let it finish
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=40
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    # check the filenames of appended model and residule images
    Element Should Contain    ${IMAGE_LIST_FIRST_IMAGE_NAME}    spire500_ext.fits
    Element Should Contain    ${IMAGE_LIST_SECOND_IMAGE_NAME}    spire500_ext_model.fits
    Element Should Contain    ${IMAGE_LIST_THIRD_IMAGE_NAME}    spire500_ext_residual.fits
    [Teardown]    Kill carta_backend And Close Browser

Fitting With One Gaussian Having Fixed Parameters
    [Documentation]    This test fails because of an issue of CARTA: the backend rounds the residuals to 32-bit numbers, so the fit stops too early.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    dice_one.fits
    Open Image Fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Fill Start Values    45    55    1    20    12    45
    Set Selenium Speed    0
    @{start}=    Evaluate    [[45, 55, 1, 20, 12, 45]]
    # the parameters that are locked. The others are free
    FOR    ${locked}    IN    x y    amplitude    major minor    angle    x y amplitude    x y major minor    x y angle
    ...    amplitude major minor    amplitude angle    major minor angle    x y amplitude major minor    x y major minor angle
    ...    x y amplitude angle    amplitude major minor angle
        ${names}=    Split String    ${locked}
        Lock Parameters    @{names}
        ${result}=    Fit Image
        ${log}=    Get Fitting Log
        Run Keyword And Continue On Failure    Fit Should Be Least Squares    ${log}    ${INITIAL_IMAGE_FOLDER}/dice_one.fits    ${start}    ${{[$names]}}
        Fitting Result Should Have Locks    ${result}    ${{[$names]}}
    END
    Set Selenium Speed    ${DELAY}
    # with all parameters locked
    Lock Parameters    x    y    amplitude    major    minor    angle
    Mouse Over   ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    #Sleep    1
    Page Should Not Contain    Clear existing fitting results and fit the current channel of the image
    [Teardown]    Kill carta_backend And Close Browser


Fitting With Multiple Gaussians Having Fixed Parameters
    [Documentation]    This test fails because of an issue of CARTA: the backend rounds the residuals to 32-bit numbers, so the fit stops too early.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    dice_four.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    # manual fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    35
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    75
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    1
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    15
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    10
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    0
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_Y_LOCK}    
    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    75
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    75
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    1
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    25
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    20
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    10
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    ${result}=    Get Text    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}
    ${log}=    Get Fitting Log
    @{start}=    Evaluate    [[35, 75, 1, 15, 10, 0], [75, 75, 1, 25, 20, 10]]
    @{locked}=    Evaluate    [['x', 'y'], ['major', 'minor']]
    Run Keyword And Continue On Failure    Fit Should Be Least Squares    ${log}    ${INITIAL_IMAGE_FOLDER}/dice_four.fits    ${start}    ${locked}
    Fitting Result Should Have Locks    ${result}    ${locked}

    Scroll Element Into View    //*[@id="root"]/div/div[15]/div/div[1]/div[3]/div/div[3]/div[1]/div/div[1]/div/div/div[1]/div/div
    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser



Automatic Triple Gaussian Fitting
    [Documentation]    This test fails because of an issue of CARTA: the backend rounds the residuals to 32-bit numbers, so the fit stops too early.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    Gaussian_triple.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    Repeat Keyword    2    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    # automatic fitting
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    ${log}=    Get Fitting Log
    @{start}=    Evaluate    [[128, 129, 0.01, 10, 6, 36], [135, 135, 0.01, 4, 9, 40], [139, 120, 0.01, 9, 9, 0]]
    Run Keyword And Continue On Failure    Fit Should Be Least Squares    ${log}    ${INITIAL_IMAGE_FOLDER}/Gaussian_triple.fits    ${start}    box=${{[127.5, 127.5, 203.650118, 128, 0]}}    is_generated=${True}
    # generate fitting results as ellipse regions
    Mouse Over    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}
    Click Element    //*[@id="bp6-tab-panel_fittingResultTabs_0"]/pre/div[2]/span[1]/a
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    ${components}=    Get Logged Results    ${log}
    Regions Of Fit Should Be    ${{[[value for value, _ in component] for component in $components]}}    0.01    0.01
    # deselect the region
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Click Element At Coordinates    ${VIEWER_DIV}    0    100
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Sleep    1

    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser

Fit Known Gaussians
    [Documentation]    The images are generated, so the parameters of the Gaussian components are known.
    [Setup]    Setup Image Fitting Test
    @{two}=    Evaluate    [[40, 60, 2, 14, 8, 30], [85, 40, 1.5, 10, 10, 0]]
    @{negative}=    Evaluate    [[50.3, 60.7, -2, 20, 10, -40]]
    Create Gaussian Image    ${TEST_FOLDER}/one.fits    ${GAUSSIAN}
    Create Gaussian Image    ${TEST_FOLDER}/two.fits    ${two}    BUNIT='Jy/pixel'    BMAJ=${None}    BMIN=${None}
    Create Gaussian Image    ${TEST_FOLDER}/negative.fits    ${negative}    BUNIT='K'    CTYPE1=${None}    CTYPE2=${None}
    Load Generated Image    one.fits
    Open Image Fitting
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/one.fits    ${GAUSSIAN}
    # start values that are not generated
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Fill Start Values    47    63    1    15    8    10
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/one.fits    ${GAUSSIAN}
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    # without sky coordinates and a flux
    Load Generated Image    negative.fits
    ${result}=    Fit Image
    Should Contain    ${result}    (px)
    Should Not Contain    ${result}    Integrated flux
    Fit Should Be    ${result}    ${None}    ${negative}    x_size=1    y_size=1    beam=${None}
    Load Generated Image    two.fits
    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/two.fits    ${two}    beam=0
    [Teardown]    Teardown Image Fitting Test

Fit Faint Gaussians
    [Documentation]    The noise is a tenth of the amplitude. This test fails because of an issue of CARTA: the backend rounds the residuals to
    ...                32-bit numbers, so the fit stops too early.
    [Setup]    Setup Image Fitting Test
    @{two}=    Evaluate    [[40, 60, 2, 14, 8, 30], [85, 40, 2, 20, 9, 100]]
    # without a beam, the uncertainties are the ones of independent pixels
    Create Gaussian Image    ${TEST_FOLDER}/faint.fits    ${two}    noise=0.2    BUNIT='Jy/pixel'    BMAJ=${None}    BMIN=${None}
    Load Generated Image    faint.fits
    Open Image Fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    @{start}=    Evaluate    [[37, 63, 1, 12, 9, 10], [88, 42, 1, 15, 11, 80]]
    Fill Start Values    @{start}[0]
    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    Fill Start Values    @{start}[1]
    Fit Image
    ${log}=    Get Fitting Log
    Run Keyword And Continue On Failure    Fit Should Be Least Squares    ${log}    ${TEST_FOLDER}/faint.fits    ${start}
    # the known values are within the uncertainties, which agree with the ones from the residuals of SciPy
    Uncertainties Should Be Realistic    ${log}    ${TEST_FOLDER}/faint.fits    ${two}    0.2
    [Teardown]    Teardown Image Fitting Test

Fit With Background
    [Setup]    Setup Image Fitting Test
    Create Gaussian Image    ${TEST_FOLDER}/background.fits    ${GAUSSIAN}    0.5
    Load Generated Image    background.fits
    Open Image Fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Fill Start Values    50    61    2.1    19    11    28
    Fill Fitting Field    Offset    0.5
    ${result}=    Fit Image
    Should Contain    ${result}    0.500000 (Jy/beam) (fixed)
    Fit Should Be    ${result}    ${TEST_FOLDER}/background.fits    ${GAUSSIAN}    background=0.5
    Fill Fitting Field    Offset    0.45
    ${result}=    Fit Image
    Should Contain    ${result}    0.450000 (Jy/beam) (fixed)
    # the background is one of the free parameters
    Click Element    ${BACKGROUND_LOCK}
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/background.fits    ${GAUSSIAN}    background=0.5
    Should Not Contain    ${result}    (fixed)
    [Teardown]    Teardown Image Fitting Test

Fit Free Background From Default Value
    [Documentation]    A least squares fit of the same image with scipy finds the right values from the same start values.
    [Setup]    Setup Image Fitting Test
    Create Gaussian Image    ${TEST_FOLDER}/background.fits    ${GAUSSIAN}    0.5
    Load Generated Image    background.fits
    Open Image Fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Fill Start Values    50    61    2.1    19    11    28
    Click Element    ${BACKGROUND_LOCK}
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/background.fits    ${GAUSSIAN}    background=0.5
    [Teardown]    Teardown Image Fitting Test

Fit With Each Solver
    [Setup]    Setup Image Fitting Test
    @{two}=    Evaluate    [[40, 60, 2, 14, 8, 30], [85, 40, 1.5, 12, 7, 80]]
    Create Gaussian Image    ${TEST_FOLDER}/two.fits    ${two}
    Load Generated Image    two.fits
    Open Image Fitting
    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    FOR    ${solver}    ${type}    IN    QR    0    SVD    3    Cholesky    1
        Select From List By Label    ${{$FITTING_ROW.replace('LABEL', 'Solver')}}//select    ${solver}
        ${value}=    Get Selected List Value    ${{$FITTING_ROW.replace('LABEL', 'Solver')}}//select
        Should Be Equal As Integers    ${value}    ${type}
        ${result}=    Fit Image
        Fit Should Be    ${result}    ${TEST_FOLDER}/two.fits    ${two}
    END
    [Teardown]    Teardown Image Fitting Test

Fit Image With Rectangular Pixels
    [Documentation]    The size of a pixel is 1 x 0.5 arcsec. The angular size of an axis depends on its direction.
    [Setup]    Setup Image Fitting Test
    FOR    ${angle}    IN    90    0
        @{component}=    Evaluate    [[60, 50, 2, 20, 10, ${angle}]]
        Create Gaussian Image    ${TEST_FOLDER}/angle_${angle}.fits    ${component}    CDELT1=${{-1 / 3600}}
        Load Generated Image    angle_${angle}.fits
        IF    ${angle} == 90    Open Image Fitting
        ${result}=    Fit Image
        Fit Should Be    ${result}    ${TEST_FOLDER}/angle_${angle}.fits    ${component}    x_size=1    beam=16
    END
    [Teardown]    Teardown Image Fitting Test

Model And Residual Images Of Fit
    [Documentation]    The residual image is the difference between the image and the model.
    [Setup]    Setup Image Fitting Test
    @{component}=    Evaluate    [[61, 48, 2, 50, 30, 30]]
    Create Gaussian Image    ${TEST_FOLDER}/image.fits    ${component}    0.3
    Load Generated Image    image.fits
    # all images have the same zoom level if they are not in panels
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Open Image Fitting    images=${True}
    Fill Fitting Field    Offset    0.3
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/image.fits    ${component}    background=0.3
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    Images Should Be    image.fits    image_model.fits    image_residual.fits    active=image.fits
    ${model}=    Gaussian    ${component}    0.3
    ${positions}    ${data}=    Get Cursor Values
    ${in_file}=    Get Values At Positions    ${positions}    a    a=${TEST_FOLDER}/image.fits
    Numbers Should Be Close    ${data}    ${in_file}
    Select Image In List    1
    ${model_positions}    ${values}=    Get Cursor Values
    Should Be Equal    ${model_positions}    ${positions}
    ${expected}=    Evaluate    [eval($model, {'np': numpy, 'x': x, 'y': y}) for x, y in $positions]    modules=numpy
    Values Should Match    ${values}    ${expected}    0.004
    Select Image In List    2
    ${residual_positions}    ${residuals}=    Get Cursor Values
    Should Be Equal    ${residual_positions}    ${positions}
    Values Should Match    ${residuals}    ${{[a - b for a, b in zip($data, $values)]}}    1e-4
    [Teardown]    Teardown Image Fitting Test

Fit Region Field Of View And Whole Image
    [Setup]    Setup Image Fitting Test
    @{two}=    Evaluate    [[40, 60, 2, 14, 8, 30], [85, 40, 1.5, 12, 7, 80]]
    Create Gaussian Image    ${TEST_FOLDER}/two.fits    ${two}
    Load Generated Image    two.fits
    Create Ellipse Region    85    40    15    12
    Open Image Fitting    images=${True}
    Select From List By Label    ${FITTING_REGION}    Region 1
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/two.fits    ${two}[1:]
    Fitting Log Should Contain    Region: Region 1    ellipse[[85.000000pix, 40.000000pix], [15.000000pix, 12.000000pix], 0.000000deg]
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    Size Of Images Should Be    two.fits=120 x 100    two_model.fits=25 x 31    two_residual.fits=25 x 31
    # the region has only one of the components, and the whole image both
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    Select From List By Label    ${FITTING_REGION}    Image
    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/two.fits    ${two}
    Fitting Log Should Contain    Region: entire image
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    Size Of Images Should Be    two.fits=120 x 100    two_model.fits=120 x 100    two_residual.fits=120 x 100
    # the field of view without the first component. A deleted region is replaced by the field of view
    Select Image In List    0
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    Select From List By Label    ${FITTING_REGION}    Region 1
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    Open Region Dialog From Region List    2
    Click Element    data:testid:region-dialog-delete-button
    Show Single Image Around    90    40    60
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    List Selection Should Be    ${FITTING_REGION}    Field of view
    Click Element    data:testid:image-fitting-component-input-decrement-button
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/two.fits    ${two}[1:]
    Fitting Log Should Contain    Region: field of view    rotbox[[90.000000pix, 40.000000pix], [60.000000pix,
    [Teardown]    Teardown Image Fitting Test

Fit Channel And Polarization Of Cube
    [Documentation]    The amplitude depends on the channel, and the center depends on the channel and the polarization.
    [Setup]    Setup Image Fitting Test
    @{component}=    Evaluate    [['30 + 20 * channel + 7 * polarization', 40, '1 + channel', 12, 6, 20]]
    Create Gaussian Cube    ${TEST_FOLDER}/cube.fits    ${component}    4    2
    Load Generated Image    cube.fits
    Open Image Fitting
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/cube.fits    ${{[[30, 40, 1, 12, 6, 20]]}}
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    Go To Next Polarization    1
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    Repeat Keyword    2    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Sleep    1
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/cube.fits    ${{[[77, 40, 3, 12, 6, 20]]}}
    [Teardown]    Teardown Image Fitting Test

Fit Image That Is Not Active
    [Setup]    Setup Image Fitting Test
    @{other}=    Evaluate    [[70, 45, 1, 16, 9, 100]]
    Create Gaussian Image    ${TEST_FOLDER}/first.fits    ${GAUSSIAN}
    Create Gaussian Image    ${TEST_FOLDER}/second.fits    ${other}
    Load Generated Image    first.fits
    Load Generated Image    second.fits    item=Append Image    button=Append
    Open Image Fitting
    ${source}=    Set Variable    ${{$FITTING_ROW.replace('LABEL', 'Data source')}}//select
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/second.fits    ${other}
    Select From List By Label    ${source}    0: first.fits
    Element Text Should Be    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    ${EMPTY}
    Element Text Should Be    ${VIEWER_TAB_TITLE}    second.fits
    ${first}=    Fit Image
    Fit Should Be    ${first}    ${TEST_FOLDER}/first.fits    ${GAUSSIAN}
    # the fitted image becomes the active one
    Element Text Should Be    ${VIEWER_TAB_TITLE}    first.fits
    # each image keeps its result
    Select From List By Label    ${source}    1: second.fits
    Element Text Should Be    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    ${result}
    Select From List By Label    ${source}    0: first.fits
    Element Text Should Be    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    ${first}
    [Teardown]    Teardown Image Fitting Test

Start Values In World Coordinates
    [Setup]    Setup Image Fitting Test
    Create Gaussian Image    ${TEST_FOLDER}/image.fits    ${GAUSSIAN}
    Load Generated Image    image.fits
    Open Image Fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Click Element    ${{$FITTING_ROW.replace('LABEL', 'Coordinate')}}//*[normalize-space(text())="World"]
    Fill Fitting Field    Center X    10:00:00.3
    Fill Fitting Field    Center Y    40:00:04.5
    Fill Fitting Field    Major axis    8"
    Fill Fitting Field    Minor axis    0.1'
    Fill Fitting Field    Amplitude    1
    Fill Fitting Field    Position angle    20
    ${x}    ${y}=    Get Position At Coordinates    ${TEST_FOLDER}/image.fits    10:00:00.3    40:00:04.5
    Start Values In Pixels Should Be    ${x}    ${y}    16    12
    # invalid values are replaced by the previous ones
    FOR    ${name}    ${value}    IN    Center X    abc    Center X    150.0    Major axis    xx    Minor axis    -2"
        Fill Fitting Field    ${name}    ${value}
    END
    Start Values In Pixels Should Be    ${x}    ${y}    16    12
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/image.fits    ${GAUSSIAN}
    # degrees
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Click Element    //*[@role="tab" and normalize-space()="Numbers"]
    Click Element    //*[contains(@id, "tab-panel_imageViewSettingsTabs") and contains(@id, "Numbers")]//label[normalize-space()="Custom format"]/following-sibling::div//label
    FOR    ${axis}    IN    X    Y
        Select From List By Label    //*[contains(@id, "tab-panel_imageViewSettingsTabs")]//*[label[starts-with(normalize-space(), "Format (${axis})")]]//select    Degrees
    END
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    Fill Fitting Field    Center X    150.002
    Fill Fitting Field    Center Y    40.001
    ${x}    ${y}=    Get Position At Coordinates    ${TEST_FOLDER}/image.fits    150.002    40.001
    Start Values In Pixels Should Be    ${x}    ${y}    16    12
    ${result}=    Fit Image
    Should Match Regexp    ${result}    Center X\\s+= 150\\.\\d+ \\(deg\\)
    Fit Should Be    ${result}    ${TEST_FOLDER}/image.fits    ${GAUSSIAN}
    [Teardown]    Teardown Image Fitting Test

Components And Invalid Start Values
    [Setup]    Setup Image Fitting Test
    Create Gaussian Image    ${TEST_FOLDER}/image.fits    ${GAUSSIAN}
    Load Generated Image    image.fits
    Open Image Fitting
    Fit Button Should Be    enabled
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Fit Button Should Be    disabled
    Fill Start Values    50    60    1    15    8    20
    Fit Button Should Be    enabled
    # invalid values are replaced by the previous ones
    FOR    ${name}    ${value}    IN    Center X    abc    Amplitude    x    Major axis    -3    Minor axis    0
        Fill Fitting Field    ${name}    ${value}
    END
    Start Values Should Be    50    60    1    15    8    20
    # the new component is selected, and all its values are needed
    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    Start Values Should Be    ${EMPTY}    ${EMPTY}    ${EMPTY}    ${EMPTY}    ${EMPTY}    ${EMPTY}
    Fit Button Should Be    disabled
    Fill Start Values    20    30    3    4    5    6
    Fit Button Should Be    enabled
    Select Component    1
    Start Values Should Be    50    60    1    15    8    20
    Click Element    ${DELETE_COMPONENT}
    Start Values Should Be    20    30    3    4    5    6
    Page Should Not Contain Element    ${DELETE_COMPONENT}
    # clear the start values, the background and the solver
    Fill Fitting Field    Offset    0.7
    Select From List By Label    ${{$FITTING_ROW.replace('LABEL', 'Solver')}}//select    SVD
    Click Element    //*[contains(@class, "fitting-dialog")]//a[normalize-space()="Clear"]
    Start Values Should Be    ${EMPTY}    ${EMPTY}    ${EMPTY}    ${EMPTY}    ${EMPTY}    ${EMPTY}
    Fitting Field Should Be    Offset    0
    List Selection Should Be    ${{$FITTING_ROW.replace('LABEL', 'Solver')}}//select    Cholesky
    Fit Button Should Be    disabled
    [Teardown]    Teardown Image Fitting Test

Locks With Automatic Start Values
    [Documentation]    The locks are not used with automatic start values, so they must not disable the button.
    [Setup]    Setup Image Fitting Test
    Create Gaussian Image    ${TEST_FOLDER}/image.fits    ${GAUSSIAN}
    Load Generated Image    image.fits
    Open Image Fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Fill Start Values    50    60    1    15    8    20
    @{locks}=    Create List    ${IMAGE_FITTING_DIALOG_CENTER_X_LOCK}    ${IMAGE_FITTING_DIALOG_CENTER_Y_LOCK}    ${IMAGE_FITTING_DIALOG_AMPLITUDE_LOCK}
    ...    ${IMAGE_FITTING_DIALOG_FWHM_X_LOCK}    ${IMAGE_FITTING_DIALOG_FWHM_Y_LOCK}
    FOR    ${lock}    IN    @{locks}
        Click Element    ${lock}
    END
    Fit Button Should Be    enabled
    # one lock does not change the result with automatic start values
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/image.fits    ${GAUSSIAN}
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Click Element    ${IMAGE_FITTING_DIALOG_PA_LOCK}
    Fit Button Should Be    disabled
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Fit Button Should Be    enabled
    [Teardown]    Teardown Image Fitting Test

Messages Of Failed Fits
    [Setup]    Setup Image Fitting Test
    Create FITS File    ${TEST_FOLDER}/empty.fits    -32    np.nan    60    40
    Create FITS File    ${TEST_FOLDER}/four_pixels.fits    -32    np.where((abs(x - 30.5) < 1) & (abs(y - 20.5) < 1), 1 + x % 2, np.nan)    60    40
    Create Gaussian Image    ${TEST_FOLDER}/image.fits    ${GAUSSIAN}
    ${is_open}=    Set Variable    ${False}
    FOR    ${name}    ${message}    IN
    ...    empty    failed to set initial values
    ...    four_pixels    insufficient data points
    ...    image    fit did not converge
        Load Generated Image    ${name}.fits
        IF    not ${is_open}    Open Image Fitting    images=${True}
        ${is_open}=    Set Variable    ${True}
        IF    $name == 'image'
            # the component is far from the image
            Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
            Fill Start Values    500    500    1    5    5    0
        END
        Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
        Dismiss Toast    Image fitting failed: ${message}.
        Element Text Should Be    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    ${EMPTY}
        Page Should Contain Element    //*[contains(@data-testid, "-image-name")]    limit=1
        Fit Button Should Be    enabled
    END
    [Teardown]    Teardown Image Fitting Test

Regions And Text Files Of Fit
    [Setup]    Setup Image Fitting Test
    @{two}=    Evaluate    [[40, 60, 2, 14, 8, 30], [85, 40, 1.5, 12, 7, 80]]
    Create Gaussian Image    ${TEST_FOLDER}/two.fits    ${two}
    Load Generated Image    two.fits
    Open Image Fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Fill Start Values    41    59    1    12    9    20
    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    Fill Start Values    84    41    1    11    8    70
    ${result}=    Fit Image
    Fit Should Be    ${result}    ${TEST_FOLDER}/two.fits    ${two}
    Click Output Button    th
    Exported Text Should Be    two.fits-2D_Fitting_Result    ${result}
    Click Element    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB_TITLE}
    Wait Until Element Is Visible    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}
    ${log}=    Get Text    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}
    Click Output Button    th
    Exported Text Should Be    two.fits-2D_Fitting_Full_Log    ${log}
    Click Output Button    circle
    Dismiss Toast    Created 2 ellipse regions.
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    Regions Of Fit Should Be    ${two}
    [Teardown]    Teardown Image Fitting Test

Restore Fitting Settings From Workspace
    [Setup]    Setup Image Fitting Test
    Create Gaussian Image    ${TEST_FOLDER}/image.fits    ${GAUSSIAN}
    Load Generated Image    image.fits
    Open Image Fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Fill Start Values    50    60    1    15    8    20
    Click Element    ${IMAGE_FITTING_DIALOG_PA_LOCK}
    Fill Fitting Field    Offset    0.01
    Select From List By Label    ${{$FITTING_ROW.replace('LABEL', 'Solver')}}//select    QR
    ${result}=    Fit Image
    Should Contain    ${result}    20.000000 (deg) (fixed)
    Should Contain    ${result}    0.010000 (Jy/beam) (fixed)
    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    Fill Start Values    20    30    3    4    5    6
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Save Workspace']
    Input Text    //input[@placeholder="Enter workspace name"]    tmp_image_fitting
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Save']
    Dismiss Toast    Workspace saved
    Reload Page
    Set Test Variable    ${IS_FOLDER_OPEN}    ${False}
    Wait Until Page Contains    No file selected.    timeout=20
    Load Generated Image    image.fits
    Load Workspace    image_fitting
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    Start Values Should Be    20    30    3    4    5    6
    Page Should Not Contain Element    ${IMAGE_FITTING_DIALOG_PA_LOCK.replace('data:testid:', 'css:[data-testid=')}] [data-icon="lock"]
    Select Component    1
    Start Values Should Be    50    60    1    15    8    20
    Page Should Contain Element    ${IMAGE_FITTING_DIALOG_PA_LOCK.replace('data:testid:', 'css:[data-testid=')}] [data-icon="lock"]
    Fitting Field Should Be    Offset    0.01
    List Selection Should Be    ${{$FITTING_ROW.replace('LABEL', 'Solver')}}//select    QR
    List Selection Should Be    ${FITTING_REGION}    Image
    FOR    ${label}    IN    Model    Residual
        Checkbox Should Not Be Selected    //*[contains(@class, "fitting-dialog")]//label[normalize-space()="${label}"]/input
    END
    # the result is calculated again
    Wait Until Element Contains    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background
    ${restored}=    Get Text    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}
    Should Be Equal    ${restored}    ${result}
    [Teardown]    Teardown Image Fitting Test

Uncertainty Of Fitted Center
    [Documentation]    The uncertainty is in seconds of right ascension. Such a second is 15 arcsec * cos(declination).
    [Setup]    Setup Image Fitting Test
    FOR    ${declination}    IN    0    40
        Create Gaussian Image    ${TEST_FOLDER}/dec_${declination}.fits    ${GAUSSIAN}    CRVAL2=${{float(${declination})}}
        Load Generated Image    dec_${declination}.fits
        IF    ${declination} == 0    Open Image Fitting
        ${result}=    Fit Image
        Click Element    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB_TITLE}
        Wait Until Element Is Visible    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}
        ${log}=    Get Text    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}
        Click Element    //*[@role="tab" and normalize-space()="Fitting Result"]
        ${seconds}    ${pixels}=    Evaluate    [float(value) for value in re.search(r'Center X .* ± (\\S+) \\(s\\)\\n.* ± (\\S+) \\(px\\)', $log).groups()]    modules=re
        ${expected}=    Evaluate    ${pixels} * 0.5 / 15 / math.cos(math.radians(${declination}))    modules=math
        Numbers Should Be Close    ${{[$seconds]}}    ${{[$expected]}}    0.001
    END
    [Teardown]    Teardown Image Fitting Test


*** Keywords ***
Setup Image Fitting Test
    Setup Generated Image Test

Teardown Image Fitting Test
    Teardown Load Image Test

Open Image Fitting
    [Documentation]    Open the dialog to fit the whole image. Turn off the images of the model and the residual if they are not needed.
    [Arguments]    ${images}=${False}
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    Wait Until Element Is Visible    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Select From List By Label    ${FITTING_REGION}    Image
    IF    not ${images}
        FOR    ${label}    IN    Model    Residual
            Click Element    //*[contains(@class, "fitting-dialog")]//label[normalize-space()="${label}"]
        END
    END

Fill Fitting Field
    [Arguments]    ${name}    ${value}
    Fill Input Field    //*[contains(@class, "fitting-dialog")]//input[@placeholder="${name}"]    ${value}
    Sleep    0.2

Fill Start Values
    [Documentation]    Enter the values of the selected component.
    [Arguments]    ${x}    ${y}    ${amplitude}    ${major}    ${minor}    ${angle}
    FOR    ${name}    ${value}    IN    Center X    ${x}    Center Y    ${y}    Amplitude    ${amplitude}    Major axis    ${major}    Minor axis    ${minor}    Position angle    ${angle}
        Fill Fitting Field    ${name}    ${value}
    END

Fitting Field Should Be
    [Arguments]    ${name}    ${expected}
    ${value}=    Get Value    //*[contains(@class, "fitting-dialog")]//input[@placeholder="${name}"]
    Should Be Equal As Strings    ${value}    ${expected}    msg=${name}

Start Values Should Be
    [Arguments]    ${x}    ${y}    ${amplitude}    ${major}    ${minor}    ${angle}
    Sleep    0.2
    FOR    ${name}    ${value}    IN    Center X    ${x}    Center Y    ${y}    Amplitude    ${amplitude}    Major axis    ${major}    Minor axis    ${minor}    Position angle    ${angle}
        Fitting Field Should Be    ${name}    ${value}
    END

Start Values In Pixels Should Be
    [Documentation]    Compare the center and the size in pixels, which are next to the fields with the world coordinates.
    [Arguments]    ${x}    ${y}    ${major}    ${minor}
    ${center}=    Get Text    ${{$FITTING_ROW.replace('LABEL', 'Center')}}//*[contains(@class, "info-string")]
    ${size}=    Get Text    ${{$FITTING_ROW.replace('LABEL', 'FWHM')}}//*[contains(@class, "info-string")]
    ${values}=    Evaluate    re.findall(r'(-?[0-9.]+) px', $center + $size)    modules=re
    Values Should Match    ${values}    ${{[$x, $y, $major, $minor]}}    0.01

Select Component
    [Documentation]    Move the slider to the component with the arrow keys.
    [Arguments]    ${number}
    ${slider}=    Set Variable    css:.fitting-dialog .components-slider [role="slider"]
    ${current}=    Get Element Attribute    ${slider}    aria-valuenow
    Click Element    ${slider}
    ${steps}=    Evaluate    ${number} - ${current}
    Repeat Keyword    ${{abs(${steps})}}    Press Keys    None    ${{'ARROW_RIGHT' if ${steps} > 0 else 'ARROW_LEFT'}}
    Sleep    0.3
    ${current}=    Get Element Attribute    ${slider}    aria-valuenow
    Should Be Equal As Integers    ${current}    ${number}

Fit Button Should Be
    [Arguments]    ${state}
    Sleep    0.2
    ${classes}=    Get Element Attribute    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}    class
    Should Be Equal    ${{'disabled' if 'bp6-disabled' in $classes else 'enabled'}}    ${state}    msg=Fit button

Fit Image
    [Documentation]    Fit the image, and return the text of the result.
    Fit Button Should Be    enabled
    ${previous}=    Get Text    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    # CARTA removes the previous result when the fit starts
    IF    $previous    Run Keyword And Ignore Error    Wait Until Element Does Not Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background    timeout=0.5
    Wait Until Element Contains    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background    timeout=20
    Wait Until Page Does Not Contain    Image fitting processing    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=20
    ${result}=    Get Text    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}
    RETURN    ${result}

Get Fitting Log
    [Documentation]    Return the text in the tab with the full log, and go back to the result.
    Click Element    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB_TITLE}
    Wait Until Element Is Visible    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}
    ${log}=    Get Text    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}
    Click Element    //*[@role="tab" and normalize-space()="Fitting Result"]
    Wait Until Element Is Visible    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}
    RETURN    ${log}

Lock Parameters
    [Documentation]    Lock only these parameters of the component: x, y, amplitude, major, minor and angle.
    [Arguments]    @{names}
    FOR    ${name}    ${button}    IN    x    ${IMAGE_FITTING_DIALOG_CENTER_X_LOCK}    y    ${IMAGE_FITTING_DIALOG_CENTER_Y_LOCK}
    ...    amplitude    ${IMAGE_FITTING_DIALOG_AMPLITUDE_LOCK}    major    ${IMAGE_FITTING_DIALOG_FWHM_X_LOCK}
    ...    minor    ${IMAGE_FITTING_DIALOG_FWHM_Y_LOCK}    angle    ${IMAGE_FITTING_DIALOG_PA_LOCK}
        ${icon}=    Set Variable    css:[data-testid="${{$button.split(':')[-1]}}"]
        ${is_locked}=    Get Element Count    ${icon} [data-icon="lock"]
        IF    bool(${is_locked}) != ($name in $names)    Click Element    ${button}
        Wait Until Page Contains Element    ${icon} [data-icon="${{'lock' if $name in $names else 'unlock'}}"]
    END

Fitting Result Should Have Units
    [Documentation]    Compare the units of the parameters, which are in the order of the result.
    [Arguments]    ${result}    @{units}
    ${results}    ${background}=    Get Fit Results    ${result}
    FOR    ${component}    IN    @{results}
        Should Be Equal    ${{[unit for value, error, unit in $component.values()]}}    ${units}
    END

Fitting Result Should Have Locks
    [Documentation]    Only the values that are not locked have an uncertainty. The flux has one if the amplitude or the size does.
    [Arguments]    ${result}    ${locked}
    ${results}    ${background}=    Get Fit Results    ${result}
    FOR    ${component}    ${names}    IN ZIP    ${results}    ${locked}
        ${fixed}=    Evaluate    [error is None for value, error, unit in $component.values()]
        ${expected}=    Evaluate    [name in $names for name in ('x', 'y', 'amplitude', 'major', 'minor', 'angle')]
        Should Be Equal    ${fixed}    ${{[*$expected, all($expected[2:5])]}}
    END

Fitting Log Should Contain
    [Documentation]    Check the text in the tab with the full log, and go back to the result.
    [Arguments]    @{texts}
    Click Element    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB_TITLE}
    Wait Until Element Is Visible    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}
    FOR    ${text}    IN    @{texts}
        Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    ${text}
    END
    Click Element    //*[@role="tab" and normalize-space()="Fitting Result"]

Regions Of Fit Should Be
    [Documentation]    Compare the ellipses from the fit with the components. The semi-axes of an ellipse are a half of the FWHM.
    [Arguments]    ${components}    ${tolerance}=0.2    ${angle_tolerance}=2
    FOR    ${index}    ${component}    IN ENUMERATE    @{components}
        Open Region Dialog From Region List    ${{${index} + 2}}
        ${dialog}=    Set Variable    //*[@data-testid="region-dialog"]
        Click Element    ${dialog}//*[contains(text(), "Image")]
        ${values}=    Create List
        FOR    ${field}    IN    X Coordinate    Y Coordinate    Semi-major    Semi-minor    P.A.
            ${value}=    Get Value    ${dialog}//input[@placeholder="${field}"]
            Append To List    ${values}    ${value}
        END
        ${name}=    Get Value    ${dialog}//input[@placeholder="Enter a region name"]
        Should Be Equal    ${name}    Fitting result: Component #${{${index} + 1}}
        Click Element    data:testid:region-dialog-header-close-button
        ${x}    ${y}    ${amplitude}    ${major}    ${minor}    ${angle}=    Set Variable    ${component}
        Values Should Match    ${values}[:4]    ${{[$x, $y, $major / 2, $minor / 2]}}    ${tolerance}
        # an ellipse is the same after 180 degrees
        ${difference}=    Evaluate    (${values}[4] - ${angle} + 90) % 180 - 90
        Values Should Match    ${{[$difference]}}    ${{[0]}}    ${angle_tolerance}
    END

Click Output Button
    [Documentation]    Click a button that is only visible when the mouse is over the result.
    [Arguments]    ${icon}
    ${panel}=    Set Variable    //*[contains(@class, "fitting-result-panel")]//*[@role="tabpanel" and not(@aria-hidden="true")]
    Mouse Over    ${panel}//pre
    Sleep    0.4
    Click Element    ${panel}//*[contains(@class, "output-button")]//*[@data-icon="${icon}"]/..

Exported Text Should Be
    [Documentation]    Compare the exported file with the text in the dialog.
    [Arguments]    ${name}    ${expected}
    ${files}=    Wait Until Keyword Succeeds    10s    0.5s    Number Of Downloads Should Be    1    ${name}*.txt
    ${text}=    Get File    ${DOWNLOAD_FOLDER}/${files}[0]
    Remove File    ${DOWNLOAD_FOLDER}/${files}[0]
    Should Be Equal    ${{$text.split()}}    ${{$expected.split()}}

Create Ellipse Region
    [Arguments]    ${x}    ${y}    ${semi_major}    ${semi_minor}
    Click Element    ${ELLIPSE_REGION_SHORTCUT_BUTTON}
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, -100, -100).click_and_hold().move_by_offset(20, 20).move_by_offset(20, 20).release()
    Open Region Dialog From Region List    2
    Set Region Properties In Image Coordinate    X Coordinate=${x}    Y Coordinate=${y}    Semi-major=${semi_major}    Semi-minor=${semi_minor}

Size Of Images Should Be
    [Documentation]    Compare the names, and the width and the height in the headers.
    [Arguments]    &{sizes}
    Images Should Be    @{{list($sizes)}}    active=${{list($sizes)[0]}}
    FOR    ${name}    ${size}    IN    &{sizes}
        Select Image In List    ${{list($sizes).index($name)}}
        ${width}    ${height}=    Split String    ${size}    ${SPACE}x${SPACE}
        Header Of Active Image Should Be    NAXIS1=${width}    NAXIS2=${height}
    END
    Select Image In List    0

Show Single Image Around
    [Documentation]    Show only the active image, with a center and a width in pixels of the image.
    [Arguments]    ${x}    ${y}    ${width}
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Click Element    //*[@role="tab" and normalize-space()="Pan and Zoom"]
    ${row}=    Set Variable    //*[contains(@class, "panel-pan-and-zoom")]//*[contains(@class, "bp6-form-group")][label[starts-with(normalize-space(), "LABEL")]]
    Click Element    ${{$row.replace('LABEL', 'Coordinate')}}//*[normalize-space(text())="Image"]
    FOR    ${label}    ${value}    IN    Center (X)    ${x}    Center (Y)    ${y}    Size (X)    ${width}
        Fill Input Field    ${{$row.replace('LABEL', $label)}}//input    ${value}
    END
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
