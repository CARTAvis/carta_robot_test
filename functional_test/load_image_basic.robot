*** Settings ***
Documentation     Load an image and check if the image is loaded properly
...               The tests from "Pixel Values Of Image Formats" on compare the pixels with the values in the image files.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py


*** Test Cases ***
Load FITS image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load CASA image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.image
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load HDF5 image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.hdf5
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load MIRIAD image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.miriad
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load FITS gz image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    tu2310418.fits.gz
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load FITS fz image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    tu2310418.fits.fz
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load FITS pv image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    carta_pv.fits
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load CASA pv image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    casa_pv.image
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load CASA uv image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    UVamp.image
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load CASA boolean image
    Pass Execution    Not yet supported...
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    boolean.image
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load CASA complex image as amplitude
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Input Text    ${FILE_FILTER}    complex.image
    Wait Until Element Contains    ${FILE_LIST}   complex.image
    Click Element    //*[contains(text(), "complex.image")]
    Wait Until Element Contains    ${FILE_INFO_TEXT}    Name
    Wait Until Element Is Enabled    ${LOAD_BUTTON}    timeout=2
    Click Element    ${LOAD_BUTTON}
    Click Element    //*[contains(text(), "Amplitude")]
    Wait Until Page Does Not Contain    File Browser    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Element Should Contain    ${VIEWER_TAB_TITLE}    AMPLITUDE("complex.image")
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load CASA complex image as phase
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Input Text    ${FILE_FILTER}    complex.image
    Wait Until Element Contains    ${FILE_LIST}   complex.image
    Click Element    //*[contains(text(), "complex.image")]
    Wait Until Element Contains    ${FILE_INFO_TEXT}    Name
    Wait Until Element Is Enabled    ${LOAD_BUTTON}    timeout=2
    Click Element    ${LOAD_BUTTON}
    Click Element    //*[contains(text(), "Phase")]
    Wait Until Page Does Not Contain    File Browser    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Element Should Contain    ${VIEWER_TAB_TITLE}    PHASE("complex.image")
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png

    # test workspace snapshot
    Mouse Over    ${VIEWER_DIV}
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Load CASA complex image as real
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Input Text    ${FILE_FILTER}    complex.image
    Wait Until Element Contains    ${FILE_LIST}   complex.image
    Click Element    //*[contains(text(), "complex.image")]
    Wait Until Element Contains    ${FILE_INFO_TEXT}    Name
    Wait Until Element Is Enabled    ${LOAD_BUTTON}    timeout=2
    Click Element    ${LOAD_BUTTON}
    Click Element    //*[contains(text(), "Real")]
    Wait Until Page Does Not Contain    File Browser    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Element Should Contain    ${VIEWER_TAB_TITLE}    REAL("complex.image")
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load CASA complex image as imaginary
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Input Text    ${FILE_FILTER}    complex.image
    Wait Until Element Contains    ${FILE_LIST}   complex.image
    Click Element    //*[contains(text(), "complex.image")]
    Wait Until Element Contains    ${FILE_INFO_TEXT}    Name
    Wait Until Element Is Enabled    ${LOAD_BUTTON}    timeout=2
    Click Element    ${LOAD_BUTTON}
    Click Element    //*[contains(text(), "Imaginary")]
    Wait Until Page Does Not Contain    File Browser    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Element Should Contain    ${VIEWER_TAB_TITLE}    IMAG("complex.image")
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load CASA integer image
    Pass Execution    Not yet supported...
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    integer.image
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load CASA componentlist image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    componentlist.image
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load CASA concatenated image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    concatenated.image
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load Axes-Swapped Cubes
    [Setup]    Setup carta_backend And Open Browser To CARTA    
    Load Initial Image    gaussian_array_large_1032.image
    # enable gridline rendering
    Mouse Over    ${VIEWER_DIV}
    Click Element    css:#image-panel-0-0 [data-testid="grid-button"]
    # make grid line thicker
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Click Element    data:testid:image-view-settings-grid-tab-title
    Repeat Keyword    3    Click Element    data:testid:image-view-settings-grid-width-input-increment-button
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    # check slider label in the animator
    Click Element    //*[contains(text(), "Animator")]
    Element Text Should Be   css:[data-testid="animator-slider"] label    Channel
    # switch to a different Stokes (Q)
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes Q
    # check the new clip min and max
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.02925218516611667
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.0030942637323668337
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_1032_${key}.png
    # check cursor info
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Click Element    ${VIEWER_00_ZOOM_TO_FIT_BUTTON}
    Mouse Over    ${VIEWER_DIV}
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    WCS: (9:44:48, 10:09:26); Image: (273, 252); Value: -2.84779e-4 Jy/pixel ; Frequency (LSRK): 1419.9000 MHz; Velocity: 106.7445 km/s; Polarization: Stokes Q
    Set Selenium Speed    0.02
    # check source locations
    PNG Two Pixels Should Have Matched RGBA    check_1032_${key}.png    498,370,570,355
    PNG Two Pixels Should Not Have Matched RGBA    check_1032_${key}.png    498,370,539,407
    Set Selenium Speed    ${DELAY}

    Load Image    gaussian_array_large_GALACTIC_0213.image
    # enable gridline rendering
    Mouse Over    ${VIEWER_DIV}
    Click Element    css:#image-panel-0-0 [data-testid="grid-button"]
    Element Text Should Be   css:[data-testid="animator-slider"] label    Channel
    # switch to a different Stokes (Q)
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes Q
    # check the new clip min and max
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.029219418991124884
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.0022093053485489067
    Capture Element Screenshot    ${VIEWER_DIV}    check_g_0213_${key}.png
    # check cursor info
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Click Element    ${VIEWER_00_ZOOM_TO_FIT_BUTTON}
    Mouse Over    ${VIEWER_DIV}
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    WCS: (228.0, 43.2); Image: (370, 342); Value:  2.16926e-5 Jy/pixel ; Frequency (LSRK): 1419.9000 MHz; Velocity: 106.7445 km/s; Polarization: Stokes Q
    Set Selenium Speed    0.02
    # check source locations
    PNG Two Pixels Should Have Matched RGBA    check_g_0213_${key}.png        379,218,402,77
    Set Selenium Speed    ${DELAY}

    Load Image    gaussian_array_large_1230.image
    # enable gridline rendering
    Mouse Over    ${VIEWER_DIV}
    Click Element    css:#image-panel-0-0 [data-testid="grid-button"]
    Element Text Should Be   css:[data-testid="animator-slider"] label    RA
    # switch to a different RA
    Click Element    ${ANIMATOR_SLIDER}
    # switch to a different Stokes (Q)
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes Q
    # check the new clip min and max
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.04319079584092838
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.0031714495620690647
    Capture Element Screenshot    ${VIEWER_DIV}    check_1230_${key}.png
    # check cursor info
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Click Element    ${VIEWER_00_ZOOM_TO_FIT_BUTTON}
    Mouse Over    ${VIEWER_DIV}
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    WCS: (9:49:39, 1.420309); Image: (273, 4); Value: -3.69371e-2 Jy/pixel ; Frequency (LSRK): 1420.3000 MHz; Velocity: 22.3201 km/s; Polarization: Stokes Q
    Set Selenium Speed    0.02
    # check grid line locations
    PNG Two Pixels Should Have Matched RGBA    check_1230_${key}.png        83,69,676,407
    Set Selenium Speed    ${DELAY}

    Load Image    gaussian_array_large_3021.image
    # enable gridline rendering
    Mouse Over    ${VIEWER_DIV}
    Click Element    css:#image-panel-0-0 [data-testid="grid-button"]
    Element Text Should Be   css:[data-testid="animator-slider"] label    DEC
    # switch to a different DEC
    Click Element    ${ANIMATOR_SLIDER}
    # switch to a different Stokes (Q)
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes Q
    # check the new clip min and max
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.042869671873631936
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.003215339596626246
    Capture Element Screenshot    ${VIEWER_DIV}    check_3021_${key}.png
    # check cursor info
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Click Element    ${VIEWER_00_ZOOM_TO_FIT_BUTTON}
    Mouse Over    ${VIEWER_DIV}
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    WCS: (1.420348, 10:09:26.7); Image: (4, 252); Value: 5.08979e-4 Jy/pixel ; Frequency (LSRK): 1420.3000 MHz; Velocity: 22.3201 km/s; Polarization: Stokes Q
    Set Selenium Speed    0.02
    # check grid line locations
    PNG Two Pixels Should Have Matched RGBA    check_3021_${key}.png        76,50,682,383
    Set Selenium Speed    ${DELAY}

    Load Image    gaussian_array_large_GALACTIC_2031.image
    # enable gridline rendering
    Mouse Over    ${VIEWER_DIV}
    Click Element    css:#image-panel-0-0 [data-testid="grid-button"]
    Element Text Should Be   css:[data-testid="animator-slider"] label    GLAT
    # switch to a different GLAT
    Click Element    ${ANIMATOR_SLIDER}
    # switch to a different Stokes (Q)
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes Q
    # check the new clip min and max
    Capture Page Screenshot    test.png
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.04236642293471964
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.0023210009619462207
    Capture Element Screenshot    ${VIEWER_DIV}    check_g_2031_${key}.png
    # check cursor info
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Click Element    ${VIEWER_00_ZOOM_TO_FIT_BUTTON}
    Mouse Over    ${VIEWER_DIV}
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    WCS: (15:11:25.2, 1.420309); Image: (371, 4); Value: -3.73602e-2 Jy/pixel ; Frequency (LSRK): 1420.3000 MHz; Velocity: 22.3201 km/s; Polarization: Stokes Q
    Set Selenium Speed    0.02
    # check grid line locations
    PNG Two Pixels Should Have Matched RGBA    check_g_2031_${key}.png        102,69,589,407
    Set Selenium Speed    ${DELAY}

    Load Image    gaussian_array_large_GALACTIC_3102.image
    # enable gridline rendering
    Mouse Over    ${VIEWER_DIV}
    Click Element    css:#image-panel-0-0 [data-testid="grid-button"]
    Element Text Should Be   css:[data-testid="animator-slider"] label    GLON
    # switch to a different GLON
    Click Element    ${ANIMATOR_SLIDER}
    # switch to a different Stokes (Q)
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Stokes Q
    # check the new clip min and max
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    -0.039658265542471816
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    0.002447188806587064
    Capture Element Screenshot    ${VIEWER_DIV}    check_g_3102_${key}.png
    # check cursor info
    Mouse Over    ${VIEWER_DIV}
    Click Element    ${VIEWER_00_ZOOM_IN_BUTTON}
    Click Element    ${VIEWER_00_ZOOM_TO_FIT_BUTTON}
    Mouse Over    ${VIEWER_DIV}
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    WCS: (1.420348, 43.1531); Image: (4, 342); Value: 7.85461e-4 Jy/pixel ; Frequency (LSRK): 1420.3000 MHz; Velocity: 22.3201 km/s; Polarization: Stokes Q
    Set Selenium Speed    0.02
    # check grid line locations
    PNG Two Pixels Should Have Matched RGBA    check_g_3102_${key}.png        76,86,682,361
    Remove Files    check_1032_${key}.png    check_g_0213_${key}.png    check_1230_${key}.png    check_3021_${key}.png    check_g_2031_${key}.png    check_g_3102_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load FITS Image With Empty Header Key
    # the test image has an empty header key resulting AST not functioning properly
    # a fix has been applied so AST grid should render correctly now
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    G044.5+0.0IFx_Mosaic_crop.fits
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    Set Selenium Speed    0
    OCR Test    check_${key}.png    315 447 442 466 "Galactic longitude"
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Load FITS Image With Multiple HDUs
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Click Element    ${FILE_BROWSER_FILTER_MODE_BUTTON}
    Click Element    //*[normalize-space(text())='Fuzzy search']
    ${IMAGE_TO_LOAD}=    Set Variable    spire500_ext.fits
    ${IMAGE_TO_LOAD_XPATH}=    Replace String    //*[contains(text(), "__FILE_NAME__")]    __FILE_NAME__    ${IMAGE_TO_LOAD}
    Input Text    ${FILE_FILTER}    ${IMAGE_TO_LOAD}
    Wait Until Element Contains    ${FILE_LIST}   ${IMAGE_TO_LOAD}
    Wait Until Page Contains Element    ${IMAGE_TO_LOAD_XPATH}
    Click Element    ${IMAGE_TO_LOAD_XPATH}
    Wait Until Element Contains    ${FILE_INFO_TEXT}    Name
    Click Element    //*[@id="root"]/div/div[7]/div/div[1]/div[3]/div/div[3]/div[1]/div[2]/div/div[1]/div[2]/div[2]/div/div/select/option[2]
    Click Element    ${LOAD_BUTTON}
    Wait Until Page Does Not Contain    File Browser    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Element Should Contain    ${IMAGE_LIST_FIRST_IMAGE_NAME}    spire500_ext.fits.HDU_6_error

    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    initial_${key}.png
    Click Element    ${CLIP_BUTTON_90}
    Capture Element Screenshot    ${VIEWER_DIV}    rerendered_${key}.png
    PNG Images Should Be Different    initial_${key}.png    rerendered_${key}.png
    Remove Files    initial_${key}.png    rerendered_${key}.png

    # test workspace snapshot
    Mouse Over    ${VIEWER_DIV}
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Pixel Values Of Image Formats
    [Documentation]    The files have the same cube in different formats, or the same image with a different compression.
    [Setup]    Setup Load Image Test
    FOR    ${name}    IN    M17_SWex.fits    M17_SWex.image    M17_SWex.hdf5    M17_SWex.miriad
        Load Image    ${name}
        Images Should Be    ${name}    active=${name}
        Cursor Values Should Be    a[0]    a=M17_SWex.fits
        Show Widget    animator-0
        Repeat Keyword    3    Click Element    ${ANIMATOR_NEXT_BUTTON}
        Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
        Cursor Values Should Be    a[3]    a=M17_SWex.fits
        Open File Browser    Open Image
    END
    # the compressed image is in the HDU 1
    FOR    ${name}    ${title}    IN    tu2310418.fits.gz    tu2310418.fits.gz    tu2310418.fits.fz    tu2310418.fits.fz.HDU_1
        Select Files    ${name}    ${name}
        Click File Browser Button    Load
        Images Should Be    ${title}    active=${title}
        Cursor Values Should Be    a    a=tu2310418.fits.gz
        Open File Browser    Open Image
    END
    [Teardown]    Teardown Load Image Test


