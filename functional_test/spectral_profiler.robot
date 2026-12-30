*** Settings ***
Documentation     Check the features in the spectral profiler
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/FittingLibrary.py
Library           ../utilities/ProfileLibrary.py
Suite Setup       Use Private Download Folder
Suite Teardown    Remove Private Download Folder


*** Variables ***
${SPECTRAL_PROFILER_CONTENT}    //*[@data-testid="spectral-profiler-0-content"]
${SPECTRAL_PROFILER_TITLE}    data:testid:spectral-profiler-0-header-title
${SPECTRAL_PROFILER_STAGE}    css:[data-testid="spectral-profiler-0-content"] .annotation-stage

# Set in the tests. The default is None instead of empty, so that a teardown after a failed setup does not match
# and remove files that were there before the test
${KEY}    ${None}

# match rate in percent and color tolerance for match_png.py. The tolerance ignores the anti-aliasing of the plots
${IDENTICAL_MATCH_RATE}    99.9 60
${DIFFERENT_MATCH_RATE}    99.7 60


*** Test Cases ***
Region Spectral Profile
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image   M17_SWex.fits
    Load Region File    region_001.crtf
    Click Element    id:SpectralProfilerButton
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Click Element    //*[contains(text(), "Styling")]
    # increase the line width in the profile plot
    Repeat Keyword    6    Click Element    data:testid:profiler-settings-line-width-input-increment-button
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Click Element    //*[contains(text(), "Region List")]
    # select the polygon region from the region list
    Click Element    data:testid:region-list-table-row-5
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    polygon_profile_${key}.png
    Exported Mean Of Region Should Be    M17_SWex.fits    polygon    275.09230737    -16.20166880    275.13387536    -16.19273611    275.09170075    -16.18730685
    # select the ellipse region from the region list
    Click Element    data:testid:region-list-table-row-4
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    ellipse_profile_${key}.png
    Exported Mean Of Region Should Be    M17_SWex.fits    circle    275.07674546    -16.19545801    10.4804
    # select the rectangle region from the region list
    Click Element    data:testid:region-list-table-row-3
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    rectangle_profile_${key}.png
    Exported Mean Of Region Should Be    M17_SWex.fits    rectangle    275.09675406    -16.20865554    20.9607    20.9607
    # select the point region from the region list
    Click Element    data:testid:region-list-table-row-2
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    point_profile_${key}.png
    Exported Mean Of Region Should Be    M17_SWex.fits    point    275.08786103    -16.20962616
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    polygon_profile_${key}.png    454,61,520,16
    PNG Two Pixels Should Not Have Matched RGBA    polygon_profile_${key}.png    454,61,522,25
    PNG Two Pixels Should Have Matched RGBA    ellipse_profile_${key}.png    357,50,553,16
    PNG Two Pixels Should Not Have Matched RGBA    ellipse_profile_${key}.png    357,50,554,51
    PNG Two Pixels Should Have Matched RGBA    point_profile_${key}.png    454,90,553,16
    PNG Two Pixels Should Not Have Matched RGBA    point_profile_${key}.png    454,90,554,76
    PNG Two Pixels Should Have Matched RGBA    rectangle_profile_${key}.png    454,58,553,16
    PNG Two Pixels Should Not Have Matched RGBA    rectangle_profile_${key}.png    454,58,619,159
    PNG Images Should Be Different    polygon_profile_${key}.png    ellipse_profile_${key}.png
    PNG Images Should Be Different    polygon_profile_${key}.png    point_profile_${key}.png
    PNG Images Should Be Different    polygon_profile_${key}.png    rectangle_profile_${key}.png
    PNG Images Should Be Different    ellipse_profile_${key}.png    point_profile_${key}.png
    PNG Images Should Be Different    ellipse_profile_${key}.png    rectangle_profile_${key}.png
    PNG Images Should Be Different    point_profile_${key}.png    rectangle_profile_${key}.png
    Remove Files    polygon_profile_${key}.png    ellipse_profile_${key}.png    point_profile_${key}.png    rectangle_profile_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Spectral Profile Visualization From Multiple Regions
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image   M17_SWex.fits
    Load Region File    region_001.crtf
    Click Element    id:SpectralProfilerButton
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Click Element    //*[contains(text(), "Styling")]
    # increase the line width in the profile plot
    Repeat Keyword    6    Click Element    data:testid:profiler-settings-line-width-input-increment-button
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    # select the region checkbox to enable region multi-plot mode
    Click Element    //*[@data-testid="spectral-profiler-0-content"]//*[contains(text(), "Region")]
    # click the region dropdown menu to see options
    Click Element    data:testid:spectral-profiler-region-dropdown
    # select all options in the list
    Click Element    data:testid:spectral-profiler-region-dropdown-region-1
    Click Element    data:testid:spectral-profiler-region-dropdown-region-2
    Click Element    data:testid:spectral-profiler-region-dropdown-region-3
    Click Element    data:testid:spectral-profiler-region-dropdown-region-4
    # click the region dropdown menu to close the option list
    Click Element    data:testid:spectral-profiler-region-dropdown
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check_${key}.png
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    454,90,585,78
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    488,110,553,95
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    390,142,615,152
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    357,160,520,97
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    454,90,673,32
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    488,110,673,32
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    390,142,673,32
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    357,160,673,32
    Mouse Over    ${SPECTRAL_PROFILER_PLOT}
    # check the cursor info
    Element Should Contain    data:testid:spectral-profiler-info-0    Cursor: (86.748221 GHz, 1.25e-2), M17_SWex.fits, Region 1, Statistic Sum, Coordinate Current
    Element Should Contain    data:testid:spectral-profiler-info-1    Cursor: (86.748221 GHz, 9.34e-3), M17_SWex.fits, Region 2, Statistic Mean, Coordinate Current
    Element Should Contain    data:testid:spectral-profiler-info-2    Cursor: (86.748221 GHz, 4.58e-3), M17_SWex.fits, Region 3, Statistic Mean, Coordinate Current
    Element Should Contain    data:testid:spectral-profiler-info-3    Cursor: (86.748221 GHz, 5.25e-3), M17_SWex.fits, Region 4, Statistic Mean, Coordinate Current
    Remove Files    check_${key}.png

    # test workspace snapshot
    Drag And Drop By Offset    data:testid:spectral-profiler-0-header-title    0    300
    Mouse Over    ${VIEWER_DIV}
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser




Spectral Profile Visualization From Multiple Statistics
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image   M17_SWex.fits
    Load Region File    region_001.crtf
    Click Element    id:SpectralProfilerButton
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Click Element    //*[contains(text(), "Styling")]
    # increase the line width in the profile plot
    Repeat Keyword    6    Click Element    data:testid:profiler-settings-line-width-input-increment-button
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Click Element    //*[contains(text(), "Region List")]
    # select the polygon region from the region list 
    Click Element    data:testid:region-list-table-row-5
    # select the statistic checkbox to enable statistic multi-plot mode
    Click Element    //*[@data-testid="spectral-profiler-0-content"]//*[contains(text(), "Statistic")]
    # click the statistic dropdown menu to see options
    Click Element    data:testid:spectral-profiler-statistic-dropdown
    # select mean
    Click Element    data:testid:spectral-profiler-statistic-dropdown-mean
    # select stdDev
    Click Element    data:testid:spectral-profiler-statistic-dropdown-stddev
    # select min
    Click Element    data:testid:spectral-profiler-statistic-dropdown-min
    # select median
    Click Element    data:testid:spectral-profiler-statistic-dropdown-median
    # select medabsdevmed
    Click Element    data:testid:spectral-profiler-statistic-dropdown-medabsdevmed

    # click the statistic dropdown menu to close the list
    Click Element    data:testid:spectral-profiler-statistic-dropdown
    #Sleep    1
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check_${key}.png
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    455,16,521,16
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    455,51,521,42
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    455,61,521,57
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    455,73,521,64
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    455,130,521,141
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    455,16,674,23
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    455,51,674,23
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    455,61,674,23
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    455,73,674,23
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    455,130,674,23
    Mouse Over    ${SPECTRAL_PROFILER_PLOT}
    # check the cursor info
    Element Should Contain    data:testid:spectral-profiler-info-0    Cursor: (86.748221 GHz, 5.25e-3), M17_SWex.fits, Region 4, Statistic Mean, Coordinate Current
    Element Should Contain    data:testid:spectral-profiler-info-1    Cursor: (86.748221 GHz, 4.41e-2), M17_SWex.fits, Region 4, Statistic StdDev, Coordinate Current
    Element Should Contain    data:testid:spectral-profiler-info-2    Cursor: (86.748221 GHz, -6.15e-2), M17_SWex.fits, Region 4, Statistic Min, Coordinate Current
    Element Should Contain    data:testid:spectral-profiler-info-3    Cursor: (86.748221 GHz, -4.96e-3), M17_SWex.fits, Region 4, Statistic Median, Coordinate Current
    Element Should Contain    data:testid:spectral-profiler-info-4    Cursor: (86.748221 GHz, 1.23e-2), M17_SWex.fits, Region 4, Statistic MedAbsDevMed, Coordinate Current

    Remove Files    check_${key}.png

    # test workspace snapshot
    Drag And Drop By Offset    data:testid:spectral-profiler-0-header-title    0    300
    Mouse Over    ${VIEWER_DIV}
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser



