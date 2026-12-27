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
    Wait Until Page Does Not Contain    Image fitting processing    timeout=5

    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 10:59:59.9999998479 ± 0.000384 (s)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= -40:00:00.0000178350 ± 0.005763 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 1.000000 ± 0.000023 (Jy/beam)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 9.999992 ± 0.000226 (arcmin)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 9.999992 ± 0.000226 (arcmin)
    # CI workaround
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= -0.196734 ± 35726.395656 (deg)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= -0.196734 ± 35726.3
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 0.999998 ± 0.000039 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    
    Click Element    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB_TITLE}
    Sleep    1
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Image: small_gaussian.fits
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Region: entire image
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Gaussian fitting with 1 component(s)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    summary from method 'trust-region/levenberg-marquardt':
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    number of iterations \= 89
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    function evaluations \= 640
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Jacobian evaluations \= 0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    reason for stopping  \= small step size
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    initial |f(x)|${SPACE*7}\= 2.211152848345e+00
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    final |f(x)|${SPACE*9}\= 2.032512800170e-06
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    initial cost${SPACE*9}\= 4.889196918743e+00
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    final cost${SPACE*11}\= 4.131108282857e-12
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    residual variance${SPACE*4}\= 6.673842137087e-15
    # CI workaround
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    final cond(J)${SPACE*8}\= inf
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Center X${SPACE*8}\= 10:59:59.9999998479 ± 3.842305688285e-4 (s)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    ${SPACE*16}\= 1.200000001456e+1 ± 4.802881229828e-5 (px)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Center Y${SPACE*8}\= -40:00:00.0000178350 ± 5.763458236754e-3 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    ${SPACE*16}\= 1.199999985138e+1 ± 4.802880983434e-5 (px)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Amplitude${SPACE*7}\= 1.000000284162e+0 ± 2.261986942176e-5 (Jy/beam)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    FWHM Major Axis \= 9.999992161933e+0 ± 2.261984497433e-4 (arcmin)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    ${SPACE*16}\= 4.999995164301e+0 ± 1.130992041368e-4 (px)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    FWHM Minor Axis \= 9.999992418445e+0 ± 2.261984613479e-4 (arcmin)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    ${SPACE*16}\= 4.999995292557e+0 ± 1.130992099391e-4 (px)
    # CI workaround
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    P.A.${SPACE*12}\= -1.967343050949e-1 ± 3.572639565584e+4 (deg)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    P.A.${SPACE*12}\= -1.967343050949e-1 ± 3.572639
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Integrated flux \= 9.999983755341e-1 ± 3.917871324727e-5 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Background${SPACE*6}\= 0.000000000000e+0 (Jy/beam) (fixed)

    [Teardown]    Kill carta_backend And Close Browser

Triple Gaussian Fitting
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
    # generate fitting results as ellipse regions
    Mouse Over    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}
    Click Element    //*[@id="bp6-tab-panel_fittingResultTabs_0"]/pre/div[2]/span[1]/a
    # check rendered regions
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Mouse Over    ${VIEWER_DIV}
    Repeat Keyword    2    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    # make region line thicker
    Click Element    //*[normalize-space(text())='Region List']
    Double Click Element    //*[normalize-space(text())='Fitting result: Component #1']
    Click Element    //*[contains(text(), "Styling")]
    Press Keys    data:testid:region-dialog-line-width-input    DELETE
    Input Text    data:testid:region-dialog-line-width-input    8
    Press Keys    //input[@placeholder="Dash length"]    DELETE
    Input Text    //input[@placeholder="Dash length"]    0
    Click Element    data:testid:region-dialog-header-close-button
    Double Click Element    //*[normalize-space(text())='Fitting result: Component #2']
    Press Keys    data:testid:region-dialog-line-width-input    DELETE
    Input Text    data:testid:region-dialog-line-width-input    8
    Press Keys    //input[@placeholder="Dash length"]    DELETE
    Input Text    //input[@placeholder="Dash length"]    0
    Click Element    data:testid:region-dialog-header-close-button
    Double Click Element    //*[normalize-space(text())='Fitting result: Component #3']
    Press Keys    data:testid:region-dialog-line-width-input    DELETE
    Input Text    data:testid:region-dialog-line-width-input    8
    Press Keys    //input[@placeholder="Dash length"]    DELETE
    Input Text    //input[@placeholder="Dash length"]    0
    Click Element    data:testid:region-dialog-header-close-button
    Sleep    10
    Click Element At Coordinates    ${VIEWER_DIV}    0    100
    Mouse Out    ${VIEWER_DIV}
    Sleep    0.2
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Set Selenium Speed    0
    # component 1
    PNG Pixel XY Should Match RGBA    check_${key}.png    356,146,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    384,269,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    329,208,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    409,196,46,230,214,255
    # component 2
    PNG Pixel XY Should Match RGBA    check_${key}.png    427,145,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    447,184,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    404,183,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    469,144,46,230,214,255
    # component 3
    PNG Pixel XY Should Match RGBA    check_${key}.png    411,242,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    485,287,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    434,295,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    467,229,46,230,214,255
    Remove Files    check_${key}.png
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Sleep    1

    # test workspace snapshot
    Test Workspace Snapshot
    
    [Teardown]    Kill carta_backend And Close Browser