Pixel Types Of FITS Images
    [Documentation]    The images are made by the test. The value of a pixel is x + 7y, or it has no value.
    [Setup]    Setup Load Image Test
    ${pixels}=    Set Variable    (x + 7 * y) % 250
    FOR    ${bitpix}    IN    8    16    32    64    -32    -64
        Create FITS File    ${TEST_FOLDER}/bitpix${bitpix}.fits    ${bitpix}    ${pixels}    60    40
    END
    # the value of a pixel is 0.5 * pixel + 100. The pixels with 110 to 140 are blank, such as one of the three that are compared
    Create FITS File    ${TEST_FOLDER}/scaled.fits    16    np.where((x + 7 * y > 110) & (x + 7 * y < 140), -7, x + 7 * y)    60    40    BSCALE=0.5    BZERO=100.0    BLANK=-7
    Create FITS File    ${TEST_FOLDER}/unscaled.fits    -32    np.where((x + 7 * y > 110) & (x + 7 * y < 140), np.nan, x + 7 * y)    60    40
    Create FITS File    ${TEST_FOLDER}/nan.fits    -32    np.nan    60    40
    Go To Folder In File Browser    ${TEST_FOLDER}
    FOR    ${name}    ${expression}    ${file}    IN
    ...    bitpix8    a    bitpix-64
    ...    bitpix16    a    bitpix-64
    ...    bitpix32    a    bitpix-64
    ...    bitpix64    a    bitpix-64
    ...    bitpix-32    a    bitpix-64
    ...    bitpix-64    a    bitpix-32
    ...    scaled    a * 0.5 + 100    unscaled
    ...    nan    a    nan
        Select Files    ${name}    ${name}.fits
        Click File Browser Button    Load
        Images Should Be    ${name}.fits    active=${name}.fits
        Cursor Values Should Be    ${expression}    folder=${TEST_FOLDER}    a=${file}.fits
        Open File Browser    Open Image
    END
    [Teardown]    Teardown Load Image Test