Spectral Profile Visualization From Multiple Images
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image   HD163296_13CO_2-1_subimage.fits
    Append Image    HD163296_C18O_2-1_subimage.fits
    Append Image    HD163296_CO_2_1_subimage.fits
    Load Region File    region_003.crtf
    # matching C18O cube to 13CO cube spatially and spectrally
    Click Element    ${IMAGE_LIST_SECOND_MATCHING_XY}
    Click Element    data:testid:image-list-1-matching-z
    # matching CO cube to 13CO cube spatially and spectrally
    Click Element    ${IMAGE_LIST_THIRD_MATCHING_XY}
    Click Element    data:testid:image-list-2-matching-z
    Click Element    //*[contains(text(), "Region List")]
    # select the rectangle region
    Click Element    data:testid:region-list-table-row-2
    Click Element    id:SpectralProfilerButton
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Click Element    //*[contains(text(), "Styling")]
    # increase the line width in the profile plot
    Repeat Keyword    6    Click Element    data:testid:profiler-settings-line-width-input-increment-button
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    # select the image check box to enable image multi-plot mode and select all images to show profiles
    Sleep    1
    Click Element    //*[@data-testid="spectral-profiler-0-content"]//*[contains(text(), "Image")]
    Click Element    //*[@data-testid="spectral-profiler-image-dropdown"]
    Click Element    //*[normalize-space(text())='0: HD163296_13CO_2-1_subimage.fits (matched)']
    Click Element    //*[normalize-space(text())='1: HD163296_C18O_2-1_subimage.fits (matched)']
    Click Element    //*[normalize-space(text())='Z Profile']
    Wait Until Page Contains Element    data:testid:spectral-profiler-info-2
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check_${key}.png
    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    559,16,589,54
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,91,592,104
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    555,132,590,135
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    559,16,710,41
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    558,91,710,41
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    555,132,710,41
    Mouse Over    ${SPECTRAL_PROFILER_PLOT}
    # check cursor info
    Element Should Contain    data:testid:spectral-profiler-info-0    Cursor: (-2.972 km/s, -5.99e-4), HD163296_13CO_2-1_subimage.fits, Region 2, Statistic Mean, Coordinate Current
    Element Should Contain    data:testid:spectral-profiler-info-1    Cursor: (-8.971 km/s, -9.48e-5), HD163296_C18O_2-1_subimage.fits, Region 2, Statistic Mean, Coordinate Current
    Element Should Contain    data:testid:spectral-profiler-info-2    Cursor: (-9.151 km/s, 2.37e-4), HD163296_CO_2_1_subimage.fits, Region 2, Statistic Mean, Coordinate Current
    Remove Files    check_${key}.png

    # test workspace snapshot
    Drag And Drop By Offset    data:testid:spectral-profiler-0-header-title    0    300
    Click Element    ${VIEWER_00_CANVAS}
    Click Element    ${VIEWER_01_CANVAS}
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Single Spectral Profile Intensity Unit Conversion
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image   M17_SWex.fits
    Mouse Over    ${VIEWER_DIV}
    # launch a spectral profiler widget and dock it to the panel with the render config widget
    Drag And Drop    id:SpectralProfilerButton    data:testid:render-config-0-header-title
    # click the spectral profile plot
    Click Element    ${SPECTRAL_PROFILER_PLOT}
    # launch the spectral profiler settings dialog
    Click Element    data:testid:spectral-profiler-0-header-settings-button
    # check cursor info
    Element Should Contain    data:testid:spectral-profiler-info-0    Data: (86.748221 GHz, -1.09e-2)
    # click the intensity unit dropdown menu and select mJy/beam
    Click Element    data:testid:spectral-profiler-settings-intensity-unit-dropdown
    Click Element    //*[contains(text(), "mJy/beam")]
    # check cursor info
    Element Should Contain    data:testid:spectral-profiler-info-0    Data: (86.748221 GHz, -1.09e+1)
    # click the intensity unit dropdown menu and select uJy/beam
    Click Element    data:testid:spectral-profiler-settings-intensity-unit-dropdown
    Click Element    //*[contains(text(), "uJy/beam")]
    # check cursor info
    Element Should Contain    data:testid:spectral-profiler-info-0    Data: (86.748221 GHz, -1.09e+4)
    # click the intensity unit dropdown menu and select MJy/beam
    Click Element    data:testid:spectral-profiler-settings-intensity-unit-dropdown
    Click Element    //*[contains(text(), "MJy/sr")]
    # check cursor info
    Element Should Contain    data:testid:spectral-profiler-info-0    Data: (86.748221 GHz, -1.34e+2)
    # click the intensity unit dropdown menu and select Jy/arcsec^2
    Click Element    data:testid:spectral-profiler-settings-intensity-unit-dropdown
    Click Element    //*[contains(text(), "Jy/arcsec^2")]
    # check cursor info
    Element Should Contain    data:testid:spectral-profiler-info-0    Data: (86.748221 GHz, -3.14e-3)
    # click the intensity unit dropdown menu and select mJy/arcsec^2
    Click Element    data:testid:spectral-profiler-settings-intensity-unit-dropdown
    Click Element    //*[contains(text(), "mJy/arcsec^2")]
    # check cursor info
    Element Should Contain    data:testid:spectral-profiler-info-0    Data: (86.748221 GHz, -3.14e+0)
    # click the intensity unit dropdown menu and select uJy/arcsec^2
    Click Element    data:testid:spectral-profiler-settings-intensity-unit-dropdown
    Click Element    //*[contains(text(), "uJy/arcsec^2")]
    # check cursor info
    Element Should Contain    data:testid:spectral-profiler-info-0    Data: (86.748221 GHz, -3.14e+3)
    # click the intensity unit dropdown menu and select mK
    Click Element    data:testid:spectral-profiler-settings-intensity-unit-dropdown
    Click Element    //*[contains(text(), "mK")]
    # check cursor info
    Element Should Contain    data:testid:spectral-profiler-info-0    Data: (86.748221 GHz, -5.77e+2)

    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Single Spectral Profile Smoothing
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image   M17_SWex.fits
    Load Region File    region_001.crtf
    Click Element    id:SpectralProfilerButton
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Click Element    //*[contains(text(), "Styling")]
    # increase the line width in the profile plot
    Repeat Keyword    6    Click Element    data:testid:profiler-settings-line-width-input-increment-button
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Click Element    //*[contains(text(), "Region List")]
    # select the ellipse region from the region list
    Click Element    data:testid:region-list-table-row-4

    Click Element    data:testid:smoothing-button
    Click Element    data:testid:smoothing-settings-method-dropdown
    Click Element    //option[contains(text(), "Boxcar")]
    Repeat Keyword    3    Click Element    data:testid:smoothing-settings-line-width-input-increment-button
    Click Element    css:[data-testid="smoothing-settings-overlay-toggle"] + span
    Click Element    data:testid:smoothing-settings-kernel-input-increment-button
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check_boxcar_${key}.png
    Exported Smoothing Should Be    Boxcar    3

    Click Element    data:testid:smoothing-button
    Click Element    data:testid:smoothing-settings-method-dropdown
    Click Element    //option[contains(text(), "Gaussian")]
    # the cube has only 25 channels, and the kernel has 17 of them
    Click Element    data:testid:smoothing-settings-sigma-input-increment-button
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check_gaussian_${key}.png
    Exported Smoothing Should Be    Gaussian    2

    Click Element    data:testid:smoothing-button
    Click Element    data:testid:smoothing-settings-method-dropdown
    Click Element    //option[contains(text(), "Hanning")]
    Click Element    data:testid:smoothing-settings-kernel-input-increment-button
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check_hanning_${key}.png
    Exported Smoothing Should Be    Hanning    5

    Click Element    data:testid:smoothing-button
    Click Element    data:testid:smoothing-settings-method-dropdown
    Click Element    //option[contains(text(), "Binning")]
    Click Element    data:testid:smoothing-settings-binning-width-input-increment-button
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check_binning_${key}.png
    Exported Smoothing Should Be    Binning    3

    Click Element    data:testid:smoothing-button
    Click Element    data:testid:smoothing-settings-method-dropdown
    Click Element    //option[contains(text(), "Savitzky-Golay")]
    Click Element    data:testid:smoothing-settings-kernel-input-increment-button
    Click Element    data:testid:smoothing-settings-fitting-order-input-increment-button
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check_Savitzky-Golay_${key}.png
    # CARTA fits the polynomial to frequencies in GHz, which are almost the same in all channels, so it loses digits
    Exported Smoothing Should Be    Savitzky-Golay    7    2    tolerance=1e-4

    Click Element    data:testid:smoothing-button
    Click Element    data:testid:smoothing-settings-method-dropdown
    Click Element    //option[contains(text(), "Decimation")]
    Click Element    data:testid:smoothing-settings-decimation-width-input-increment-button
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check_decimation_${key}.png
    Exported Smoothing Should Be    Decimation    4

    Click Element    data:testid:smoothing-button
    Click Element    data:testid:smoothing-settings-method-dropdown
    Click Element    //option[contains(text(), "None")]
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check_original_${key}.png

    Set Selenium Speed    0
    PNG Two Pixels Should Have Matched RGBA    check_boxcar_${key}.png    390,39,518,16
    PNG Two Pixels Should Have Matched RGBA    check_boxcar_${key}.png    390,74,553,61
    PNG Two Pixels Should Not Have Matched RGBA    check_boxcar_${key}.png    390,39,390,73
    PNG Two Pixels Should Have Matched RGBA    check_gaussian_${key}.png    390,39,518,16
    PNG Two Pixels Should Have Matched RGBA    check_gaussian_${key}.png    325,110,617,99
    PNG Two Pixels Should Not Have Matched RGBA    check_gaussian_${key}.png    390,39,325,110
    PNG Two Pixels Should Have Matched RGBA    check_hanning_${key}.png    390,39,518,16
    PNG Two Pixels Should Have Matched RGBA    check_hanning_${key}.png    325,116,617,106
    PNG Two Pixels Should Not Have Matched RGBA    check_hanning_${key}.png    390,39,325,116
    PNG Two Pixels Should Have Matched RGBA    check_binning_${key}.png    390,39,518,16
    PNG Two Pixels Should Have Matched RGBA    check_binning_${key}.png    293,117,486,61
    PNG Two Pixels Should Not Have Matched RGBA    check_binning_${key}.png    390,39,293,117
    PNG Two Pixels Should Have Matched RGBA    check_Savitzky-Golay_${key}.png    390,39,518,16
    PNG Two Pixels Should Have Matched RGBA    check_Savitzky-Golay_${key}.png    325,108,617,97
    PNG Two Pixels Should Not Have Matched RGBA    check_Savitzky-Golay_${key}.png    390,39,325,108
    PNG Two Pixels Should Have Matched RGBA    check_decimation_${key}.png    357,50,585,53
    PNG Two Pixels Should Have Matched RGBA    check_decimation_${key}.png    440,39,569,16
    PNG Two Pixels Should Not Have Matched RGBA    check_decimation_${key}.png    357,50,440,39
    PNG Two Pixels Should Have Matched RGBA    check_original_${key}.png    390,39,518,16
    PNG Two Pixels Should Not Have Matched RGBA    check_original_${key}.png    390,39,673,45
    Remove Files    check_boxcar_${key}.png    check_gaussian_${key}.png    check_hanning_${key}.png    check_binning_${key}.png    check_Savitzky-Golay_${key}.png    check_decimation_${key}.png    check_original_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Multiple Spectral Profiles Smoothing
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image   HD163296_13CO_2-1_subimage.fits
    Append Image    HD163296_C18O_2-1_subimage.fits
    # match C18O cube to 13CO cube spatially and spectrally via the image list widget
    Click Element    ${IMAGE_LIST_SECOND_MATCHING_XY}
    Click Element    data:testid:image-list-1-matching-z
    Load Region File    region_003.crtf
    Click Element    //*[contains(text(), "Region List")]
    # select the rectangle region
    Click Element    data:testid:region-list-table-row-2
    Click Element    id:SpectralProfilerButton
    # select the image checkbox to enable image multi-plot mode and select all images to show profiles
    Click Element    //*[@data-testid="spectral-profiler-0-content"]//*[contains(text(), "Image")]
    Click Element    //*[@data-testid="spectral-profiler-image-dropdown"]
    Click Element    //*[normalize-space(text())='0: HD163296_13CO_2-1_subimage.fits (matched)']
    Click Element    //*[normalize-space(text())='Z Profile']
    # change profile styling
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Click Element    //*[contains(text(), "Styling")]
    # increase the line width in the profile plot
    Repeat Keyword    4    Click Element    data:testid:profiler-settings-line-width-input-increment-button
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check_${key}.png
    # apply smoothing with the binning method
    Click Element    data:testid:smoothing-button
    Click Element    data:testid:smoothing-settings-method-dropdown
    Click Element    //option[contains(text(), "Binning")]
    Click Element    css:[data-testid="smoothing-settings-overlay-toggle"] + span
    Repeat Keyword    2    Click Element    data:testid:smoothing-settings-binning-width-input-increment-button
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check2_${key}.png
    Exported Smoothing Should Be    Binning    4    n_profiles=${2}

    Set Selenium Speed    0
    PNG Images Should Be Different    check_${key}.png    check2_${key}.png
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    372,16,424,47
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    361,35,429,60
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    372,16,361,35    
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    424,47,429,60
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    372,16,429,60
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    361,35,424,47
    PNG Two Pixels Should Not Have Matched RGBA    check2_${key}.png    372,16,463,28
    PNG Two Pixels Should Not Have Matched RGBA    check2_${key}.png    361,35,463,28
    PNG Two Pixels Should Not Have Matched RGBA    check2_${key}.png    372,16,463,28
    PNG Two Pixels Should Not Have Matched RGBA    check2_${key}.png    424,47,463,28
    Remove Files    check_${key}.png    check2_${key}.png

    # test workspace snapshot
    Drag And Drop By Offset    data:testid:spectral-profiler-0-header-title    0    300
    Mouse Over    ${VIEWER_10_CANVAS}
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Spectral Profile Fitting Guess Then Fit
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    # enter the point region creation mode via the region shortcut button
    # create a point region at the center of the image view
    Create Point Region At Coordinates    ${VIEWER_DIV}    0    0
    # launch the region config dialog by double-clicking the point region
    Double Click Element    ${VIEWER_DIV}
    # switch to image Cooridnate and set a new center position
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="X Coordinate"]    DELETE
    Input Text    //input[@placeholder="X Coordinate"]    63
    Press Keys    //input[@placeholder="Y Coordinate"]    DELETE
    Input Text    //input[@placeholder="Y Coordinate"]    43
    # click the image Cooridnate radio button again to apply changes
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button
    # launch a spectral profiler widget
    Click Element    id:SpectralProfilerButton
    #Sleep    0.5
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check_${key}.png
    # click the profile fitting button
    Click Element    ${PROFILE_FITTING_BUTTON}
    # click the auto detect button    
    Click Element    ${PROFILE_FITTING_AUTO_DETECT_BUTTON}
    Set Selenium Speed    0
    # check the auto detect results
    Element Should Contain    data:testid:profile-fitting-auto-detect-info    detected 5 components.
    Element Attribute Value Should Be    data:testid:profile-fitting-component-input    value    5
    Element Attribute Value Should Be    data:testid:profile-fitting-center-input    value    349.47310991224464
    Element Attribute Value Should Be    data:testid:profile-fitting-amplitude-input    value    0.17664572759531438
    Element Attribute Value Should Be    data:testid:profile-fitting-fwhm-input    value    0.004394980985239272
    Set Selenium Speed    ${DELAY}
    # close the profile fitting dialog
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    #Sleep    0.5
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check2_${key}.png
    Set Selenium Speed    0
    PNG Images Should Be Different    check_${key}.png    check2_${key}.png
    PNG Two Pixels Should Not Have Matched RGBA    check2_${key}.png    100,80,197,80
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    197,80,409,80
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    409,80,538,80
    PNG Two Pixels Should Have Matched RGBA    check2_${key}.png    538,80,583,80
    PNG Two Pixels Should Not Have Matched RGBA    check2_${key}.png    583,80,738,80
    PNG Two Pixels Should Not Have Matched RGBA    check2_${key}.png    738,80,100,80    
    Set Selenium Speed    ${DELAY}
    # launch the profile fitting dialog
    Click Element    ${PROFILE_FITTING_BUTTON}
    # click the auto detect button
    Click Element    ${PROFILE_FITTING_AUTO_DETECT_BUTTON}
    # make the fit button visible and click it to trigger profile fitting
    Scroll Element Into View    ${PROFILE_FITTING_FIT_BUTTON}
    Click Element    ${PROFILE_FITTING_FIT_BUTTON}
    Set Selenium Speed    0
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Component #1
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Center \= 349.387533 (GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Center Error \= 0.000084 (0.000%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Amplitude \= 0.190430 (Jy/beam)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Amplitude Error \= 0.006077 (3.191%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    FWHM \= 0.005394 (GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    FWHM Error \= 0.000199 (3.685%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Integral \= 0.001093 (Jy/beam * GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Integral Error ~\= 0.000035 (3.191%)

    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Component #2
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Center \= 349.421432 (GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Center Error \= 0.000071 (0.000%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Amplitude \= 0.208667 (Jy/beam)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Amplitude Error \= 0.006609 (3.167%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    FWHM \= 0.004561 (GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    FWHM Error \= 0.000167 (3.657%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Integral \= 0.001013 (Jy/beam * GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Integral Error ~\= 0.000032 (3.167%)

    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Component #3
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Center \= 349.441466 (GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Center Error \= 0.000090 (0.000%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Amplitude \= 0.215326 (Jy/beam)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Amplitude Error \= 0.005998 (2.786%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    FWHM \= 0.005877 (GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    FWHM Error \= 0.000233 (3.967%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Integral \= 0.001347 (Jy/beam * GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Integral Error ~\= 0.000044 (3.248%)

    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Component #4
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Center \= 349.448644 (GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Center Error \= 0.000075 (0.000%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Amplitude \= 0.212583 (Jy/beam)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Amplitude Error \= 0.007165 (3.371%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    FWHM \= 0.003906 (GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    FWHM Error \= 0.000181 (4.622%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Integral \= 0.000884 (Jy/beam * GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Integral Error ~\= 0.000037 (4.206%)

    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Component #5
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Center \= 349.473138 (GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Center Error \= 0.000068 (0.000%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Amplitude \= 0.205475 (Jy/beam)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Amplitude Error \= 0.006969 (3.392%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    FWHM \= 0.004102 (GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    FWHM Error \= 0.000161 (3.916%)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Integral \= 0.000897 (Jy/beam * GHz)
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Integral Error ~\= 0.000030 (3.392%)
    Set Selenium Speed    ${DELAY}
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}    # close fitting dialog
    #Sleep    0.5
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check3_${key}.png
    Set Selenium Speed    0   
    PNG Images Should Be Different    check_${key}.png    check3_${key}.png
    PNG Images Should Be Different    check2_${key}.png    check3_${key}.png
    PNG Two Pixels Should Not Have Matched RGBA    check3_${key}.png    180,32,193,32
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    193,32,409,21
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    409,21,536,16
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    536,16,581,16
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    581,16,737,23
    # chech residual dots
    PNG Two Pixels Should Have Matched RGBA    check3_${key}.png    737,23,202,147
    Set Selenium Speed    ${DELAY}
    Click Element    ${PROFILE_FITTING_BUTTON}    # profile fitting button

    # test workspace snapshot
    Test Workspace Snapshot

    Scroll Element Into View    ${PROFILE_FITTING_RESET_BUTTON}
    Click Element    ${PROFILE_FITTING_RESET_BUTTON}    # reset button
    Set Selenium Speed    0
    # check the default initial values
    Element Attribute Value Should Be    data:testid:profile-fitting-component-input    value    1
    Element Attribute Value Should Be    data:testid:profile-fitting-center-input    value    0
    Element Attribute Value Should Be    data:testid:profile-fitting-amplitude-input    value    0
    Element Attribute Value Should Be    data:testid:profile-fitting-fwhm-input    value    0
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    ${EMPTY}
    Set Selenium Speed    ${DELAY}
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}    # close fitting dialog
    #Sleep    0.5
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check4_${key}.png
    PNG Images Should Be Identical    check_${key}.png    check4_${key}.png
    Remove Files    check_${key}.png    check2_${key}.png    check3_${key}.png    check4_${key}.png    
    [Teardown]    Kill carta_backend And Close Browser



Spectral Profile Fitting with Rest Frame Conversion
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    CO_6_5_z20_cube.fits
    Mouse Over    ${VIEWER_DIV}
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # enable the settings dialog
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    # enable rest frame conversion x-axis
    Click Element    //*[contains(text(), "X-axis")]
    # enable rest frame conversion y-axis
    Click Element    //*[contains(text(), "Y-axis")]
    # switch to redshift mode
    Click Element    data:testid:spectral-profiler-shift-mode-dropdown
    Click Element    //*[normalize-space(text())='Redshift (z)']
    # set z to 20
    Press Keys    data:testid:spectral-profiler-redshift-input    DELETE
    Input Text    data:testid:spectral-profiler-redshift-input    20
    Click Element    //*[contains(text(), "Redshift (z)")]
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button
    # trigger profile fitting
    # click the profile fitting button
    Click Element    ${PROFILE_FITTING_BUTTON}
    # click the auto detect button    
    Click Element    ${PROFILE_FITTING_AUTO_DETECT_BUTTON}
    # make the fit button visible and click it to trigger profile fitting
    Scroll Element Into View    ${PROFILE_FITTING_FIT_BUTTON}
    Click Element    ${PROFILE_FITTING_FIT_BUTTON}
    Set Selenium Speed    0
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Center = 691.462729 (GHz (rest frame))
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Amplitude = 1.327226 (Jy/beam (rest frame))
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    FWHM = 0.654178 (GHz (rest frame))
    Element Should Contain    ${PROFILE_FITTING_RESULT_TAB}    Integral = 0.924215 (Jy/beam (rest frame) * GHz (rest frame))

    # test workspace snapshot
    Scroll Element Into View    //*[contains(text(), "Conversion")]
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser




# TODO: add multi-profile test for polarization when the bug is fixed.



Multiple Polarizations
    [Documentation]    The expected values are computed from the pixel values in the file.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load IQU Cube With Cursor At Center
    Click Element    id:SpectralProfilerButton
    Spectral Info Should Be    Data: (115.2712 GHz, 1.00e+1)
    # a single polarization, without the multiple selection mode
    Select In Spectral Profiler    polarization    stokes-q
    Selection In Spectral Profiler Should Be    polarization    Stokes Q
    Spectral Info Should Be    Data: (115.2712 GHz, 7.55e-1)

    # all polarizations, including the computed ones. The units are different, so there is no unit in the label
    Toggle Multiple Selection    polarization    ${True}
    Selection In Spectral Profiler Should Be    polarization    Stokes Q
    Select In Spectral Profiler    polarization    current    stokes-i    stokes-u    plinear    pflinear    pangle
    Selection In Spectral Profiler Should Be    polarization    Current,Stokes I,Plinear,PFlinear,Pangle,Stokes Q,Stokes U
    ${label}=    Set Variable    image_IQU.fits, Cursor, Statistic Sum, Coordinate
    Spectral Info Should Be
    ...    Data: (115.2712 GHz, 1.00e+1), ${label} Current
    ...    Data: (115.2712 GHz, 1.00e+1), ${label} Stokes I
    ...    Data: (115.2712 GHz, 9.74e-1), ${label} Plinear
    ...    Data: (115.2712 GHz, 9.70e+0), ${label} PFlinear
    ...    Data: (115.2712 GHz, 1.96e+1), ${label} Pangle
    ...    Data: (115.2712 GHz, 7.55e-1), ${label} Stokes Q
    ...    Data: (115.2712 GHz, 6.15e-1), ${label} Stokes U
    ${profiles}=    Export Spectral Profiles    7
    ${name}=    Set Variable    image_IQU.fits Z-profile-Cursor-Statistic_Sum-Coordinate
    Exported Profile Should Match    ${profiles}    ${name}_Current    Value    1.0031381607e+01    1.0079112053e+01
    Exported Profile Should Match    ${profiles}    ${name}_Stokes_I    Value    1.0031381607e+01    1.0079112053e+01
    Exported Profile Should Match    ${profiles}    ${name}_Stokes_Q    Value    7.5465911627e-01    6.4677184820e-01
    Exported Profile Should Match    ${profiles}    ${name}_Stokes_U    Value    6.1499863863e-01    7.8242826462e-01
    Exported Profile Should Match    ${profiles}    ${name}_Plinear    Value    9.7351615666e-01    1.0151393071e+00
    Exported Profile Should Match    ${profiles}    ${name}_PFlinear    Value    9.7047066376e+00    1.0071713677e+01
    Exported Profile Should Match    ${profiles}    ${name}_Pangle    Value    1.9588909774e+01    2.5211070171e+01

    # the label has a unit again when the units are the same
    Select In Spectral Profiler    polarization    pflinear    pangle
    ${profiles}=    Export Spectral Profiles    5
    Exported Profile Should Match    ${profiles}    ${name}_Plinear    Value (Jy/pixel)    9.7351615666e-01    1.0151393071e+00
    Select In Spectral Profiler    polarization    pflinear    current    stokes-i    stokes-q    stokes-u    plinear
    Spectral Info Should Be    Data: (115.2712 GHz, 9.70e+0)
    ${profiles}=    Export Spectral Profiles    1
    Exported Profile Should Match    ${profiles}    ${name}_PFlinear    Value (%)    9.7047066376e+00    1.0071713677e+01
    Select In Spectral Profiler    polarization    pangle    pflinear
    ${profiles}=    Export Spectral Profiles    1
    Exported Profile Should Match    ${profiles}    ${name}_Pangle    Value (degree)    1.9588909774e+01    2.5211070171e+01

    # several polarizations are selected, so the widget goes back to the polarization of the image
    Select In Spectral Profiler    polarization    stokes-u
    Toggle Multiple Selection    polarization    ${False}
    Selection In Spectral Profiler Should Be    polarization    Current
    Spectral Info Should Be    Data: (115.2712 GHz, 1.00e+1)
    [Teardown]    Kill carta_backend And Close Browser



All Statistics Of A Region
    [Documentation]    The expected values are computed from the pixel values in the file.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load IQU Cube With Cursor At Center
    Create Rectangle Region At Image Center
    Click Element    id:SpectralProfilerButton
    Spectral Info Should Be    Data: (115.2712 GHz, 4.07e-1)
    Toggle Multiple Selection    statistic    ${True}
    Selection In Spectral Profiler Should Be    statistic    Mean
    # Chrome downloads at most 10 files at once, so export the profiles in two batches
    Select In Spectral Profiler    statistic    sum    fluxdensity    rms    sumsq    stddev    min    max
    ${profiles}=    Export Spectral Profiles    8
    Select In Spectral Profiler    statistic    extrema    median    q1    q3    quartile-(q3-q1)    medabsdevmed
    ...    sum    fluxdensity    mean    rms    sumsq    stddev    min    max
    ${more_profiles}=    Export Spectral Profiles    6
    Set To Dictionary    ${profiles}    &{more_profiles}
    ${name}=    Set Variable    image_IQU.fits Z-profile-Region_1-Statistic
    # Name, unit, value of the first channel, value of the last channel. The first batch has different units, so there
    # is no unit in the label
    FOR    ${statistic}    ${label}    ${first}    ${last}    IN
    ...    Sum    Value    1.0170428052e+01    9.3250046722e+00
    ...    FluxDensity    Value    1.0170428052e+01    9.3250046722e+00
    ...    Mean    Value    4.0681712206e-01    3.7300018689e-01
    ...    RMS    Value    2.0078543705e+00    2.0190691427e+00
    ...    StdDev    Value    2.0067539612e+00    2.0252343135e+00
    ...    SumSq    Value    1.0078697933e+02    1.0191600508e+02
    ...    Min    Value    -1.5639944375e-01    -2.5738766789e-01
    ...    Max    Value    1.0031381607e+01    1.0079112053e+01
    ...    Extrema    Value (Jy/pixel)    1.0031381607e+01    1.0079112053e+01
    ...    Median    Value (Jy/pixel)    1.3642311096e-03    -5.9140682220e-02
    ...    Q1    Value (Jy/pixel)    -5.6332018226e-02    -1.1177682877e-01
    ...    Q3    Value (Jy/pixel)    7.9687073827e-02    7.6537035406e-02
    ...    Quartile_(Q3-Q1)    Value (Jy/pixel)    1.3601909205e-01    1.8831386417e-01
    ...    MedAbsDevMed    Value (Jy/pixel)    6.4384177327e-02    7.2169214487e-02
        Exported Profile Should Match    ${profiles}    ${name}_${statistic}-Coordinate_Current    ${label}    ${first}    ${last}
    END

    # with one statistic, the label has the unit of the statistic
    Toggle Multiple Selection    statistic    ${False}
    Selection In Spectral Profiler Should Be    statistic    Mean
    FOR    ${option}    ${statistic}    ${unit}    ${first}    ${last}    IN
    ...    mean    Mean    Jy/pixel    4.0681712206e-01    3.7300018689e-01
    ...    fluxdensity    FluxDensity    Jy    1.0170428052e+01    9.3250046722e+00
    ...    sumsq    SumSq    (Jy/pixel)^2    1.0078697933e+02    1.0191600508e+02
        Select In Spectral Profiler    statistic    ${option}
        Selection In Spectral Profiler Should Be    statistic    ${statistic}
        ${profiles}=    Export Spectral Profiles    1
        Exported Profile Should Match    ${profiles}    ${name}_${statistic}-Coordinate_Current    Value (${unit})    ${first}    ${last}
    END

    # statistics are not available for the cursor, which has only one pixel
    Select In Spectral Profiler    region    cursor
    Spectral Info Should Be    Data: (115.2712 GHz, 1.00e+1)
    Element Should Have Class    data:testid:spectral-profiler-statistic-dropdown    bp6-disabled
    Select In Spectral Profiler    region    region-1
    Spectral Info Should Be    Data: (115.2712 GHz, 1.01e+2)
    [Teardown]    Kill carta_backend And Close Browser



Region Selection Rules
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Load Region File    region_001.crtf
    # a line region has no spectral profile, so it is not an option
    Click Element    ${LINE_REGION_SHORTCUT_BUTTON}
    Drag And Drop By Offset    ${VIEWER_DIV}    60    60
    Click Element    id:SpectralProfilerButton
    Move Spectral Profiler Off The Region List
    Click Element    //*[contains(text(), "Region List")]
    Page Should Contain Element    data:testid:region-list-table-row-6
    Click Element    data:testid:region-list-table-row-5
    Options In Spectral Profiler Should Be    region    [x] Active    Cursor    Region 1    Region 2    Region 3    Region 4

    # the default selection follows the active region, and a fixed region does not
    Spectral Export Name Should Be    Region_4-Statistic_Mean
    Click Element    data:testid:region-list-table-row-3
    Spectral Export Name Should Be    Region_2-Statistic_Mean
    Select In Spectral Profiler    region    region-3
    Click Element    data:testid:region-list-table-row-5
    Spectral Export Name Should Be    Region_3-Statistic_Mean
    # Make the fixed region the active one. Otherwise, CARTA replaces it with the active region below
    Click Element    data:testid:region-list-table-row-4

    # multiple selection mode: "Active" is disabled, and the last region stays selected
    Toggle Multiple Selection    region    ${True}
    Options In Spectral Profiler Should Be    region    Active (disabled)    Cursor    Region 1    Region 2    [x] Region 3    Region 4
    Select In Spectral Profiler    region    region-3
    Selection In Spectral Profiler Should Be    region    Region 3
    Select In Spectral Profiler    region    region-4    region-1
    Selection In Spectral Profiler Should Be    region    Region 1,Region 3,Region 4
    # Region 1 is a point, so its statistic is the sum
    Spectral Labels Should Be    Region 1, Statistic Sum    Region 3, Statistic Mean    Region 4, Statistic Mean

    # another category in the multiple selection mode replaces this one. Several regions become the active region
    Toggle Multiple Selection    statistic    ${True}
    Checkbox Should Not Be Selected    ${SPECTRAL_PROFILER_CONTENT}//label[normalize-space()="Region"]/input
    Selection In Spectral Profiler Should Be    region    Active
    Select In Spectral Profiler    statistic    max    min
    Spectral Labels Should Be    Region 3, Statistic Mean    Region 3, Statistic Min    Region 3, Statistic Max
    # several statistics become the mean
    Toggle Multiple Selection    region    ${True}
    Selection In Spectral Profiler Should Be    statistic    Mean
    Selection In Spectral Profiler Should Be    region    Region 3
    Select In Spectral Profiler    region    region-2    region-4
    Spectral Labels Should Be    Region 2, Statistic Mean    Region 3, Statistic Mean    Region 4, Statistic Mean

    # the profile of a deleted region is removed, and the cursor replaces the last region
    Delete Region In Region List    5
    Spectral Labels Should Be    Region 2, Statistic Mean    Region 3, Statistic Mean
    Select In Spectral Profiler    region    region-2
    Selection In Spectral Profiler Should Be    region    Region 3
    Delete Region In Region List    4
    Selection In Spectral Profiler Should Be    region    Cursor
    Options In Spectral Profiler Should Be    region    Active (disabled)    [x] Cursor    Region 1    Region 2
    [Teardown]    Kill carta_backend And Close Browser



Profiles Follow Image Matching
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_13CO_2-1_subimage.fits
    Append Image    HD163296_C18O_2-1_subimage.fits
    Append Image    HD163296_CO_2_1_subimage.fits
    FOR    ${index}    IN    1    2
        Click Element    data:testid:image-list-${index}-matching-xy
        Click Element    data:testid:image-list-${index}-matching-z
    END
    Load Region File    region_003.crtf
    Click Element    id:SpectralProfilerButton
    Move Spectral Profiler Off The Image List
    Toggle Multiple Selection    image    ${True}
    Options In Spectral Profiler Should Be    image    Active (matched) (disabled)    0: HD163296_13CO_2-1_subimage.fits (matched)
    ...    1: HD163296_C18O_2-1_subimage.fits (matched)    [x] 2: HD163296_CO_2_1_subimage.fits (matched)
    Select Images In Spectral Profiler    0    1
    Spectral Images Should Be    HD163296_13CO_2-1_subimage.fits    HD163296_C18O_2-1_subimage.fits    HD163296_CO_2_1_subimage.fits

    # an image that is not matched spectrally anymore is removed, and it does not come back
    Click Element    data:testid:image-list-1-matching-z
    Spectral Images Should Be    HD163296_13CO_2-1_subimage.fits    HD163296_CO_2_1_subimage.fits
    Click Element    data:testid:image-list-1-matching-z
    Options In Spectral Profiler Should Be    image    Active (matched) (disabled)    [x] 0: HD163296_13CO_2-1_subimage.fits (matched)
    ...    1: HD163296_C18O_2-1_subimage.fits (matched)    [x] 2: HD163296_CO_2_1_subimage.fits (matched)
    # the same for an image that is not matched spatially
    Select Images In Spectral Profiler    1
    Click Element    data:testid:image-list-1-matching-xy
    Spectral Images Should Be    HD163296_13CO_2-1_subimage.fits    HD163296_CO_2_1_subimage.fits
    Click Element    data:testid:image-list-1-matching-xy
    Select Images In Spectral Profiler    1
    Spectral Images Should Be    HD163296_13CO_2-1_subimage.fits    HD163296_C18O_2-1_subimage.fits    HD163296_CO_2_1_subimage.fits

    # closing the active image removes its profile
    Close Image
    Wait Until Page Does Not Contain Element    ${IMAGE_LIST_THIRD_IMAGE_NAME}
    Spectral Images Should Be    HD163296_13CO_2-1_subimage.fits    HD163296_C18O_2-1_subimage.fits
    [Teardown]    Kill carta_backend And Close Browser



Matched Images Without Common Intensity Unit
    [Documentation]    Without a beam, Jy/beam and K cannot be converted into each other.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_Jy_per_beam_no_beam.fits
    Append Image    image_K_no_beam.fits
    Click Element    data:testid:image-list-1-matching-xy
    Click Element    data:testid:image-list-1-matching-z
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    id:SpectralProfilerButton
    Toggle Multiple Selection    image    ${True}
    Select Images In Spectral Profiler    0
    # the profile of the first image is selected, but not visible
    Options In Spectral Profiler Should Be    image    Active (matched) (disabled)    [x] 0: image_Jy_per_beam_no_beam.fits (matched) (hidden)
    ...    [x] 1: image_K_no_beam.fits (matched)
    Page Should Contain Element    data:testid:spectral-profiler-info-0
    Page Should Not Contain Element    data:testid:spectral-profiler-info-1
    ${profiles}=    Export Spectral Profiles    1
    Dictionary Should Contain Key    ${profiles}    image_K_no_beam.fits Z-profile-Cursor-Statistic_Sum-Coordinate_Current
    [Teardown]    Kill carta_backend And Close Browser



Extra Statistics Turned Off
    [Documentation]    This test changes the preferences, so it uses its own home folder for CARTA.
    [Setup]    Run Keywords    Use Private Preferences    AND    Setup carta_backend And Open Browser To CARTA
    Load IQU Cube With Cursor At Center
    Create Rectangle Region At Image Center
    Click Element    id:SpectralProfilerButton
    @{standard}=    Create List    Sum    FluxDensity    [x] Mean    RMS    StdDev    SumSq    Min    Max    Extrema
    Options In Spectral Profiler Should Be    statistic    @{standard}
    ...    Median (disabled)    Q1 (disabled)    Q3 (disabled)    Quartile (Q3-Q1) (disabled)    MedAbsDevMed (disabled)
    Toggle Extra Statistics    ${QUANTILE_CHECKBOX}    selected=${True}
    Toggle Extra Statistics    ${MAD_CHECKBOX}    selected=${True}
    Options In Spectral Profiler Should Be    statistic    @{standard}    Median    Q1    Q3    Quartile (Q3-Q1)    MedAbsDevMed

    # a single extra statistic that is turned off is replaced by the mean
    Select In Spectral Profiler    statistic    median
    Spectral Info Should Be    Data: (115.2712 GHz, 1.36e-3)
    Toggle Extra Statistics    ${QUANTILE_CHECKBOX}    selected=${False}
    Selection In Spectral Profiler Should Be    statistic    Mean
    Spectral Info Should Be    Data: (115.2712 GHz, 4.07e-1)

    # from several statistics, only the ones that are turned off are removed
    Toggle Extra Statistics    ${QUANTILE_CHECKBOX}    selected=${True}
    Toggle Multiple Selection    statistic    ${True}
    Select In Spectral Profiler    statistic    max    q3    medabsdevmed
    Spectral Labels Should Be    Region 1, Statistic Mean    Region 1, Statistic Max    Region 1, Statistic Q3    Region 1, Statistic MedAbsDevMed
    Toggle Extra Statistics    ${QUANTILE_CHECKBOX}    selected=${False}
    Spectral Labels Should Be    Region 1, Statistic Mean    Region 1, Statistic Max    Region 1, Statistic MedAbsDevMed
    # a disabled statistic cannot be selected
    Select In Spectral Profiler    statistic    q1
    Selection In Spectral Profiler Should Be    statistic    Mean,Max,MedAbsDevMed
    [Teardown]    Run Keywords    Kill carta_backend And Close Browser    AND    Remove Private Preferences



Channel Linking With Image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load IQU Cube With Cursor At Center
    Click Element    //*[contains(text(), "Animator")]
    Click Element    id:SpectralProfilerButton
    # the widget follows the channel of the animator
    Spectral Info Should Be    Data: (115.2712 GHz, 1.00e+1)
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Spectral Info Should Be    Data: (115.270815 GHz, 1.01e+1)
    Click Element    ${ANIMATOR_LAST_BUTTON}
    Spectral Info Should Be    Data: (115.133163 GHz, 1.01e+1)

    # the image follows a click on the plot
    ${frequency_1}=    Get Cursor Frequency On Spectral Plot    -100
    Click Element At Coordinates    ${SPECTRAL_PROFILER_STAGE}    -100    0
    Image Frequency Should Be    ${frequency_1}
    ${frequency_2}=    Get Cursor Frequency On Spectral Plot    150
    Should Be True    ${frequency_2} > ${frequency_1} + 0.03
    Click Element At Coordinates    ${SPECTRAL_PROFILER_STAGE}    150    0
    Image Frequency Should Be    ${frequency_2}
    ${data}=    Get Spectral Info
    Should Start With    ${data}[0]    Data: (${frequency_2} GHz,

    # the image follows the marker of the channel. A drag that does not start on the marker would zoom the plot instead
    ${frequency_3}=    Get Cursor Frequency On Spectral Plot    50
    Drag On Spectral Plot    150    0    50    0
    Image Frequency Should Be    ${frequency_3}    tolerance=0.0008
    ${frequency}=    Get Cursor Frequency On Spectral Plot    150
    Should Be Equal    ${frequency}    ${frequency_2}
    [Teardown]    Kill carta_backend And Close Browser



Plot Zoom And Ranges
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load IQU Cube With Cursor At Center
    Click Element    id:SpectralProfilerButton
    Open Spectral Profiler Settings Beside Plot    Styling
    # the full range of the frequency, and the range of the values with some margin
    ${full}=    Get Spectral Plot Ranges
    Spectral Plot Range Should Be    X min    115.13316330262583
    Spectral Plot Range Should Be    X max    115.2712
    Should Be True    9.6 < ${full}[2] < 9.715154647827148
    Should Be True    10.269715309143066 < ${full}[3] < 10.35
    Reset Range Button Should Be Disabled    ${True}

    # drag horizontally, vertically and diagonally
    ${left}=    Get Cursor Frequency On Spectral Plot    -200
    ${right}=    Get Cursor Frequency On Spectral Plot    100
    Drag On Spectral Plot    -200    0    100    0
    Spectral Plot Range Should Be    X min    ${left}    tolerance=0.0006
    Spectral Plot Range Should Be    X max    ${right}    tolerance=0.0006
    # the range of the values follows the visible channels
    ${ranges}=    Get Spectral Plot Ranges
    Should Be True    ${full}[2] <= ${ranges}[2] < ${ranges}[3] <= ${full}[3]
    Reset Range Button Should Be Disabled    ${False}
    Reset Spectral Plot Range By Double Click    ${full}
    Drag On Spectral Plot    0    -50    0    20
    Spectral Plot Range Should Be    X min    ${full}[0]
    Spectral Plot Range Should Be    X max    ${full}[1]
    ${ranges}=    Get Spectral Plot Ranges
    Should Be True    ${full}[2] < ${ranges}[2] < ${ranges}[3] < ${full}[3]
    Reset Spectral Plot Range By Double Click    ${full}
    Drag On Spectral Plot    -200    -50    100    20
    Spectral Plot Range Should Be    X min    ${left}    tolerance=0.0006
    Spectral Plot Range Should Be    X max    ${right}    tolerance=0.0006
    Spectral Plot Range Should Be    Y min    ${ranges}[2]
    Spectral Plot Range Should Be    Y max    ${ranges}[3]

    # drag with the shift key to pan: the range moves to the higher frequency and keeps its width
    ${before}=    Get Spectral Plot Ranges
    Drag On Spectral Plot    100    0    0    0    shift=${True}
    ${after}=    Get Spectral Plot Ranges
    Should Be True    ${after}[0] > ${before}[0] + 0.005
    Should Be True    abs((${after}[1] - ${after}[0]) - (${before}[1] - ${before}[0])) < 1e-6
    Reset Spectral Plot Range By Double Click    ${full}

    # one step of the wheel removes 30% of the range
    Scroll On Spectral Plot    -300
    ${zoomed}=    Get Spectral Plot Ranges
    Should Be True    abs((${zoomed}[1] - ${zoomed}[0]) / (${full}[1] - ${full}[0]) - 0.7) < 1e-6
    Should Be True    ${full}[0] < ${zoomed}[0] and ${zoomed}[1] < ${full}[1]
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//button[contains(@class, "reset-range-button")]
    Spectral Plot Range Should Be    X min    ${full}[0]
    Spectral Plot Range Should Be    X max    ${full}[1]
    Reset Range Button Should Be Disabled    ${True}

    # type the ranges. The plot shows them, so the same position in the plot has another frequency
    Enter Spectral Plot Range    X min    115.15
    Enter Spectral Plot Range    X max    115.17
    Enter Spectral Plot Range    Y min    9.8
    Enter Spectral Plot Range    Y max    10.1
    ${ranges}=    Get Spectral Plot Ranges
    Should Be Equal    ${ranges}    ${{[115.15, 115.17, 9.8, 10.1]}}
    ${left}=    Get Cursor Frequency On Spectral Plot    -300
    ${right}=    Get Cursor Frequency On Spectral Plot    100
    Should Be True    115.15 < ${left} < ${right} < 115.17
    # invalid ranges are replaced by the current ones
    Enter Spectral Plot Range    X min    115.2
    Enter Spectral Plot Range    X max    115.1
    Enter Spectral Plot Range    Y min    11
    Enter Spectral Plot Range    Y max    9
    ${ranges}=    Get Spectral Plot Ranges
    Should Be Equal    ${ranges}    ${{[115.15, 115.17, 9.8, 10.1]}}
    Reset Spectral Plot Range By Double Click    ${full}
    [Teardown]    Kill carta_backend And Close Browser



Plot Styling And Cursor Info Options
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Load IQU Cube With Cursor At Center
    Click Element    id:SpectralProfilerButton
    Spectral Info Should Be    Data: (115.2712 GHz, 1.00e+1)
    Capture Spectral Plot    steps

    # line styles. The point size is only available for points, and the line width is only available for lines
    Open Spectral Profiler Settings Beside Plot    Styling
    ${line_width}=    Spectral Settings Field    Line width
    ${point_size}=    Spectral Settings Field    Point size
    Element Should Be Enabled    ${line_width}//input
    Element Should Be Disabled    ${point_size}//input
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//*[@data-icon="timeline-line-chart"]
    Capture Spectral Plot    lines
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//*[@data-icon="scatter-plot"]
    Element Should Be Disabled    ${line_width}//input
    Element Should Be Enabled    ${point_size}//input
    Capture Spectral Plot    points
    Repeat Keyword    4    Click Element    ${point_size}//button[@aria-label="increment"]
    Capture Spectral Plot    large_points
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//*[@data-icon="step-chart"]
    Capture Spectral Plot    steps_again
    # color of the line
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//button[contains(@class, "colorselect")]
    Click Element    //ul[.//*[contains(@class, "custom-color")]]/li[4]/a
    Capture Spectral Plot    color
    Spectral Plots Should Be Different    steps    lines
    Spectral Plots Should Be Different    steps    points
    Spectral Plots Should Be Different    points    large_points
    Spectral Plots Should Be Identical    steps    steps_again
    Spectral Plots Should Be Different    steps    color

    # mean and RMS of the 360 channels, computed from the pixel values in the file
    ${mean_rms}=    Spectral Settings Field    Show mean/RMS
    Click Element    ${mean_rms}//span[contains(@class, "control-indicator")]
    Spectral Info Should Be    Data: (115.2712 GHz, 1.00e+1), Mean/RMS: 1.0e+1/1.01e-1
    Capture Spectral Plot    mean_rms
    Spectral Plots Should Be Different    color    mean_rms    match_rate=99.0 10

    # the spectral axis in another coordinate
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//*[@role="tab" and normalize-space()="Conversion"]
    ${secondary_info}=    Spectral Settings Field    Secondary info
    Click Element    ${secondary_info}//span[contains(@class, "control-indicator")]
    ${secondary_coordinate}=    Spectral Settings Field    Secondary coordinate
    Select From List By Label    ${secondary_coordinate}//select    Channel
    Spectral Info Should Be    Data: (115.2712 GHz, Channel 0, 1.00e+1), Mean/RMS: 1.0e+1/1.01e-1
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}

    # the mean and the RMS are only available for a single profile
    Toggle Multiple Selection    polarization    ${True}
    Select In Spectral Profiler    polarization    stokes-q
    Spectral Info Should Be
    ...    Data: (115.2712 GHz, Channel 0, 1.00e+1), image_IQU.fits, Cursor, Statistic Sum, Coordinate Current
    ...    Data: (115.2712 GHz, Channel 0, 7.55e-1), image_IQU.fits, Cursor, Statistic Sum, Coordinate Stokes Q
    Toggle Multiple Selection    polarization    ${False}
    Spectral Info Should Be    Data: (115.2712 GHz, Channel 0, 1.00e+1), Mean/RMS: 1.0e+1/1.01e-1
    [Teardown]    Run Keywords    Remove Files    ${OUTPUT DIR}/spectral_*_${KEY}.png    AND    Kill carta_backend And Close Browser



Profiles Update With Cursor And Region
    [Documentation]    The expected values are computed from the pixel values in the file.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load IQU Cube With Cursor At Center
    Click Element    id:SpectralProfilerButton
    Move Spectral Profiler Off The Image
    ${name}=    Set Variable    image_IQU.fits Z-profile-Cursor-Statistic_Sum-Coordinate_Current
    Spectral Info Should Be    Data: (115.2712 GHz, 1.00e+1)
    # the pixel on the right, and the pixel above. A pixel of the image has about 38 pixels on the screen
    Move Cursor On Image    39    0    Image: (6, 5)
    Spectral Info Should Be    Data: (115.2712 GHz, 3.53e-2)
    Move Cursor On Image    0    -39    Image: (5, 6)
    Spectral Info Should Be    Data: (115.2712 GHz, 1.39e-1)
    ${profiles}=    Export Spectral Profiles    1
    Exported Profile Should Match    ${profiles}    ${name}    Value (Jy/pixel)    1.3872657716e-01    -1.1177682877e-01

    # a new region becomes the active region, and the widget follows its changes
    Create Rectangle Region At Image Center
    ${name}=    Set Variable    image_IQU.fits Z-profile-Region_1-Statistic_Mean-Coordinate_Current
    Spectral Info Should Be    Data: (115.2712 GHz, 4.07e-1)
    Double Click Element    ${VIEWER_DIV}
    Set Region Properties In Image Coordinate    X Coordinate=2
    Spectral Info Should Be    Data: (115.2712 GHz, 2.83e-3)
    ${profiles}=    Export Spectral Profiles    1
    Exported Profile Should Match    ${profiles}    ${name}    Value (Jy/pixel)    2.8345638886e-03    -1.3112769518e-02
    ...    rotbox[[2.000000pix, 5.000000pix], [5.000000pix, 5.000000pix], 0.000000deg]
    Double Click Element At Offset    ${VIEWER_DIV}    -115    0
    Set Region Properties In Image Coordinate    X Coordinate=5    Width=3    Height=3
    Spectral Info Should Be    Data: (115.2712 GHz, 1.12e+0)
    ${profiles}=    Export Spectral Profiles    1
    Exported Profile Should Match    ${profiles}    ${name}    Value (Jy/pixel)    1.1157349385e+00    1.0685549788e+00
    ...    rotbox[[5.000000pix, 5.000000pix], [3.000000pix, 3.000000pix], 0.000000deg]

    # without the region, the widget shows the cursor again
    Click Element    ${VIEWER_DIV}
    Press Keys    None    DELETE
    Spectral Export Name Should Be    Cursor-Statistic_Sum
    [Teardown]    Kill carta_backend And Close Browser



Images Without Spectral Profile
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load IQU Cube With Cursor At Center
    Click Element    id:SpectralProfilerButton
    Spectral Info Should Be    Data: (115.2712 GHz, 1.00e+1)
    # a single channel, and a position-velocity image
    FOR    ${image}    IN    M17_SWex-channel0-addOneGaussian.fits    M17_SWex_pv.fits
        Append Image    ${image}
        Mouse Over    ${VIEWER_10_CANVAS}
        # the widget is empty, and only the image can be selected
        Spectral Info Should Be
        FOR    ${category}    IN    region    statistic    polarization
            Element Should Have Class    ${SPECTRAL_PROFILER_CONTENT}//*[@data-testid="spectral-profiler-${category}-dropdown"]    bp6-disabled
            Element Should Be Disabled    ${SPECTRAL_PROFILER_CONTENT}//label[normalize-space()="${category.capitalize()}"]/input
        END
        # the cube is still available
        Open Dropdown In Spectral Profiler    image
        Click Element    css:[data-testid^="spectral-profiler-image-dropdown-0:"]
        Close Dropdown In Spectral Profiler    image
        Spectral Info Should Be    Data: (115.2712 GHz, 1.00e+1)
        Select In Spectral Profiler    image    active
        Spectral Info Should Be
        Close Image
        Wait Until Page Does Not Contain Element    ${IMAGE_LIST_SECOND_IMAGE_NAME}
        Spectral Info Should Be    Data: (115.2712 GHz, 1.00e+1)
    END
    # without any image
    Close Image
    Spectral Info Should Be
    [Teardown]    Kill carta_backend And Close Browser



Smoothing Methods Without And With Overlay
    [Documentation]    The expected values are computed with NumPy from the pixel values in the file.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load IQU Cube With Cursor At Center
    Click Element    id:SpectralProfilerButton
    Select In Spectral Profiler    polarization    stokes-q
    Spectral Info Should Be    Data: (115.2712 GHz, 7.55e-1)
    ${name}=    Set Variable    image_IQU.fits Z-profile-Cursor-Statistic_Sum-Coordinate_Stokes_Q
    # method, index and value of two channels. Each method uses its default parameters
    FOR    ${method}    ${index_1}    ${value_1}    ${index_2}    ${value_2}    ${n_channels}    ${comment}    IN
    ...    Boxcar    2    6.9006583095e-01    180    -6.1799767613e-01    360    kernel: 2
    ...    Gaussian    4    6.7304664339e-01    180    -6.5261311117e-01    360    sigma: 1
    ...    Hanning    2    7.2805741429e-01    180    -6.4263108373e-01    360    kernel: 3
    ...    Savitzky-Golay    2    7.2290266752e-01    180    -6.7747058868e-01    360    order: 0
    ...    Binning    90    -6.1799767613e-01    179    6.5939095616e-01    180    bin width: 2
    ...    Decimation    120    -6.1768460274e-01    239    6.4677184820e-01    240    decimation width: 3
        Smooth Spectral Profile    ${method}
        ${profiles}=    Export Spectral Profiles    2
        Exported Channel Should Be    ${profiles}    ${name}-smoothed    ${index_1}    ${value_1}    ${n_channels}
        Exported Channel Should Be    ${profiles}    ${name}-smoothed    ${index_2}    ${value_2}    ${n_channels}
        Exported Comment Should Be    ${profiles}    ${name}-smoothed    smooth: ${method}
        Exported Comment Should Be    ${profiles}    ${name}-smoothed    ${comment}
        # the original profile stays the same
        Exported Profile Should Match    ${profiles}    ${name}    Value (Jy/pixel)    7.5465911627e-01    6.4677184820e-01
    END
    # change the parameters
    Smooth Spectral Profile    Savitzky-Golay    kernel    fitting-order
    ${profiles}=    Export Spectral Profiles    2
    Exported Channel Should Be    ${profiles}    ${name}-smoothed    180    -6.7482745080e-01    360
    Exported Comment Should Be    ${profiles}    ${name}-smoothed    kernel: 7
    Exported Comment Should Be    ${profiles}    ${name}-smoothed    order: 2
    Smooth Spectral Profile    Binning    binning-width
    ${profiles}=    Export Spectral Profiles    2
    Exported Channel Should Be    ${profiles}    ${name}-smoothed    0    7.6225237052e-01    120
    Exported Channel Should Be    ${profiles}    ${name}-smoothed    60    -6.5157411496e-01    120

    # without the overlay, the widget shows only the smoothed value
    Spectral Info Should Be    Data: (115.270815 GHz, 7.62e-1)
    Click Element    data:testid:smoothing-button
    Click Element    css:[data-testid="smoothing-settings-overlay-toggle"] + span
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Spectral Info Should Be    Data: (115.2712 GHz, 7.55e-1), Smoothed: (115.270815 GHz, 7.62e-1), image_IQU.fits, Cursor, Statistic Sum, Coordinate Stokes Q
    Smooth Spectral Profile    None
    Spectral Info Should Be    Data: (115.2712 GHz, 7.55e-1)
    Export Spectral Profiles    1
    [Teardown]    Kill carta_backend And Close Browser



Manual Fitting With One Component
    [Documentation]    The expected results are from least squares fits of the same profile with SciPy.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Open Fitting Tab With CO Line
    # without an initial guess, there is nothing to fit
    Fit Button Should Be Disabled    ${True}
    Enter Initial Guess    32.93    30    0.03
    Click Element    ${PROFILE_FITTING_FIT_BUTTON}
    Fitted Component Should Be    Center=32.927574    Amplitude=33.617216    FWHM=0.032266    Integral=1.154626

    # another function resets the guess and the result
    Select From Fitting List    Profile function    Lorentzian
    Initial Guess Should Be    0    0    0
    Element Text Should Be    ${PROFILE_FITTING_RESULT_TAB}    ${EMPTY}
    Enter Initial Guess    32.93    30    0.03
    Click Element    ${PROFILE_FITTING_FIT_BUTTON}
    Fitted Component Should Be    Center=32.927701    Amplitude=36.668348    FWHM=0.025445    Integral=1.465613
    Select From Fitting List    Profile function    Gaussian

    # a locked parameter cannot be edited, and the fit keeps its value
    FOR    ${label}    ${center}    ${amplitude}    ${fwhm}    ${integral}    IN
    ...    Center    32.93    33.032289    0.032906    1.157030
    ...    Amplitude    32.927591    30    0.034774    1.110466
    ...    FWHM    32.927558    34.819296    0.03    1.111920
        # reset the previous result first. Without this, CARTA does not update the result of the components
        Click Element    ${PROFILE_FITTING_RESET_BUTTON}
        Enter Initial Guess    32.93    30    0.03
        ${field}=    Spectral Settings Field    ${label}
        Click Element    ${field}//*[@data-icon="unlock"]
        Element Should Be Disabled    ${field}//input
        Click Element    ${PROFILE_FITTING_FIT_BUTTON}
        Fitted Component Should Be    Center=${center}    Amplitude=${amplitude}    FWHM=${fwhm}    Integral=${integral}
        Element Should Not Contain    ${PROFILE_FITTING_RESULT_TAB}    ${label} Error
        Click Element    ${field}//*[@data-icon="lock"]
        Element Should Be Enabled    ${field}//input
    END

    # add a component and delete it. The first component stays
    Click Element    data:testid:profile-fitting-component-input-increment-button
    Initial Guess Should Be    0    0    0
    Fit Button Should Be Disabled    ${True}
    ${field}=    Spectral Settings Field    Components
    Click Element    ${field}//*[@data-icon="trash"]
    Textfield Value Should Be    data:testid:profile-fitting-component-input    1
    Initial Guess Should Be    32.93    30    0.03
    Fit Button Should Be Disabled    ${False}

    # draw a box on the plot for the initial guess
    Click Element    ${PROFILE_FITTING_RESET_BUTTON}
    ${field}=    Spectral Settings Field    Center
    Click Element    ${field}//*[@data-icon="select"]
    ${left}=    Get Cursor Frequency On Spectral Plot    -80
    ${right}=    Get Cursor Frequency On Spectral Plot    80
    Drag On Spectral Plot    -80    -90    80    50
    ${center}=    Get Value    data:testid:profile-fitting-center-input
    ${amplitude}=    Get Value    data:testid:profile-fitting-amplitude-input
    ${fwhm}=    Get Value    data:testid:profile-fitting-fwhm-input
    # the distance between two channels is 0.005 GHz
    Should Be True    abs(${center} - (${left} + ${right}) / 2) < 0.005
    Should Be True    abs(${fwhm} - (${right} - ${left})) < 0.005
    Should Be True    15 < ${amplitude} < 45
    Click Element    ${PROFILE_FITTING_FIT_BUTTON}
    Fitted Component Should Be    Center=32.927574    Amplitude=33.617216    FWHM=0.032266    Integral=1.154626
    [Teardown]    Kill carta_backend And Close Browser



Fitting With Continuum And Fitting State
    [Documentation]    The expected results are from least squares fits of the same profile with SciPy.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Open Fitting Tab With CO Line
    Enter Initial Guess    32.93    30    0.03
    Select From Fitting List    Continuum    0th order
    Click Element    ${PROFILE_FITTING_FIT_BUTTON}
    Fitted Component Should Be    Center=32.927573    Amplitude=33.556235    FWHM=0.032141    Integral=1.148072    Y Intercept=0.089158
    # with a locked continuum of zero, the result is the same as without a continuum
    ${y_intercept}=    Spectral Settings Field    Y intercept
    Click Element    ${y_intercept}//*[@data-icon="unlock"]
    Click Element    ${PROFILE_FITTING_FIT_BUTTON}
    Fitted Component Should Be    Center=32.927574    Amplitude=33.617216    FWHM=0.032266    Integral=1.154626
    Click Element    ${y_intercept}//*[@data-icon="lock"]
    # The errors of the baseline are large, since the origin is far from the line. The slope and the Y intercept agree
    # with the ones from SciPy to about 2e-4
    Select From Fitting List    Continuum    1st order
    Click Element    ${PROFILE_FITTING_FIT_BUTTON}
    Fitted Component Should Be    Center=32.927576    Amplitude=33.555783    FWHM=0.032141    Integral=1.148032
    Fitted Component Should Be    Slope=-0.179982    Y Intercept=6.016108    rel_tol=1e-3

    # View log shows the parameters with more digits
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//a[normalize-space()="View log"]
    Wait Until Element Is Visible    css:.fitting-log-text
    Element Should Contain    css:.fitting-log-text    Gaussian function fitting with 1 component(s)
    Element Should Contain    css:.fitting-log-text    center1${SPACE * 14}= 3.29275756
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_TITLE}
    Wait Until Page Does Not Contain Element    css:.fitting-log-text

    # the residual is optional in the plot
    Capture Spectral Plot    residual
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//label[normalize-space()="Residual"]
    Capture Spectral Plot    no_residual
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//label[normalize-space()="Residual"]
    Capture Spectral Plot    residual_again
    Spectral Plots Should Be Different    residual    no_residual    match_rate=99.95 60
    Spectral Plots Should Be Identical    residual    residual_again    match_rate=99.95 60

    # draw a line on the plot for the initial guess of the continuum
    Click Element    ${PROFILE_FITTING_RESET_BUTTON}
    Element Text Should Be    ${PROFILE_FITTING_RESULT_TAB}    ${EMPTY}
    Select From Fitting List    Continuum    0th order
    Click Element    ${y_intercept}//*[@data-icon="select"]
    Drag On Spectral Plot    -150    0    100    0
    ${value}=    Get Value    ${y_intercept}//input
    Should Be True    5 < ${value} < 25
    Select From Fitting List    Continuum    1st order
    ${slope}=    Spectral Settings Field    Slope
    Click Element    ${slope}//*[@data-icon="select"]
    Drag On Spectral Plot    -150    50    100    -50
    ${value}=    Get Value    ${slope}//input
    # about 60% of the range of the values in 250 of the 777 pixels of the frequency range
    Should Be True    300 < ${value} < 700

    # auto detection with a continuum, and with a fit
    Click Element    ${PROFILE_FITTING_RESET_BUTTON}
    Click Element    ${PROFILE_FITTING_AUTO_DETECT_BUTTON}
    Wait Until Element Contains    data:testid:profile-fitting-auto-detect-info    detected 1 component.
    Initial Guess Should Be    32.92932229524    31.686098337    0.02
    Element Text Should Be    ${PROFILE_FITTING_RESULT_TAB}    ${EMPTY}
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//label[normalize-space()="w/ cont."]
    Click Element    ${PROFILE_FITTING_AUTO_DETECT_BUTTON}
    Initial Guess Should Be    32.92932229524    29.578184704    0.02
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//label[normalize-space()="Auto fit"]
    Click Element    ${PROFILE_FITTING_AUTO_DETECT_BUTTON}
    Fitted Component Should Be    Center=32.927574    Amplitude=33.617216    FWHM=0.032266    Integral=1.154626

    # another profile removes the result, and fitting is not available for several profiles
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Select In Spectral Profiler    region    cursor
    Click Element    ${PROFILE_FITTING_BUTTON}
    Element Text Should Be    ${PROFILE_FITTING_RESULT_TAB}    ${EMPTY}
    Element Should Not Have Class    ${PROFILE_FITTING_AUTO_DETECT_BUTTON}    bp6-disabled
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Select In Spectral Profiler    region    active
    Toggle Multiple Selection    region    ${True}
    Select In Spectral Profiler    region    cursor
    Spectral Info Should Be
    ...    Data: (32.85432 GHz, -1.01e+0), CO_6_5_z20_cube.fits, Cursor, Statistic Sum, Coordinate Current
    ...    Data: (32.85432 GHz, 1.09e-1), CO_6_5_z20_cube.fits, Region 1, Statistic Sum, Coordinate Current
    Click Element    ${PROFILE_FITTING_BUTTON}
    Wait Until Element Is Visible    ${PROFILE_FITTING_AUTO_DETECT_BUTTON}
    Element Should Have Class    ${PROFILE_FITTING_AUTO_DETECT_BUTTON}    bp6-disabled
    Element Should Be Disabled    data:testid:profile-fitting-center-input
    [Teardown]    Run Keywords    Remove Files    ${OUTPUT DIR}/spectral_*_${KEY}.png    AND    Kill carta_backend And Close Browser



Export Several Profiles And Plot Image
    [Documentation]    The expected values are computed with NumPy from the pixel values in the file.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Load IQU Cube With Cursor At Center
    Create Rectangle Region At Image Center
    # a point region at pixel (8, 8)
    Create Point Region At Coordinates    ${VIEWER_DIV}    115    -115
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Image: (8, 8)
    Click Element    id:SpectralProfilerButton
    Toggle Multiple Selection    region    ${True}
    Select In Spectral Profiler    region    region-1
    Selection In Spectral Profiler Should Be    region    Region 1,Region 2
    ${region_1}=    Set Variable    image_IQU.fits Z-profile-Region_1-Statistic_Mean-Coordinate_Current
    ${region_2}=    Set Variable    image_IQU.fits Z-profile-Region_2-Statistic_Sum-Coordinate_Current
    ${profiles}=    Export Spectral Profiles    2
    Exported Profile Should Match    ${profiles}    ${region_1}    Value (Jy/pixel)    4.0681712206e-01    3.7300018689e-01
    ...    rotbox[[5.000000pix, 5.000000pix], [5.000000pix, 5.000000pix], 0.000000deg]
    Exported Profile Should Match    ${profiles}    ${region_2}    Value (Jy/pixel)    1.0689387470e-01    -2.3496914655e-02
    Export Spectral Plot Image    original

    # with smoothing, there is another file for each profile
    Smooth Spectral Profile    Binning
    ${profiles}=    Export Spectral Profiles    4
    Exported Profile Should Match    ${profiles}    ${region_1}    Value (Jy/pixel)    4.0681712206e-01    3.7300018689e-01
    Exported Profile Should Match    ${profiles}    ${region_2}    Value (Jy/pixel)    1.0689387470e-01    -2.3496914655e-02
    Exported Profile Should Match    ${profiles}    ${region_1}-smoothed    Value (Jy/pixel)    4.0484886209e-01    3.7035290627e-01
    ...    smooth: Binning    bin width: 2    n_channels=180
    Exported Profile Should Match    ${profiles}    ${region_2}-smoothed    Value (Jy/pixel)    3.5552812740e-02    -7.4268581346e-02
    ...    smooth: Binning    bin width: 2    n_channels=180
    # the image has the smoothed profiles
    Export Spectral Plot Image    smoothed
    Spectral Plots Should Be Different    original    smoothed
    Smooth Spectral Profile    None
    Export Spectral Plot Image    original_again
    Spectral Plots Should Be Identical    original    original_again
    [Teardown]    Run Keywords    Remove Files    ${OUTPUT DIR}/spectral_*_${KEY}.png    AND    Kill carta_backend And Close Browser



Two Widgets Restored From Workspace
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Load IQU Cube With Cursor At Center
    Create Rectangle Region At Image Center
    # the first widget has two profiles of the region with smoothing
    Click Element    id:SpectralProfilerButton
    # select the region last, since CARTA selects the active region again when the multiple selection changes
    Toggle Multiple Selection    polarization    ${True}
    Select In Spectral Profiler    region    region-1
    Select In Spectral Profiler    polarization    stokes-q    stokes-u    current
    Smooth Spectral Profile    Binning    binning-width
    Move Spectral Profiler Off The Image
    # the second widget has one profile of the cursor with other settings
    Click Element    id:SpectralProfilerButton
    Use Spectral Profiler Widget    1
    Select In Spectral Profiler    region    cursor
    Select In Spectral Profiler    polarization    stokes-q
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//*[@role="tab" and normalize-space()="Styling"]
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//*[@data-icon="scatter-plot"]
    ${mean_rms}=    Spectral Settings Field    Show mean/RMS
    Click Element    ${mean_rms}//span[contains(@class, "control-indicator")]
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Two Widgets Should Have Their Own Settings

    # save the workspace with a unique name
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Save Workspace']
    Input Text    //input[@placeholder="Enter workspace name"]    tmp_${KEY}
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Save']
    Dismiss Toast    Workspace saved

    # reload CARTA, so that there is no spectral profiler
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Load Initial Image    image_IQU.fits
    Page Should Not Contain Element    ${SPECTRAL_PROFILER_CONTENT}
    Load Workspace    ${KEY}
    Wait Until Page Contains Element    ${SPECTRAL_PROFILER_CONTENT}    timeout=10
    Two Widgets Should Have Their Own Settings

    # the widgets are still independent
    Select In Spectral Profiler    polarization    stokes-u
    Selection In Spectral Profiler Should Be    polarization    Stokes U
    Use Spectral Profiler Widget    0
    Selection In Spectral Profiler Should Be    polarization    Stokes Q,Stokes U
    [Teardown]    Run Keywords    Kill carta_backend And Close Browser    AND    Remove Saved Workspace    ${KEY}



Smoothing Of Profile With Blank Channels
    [Documentation]    A channel has no smoothed value if there is a blank channel in its kernel. The blank channels must not change the other
    ...                values. The profile has a Gaussian line on a slope.
    [Setup]    Setup Generated Image Test
    Create Line Cube    line.fits    blank=5, 17, 18, 30
    Load Generated Image    line.fits
    Create Point Region    49    39
    Click Element    id:SpectralProfilerButton
    Exported Profile Should Be Line    blank=5, 17, 18, 30
    FOR    ${method}    ${parameter}    ${size}    IN
    ...    Boxcar    kernel    4    Boxcar    kernel    5    Gaussian    sigma    1    Hanning    kernel    5    Binning    binning-width    4
        Set Smoothing    ${method}    ${parameter}=${size}
        Exported Smoothing Should Be    ${method}    ${size}
    END
    Set Smoothing    Savitzky-Golay    kernel=7    fitting-order=2
    Exported Smoothing Should Be    Savitzky-Golay    7    order=2    tolerance=1e-4
    [Teardown]    Teardown Load Image Test


Savitzky-Golay Smoothing Of Order 4
    [Documentation]    This test fails because of an issue of CARTA: the polynomial is fitted to the frequencies in GHz without subtracting the one
    ...                of the channel. The powers of the frequencies are then nearly the same, and the result has not enough digits.
    [Setup]    Setup Generated Image Test
    Create Line Cube    line.fits
    Load Generated Image    line.fits
    Create Point Region    49    39
    Click Element    id:SpectralProfilerButton
    Set Smoothing    Savitzky-Golay    kernel=9    fitting-order=4
    Exported Smoothing Should Be    Savitzky-Golay    9    order=4    tolerance=1e-4
    [Teardown]    Teardown Load Image Test


Statistics Of Region With Blank Pixels
    [Documentation]    The region has 10 x 8 pixels. A third of them are blank, and they are at other places in each channel. All pixels are blank
    ...                in the channel 5. The beam covers 18.13 pixels.
    [Setup]    Setup Generated Image Test
    ${pixels}=    Set Variable    np.where((x + y + np.indices(x.shape)[0]) % 3 < 1, np.nan, np.sin(x * y + np.indices(x.shape)[0]) + 0.1)
    Create Sky Cube    blank.fits    np.where(np.isin(np.indices(x.shape)[0], 5), np.nan, ${pixels})    12    BMAJ=0.004    BMIN=0.004    BPA=0.0
    Load Generated Image    blank.fits
    Create Rectangle Region    49.5    39.5    10    8
    Click Element    id:SpectralProfilerButton
    Toggle Extra Statistics    ${QUANTILE_CHECKBOX}    selected=${True}
    ${beam_area}=    Evaluate    math.pi / (4 * math.log(2)) * 4 * 4    modules=math
    FOR    ${option}    ${expression}    IN
    ...    sum    np.nansum(r, axis=1)
    ...    fluxdensity    np.nansum(r, axis=1) / ${beam_area}
    ...    mean    np.nanmean(r, axis=1)
    ...    rms    np.sqrt(np.nanmean(r**2, axis=1))
    ...    stddev    np.nanstd(r, axis=1, ddof=1)
    ...    sumsq    np.nansum(r**2, axis=1)
    ...    min    np.nanmin(r, axis=1)
    ...    max    np.nanmax(r, axis=1)
    ...    median    np.nanmedian(r, axis=1)
        Select In Spectral Profiler    statistic    ${option}
        # float64, as the sums of the pixels have rounding errors else
        ${expected}=    Get Values In Image    ${TEST_FOLDER}/blank.fits
        ...    (lambda r: np.where(np.isnan(r).all(axis=1), np.nan, ${expression}))(image[:, 36:44, 45:55].reshape(12, 80).astype(float))
        Run Keyword And Continue On Failure    Exported Statistic Should Be    ${option}    ${expected}
    END
    [Teardown]    Teardown Load Image Test


Fitting Of Profile With Blank Channels
    [Documentation]    The profile is a Gaussian line without noise, so that the fit must give its parameters. Two channels next to the peak are
    ...                blank.
    [Setup]    Setup Generated Image Test
    Create Line Cube    line.fits    blank=5, 17, 18, 30    slope=0
    Load Generated Image    line.fits
    Create Point Region    49    39
    Click Element    id:SpectralProfilerButton
    Exported Profile Should Be Line    blank=5, 17, 18, 30    slope=0
    Open Spectral Profiler Settings Beside Plot    Fitting
    Enter Initial Guess    100.019    8    0.009
    Click Element    ${PROFILE_FITTING_FIT_BUTTON}
    # the peak is in the channel 20, and the sigma is 3 channels of 0.001 GHz
    Fitted Component Should Be    Center=100.02    Amplitude=10    FWHM=0.00706446    Integral=0.0751988    rel_tol=1e-4
    [Teardown]    Teardown Load Image Test


Faraday Depth Cube
    [Documentation]    The third axis of a rotation measure synthesis cube is the Faraday depth in rad/m^2. The first cube is from the ASKAP survey POSSUM,
    ...                with the depth after the polarization. The others are generated, without a polarization axis and with it at the end. This test fails
    ...                because of an issue of CARTA: if the polarization axis has one plane with the value 0, as in the first cube, it is used in place of the
    ...                depth, and the profile is empty.
    [Setup]    Setup Generated Image Test
    # the brightest pixel of the cube has its peak at +144 rad/m^2
    ${name}=    Set Variable    PSM_943MHz_20asec_1625-6457_11722_p3d_v1_FDF_tot_dirty_cutout.fits
    ${values}=    Get Values In Image    ${ASKAP_FOLDER}/${name}    image[:, 0, 47, 24]
    Should Be Equal As Integers    ${{-2004 + 12 * $values.index(max($values))}}    144
    Load ASKAP Image    FDF    ${name}
    Run Keyword And Continue On Failure    Faraday Depth Profile Should Be    24    47    ${{[-2004 + 12 * channel for channel in range(335)]}}    ${values}
    ${spectrum}=    Set Variable    (1 + x / 100) * np.exp(-(np.indices(x.shape)[AXIS] - 30.0) ** 2 / 18)
    &{depth}=    Create Dictionary    CTYPE3='FDEP'    CRVAL3=0.0    CRPIX3=26.0    CDELT3=20.0    CUNIT3='rad/m^2'
    Create FITS File    ${TEST_FOLDER}/depth.fits    -32    ${spectrum.replace('AXIS', '0')}    100    80    51    &{SKY_IMAGE_HEADER}    &{depth}
    Create FITS File    ${TEST_FOLDER}/pol_last.fits    -32    ${spectrum.replace('AXIS', '1')}    100    80    51    1    &{SKY_IMAGE_HEADER}    &{depth}
    ...    CTYPE4='STOKES'    CRVAL4=1.0    CRPIX4=1.0    CDELT4=1.0
    ${values}=    Evaluate    [1.4 * math.exp(-(channel - 30) ** 2 / 18) for channel in range(51)]    modules=math
    FOR    ${name}    IN    depth.fits    pol_last.fits
        Load Generated Image    ${name}
        Run Keyword And Continue On Failure    Faraday Depth Profile Should Be    40    30    ${{[-500 + 20 * channel for channel in range(51)]}}    ${values}
    END
    [Teardown]    Teardown Load Image Test


Fitting Of Absorption Line
    [Documentation]    The first line is the absorption of the neutral hydrogen in the Small Magellanic Cloud in front of a radio source, in a cutout of an
    ...                ASKAP cube. Its results are from a least squares fit of the same profile with SciPy. The second line is generated. Its optical depth is
    ...                a Gaussian with the peak 1.2, and image arithmetic calculates it from the ratio to the continuum.
    [Setup]    Setup Generated Image Test
    Load ASKAP Image    K_cutout    SMC_askap_parkes_K_cutout.fits
    Create Point Region    100    100
    Click Element    id:SpectralProfilerButton
    ${line}=    Wait Until Keyword Succeeds    5s    0.2s    Get Velocity In Profile
    # the velocities are in m/s, and the header does not have their unit. CARTA could use km/s, too
    ${unit}=    Evaluate    1 if ${line} > 1000 else 1000
    Open Spectral Profiler Settings Beside Plot    Fitting
    Select From Fitting List    Continuum    0th order
    Enter Initial Guess    ${{138600 / ${unit}}}    -39    ${{3000 / ${unit}}}
    Click Element    ${PROFILE_FITTING_FIT_BUTTON}
    Fitted Component Should Be    Center=${{138829.95 / ${unit}}}    Amplitude=-42.61127    FWHM=${{2040.42 / ${unit}}}    Y Intercept=1.59444    rel_tol=1e-3
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}

    # a line of the optical depth 1.2 in front of a source with 0.5 Jy/beam, and noise of 1%
    Create Sky Cube    absorption.fits    0.5 * np.exp(-1.2 * np.exp(-(np.indices(x.shape)[0] - 20.0) ** 2 / 18)) + np.random.default_rng(1).normal(0, 0.005, x.shape)    40
    Load Generated Image    absorption.fits
    Create Point Region    49    39
    Click Element    id:SpectralProfilerButton
    Open Spectral Profiler Settings Beside Plot    Fitting
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//label[normalize-space()="w/ cont."]
    Click Element    ${PROFILE_FITTING_AUTO_DETECT_BUTTON}
    Wait Until Element Contains    data:testid:profile-fitting-auto-detect-info    detected 1 component
    ${guess}=    Create List
    FOR    ${parameter}    IN    center    amplitude    fwhm
        ${value}=    Get Value    data:testid:profile-fitting-${parameter}-input
        Append To List    ${guess}    ${value}
    END
    Values Should Match    ${guess}[:1]    ${{[100.02]}}    0.002
    Values Should Match    ${guess}[1:2]    ${{[0.5 * (math.exp(-1.2) - 1)]}}    0.04
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    # the optical depth
    Load Expression    -LOG("absorption.fits"/0.5)
    Create Point Region    49    39
    Click Element    id:SpectralProfilerButton
    ${flux}=    Get Values In Image    ${TEST_FOLDER}/absorption.fits    image[:, 39, 49]
    Exported Statistic Should Be    -LOG    ${{[-math.log(value / 0.5) for value in $flux]}}
    Open Spectral Profiler Settings Beside Plot    Fitting
    Enter Initial Guess    100.019    1    0.009
    Click Element    ${PROFILE_FITTING_FIT_BUTTON}
    Fitted Component Should Be    Amplitude=1.2    FWHM=0.00706446    Integral=0.00902386    rel_tol=0.04
    Fitted Component Should Be    Center=100.02    rel_tol=3e-6
    [Teardown]    Teardown Load Image Test


Light Curve Of Cube With Time Axis
    [Documentation]    The third axis of a cube is the time, as in searches for radio transients with images of 10 seconds. The profile of a point region and of
    ...                a source region is the light curve of a flare. The second cube has a polarization axis too.
    [Setup]    Setup Generated Image Test
    # the flare starts at 1080 s, and decays. The source is 4 pixels large, on a background with a gradient
    ${flare}=    Set Variable    0.01 * x + 5 * np.where(STEP < 8, 0, np.exp(-(STEP - 8.0) / 6)) * np.exp(-np.log(2) * ((x - 40) ** 2 + (y - 30) ** 2) / 4)
    &{time}=    Create Dictionary    CTYPE3='TIME'    CRVAL3=1000.0    CRPIX3=1.0    CDELT3=10.0    CUNIT3='s'
    Create FITS File    ${TEST_FOLDER}/time.fits    -32    ${flare.replace('STEP', 'np.indices(x.shape)[0]')}    100    80    40    &{SKY_IMAGE_HEADER}    &{time}
    Create FITS File    ${TEST_FOLDER}/time_pol.fits    -32    ${flare.replace('STEP', 'np.indices(x.shape)[1]')} * (1 + np.indices(x.shape)[0])    100    80    40    2
    ...    &{SKY_IMAGE_HEADER}    &{time}    CTYPE4='STOKES'    CRVAL4=1.0    CRPIX4=1.0    CDELT4=1.0
    ${times}=    Evaluate    [1000.0 + 10 * step for step in range(40)]
    FOR    ${name}    ${plane}    IN    time.fits    image    time_pol.fits    image[0]
        Load Generated Image    ${name}
        Mouse Over    ${VIEWER_DIV}
        Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    TIME: 1000.0000 s
        Create Point Region    40    30
        Create Rectangle Region    40    30    9    9
        Click Element    id:SpectralProfilerButton
        # the mean of 9 x 9 pixels
        ${values}=    Get Values In Image    ${TEST_FOLDER}/${name}    ${plane}\[:, 26:35, 36:45].mean(axis\=(1, 2))
        Spectral Profile Should Be    ${times}    ${values}    TIME (s)    Value (Jy/beam)    tolerance=1e-5
        Select In Spectral Profiler    region    region-1
        ${values}=    Get Values In Image    ${TEST_FOLDER}/${name}    ${plane}\[:, 30, 40]
        Spectral Profile Should Be    ${times}    ${values}    TIME (s)    Value (Jy/beam)
        Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
        # the image of the peak of the flare
        Go To Channel    8
        Cursor Values Should Be    ${plane.replace('image', 'a')}\[8]    folder=${TEST_FOLDER}    a=${name}
        Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    TIME: 1080.0000 s
    END
    [Teardown]    Teardown Load Image Test


Fitting Of Ammonia Hyperfine Lines
    [Documentation]    The line NH3 (1,1) has a main group and four satellites at known velocities. They are fit together, first without any condition,
    ...                and for a faint line with locked velocities. The ratios of the integrals give the optical depth.
    [Setup]    Setup Generated Image Test
    # the offsets of the groups in km/s, and their intensities in the optically thin case. The source has a velocity of 5 km/s and a FWHM of 1.5 km/s
    @{offsets}=    Evaluate    [-19.4, -7.7, 0.0, 7.7, 19.4]
    @{weights}=    Evaluate    [0.22, 0.28, 1.0, 0.28, 0.22]
    ${velocity}=    Set Variable    (-20 + 0.2 * np.indices(x.shape)[0])
    ${lines}=    Evaluate    ' + '.join(f'{weight} * np.exp(-4 * np.log(2) * (${velocity} - {5 + offset}) ** 2 / 1.5 ** 2)' for offset, weight in zip($offsets, $weights))
    # the peak is 0.05 Jy/beam in the first cube with a signal-to-noise ratio of 100, and 0.01 Jy/beam in the other one with a ratio of 20
    FOR    ${name}    ${peak}    IN    bright    0.05    faint    0.01
        Create FITS File    ${TEST_FOLDER}/${name}.fits    -32    ${peak} * (${lines}) + np.random.default_rng(3).normal(0, 0.0005, x.shape)    30    24    251    &{SKY_IMAGE_HEADER}
        ...    CTYPE3='VRAD'    CRVAL3=-20000.0    CRPIX3=1.0    CDELT3=200.0    CUNIT3='m/s'    RESTFRQ=2.3694496E10    SPECSYS='LSRK'
        Load Generated Image    ${name}.fits
        Create Point Region    15    12
        Click Element    id:SpectralProfilerButton
        Open Spectral Profiler Settings Beside Plot    Fitting
        # the start values of the bright line are 0.4 km/s off
        FOR    ${number}    ${offset}    IN ENUMERATE    @{offsets}
            IF    ${number}
                Click Element    data:testid:profile-fitting-component-input-increment-button
                Select Spectral Component    ${{$number + 1}}
            END
            Enter Initial Guess    ${{round(5 + $offset + (0.4 if $name == 'bright' else 0), 1)}}    ${{0.4 * ${peak}}}    2
            ${field}=    Spectral Settings Field    Center
            IF    $name == 'faint'    Click Element    ${field}//*[@data-icon="unlock"]
        END
        Click Element    ${PROFILE_FITTING_FIT_BUTTON}
        ${components}=    Wait Until Keyword Succeeds    8s    0.3s    Get Fitted Components    5
        ${start}=    Evaluate    [[round(5 + offset, 1), ${peak} * weight, 1.5] for offset, weight in zip($offsets, $weights)]
        Spectral Lines Should Be Least Squares    ${components}    ${{[round(-20 + 0.2 * channel, 1) for channel in range(251)]}}    ${TEST_FOLDER}/${name}.fits    15    12
        ...    ${start}    has_fixed_centers=${{$name == 'faint'}}
        # the lines of the bright spectrum are where they were put, within four times the uncertainty
        IF    $name == 'bright'
            FOR    ${component}    ${offset}    IN ZIP    ${components}    ${offsets}
                Values Should Match    ${{[$component['Center'], $component['FWHM']]}}    ${{[5 + $offset, 1.5]}}    ${{4 * $component['FWHM Error']}}
            END
        END
        # the ratio of the main group to the four satellites
        ${integrals}=    Evaluate    [component['Integral'] for component in $components]
        Values Should Match    ${{[sum($integrals) / $integrals[2]]}}    ${{[2]}}    ${{0.02 if $name == 'bright' else 0.1}}
        Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
        Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    END
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Load IQU Cube With Cursor At Center
    Load Initial Image    image_IQU.fits
    Mouse Over    ${VIEWER_DIV}
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    Image: (5, 5)

Create Rectangle Region At Image Center
    [Documentation]    Create a rectangle region that covers the central 5 x 5 pixels of image_IQU.fits.
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Drag And Drop By Offset    ${VIEWER_DIV}    60    60
    Double Click Element    ${VIEWER_DIV}
    Set Region Properties In Image Coordinate    X Coordinate=5    Y Coordinate=5    Width=5    Height=5

Delete Region In Region List
    [Arguments]    ${row}
    Click Element    data:testid:region-list-table-row-${row}
    Press Keys    None    DELETE
    Wait Until Page Does Not Contain Element    data:testid:region-list-table-row-${{int($row) + 2}}

Move Spectral Profiler Off The Region List
    Drag And Drop By Offset    ${SPECTRAL_PROFILER_TITLE}    0    -60

Move Spectral Profiler Off The Image List
    Drag And Drop By Offset    ${SPECTRAL_PROFILER_TITLE}    0    -60

Toggle Multiple Selection
    [Documentation]    Click the checkbox of a category: "image", "region", "statistic" or "polarization".
    [Arguments]    ${category}    ${selected}
    ${checkbox}=    Set Variable    ${SPECTRAL_PROFILER_CONTENT}//label[normalize-space()="${category.capitalize()}"]
    Click Element    ${checkbox}
    IF    ${selected}
        Checkbox Should Be Selected    ${checkbox}/input
    ELSE
        Checkbox Should Not Be Selected    ${checkbox}/input
    END

Open Dropdown In Spectral Profiler
    [Arguments]    ${category}
    Click Element    ${SPECTRAL_PROFILER_CONTENT}//*[@data-testid="spectral-profiler-${category}-dropdown"]
    Wait Until Element Is Visible    css:.spectral-profiler-dropdown

Close Dropdown In Spectral Profiler
    [Arguments]    ${category}
    Click Element    ${SPECTRAL_PROFILER_CONTENT}//*[@data-testid="spectral-profiler-${category}-dropdown"]
    Wait Until Page Does Not Contain Element    css:.spectral-profiler-dropdown

Select In Spectral Profiler
    [Documentation]    Click options in a dropdown. In the multiple selection mode, a click on a selected option removes it.
    [Arguments]    ${category}    @{options}
    Open Dropdown In Spectral Profiler    ${category}
    FOR    ${option}    IN    @{options}
        Click Element    data:testid:spectral-profiler-${category}-dropdown-${option}
    END
    Close Dropdown In Spectral Profiler    ${category}

Select Images In Spectral Profiler
    [Documentation]    The same as the above for images, by their index in the image list.
    [Arguments]    @{indices}
    Open Dropdown In Spectral Profiler    image
    FOR    ${index}    IN    @{indices}
        Click Element    css:[data-testid^="spectral-profiler-image-dropdown-${index}:"]
    END
    Close Dropdown In Spectral Profiler    image

Selection In Spectral Profiler Should Be
    [Documentation]    Check the text of a dropdown button, which is a list such as "Region 1,Region 3".
    [Arguments]    ${category}    ${expected}
    Wait Until Keyword Succeeds    10s    0.2s    Element Text Should Be    ${SPECTRAL_PROFILER_CONTENT}//*[@data-testid="spectral-profiler-${category}-dropdown"]    ${expected}

Options In Spectral Profiler Should Be
    [Documentation]    Check all options of a dropdown. A selected option starts with "[x] ", and a disabled one ends with " (disabled)".
    [Arguments]    ${category}    @{expected}
    Open Dropdown In Spectral Profiler    ${category}
    ${options}=    Execute Javascript
    ...    return Array.from(document.querySelectorAll('.spectral-profiler-dropdown [data-testid^="spectral-profiler-"]')).map(item => (item.querySelector('[data-icon="tick"]') ? '[x] ' : '') + item.textContent.trim() + (item.className.includes('disabled') ? ' (disabled)' : ''));
    Close Dropdown In Spectral Profiler    ${category}
    Lists Should Be Equal    ${options}    ${expected}

Element Should Have Class
    [Arguments]    ${locator}    ${expected}
    ${classes}=    Get Element Attribute    ${locator}    class
    Should Contain    ${classes.split()}    ${expected}

Element Should Not Have Class
    [Arguments]    ${locator}    ${unexpected}
    ${classes}=    Get Element Attribute    ${locator}    class
    Should Not Contain    ${classes.split()}    ${unexpected}

Get Spectral Info
    [Documentation]    Return the lines below the plot. Read them in one step, since they can change between two steps.
    [Arguments]    ${widget}=0
    ${lines}=    Execute Javascript
    ...    return Array.from(document.querySelectorAll('[data-testid="spectral-profiler-' + arguments[0] + '-content"] [data-testid^="spectral-profiler-info-"]')).map(line => line.textContent.trim());
    ...    ARGUMENTS    ${widget}
    RETURN    ${lines}

Spectral Info Should Be
    [Documentation]    Wait until the lines below the plot are the given ones.
    [Arguments]    @{expected}    ${widget}=0
    # take a screenshot only after the last retry
    TRY
        Wait Until Keyword Succeeds    10s    0.2s    Spectral Info Should Match    ${widget}    @{expected}
    EXCEPT    AS    ${error}
        Capture Page Screenshot
        Fail    ${error}
    END

Spectral Info Should Match
    [Arguments]    ${widget}    @{expected}
    ${lines}=    Get Spectral Info    ${widget}
    Lists Should Be Equal    ${lines}    ${expected}

Spectral Labels Should Be
    [Documentation]    Check the region and the statistic of each profile, such as "Region 1, Statistic Mean".
    [Arguments]    @{expected}
    Wait Until Keyword Succeeds    10s    0.2s    Spectral Labels Should Match    (Region \\d+, Statistic \\w+),    @{expected}

Spectral Images Should Be
    [Documentation]    Check the image of each profile.
    [Arguments]    @{expected}
    Wait Until Keyword Succeeds    10s    0.2s    Spectral Labels Should Match    \\), (\\S+), (?:Region|Cursor)    @{expected}

Spectral Labels Should Match
    [Arguments]    ${pattern}    @{expected}
    ${lines}=    Get Spectral Info
    ${labels}=    Evaluate    [''.join(re.findall($pattern, line)) for line in $lines]    modules=re
    Lists Should Be Equal    ${labels}    ${expected}

Export Spectral Profiles
    [Documentation]    Export the data of the plot, one file per profile. Return the lines of each file with the first line
    ...                as the key, such as "image_IQU.fits Z-profile-Cursor-Statistic_Sum-Coordinate_Current".
    [Arguments]    ${n_files}
    Empty Directory    ${DOWNLOAD_FOLDER}
    # the toolbar shows up when the mouse is on the plot
    Mouse Over    ${SPECTRAL_PROFILER_STAGE}
    Click Element    css:[data-testid="spectral-profiler-0-content"] .profiler-toolbar [data-icon="th"]
    Mouse Over    ${SPECTRAL_PROFILER_TITLE}
    ${files}=    Wait Until Keyword Succeeds    10s    0.2s    Number Of Downloads Should Be    ${n_files}    *.tsv
    &{profiles}=    Create Dictionary
    FOR    ${file}    IN    @{files}
        ${content}=    Get File    ${DOWNLOAD_FOLDER}/${file}
        @{lines}=    Split To Lines    ${content}
        ${title}=    Evaluate    $lines[0][2:]
        # the file name has the same name and the time. Chrome replaces the characters / and "
        ${file_name}=    Evaluate    $title.replace(' Z-profile', '-Z-profile').replace('/', '_').replace('"', '_')
        Should Match    ${file}    ${file_name}-20??-??-??-??-??-??*.tsv
        Set To Dictionary    ${profiles}    ${title}=${lines}
    END
    Length Should Be    ${profiles}    ${n_files}
    RETURN    ${profiles}

Spectral Export Name Should Be
    [Documentation]    Check which profile a plot with a single profile shows, from the name of the exported data.
    [Arguments]    ${expected}
    Wait Until Keyword Succeeds    10s    0.2s    Spectral Export Name Should Match    ${expected}

Spectral Export Name Should Match
    [Arguments]    ${expected}
    ${profiles}=    Export Spectral Profiles    1
    Should Contain    ${{list($profiles)[0]}}    Z-profile-${expected}-Coordinate

Exported Profile Should Match
    [Documentation]    Check the axis labels, the first and the last value, and the number of channels. Pass the other
    ...                comments that should be in the file.
    [Arguments]    ${profiles}    ${title}    ${y_label}    ${first}    ${last}    @{comments}    ${x_label}=[LSRK] Frequency (GHz)    ${n_channels}=360
    Exported Channel Should Be    ${profiles}    ${title}    0    ${first}    ${n_channels}
    Exported Channel Should Be    ${profiles}    ${title}    -1    ${last}    ${n_channels}
    Exported Comment Should Be    ${profiles}    ${title}    xLabel: ${x_label}
    Exported Comment Should Be    ${profiles}    ${title}    yLabel: ${y_label}
    FOR    ${comment}    IN    @{comments}
        Exported Comment Should Be    ${profiles}    ${title}    ${comment}
    END

Exported Mean Of Region Should Be
    [Documentation]    Compare the only profile of the plot with the mean of the pixels. See "Get Mean Profile Of Region" for the arguments.
    [Arguments]    ${file}    @{region}
    ${expected}=    Get Mean Profile Of Region    ${INITIAL_IMAGE_FOLDER}/${file}    @{region}
    Wait Until Keyword Succeeds    10s    0.2s    Exported Mean Of Region Should Match    ${expected}

Exported Mean Of Region Should Match
    [Arguments]    ${expected}
    ${profiles}=    Export Spectral Profiles    1
    ${values}=    Evaluate    [float(line.split('\\t')[1]) for line in list($profiles.values())[0] if not line.startswith('#')]
    Numbers Should Be Close    ${values}    ${expected}

Exported Smoothing Should Be
    [Documentation]    Compare the smoothed profiles with the ones that are calculated from the original profiles. The plot has to show both. See
    ...                "Get Smoothed Profile" for the arguments.
    [Arguments]    ${method}    ${size}    ${order}=0    ${n_profiles}=${1}    ${tolerance}=1e-6
    ${profiles}=    Export Spectral Profiles    ${{2 * $n_profiles}}
    @{titles}=    Evaluate    [title for title in $profiles if not title.endswith('-smoothed')]
    Length Should Be    ${titles}    ${n_profiles}
    FOR    ${title}    IN    @{titles}
        Exported Comment Should Be    ${profiles}    ${title}-smoothed    smooth: ${method}
        Smoothed Profile Should Be    ${profiles}[${title}]    ${profiles}[${title}-smoothed]    ${method}    ${size}    ${order}    ${tolerance}
    END

Exported Channel Should Be
    [Documentation]    Check the value of a data line. The relative tolerance is the precision of the 32-bit pixel values.
    [Arguments]    ${profiles}    ${title}    ${index}    ${expected}    ${n_channels}
    Dictionary Should Contain Key    ${profiles}    ${title}
    ${values}=    Evaluate    [line.split('\\t')[1] for line in $profiles[$title] if not line.startswith('#')]
    Length Should Be    ${values}    ${n_channels}
    ${value}=    Set Variable    ${values}[${index}]
    ${is_close}=    Evaluate    math.isclose(float($value), float($expected), rel_tol=2e-7)    modules=math
    Should Be True    ${is_close}    msg=${title}: ${value} instead of ${expected} in line ${index}

Exported Comment Should Be
    [Arguments]    ${profiles}    ${title}    ${comment}
    ${is_found}=    Evaluate    '# ' + $comment in [line.strip() for line in $profiles[$title]]
    Should Be True    ${is_found}    msg=${title}: there is no comment "${comment}"

Move Spectral Profiler Off The Image
    [Documentation]    Uncover the upper part of the image. The widget covers the animator and the region list after this.
    Drag And Drop By Offset    ${SPECTRAL_PROFILER_TITLE}    0    300

Get Cursor Frequency On Spectral Plot
    [Documentation]    Move the mouse on the plot, and return the frequency of the nearest channel in GHz.
    [Arguments]    ${x_offset}
    Perform Mouse Actions    ${SPECTRAL_PROFILER_STAGE}    .move_to_element_with_offset($element, ${x_offset}, 0)
    # the widget updates the cursor at most every 33 ms
    Sleep    0.2
    ${lines}=    Get Spectral Info
    ${frequency}=    Evaluate    re.match(r'Cursor: \\(([0-9.]+) GHz', $lines[0]).group(1)    modules=re
    RETURN    ${frequency}

Image Frequency Should Be
    [Arguments]    ${expected}    ${tolerance}=0.0001
    # without the mouse on the plot, the widget shows the channel of the image
    Mouse Over    ${SPECTRAL_PROFILER_TITLE}
    Wait Until Keyword Succeeds    10s    0.2s    Image Frequency Should Match    ${expected}    ${tolerance}

Image Frequency Should Match
    [Arguments]    ${expected}    ${tolerance}
    ${info}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
    ${frequency}=    Evaluate    float(re.search(r'Frequency \\(LSRK\\): ([0-9.]+) GHz', $info).group(1))    modules=re
    Should Be True    abs(${frequency} - ${expected}) <= ${tolerance}    msg=The image shows ${frequency} GHz instead of ${expected} GHz
    ${lines}=    Get Spectral Info
    ${widget_frequency}=    Evaluate    float(re.match(r'Data: \\(([0-9.]+) GHz', $lines[0]).group(1))    modules=re
    Should Be True    abs(${widget_frequency} - ${frequency}) < 0.0001    msg=The widget shows ${widget_frequency} GHz, and the image shows ${frequency} GHz

Drag On Spectral Plot
    [Documentation]    Drag the mouse on the plot. The offsets are from the center of the plot area.
    [Arguments]    ${x_start}    ${y_start}    ${x_end}    ${y_end}    ${shift}=${False}
    ${dx}=    Evaluate    (int($x_end) - int($x_start)) // 2
    ${dy}=    Evaluate    (int($y_end) - int($y_start)) // 2
    ${press}=    Set Variable If    ${shift}    .key_down('\\ue008')    ${EMPTY}
    ${release}=    Set Variable If    ${shift}    .key_up('\\ue008')    ${EMPTY}
    Perform Mouse Actions    ${SPECTRAL_PROFILER_STAGE}
    ...    .move_to_element_with_offset($element, ${x_start}, ${y_start}).pause(0.2)${press}.click_and_hold().move_by_offset(${dx}, ${dy}).move_by_offset(${dx}, ${dy}).pause(0.2).release()${release}
    Mouse Over    ${SPECTRAL_PROFILER_TITLE}

Scroll On Spectral Plot
    [Arguments]    ${delta}
    ${element}=    Get WebElement    ${SPECTRAL_PROFILER_STAGE}
    ${driver}=    Evaluate    $element.parent
    ${origin}=    Evaluate    selenium.webdriver.common.actions.wheel_input.ScrollOrigin.from_element($element)    modules=selenium.webdriver.common.actions.wheel_input
    Evaluate    selenium.webdriver.ActionChains($driver).move_to_element($element).scroll_from_origin($origin, 0, ${delta}).perform()    modules=selenium.webdriver

Spectral Settings Field
    [Documentation]    Return the locator of the form group with the given label in the settings dialog.
    [Arguments]    ${label}
    RETURN    ${SPECTRAL_PROFILER_SETTINGS}//*[contains(@class, "form-group") and label[starts-with(normalize-space(), "${label}")]]

Get Spectral Plot Ranges
    [Documentation]    Return X min, X max, Y min and Y max in the settings dialog.
    ${ranges}=    Create List
    FOR    ${label}    IN    X min    X max    Y min    Y max
        ${field}=    Spectral Settings Field    ${label}
        ${value}=    Get Value    ${field}//input
        Append To List    ${ranges}    ${{float($value)}}
    END
    RETURN    ${ranges}

Spectral Plot Range Should Be
    [Arguments]    ${label}    ${expected}    ${tolerance}=1e-9
    Wait Until Keyword Succeeds    5s    0.2s    Spectral Plot Range Should Match    ${label}    ${expected}    ${tolerance}

Spectral Plot Range Should Match
    [Arguments]    ${label}    ${expected}    ${tolerance}
    ${field}=    Spectral Settings Field    ${label}
    ${value}=    Get Value    ${field}//input
    Should Be True    abs(${value} - ${expected}) <= ${tolerance}    msg=${label} is ${value} instead of ${expected}

Enter Spectral Plot Range
    [Arguments]    ${label}    ${value}
    ${field}=    Spectral Settings Field    ${label}
    # clearing the field without key presses would put the current value back before the new one is typed
    Clear Input Field    ${field}//input
    Press Keys    None    ${value}    RETURN

Reset Spectral Plot Range By Double Click
    [Arguments]    ${full}
    Double Click Element    ${SPECTRAL_PROFILER_STAGE}
    Mouse Over    ${SPECTRAL_PROFILER_TITLE}
    FOR    ${label}    ${value}    IN ZIP    ${{['X min', 'X max', 'Y min', 'Y max']}}    ${full}
        Spectral Plot Range Should Be    ${label}    ${value}
    END

Reset Range Button Should Be Disabled
    [Arguments]    ${disabled}
    ${button}=    Set Variable    ${SPECTRAL_PROFILER_SETTINGS}//button[contains(@class, "reset-range-button")]
    IF    ${disabled}
        Wait Until Element Is Not Enabled    ${button}
    ELSE
        Wait Until Element Is Enabled    ${button}
    END

Wait Until Element Is Not Enabled
    [Arguments]    ${locator}
    Wait Until Keyword Succeeds    5s    0.2s    Element Should Be Disabled    ${locator}

Capture Spectral Plot
    [Documentation]    Take a screenshot of the left part of the plot, which the settings dialog does not cover.
    [Arguments]    ${label}
    # no cursor on the plot
    Mouse Over    ${SPECTRAL_PROFILER_TITLE}
    Sleep    0.5
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    spectral_${label}_${KEY}.png
    ${path}=    Set Variable    ${OUTPUT DIR}/spectral_${label}_${KEY}.png
    Evaluate    PIL.Image.open($path).crop((0, 0, 540, 228)).save($path)    modules=PIL.Image

Spectral Plots Should Be Different
    [Arguments]    ${label_1}    ${label_2}    ${match_rate}=${DIFFERENT_MATCH_RATE}
    PNG Images Should Be Different    ${OUTPUT DIR}/spectral_${label_1}_${KEY}.png    ${OUTPUT DIR}/spectral_${label_2}_${KEY}.png    ${match_rate}

Spectral Plots Should Be Identical
    [Arguments]    ${label_1}    ${label_2}    ${match_rate}=${IDENTICAL_MATCH_RATE}
    PNG Images Should Be Identical    ${OUTPUT DIR}/spectral_${label_1}_${KEY}.png    ${OUTPUT DIR}/spectral_${label_2}_${KEY}.png    ${match_rate}

Smooth Spectral Profile
    [Documentation]    Select a smoothing method. Then click the increment button of the given parameters, such as "kernel".
    [Arguments]    ${method}    @{increments}
    Click Element    data:testid:smoothing-button
    Select From List By Label    data:testid:smoothing-settings-method-dropdown    ${method}
    FOR    ${parameter}    IN    @{increments}
        Click Element    data:testid:smoothing-settings-${parameter}-input-increment-button
    END
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}

Open Fitting Tab With CO Line
    [Documentation]    Show the profile of the central pixel, which has an emission line, and open the fitting tab.
    Load Initial Image    CO_6_5_z20_cube.fits
    Create Point Region At Coordinates    ${VIEWER_DIV}    0    0
    Double Click Element    ${VIEWER_DIV}
    Set Region Properties In Image Coordinate    X Coordinate=25    Y Coordinate=25
    Click Element    id:SpectralProfilerButton
    Spectral Info Should Be    Data: (32.85432 GHz, 1.09e-1)
    Open Spectral Profiler Settings Beside Plot    Fitting

Select From Fitting List
    [Arguments]    ${label}    ${option}
    ${field}=    Spectral Settings Field    ${label}
    Select From List By Label    ${field}//select    ${option}

Create Line Cube
    [Documentation]    Create a cube with 40 channels of 0.001 GHz from 100 GHz. All pixels of a channel have the same value.
    [Arguments]    ${name}    ${blank}=${EMPTY}    ${slope}=0.05
    ${line}=    Set Variable    10 * np.exp(-(np.indices(x.shape)[0] - 20.0) ** 2 / 18) + ${slope} * np.indices(x.shape)[0]
    Create Sky Cube    ${name}    np.where(np.isin(np.indices(x.shape)[0], [${blank}]), np.nan, ${line})    40

Create Sky Cube
    [Documentation]    Create a cube with 100 x 80 pixels of 0.001 degrees. The channels have a distance of 0.001 GHz.
    [Arguments]    ${name}    ${expression}    ${channels}    &{cards}
    Create FITS File    ${TEST_FOLDER}/${name}    -32    ${expression}    100    80    ${channels}    &{SKY_IMAGE_HEADER}
    ...    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E6    CUNIT3='Hz'    RESTFRQ=1E11    SPECSYS='LSRK'    &{cards}

Exported Profile Should Be Line
    [Documentation]    Compare the values with the ones of "Create Line Cube".
    [Arguments]    ${blank}=${EMPTY}    ${slope}=0.05
    ${expected}=    Evaluate    [math.nan if channel in [${blank}] else 10 * math.exp(-(channel - 20) ** 2 / 18) + ${slope} * channel for channel in range(40)]    modules=math
    Exported Statistic Should Be    line    ${expected}

Exported Statistic Should Be
    [Documentation]    Compare the only profile of the plot with a value for each channel. A blank channel is NaN, or it is not in the file.
    [Arguments]    ${statistic}    ${expected}
    Wait Until Keyword Succeeds    5s    0.2s    Exported Statistic Should Match    ${statistic}    ${expected}

Exported Statistic Should Match
    [Arguments]    ${statistic}    ${expected}
    ${profiles}=    Export Spectral Profiles    1
    ${data}=    Evaluate    {round((float(line.split('\\t')[0]) - 100) / 0.001): float(line.split('\\t')[1]) for line in list($profiles.values())[0] if not line.startswith('#')}
    ${values}=    Evaluate    [$data.get(channel, math.nan) for channel in range(len($expected))]    modules=math
    TRY
        Numbers Should Be Close    ${values}    ${expected}    1e-6
    EXCEPT    AS    ${error}
        Fail    ${statistic}: ${error}
    END

Set Smoothing
    [Documentation]    Select a method, and fill in its parameters, such as "kernel=5".
    [Arguments]    ${method}    &{parameters}
    Click Element    data:testid:smoothing-button
    Select From List By Label    data:testid:smoothing-settings-method-dropdown    ${method}
    FOR    ${parameter}    ${value}    IN    &{parameters}
        Fill Input Field    data:testid:smoothing-settings-${parameter}-input    ${value}
        Element Attribute Value Should Be    data:testid:smoothing-settings-${parameter}-input    value    ${value}
    END
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}

Fit Button Should Be Disabled
    [Arguments]    ${disabled}
    IF    ${disabled}
        Element Should Have Class    ${PROFILE_FITTING_FIT_BUTTON}    bp6-disabled
    ELSE
        Element Should Not Have Class    ${PROFILE_FITTING_FIT_BUTTON}    bp6-disabled
    END

Export Spectral Plot Image
    [Documentation]    Export the plot as a PNG image, and move it to the output folder for "Spectral Plots Should Be ...".
    [Arguments]    ${label}
    Empty Directory    ${DOWNLOAD_FOLDER}
    # the toolbar shows up when the mouse is on the plot
    Mouse Over    ${SPECTRAL_PROFILER_STAGE}
    Click Element    ${SPECTRAL_PROFILER_CONTENT}//*[contains(@class, "profiler-toolbar")]//*[@data-icon="floppy-disk"]
    Mouse Over    ${SPECTRAL_PROFILER_TITLE}
    ${files}=    Wait Until Keyword Succeeds    10s    0.2s    Number Of Downloads Should Be    1    *.png
    Should Match    ${files}[0]    image_IQU.fits-Z-profile*.png
    Move File    ${DOWNLOAD_FOLDER}/${files}[0]    ${OUTPUT DIR}/spectral_${label}_${KEY}.png

Use Spectral Profiler Widget
    [Documentation]    Let the other keywords of this suite use the widget with the given index in the current test.
    [Arguments]    ${index}
    Set Test Variable    ${SPECTRAL_PROFILER_CONTENT}    //*[@data-testid="spectral-profiler-${index}-content"]
    Set Test Variable    ${SPECTRAL_PROFILER_TITLE}    data:testid:spectral-profiler-${index}-header-title
    Set Test Variable    ${SPECTRAL_PROFILER_STAGE}    css:[data-testid="spectral-profiler-${index}-content"] .annotation-stage
    Set Test Variable    ${SPECTRAL_PROFILER_SETTINGS}    //*[@data-testid="spectral-profiler-${index}-floating-settings-0-content"]
    Set Test Variable    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}    data:testid:spectral-profiler-${index}-header-settings-button
    Set Test Variable    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}    data:testid:spectral-profiler-${index}-floating-settings-0-header-close-button

Two Widgets Should Have Their Own Settings
    Use Spectral Profiler Widget    0
    Selection In Spectral Profiler Should Be    region    Region 1
    Selection In Spectral Profiler Should Be    polarization    Stokes Q,Stokes U
    # the values are the means of the first three channels, computed from the pixel values in the file
    Spectral Info Should Be
    ...    Data: (115.270815 GHz, 2.12e-2), image_IQU.fits, Region 1, Statistic Mean, Coordinate Stokes Q
    ...    Data: (115.270815 GHz, 3.86e-2), image_IQU.fits, Region 1, Statistic Mean, Coordinate Stokes U
    Use Spectral Profiler Widget    1
    Selection In Spectral Profiler Should Be    region    Cursor
    Selection In Spectral Profiler Should Be    polarization    Stokes Q
    Spectral Info Should Be    Data: (115.2712 GHz, 7.55e-1), Mean/RMS: 5.89e-5/7.13e-1    widget=1

Faraday Depth Profile Should Be
    [Documentation]    Compare the profile of a pixel of the active image. The x axis has the Faraday depth in rad/m^2.
    [Arguments]    ${x}    ${y}    ${depths}    ${values}
    Create Point Region    ${x}    ${y}
    Click Element    id:SpectralProfilerButton
    TRY
        Spectral Profile Should Be    ${depths}    ${values}    x_label=rad/m    y_label=Jy/beam    tolerance=1e-5
    FINALLY
        Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    END

Get Velocity In Profile
    [Documentation]    Return the velocity in the line below the plot, such as "Data: (257.847 km/s, -3.65e-1)".
    ${lines}=    Get Spectral Info
    ${velocity}=    Evaluate    float(re.search(r'Data: \\((-?[0-9.]+)', $lines[0]).group(1))    modules=re
    RETURN    ${velocity}

Select Spectral Component
    [Documentation]    Move the slider in the fitting tab to a component with the arrow keys.
    [Arguments]    ${number}
    ${slider}=    Set Variable    ${SPECTRAL_PROFILER_SETTINGS}//*[contains(@class, "components-slider")]//*[@role="slider"]
    ${current}=    Get Element Attribute    ${slider}    aria-valuenow
    ${steps}=    Evaluate    int(${number}) - int(${current})
    IF    ${steps}
        Click Element    ${slider}
        Repeat Keyword    ${{abs(${steps})}}    Press Keys    None    ${{'ARROW_RIGHT' if ${steps} > 0 else 'ARROW_LEFT'}}
    END
    ${current}=    Get Element Attribute    ${slider}    aria-valuenow
    Should Be Equal As Integers    ${current}    ${number}

Get Fitted Components
    [Documentation]    Return the center, the amplitude, the FWHM and the integral of all components in the result, sorted by the center.
    [Arguments]    ${number}
    ${text}=    Get Text    ${PROFILE_FITTING_RESULT_TAB}
    ${components}=    Evaluate    [{name: float(value) for name, value in re.findall(r'^([\\w ]+?) ~?= ([-+.\\de]+)', part, re.M)} for part in $text.split('Component #')[1:]]    modules=re
    Length Should Be    ${components}    ${number}
    FOR    ${component}    IN    @{components}
        Dictionary Should Contain Key    ${component}    Integral
    END
    RETURN    ${{sorted($components, key=lambda component: component['Center'])}}