FOV Image Fitting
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
    Wait Until Page Does Not Contain    Image fitting processing    timeout=2
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 0:00:00.7677241853 ± 0.001515 (s)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 30:00:02.9895992722 ± 0.026720 (arcsec)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 6.891616 ± 0.072396 (Jy/pixel)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 5.989647 ± 0.062921 (arcsec)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 5.094565 ± 0.053518 (arcsec)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= -0.034082 ± 2.617999 (deg)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 1489.271418 ± 15.644633 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #2:
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 0:00:00.3846146426 ± 0.001168 (s)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 30:00:06.0332033809 ± 0.022890 (arcsec)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 9.865010 ± 0.087321 (Jy/pixel)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 7.071185 ± 0.062591 (arcsec)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 2.966246 ± 0.026256 (arcsec)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 34.054985 ± 0.365113 (deg)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 1465.350023 ± 12.970626 (Jy)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/pixel) (fixed)
    Click Element    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB_TITLE}
    Sleep    1
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Image: double.miriad
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    Region: field of view
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    rotbox[[511.500000pix, 511.500000pix], [203.650118pix, 128.000000pix], 0.000000deg]
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    rotbox(wcs:FK5)[[0:00:00.0153959990, 29:59:59.7999999385], [81.4600472813", 51.2000000000"], 0.000000deg]
    [Teardown]    Kill carta_backend And Close Browser