Pixel Values Of HDUs
    [Setup]    Setup Load Image Test
    ${name}=    Set Variable    spire500_ext.fits
    # the first HDU with an image is selected at first
    Select Files    ${name}    ${name}
    ${hdus}=    Get List Items    css:[data-testid="file-info"] select    values=True
    Should Be Equal    ${hdus}    ${{['1', '6', '7']}}
    Click File Browser Button    Load
    Images Should Be    ${name}.HDU_1_image    active=${name}.HDU_1_image
    Cursor Values Should Be    a    a=${name}\[1]
    FOR    ${hdu}    ${extension}    IN    6    error    7    coverage
        Open File Browser    Open Image
        Select Files    ${name}    ${name}
        Select From List By Value    css:[data-testid="file-info"] select    ${hdu}
        Wait Until Element Contains    ${FILE_INFO_TEXT}    ${extension}
        Click File Browser Button    Load
        Images Should Be    ${name}.HDU_${hdu}_${extension}    active=${name}.HDU_${hdu}_${extension}
        Cursor Values Should Be    a    a=${name}\[${hdu}]
    END
    [Teardown]    Teardown Load Image Test


Pixel Values Of Complex Image
    [Documentation]    The amplitude and the phase are calculated from the real and the imaginary part.
    [Setup]    Setup Load Image Test
    &{values}=    Create Dictionary
    Select Files    complex.image    complex.image
    File Browser Buttons Should Be    Load as
    FOR    ${button}    ${item}    ${function}    IN
    ...    Load as    Real    REAL
    ...    Append as    Imaginary    IMAG
    ...    Append as    Amplitude    AMPLITUDE
    ...    Append as    Phase    PHASE
        IF    $button == 'Append as'
            Open File Browser    Append Image
            Select Files    complex.image    complex.image
            File Browser Buttons Should Be    Append as
        END
        Click Element    //*[contains(@class, "file-browser-dialog")]//a[normalize-space()="${button}"]
        Click Element    //*[contains(@class, "bp6-popover")]//*[normalize-space(text())="${item}"]
        Wait Until File Browser Is Closed
        Element Text Should Be    ${VIEWER_TAB_TITLE}    ${function}("complex.image")
        ${positions}    ${values}[${function}]=    Get Cursor Values
    END
    Images Should Be    REAL("complex.image")    IMAG("complex.image")    AMPLITUDE("complex.image")    PHASE("complex.image")    active=PHASE("complex.image")
    ${amplitude}=    Evaluate    [math.hypot(*pair) for pair in zip($values['REAL'], $values['IMAG'])]
    ${phase}=    Evaluate    [math.atan2(*pair) for pair in zip($values['IMAG'], $values['REAL'])]
    Numbers Should Be Close    ${values}[AMPLITUDE]    ${amplitude}    2e-5
    Numbers Should Be Close    ${values}[PHASE]    ${phase}    1e-4
    [Teardown]    Teardown Load Image Test


Files That Cannot Be Opened
    [Documentation]    The file browser shows the reason, and the button is disabled. The images stay open.
    [Setup]    Setup Load Image Test
    Load Initial Image    disk_0.fits
    Create FITS File    ${TEST_FOLDER}/one_axis.fits    -32    x    60
    Create FITS File    ${TEST_FOLDER}/five_axes.fits    -32    x    6    5    4    3    2
    Create File    ${TEST_FOLDER}/empty.fits
    Create File    ${TEST_FOLDER}/text.fits    This is not a FITS file
    # the pixels are missing
    Create FITS File    ${TEST_FOLDER}/complete.fits    -32    x    60    400
    Evaluate    open($TEST_FOLDER + '/damaged.fits', 'wb').write(open($TEST_FOLDER + '/complete.fits', 'rb').read(5760))
    Open File Browser    Append Image
    FOR    ${name}    ${message}    IN
    ...    boolean.image    Image data type not supported.
    ...    integer.image    Image data type not supported.
    ...    fake_catalog.fits    No image HDUs found.
        Select Files    ${name}    ${name}
        File Should Not Be Accepted    ${message}
    END
    Go To Folder In File Browser    ${TEST_FOLDER}
    FOR    ${name}    ${message}    IN
    ...    one_axis    No image HDUs found.
    ...    five_axes    Error loading headers or image.
        Select Files    ${name}    ${name}.fits
        File Should Not Be Accepted    ${message}
    END
    # files without a known format are not in the list
    FOR    ${name}    IN    empty    text
        Filter Files    ${name}
        Wait Until Element Contains    ${FILE_LIST}    No results
    END
    # the header is correct, so that the file can be selected
    Select Files    damaged    damaged.fits
    Click Element    //*[contains(@class, "file-browser-dialog")]//a[normalize-space()="Append"]
    Alert Should Be    Error loading file: Cannot load image data. Check log.
    Click Element    css:.file-browser-dialog .bp6-dialog-close-button
    Images Should Be    disk_0.fits    active=disk_0.fits
    Cursor Values Should Be    a    a=disk_0.fits
    [Teardown]    Teardown Load Image Test