FOV Matched Image Fitting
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
    Wait Until Page Does Not Contain    Image fitting processing    timeout=5
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 109.8614700160 (deg) ± 0.021480 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= -31.5622759241 (deg) ± 0.024337 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 6.949444 ± 0.068954 (Jy/pixel)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 5.775858 ± 0.057309 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 5.097791 ± 0.050581 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 0.095633 ± 3.210666 (deg)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 362.270524 ± 3.594514 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #2:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 109.8601265709 (deg) ± 0.019853 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= -31.5611268161 (deg) ± 0.018661 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 9.699740 ± 0.081091 (Jy/pixel)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 7.056882 ± 0.058996 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 3.016857 ± 0.025221 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 47.568251 ± 0.354359 (deg)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 365.605036 ± 3.056502 (Jy)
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
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    # check the filenames of appended model and residule images
    Element Should Contain    ${IMAGE_LIST_FIRST_IMAGE_NAME}    cluster_00512.fits
    Element Should Contain    ${IMAGE_LIST_SECOND_IMAGE_NAME}    cluster_00512_model.fits
    Element Should Contain    ${IMAGE_LIST_THIRD_IMAGE_NAME}    cluster_00512_residual.fits
    # model and residual images are automatically matched to the reference image
    # mouse over the top-left panel
    Mouse Over    css:#image-panel-0-0 .region-stage
    Click Element    ${CURSOR_INFO_WIDGET_BUTTON}
    # check pixel values of the three images in the cursor info widget
    Element Should Contain    data:testid:simple-table-0-1    1.95008e+1
    # CI workaround
    Run Keyword And Warn On Failure    Element Should Contain    data:testid:simple-table-1-1    1.20961e+1
    Element Should Contain    data:testid:simple-table-1-1    1.2
    # CI workaround
    Run Keyword And Warn On Failure    Element Should Contain    data:testid:simple-table-2-1    7.26406
    Run Keyword And Warn On Failure    Element Should Contain    data:testid:simple-table-2-1    7.2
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
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    dice_one.fits
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    # manual fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    45
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    55
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    1
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    15
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    20
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    45
    # with center locked, amplitude free, FWHM free, and PA free
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3777367749 (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.1574465497 (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 2.382568 ± 0.067013 (Jy/beam)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.734567 ± 0.021589 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.361542 ± 0.009732 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 43.783716 ± 1.416673 (deg)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 38.767326 ± 1.155697 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    # zoom the reference image to fix the new FOV in the multi-panel view
    Set Selenium Speed    ${DELAY}
    Mouse Over    css:#image-panel-0-0 .region-stage
    Click Element    css:#image-panel-0-0 [data-testid="zoom-to-fit-button"]
    # with center free, amplitude locked, FWHM free, and PA free
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_AMPLITUDE_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3674122687 ± 0.001029 (s)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.0124248555 ± 0.015488 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 1.000000 (Jy/beam) (fixed)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.613421 ± 0.034892 (arcsec)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.661957 ± 0.037875 (arcsec)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 46.079536 ± 30.412366 (deg)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 24.878172 ± 1.475226 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    Set Selenium Speed    ${DELAY}
    # with center free, amplitude free, FWHM locked, and PA free
    Click Element    ${IMAGE_FITTING_DIALOG_AMPLITUDE_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3672367946 ± 0.000370 (s)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.0081254667 ± 0.004542 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 3.022558 ± 0.067750 (Jy/beam)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.450000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.600000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 25.142565 ± 3.165650 (deg)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 49.999830 ± 1.186596 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    Set Selenium Speed    ${DELAY}
    # with center free, amplitude free, FWHM free, and PA locked
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_PA_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3672142086 ± 0.000183 (s)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.0072626361 ± 0.002749 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 4.957899 ± 0.090701 (Jy/beam)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.354025 ± 0.006477 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.353760 ± 0.006471 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 45.000000 (deg) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 38.042577 ± 0.781411 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    Set Selenium Speed    ${DELAY}
    # with center locked, amplitude locked, FWHM free, and PA free
    Click Element    ${IMAGE_FITTING_DIALOG_PA_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_AMPLITUDE_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3777367749 (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.1574465497 (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 1.000000 (Jy/beam) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.827322 ± 0.045390 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.548621 ± 0.029232 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 38.159081 ± 5.110127 (deg)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 27.808448 ± 1.556683 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    Set Selenium Speed    ${DELAY}
    # with center locked, amplitude free, FWHM locked, and PA free
    Click Element    ${IMAGE_FITTING_DIALOG_AMPLITUDE_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3777367749 (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.1574465497 (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 1.941201 ± 0.067750 (Jy/beam)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.450000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.600000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 37.839369 ± 4.929092 (deg)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 32.111784 ± 1.186596 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    Set Selenium Speed    ${DELAY}
    # with center locked, amplitude free, FWHM free, and PA locked
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_PA_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3777367749 (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.1574465497 (fixed)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 2.291762 ± 0.067100 (Jy/beam)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.717603 ± 0.021873 (arcsec)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.371680 ± 0.010453 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 45.000000 (deg) (fixed)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 37.450058 ± 1.161857 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    Set Selenium Speed    ${DELAY}
    # with center free, amplitude locked, FWHM locked, and PA free
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_PA_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_AMPLITUDE_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3672408472 ± 0.001022 (s)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.0066810390 ± 0.015338 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 1.000000 (Jy/beam) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.450000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.600000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 45.066065 ± 9.568361 (deg)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 16.542221 (Jy) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    Set Selenium Speed    ${DELAY}
    # with center free, amplitude locked, FWHM free, and PA locked
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_PA_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3674273224 ± 0.001027 (s)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.0038317164 ± 0.015398 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 1.000000 (Jy/beam) (fixed)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.568339 ± 0.033812 (arcsec)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.641322 ± 0.038552 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 45.000000 (deg) (fixed)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 22.331266 ± 1.393965 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    Set Selenium Speed    ${DELAY}
    # with center free, amplitude free, FWHM locked, and PA locked
    Click Element    ${IMAGE_FITTING_DIALOG_AMPLITUDE_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3671906758 ± 0.000331 (s)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.0079087495 ± 0.004966 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 3.087497 ± 0.067750 (Jy/beam)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.450000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.600000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 45.000000 (deg) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 51.074063 ± 1.186596 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    Set Selenium Speed    ${DELAY}
    # with center locked, amplitude locked, FWHM locked, and PA free
    Click Element    ${IMAGE_FITTING_DIALOG_PA_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_AMPLITUDE_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3777367749 (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.1574465497 (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 1.000000 (Jy/beam) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.450000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.600000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 50.028899 ± 9.568361 (deg)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 16.542221 (Jy) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    Set Selenium Speed    ${DELAY}
    # with center locked, amplitude free, FWHM locked, and PA locked
    Click Element    ${IMAGE_FITTING_DIALOG_AMPLITUDE_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_PA_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3777367749 (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.1574465497 (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 1.654430 ± 0.067750 (Jy/beam)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.450000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.600000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 45.000000 (deg) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 27.367953 ± 1.186596 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    Set Selenium Speed    ${DELAY}
    # with center locked, amplitude locked, FWHM free, and PA locked
    Click Element    ${IMAGE_FITTING_DIALOG_AMPLITUDE_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3777367749 (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.1574465497 (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 1.000000 (Jy/beam) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.931270 ± 0.049738 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.519101 ± 0.026633 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 45.000000 (deg) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 29.618108 ± 1.601962 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    Set Selenium Speed    ${DELAY}
    # with center free, amplitude locked, FWHM locked, and PA locked
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3677548778 ± 0.001022 (s)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.0050935737 ± 0.015333 (arcsec)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 1.000000 (Jy/beam) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.450000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.600000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 45.000000 (deg) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 16.542221 (Jy) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    Set Selenium Speed    ${DELAY}
    # with center locked, amplitude locked, FWHM locked, and PA locked
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_Y_LOCK}
    Mouse Over   ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    #Sleep    1
    Page Should Not Contain    Clear existing fitting results and fit the current channel of the image
    [Teardown]    Kill carta_backend And Close Browser


Fitting With Multiple Gaussians Having Fixed Parameters
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    dice_four.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    # manual fitting
    Click Element    ${IMAGE_FITTING_AUTO_TOGGLE}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    35
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    75
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    1
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    10
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    15
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    0
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_CENTER_Y_LOCK}    
    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_X}    75
    Input Text    ${IMAGE_FITTING_DIALOG_CENTER_Y}    75
    Input Text    ${IMAGE_FITTING_DIALOG_AMPLITUDE}    1
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    20
    Input Text    ${IMAGE_FITTING_DIALOG_FWHM_MINOR}    25
    Input Text    ${IMAGE_FITTING_DIALOG_PA}    10
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_X_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FWHM_Y_LOCK}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=2
    Set Selenium Speed    0
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #1:
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3987650670 (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.7574425865 (fixed)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 1.428114 ± 0.079495 (Jy/beam)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.402444 ± 0.021579 (arcsec)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.872463 ± 0.050416 (arcsec)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 0.017295 ± 2.743556 (deg)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 30.721695 ± 1.788036 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Component #2:
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center X${SPACE*8}\= 6:12:54.3136120678 ± 0.000750 (s)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Center Y${SPACE*8}\= 17:59:14.7551247569 ± 0.008897 (arcsec)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Amplitude${SPACE*7}\= 2.068573 ± 0.072591 (Jy/beam)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Major Axis \= 0.600000 (arcsec) (fixed)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    FWHM Minor Axis \= 0.750000 (arcsec) (fixed)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    P.A.${SPACE*12}\= 5.556748 ± 6.368759 (deg)
    Run Keyword And Warn On Failure    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Integrated flux \= 57.031307 ± 2.072691 (Jy)
    Element Should Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background${SPACE*6}\= 0.000000 (Jy/beam) (fixed)
    
    Scroll Element Into View    //*[@id="root"]/div/div[15]/div/div[1]/div[3]/div/div[3]/div[1]/div/div[1]/div/div/div[1]/div/div
    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser



Automatic Triple Gaussian Fitting
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    Gaussian_triple.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    Repeat Keyword    2    Click Element    ${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}
    # automatic fitting
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Wait Until Page Does Not Contain    Image fitting processing    timeout=10
    # generate fitting results as ellipse regions
    Mouse Over    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}
    Click Element    //*[@id="bp6-tab-panel_fittingResultTabs_0"]/pre/div[2]/span[1]/a
    # check rendered regions
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    #Mouse Over    ${VIEWER_DIV}
    #Repeat Keyword    2    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    # make region line thicker
    Click Element    //*[normalize-space(text())='Region List']
    Double Click Element    //*[normalize-space(text())='Fitting result: Component #1']
    Click Element    //*[contains(text(), "Styling")]
    Press Keys    data:testid:region-dialog-line-width-input    DELETE
    Input Text    data:testid:region-dialog-line-width-input    8
    Press Keys    //input[@placeholder="Dash length"]    DELETE
    Input Text    //input[@placeholder="Dash length"]    0
    Click Element    data:testid:region-dialog-header-close-button
    Double Click Element    //*[normalize-space(text())='Fitting result: Component #2']
    Press Keys    data:testid:region-dialog-line-width-input    DELETE
    Input Text    data:testid:region-dialog-line-width-input    8
    Press Keys    //input[@placeholder="Dash length"]    DELETE
    Input Text    //input[@placeholder="Dash length"]    0
    Click Element    data:testid:region-dialog-header-close-button
    Double Click Element    //*[normalize-space(text())='Fitting result: Component #3']
    Press Keys    data:testid:region-dialog-line-width-input    DELETE
    Input Text    data:testid:region-dialog-line-width-input    8
    Press Keys    //input[@placeholder="Dash length"]    DELETE
    Input Text    //input[@placeholder="Dash length"]    0
    Click Element    data:testid:region-dialog-header-close-button
    Click Element At Coordinates    ${VIEWER_DIV}    0    100
    Mouse Out    ${VIEWER_DIV}
    Sleep    0.2
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Set Selenium Speed    0
    # component 1
    PNG Pixel XY Should Match RGBA    check_${key}.png    365,185,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    357,222,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    387,243,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    397,205,46,230,214,255
    # component 2
    PNG Pixel XY Should Match RGBA    check_${key}.png    404,181,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    392,200,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    415,199,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    424,180,46,230,214,255
    # component 3
    PNG Pixel XY Should Match RGBA    check_${key}.png    398,232,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    408,257,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    433,250,46,230,214,255
    PNG Pixel XY Should Match RGBA    check_${key}.png    425,225,46,230,214,255
    Remove Files    check_${key}.png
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
    # the semi-axes of the ellipses are a half of the FWHM
    Click Output Button    circle
    Dismiss Toast    Created 2 ellipse regions.
    Click Element    ${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}
    FOR    ${index}    ${component}    IN ENUMERATE    @{two}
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
        Values Should Match    ${values}[:4]    ${{[$x, $y, $major / 2, $minor / 2]}}    0.2
        Values Should Match    ${values}[4:]    ${{[$angle]}}    2
    END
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
    [Documentation]    The generated images are in a private folder.
    Setup Load Image Test
    Set Test Variable    ${IS_FOLDER_OPEN}    ${False}

Teardown Image Fitting Test
    Teardown Load Image Test

Load Generated Image
    [Arguments]    ${name}    ${item}=Open Image    ${button}=Load
    ${is_open}=    Run Keyword And Return Status    Page Should Contain Element    ${FILE_LIST}
    IF    not ${is_open}    Open File Browser    ${item}
    # the file browser remembers the folder
    IF    not ${IS_FOLDER_OPEN}    Go To Folder In File Browser    ${TEST_FOLDER}
    Set Test Variable    ${IS_FOLDER_OPEN}    ${True}
    Select Files    ${name}    ${name}
    Click File Browser Button    ${button}
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    ${name}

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

Fitting Log Should Contain
    [Documentation]    Check the text in the tab with the full log, and go back to the result.
    [Arguments]    @{texts}
    Click Element    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB_TITLE}
    Wait Until Element Is Visible    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}
    FOR    ${text}    IN    @{texts}
        Element Should Contain    ${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    ${text}
    END
    Click Element    //*[@role="tab" and normalize-space()="Fitting Result"]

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