Folders Of File Browser
    [Setup]    Setup Load Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    x + 100 * y    60    40
    # the subfolder has files with the same names
    Select Files    subfolder    subfolder
    Wait Until Element Contains    ${FILE_LIST}    subsubfolder
    Select Files    dice_four    dice_four.fits
    Click File Browser Button    Load
    Cursor Values Should Be    a    a=subfolder/dice_four.fits
    # the file browser opens the same folder again
    Open File Browser    Append Image
    Folder In File Browser Should Be    ${INITIAL_IMAGE_FOLDER}/subfolder
    Element Should Contain    ${FILE_LIST}    subsubfolder
    # go to the parent folder with its name
    Click Element    //*[contains(@class, "path-breadcrumbs")]//*[normalize-space(.)="${{os.path.basename($INITIAL_IMAGE_FOLDER)}}" and contains(@class, "folder-breadcrumb")]
    Folder In File Browser Should Be    ${INITIAL_IMAGE_FOLDER}
    # enter a path
    Go To Folder In File Browser    ${TEST_FOLDER}
    Folder In File Browser Should Be    ${TEST_FOLDER}
    Select Files    image    image.fits
    Click File Browser Button    Append
    Images Should Be    dice_four.fits    image.fits    active=image.fits
    Cursor Values Should Be    a    folder=${TEST_FOLDER}    a=image.fits
    Open File Browser    Open Image
    Folder In File Browser Should Be    ${TEST_FOLDER}
    [Teardown]    Teardown Load Image Test


Open Append And Close Images
    [Setup]    Setup Load Image Test
    File Browser Buttons Should Be    Load (off)
    Select Files    disk_0    disk_0.fits
    File Browser Buttons Should Be    Load
    Click File Browser Button    Load
    Open File Browser    Append Image
    File Browser Buttons Should Be    Append (off)
    Select Files    disk_1    disk_1.fits
    Click File Browser Button    Append
    Images Should Be    disk_0.fits    disk_1.fits    active=disk_1.fits
    # a double click loads the file, too
    Open File Browser    Append Image
    Filter Files    dice_one
    Sleep    0.8
    Double Click Element    ${FILE_LIST_ENTRY.replace('NAME', 'dice_one.fits')}
    Wait Until File Browser Is Closed
    Images Should Be    disk_0.fits    disk_1.fits    dice_one.fits    active=dice_one.fits
    Cursor Values Should Be    a    a=dice_one.fits
    # the same file can be open twice
    Open File Browser    Append Image
    Select Files    disk_0    disk_0.fits
    Click File Browser Button    Append
    Images Should Be    disk_0.fits    disk_1.fits    dice_one.fits    disk_0.fits    active=disk_0.fits
    # close the images
    Select Image In List    1
    Close Image
    Images Should Be    disk_0.fits    dice_one.fits    disk_0.fits    active=disk_0.fits
    # a new image replaces all other ones
    Open File Browser    Open Image
    Select Files    disk_2    disk_2.fits
    Click File Browser Button    Load
    Images Should Be    disk_2.fits    active=disk_2.fits
    Cursor Values Should Be    a    a=disk_2.fits
    Close Image
    Wait Until Page Contains    No file loaded
    [Teardown]    Teardown Load Image Test


Images In URL
    [Setup]    Setup Load Image Test
    ${folder}=    Set Variable    ${INITIAL_IMAGE_FOLDER}
    Open URL    http://${SERVER}/?file=${folder}/disk_0.fits
    Images Should Be    disk_0.fits    active=disk_0.fits
    Page Should Not Contain Element    css:.file-browser-dialog
    Cursor Values Should Be    a    a=disk_0.fits
    Open URL    http://${SERVER}/?folder=${folder}&file=spire500_ext.fits[6]
    Images Should Be    spire500_ext.fits.HDU_6_error    active=spire500_ext.fits.HDU_6_error
    Cursor Values Should Be    a    a=spire500_ext.fits[6]
    Open URL    http://${SERVER}/?folder=${folder}/subfolder&files=dice_one.fits,dice_four.fits
    Images Should Be    dice_one.fits    dice_four.fits    active=dice_four.fits
    Cursor Values Should Be    a    a=subfolder/dice_four.fits
    Open URL    http://${SERVER}/?folder=${folder}&files=[disk_2.fits,%20disk_0.fits,%20disk_1.fits]
    Images Should Be    disk_2.fits    disk_0.fits    disk_1.fits    active=disk_1.fits
    # a folder without a file opens the file browser
    Open URL    http://${SERVER}/?folder=${folder}/subfolder
    Wait Until Element Contains    ${FILE_LIST}    subsubfolder
    Folder In File Browser Should Be    ${folder}/subfolder
    [Teardown]    Teardown Load Image Test


Missing File In URL
    [Documentation]    CARTA does not load the images after the missing one, and it changes the zoom to fit again and again. The file browser
    ...                loads the other images, see "Select Several Files" in load_image_advanced.robot.
    [Setup]    Setup Load Image Test
    Open URL    http://${SERVER}/?folder=${INITIAL_IMAGE_FOLDER}&files=disk_0.fits,missing.fits,disk_1.fits
    Alert Should Be    Error loading file: File missing.fits does not exist.
    # check both, also if the first one fails
    Run Keyword And Continue On Failure    Images Should Be    disk_0.fits    disk_1.fits    active=disk_1.fits
    Mouse Over    css:#image-panel-0-0 .region-stage
    Click Element    css:#image-panel-0-0 [data-testid="zoom-to-1x-fit-button"]
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Sleep    0.5
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Sleep    0.5
    Mouse Over    css:#image-panel-0-0 .region-stage
    Mouse Over    css:#image-panel-0-0 [data-testid="zoom-in-button"]
    Wait Until Element Contains    css:.bp6-tooltip    Current: 1.00x
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Open URL
    [Documentation]    Open the page, and wait until its widgets are there.
    [Arguments]    ${url}
    Go To    ${url}
    Wait Until Page Contains Element    data:testid:layer-list-0-header-title    timeout=20

File Should Not Be Accepted
    [Arguments]    ${message}
    Wait Until Element Contains    data:testid:file-info    ${message}
    Element Should Contain    data:testid:file-info    Cannot open file!
    File Browser Buttons Should Be    Append (off)

Folder In File Browser Should Be
    [Arguments]    ${folder}
    ${breadcrumbs}=    Set Variable    css:.file-browser-dialog .path-breadcrumbs
    Wait Until Element Contains    ${breadcrumbs}    ${{os.path.basename($folder)}}
    Click Element    css:.file-browser-dialog .edit-path-button
    ${path}=    Get Element Attribute    css:.file-browser-dialog .directory-path-input input    value
    Click Element    css:.file-browser-dialog .edit-path-button
    Should Be Equal    ${path}    ${folder}
