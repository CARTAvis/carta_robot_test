*** Settings ***
Documentation     Test moment map generator functionalities 
...               The tests from "Values Of All Moments" on compare the moment images with the pixels in the image files.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/ConversionLibrary.py
Suite Setup       Use Private Download Folder
Suite Teardown    Remove Private Download Folder


*** Variables ***
# 51 x 51 pixels and 31 channels
${CO_CUBE}    CO_6_5_z20_cube.fits
# 51 x 51 pixels and 1200 channels, with velocities from -1800 to 800 km/s
${CO_WIDE_CUBE}    CO_6_5_z0_vrad_-500kms_cube.fits
${IQUV_CUBE}    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits

${MOMENT_TAB}    //*[@data-testid="moment-generator-tab"]
${KEEP_SWITCH}    //*[@data-testid="moment-generator-tab"]//label[contains(., "Keep previous moment image(s)")]
${MOMENT_ITEM}    //*[contains(@class, "bp6-multi-select-popover")]//a[contains(@class, "bp6-menu-item")]
# the tags in the list of the moments
&{MOMENT_TAGS}    average=-1    integrated=0    weighted_coord=1    weighted_dispersion_coord=2    median=3    median_coord=4
...               standard_deviation=5    rms=6    abs_mean_dev=7    maximum=8    maximum_coord=9    minimum=10    minimum_coord=11


*** Test Cases ***
Generate A Moment Image From FITS Cube
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    #Sleep    2
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    test_${key}.png
    PNG Two Pixels Should Have Matched RGBA    test_${key}.png    529,160,542,158
    PNG Two Pixels Should Not Have Matched RGBA    test_${key}.png    150,158,542,158
    Remove Files    test_${key}.png
    Title Should Be Moment Image    M17_SWex.fits    integrated
    Moment Values Should Be    M17_SWex.fits    integrated    cube=image[0]
    [Teardown]    Kill carta_backend And Close Browser

Generate A Moment Image From CASA Cube
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.image
    Mouse Over    ${VIEWER_DIV}
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    #Sleep    2
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    test_${key}.png
    PNG Two Pixels Should Have Matched RGBA    test_${key}.png    529,160,542,158
    PNG Two Pixels Should Not Have Matched RGBA    test_${key}.png    150,158,542,158
    Remove Files    test_${key}.png
    Title Should Be Moment Image    M17_SWex.image    integrated
    Moment Values Should Be    M17_SWex.fits    integrated    cube=image[0]
    [Teardown]    Kill carta_backend And Close Browser

Generate A Moment Image From MIRIAD Cube
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.miriad
    Mouse Over    ${VIEWER_DIV}
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    #Sleep    2
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    test_${key}.png
    PNG Two Pixels Should Have Matched RGBA    test_${key}.png    529,160,542,158
    PNG Two Pixels Should Not Have Matched RGBA    test_${key}.png    150,158,542,158
    Remove Files    test_${key}.png
    Title Should Be Moment Image    M17_SWex.miriad    integrated
    Moment Values Should Be    M17_SWex.fits    integrated    cube=image[0]
    [Teardown]    Kill carta_backend And Close Browser

Generate A Moment Image From HDF5 Cube
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.hdf5
    Mouse Over    ${VIEWER_DIV}
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    #Sleep    2
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    test_${key}.png
    PNG Two Pixels Should Have Matched RGBA    test_${key}.png    529,160,542,158
    PNG Two Pixels Should Not Have Matched RGBA    test_${key}.png    150,158,542,158
    Remove Files    test_${key}.png
    Title Should Be Moment Image    M17_SWex.hdf5    integrated
    Moment Values Should Be    M17_SWex.fits    integrated    cube=image[0]
    [Teardown]    Kill carta_backend And Close Browser


Generate A Moment Image From Cube With PerPlaneBeam
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    #Sleep    2
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    test_${key}.png
    PNG Two Pixels Should Have Matched RGBA    test_${key}.png    198,208,577,208
    PNG Two Pixels Should Not Have Matched RGBA    test_${key}.png    180,263,595,208
    Remove Files    test_${key}.png
    Title Should Be Moment Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits    integrated
    Moment Values Should Be    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.subimage.fits    integrated    cube=image[0]
    [Teardown]    Kill carta_backend And Close Browser


Generate All Moment Images
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Mouse Over    ${VIEWER_DIV}
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    Move Moment Dialog To Top
    # set mask mode to include
    Click Element    data:testid:moment-generator-mask-dropdown
    Click Element    //option[contains(text(), "Include")]
    # set mask range from value to 0.03
    Press Keys    data:testid:moment-generator-mask-range-from-input    DELETE
    Input Text    data:testid:moment-generator-mask-range-from-input    0.03
    # select all kinds of moments
    Click Element    data:testid:moment-generator-clear-select-button
    Click Element    //*[contains(text(), "-1: Mean value of the spectrum")]
    Click Element    //*[contains(text(), "0: Integrated value of the spectrum")]
    Click Element    //*[contains(text(), "1: Intensity weighted coordinate")]
    Click Element    //*[contains(text(), "2: Intensity weighted dispersion of the coordinate")]
    Click Element    //*[contains(text(), "3: Median value of the spectrum")]
    Click Element    //*[contains(text(), "4: Median coordinate")]
    Click Element    //*[contains(text(), "5: Standard deviation about the mean of the spectrum")]
    Click Element    //*[contains(text(), "6: Root mean square of the spectrum")]
    Click Element    //*[contains(text(), "7: Absolute mean deviation of the spectrum")]
    Click Element    //*[contains(text(), "8: Maximum value of the spectrum")]
    Click Element    //*[contains(text(), "9: Coordinate of the maximum value of the spectrum")]
    Click Element    //*[contains(text(), "10: Minimum value of the spectrum")]
    Click Element    //*[contains(text(), "11: Coordinate of the minimum value of the spectrum")]
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    #Sleep    5
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    # create a statistics widget and dock it to the panel with the X spatial profiler
    Drag And Drop    StatisticsWidgetButton    ${X_SPATIAL_PROFILER_TAB}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.minimum_coord
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    3.025600051880e+1 km/s
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    moment_11_${key}.png
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.minimum
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    2.420960962772e-1 Jy/beam
    Capture Element Screenshot    ${VIEWER_DIV}    moment_10_${key}.png
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.maximum_coord
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    3.025600051880e+1 km/s
    Capture Element Screenshot    ${VIEWER_DIV}    moment_9_${key}.png
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.maximum
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    4.446276426315e-1 Jy/beam
    Capture Element Screenshot    ${VIEWER_DIV}    moment_8_${key}.png
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.abs_mean_dev
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    1.477163285017e-1 Jy/beam
    Capture Element Screenshot    ${VIEWER_DIV}    moment_7_${key}.png
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.rms
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    2.927759885788e-1 Jy/beam
    Capture Element Screenshot    ${VIEWER_DIV}    moment_6_${key}.png
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.standard_deviation
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    1.882859319448e-1 Jy/beam
    Capture Element Screenshot    ${VIEWER_DIV}    moment_5_${key}.png
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.median_coord
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    3.025600051880e+1 km/s
    Capture Element Screenshot    ${VIEWER_DIV}    moment_4_${key}.png
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.median
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    2.901065945625e-1 Jy/beam
    Capture Element Screenshot    ${VIEWER_DIV}    moment_3_${key}.png
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.weighted_dispersion_coord
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    5.907100677490e+0 km/s
    Capture Element Screenshot    ${VIEWER_DIV}    moment_2_${key}.png
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.weighted_coord
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    3.025600051880e+1 km/s
    Capture Element Screenshot    ${VIEWER_DIV}    moment_1_${key}.png
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.integrated
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    8.415695428848e-1 Jy/beam.km/s
    Capture Element Screenshot    ${VIEWER_DIV}    moment_0_${key}.png
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.average
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    2.551147937775e-1 Jy/beam
    Capture Element Screenshot    ${VIEWER_DIV}    moment_-1_${key}.png
    #Sleep    1
    Set Selenium Speed    0
    PNG Images Should Be Different    moment_-1_${key}.png    moment_0_${key}.png
    PNG Images Should Be Different    moment_-1_${key}.png    moment_1_${key}.png
    PNG Images Should Be Different    moment_-1_${key}.png    moment_2_${key}.png
    PNG Images Should Be Different    moment_-1_${key}.png    moment_3_${key}.png
    PNG Images Should Be Different    moment_-1_${key}.png    moment_4_${key}.png
    PNG Images Should Be Different    moment_-1_${key}.png    moment_5_${key}.png
    PNG Images Should Be Different    moment_-1_${key}.png    moment_6_${key}.png
    PNG Images Should Be Different    moment_-1_${key}.png    moment_7_${key}.png
    PNG Images Should Be Different    moment_-1_${key}.png    moment_8_${key}.png
    PNG Images Should Be Different    moment_-1_${key}.png    moment_9_${key}.png
    PNG Images Should Be Different    moment_-1_${key}.png    moment_10_${key}.png
    PNG Images Should Be Different    moment_-1_${key}.png    moment_11_${key}.png
    Set Selenium Speed    ${DELAY}
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Sleep    1
    Remove Files    moment_*_${key}.png

    # CARTA requests the value at the cursor and the profiles of a generated image only when the mouse moves over it. See
    # "Value After Matching Without Mouse Movement" in cursor_info.robot. A value with "*" is not up to date
    Mouse Over    css:#image-panel-1-0
    Wait Until Element Does Not Contain    css:#image-panel-1-0    *
    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Generate A Moment Image With Custom Parameters
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Mouse Over    ${VIEWER_DIV}
    Load Region File    region_001.crtf
    Append Image    S255_CH3CN_subcube.fits
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    # use the image dropdown to explicitly select M17_SWex.fits
    Click Element    data:testid:moment-generator-image-dropdown
    Click Element    //*[@data-testid="moment-generator-image-dropdown"]/option[contains(text(), "0: M17_SWex.fits")]
    Element Should Contain    data:testid:moment-generator-file-info    M17
    # use the region dropdown to explicitly select Region 4
    Click Element    data:testid:moment-generator-region-dropdown
    Click Element    //*[@data-testid="moment-generator-region-dropdown"]/option[contains(text(), "Region 4")]
    Element Should Contain    data:testid:moment-generator-region-info    Region 4
    # use the coordinate dropdown to select radio velocity as the reference 
    Click Element    css:[data-testid="moment-generator-tab"] [data-testid="spectral-profiler-coordinate-dropdown"]
    Click Element    //*[@data-testid="moment-generator-tab"]//option[contains(text(), "Radio velocity (km/s)")]
    # set velocity range from 15 to 25
    Press Keys    data:testid:moment-generator-spectral-range-from-input    DELETE
    Input Text    data:testid:moment-generator-spectral-range-from-input    15
    Press Keys    data:testid:moment-generator-spectral-range-to-input    DELETE
    Input Text    data:testid:moment-generator-spectral-range-to-input    25
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated

    # test workspace snapshot
    Test Workspace Snapshot


    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${FILE_HEADER_DIALOG_BUTTON}
    # switch to the file information tab
    Click Element    data:testid:file-information-tab-title
    # verify file info context
    Element Should Contain    ${FILE_INFO_TEXT}    M17_SWex.fits.moment.integrated
    Element Should Contain    ${FILE_INFO_TEXT}    [284, 129, 1, 1]
    [Teardown]    Kill carta_backend And Close Browser


Generate Moment Images From Unmatched Cubes
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Append Image    M17_SWex.hdf5
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    #Sleep    2
    # use the image dropdown to explicitly select M17_SWex.fits
    Click Element    data:testid:moment-generator-image-dropdown
    Click Element    //*[@data-testid="moment-generator-image-dropdown"]/option[contains(text(), "0: M17_SWex.fits")]
    Element Should Be Enabled    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    #Sleep    2
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.integrated
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.hdf5.moment.integrated
    [Teardown]    Kill carta_backend And Close Browser


Generate Moment Images From Matched Cubes
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    # create an ellipse region at the image view center via the region shortcut button
    Click Element    ${ELLIPSE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    Append Image    M17_SWex.hdf5
    # trigger image matching
    Mouse Over    ${VIEWER_10_CANVAS}
    Click Element    ${VIEWER_10_MATCH_BUTTON}
    Click Element    //*[contains(text(), "Spectral (VRAD) and spatial")]
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    #Sleep    2
    # use the image dropdown to explicitly select M17_SWex.fits
    Click Element    data:testid:moment-generator-image-dropdown
    Click Element    //*[@data-testid="moment-generator-image-dropdown"]/option[contains(text(), "0: M17_SWex.fits")]
    Element Should Be Enabled    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    #Sleep    2
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.fits.moment.integrated
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Element Should Contain    ${VIEWER_TAB_TITLE}    M17_SWex.hdf5.moment.integrated

    # test workspace snapshot
    Mouse Over    ${VIEWER_01_CANVAS}
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Generate A Moment Image With A Region Mask FITS
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Load Region File    region_001.crtf
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    # use the region dropdown to select Region 2
    Click Element    data:testid:moment-generator-region-dropdown
    # Cursor region
    Element Should be Disabled    //*[@data-testid="moment-generator-region-dropdown"]/option[contains(text(), "Cursor")]
    # Region 1
    Element Should be Disabled    //*[@data-testid="moment-generator-region-dropdown"]/option[contains(text(), "Region 1")]
    Click Element    //*[@data-testid="moment-generator-region-dropdown"]/option[contains(text(), "Region 2")]
    Click Element    ${MOMENT_GENERATOR_AUTO_MATCHING_TOGGLE}
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    #Sleep    2
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    moment_rectangle_mask_${key}.png
    PNG Two Pixels Should Have Matched RGBA    moment_rectangle_mask_${key}.png    403,186,410,186
    PNG Two Pixels Should Not Have Matched RGBA    moment_rectangle_mask_${key}.png    403,178,410,186
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    # use the image dropdown to select M17_SWex.fits
    Click Element    data:testid:moment-generator-image-dropdown
    Click Element    //*[@data-testid="moment-generator-image-dropdown"]/option[contains(text(), "0: M17_SWex.fits")]
    # use the region dropdown to select Region 3
    Click Element    data:testid:moment-generator-region-dropdown
    Click Element    //*[@data-testid="moment-generator-region-dropdown"]/option[contains(text(), "Region 3")]
    Move Moment Dialog To Top
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    #Sleep    2
    Capture Element Screenshot    ${VIEWER_DIV}    moment_ellipse_mask_${key}.png
    PNG Two Pixels Should Have Matched RGBA    moment_ellipse_mask_${key}.png    228,74,236,66
    PNG Two Pixels Should Not Have Matched RGBA    moment_ellipse_mask_${key}.png    228,74,236,74
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    # use the image dropdown to select M17_SWex.fits
    Click Element    data:testid:moment-generator-image-dropdown
    Click Element    //*[@data-testid="moment-generator-image-dropdown"]/option[contains(text(), "0: M17_SWex.fits")]
    # use the region dropdown to select Region 4
    Click Element    data:testid:moment-generator-region-dropdown
    Click Element    //*[@data-testid="moment-generator-region-dropdown"]/option[contains(text(), "Region 4")]
    Move Moment Dialog To Top
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    #Sleep    2
    Capture Element Screenshot    ${VIEWER_DIV}    moment_polygon_mask_${key}.png
    PNG Two Pixels Should Have Matched RGBA    moment_polygon_mask_${key}.png    630,135,630,140
    PNG Two Pixels Should Not Have Matched RGBA    moment_polygon_mask_${key}.png    630,135,671,313
    Remove Files    moment_rectangle_mask_${key}.png    moment_ellipse_mask_${key}.png    moment_polygon_mask_${key}.png
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    [Teardown]    Kill carta_backend And Close Browser


Generate A Moment Image With A Region Mask HDF5
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.hdf5
    Load Region File    region_001.crtf
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    # use the region dropdown to select Region 2
    Click Element    data:testid:moment-generator-region-dropdown
    # Cursor region
    Element Should be Disabled    //*[@data-testid="moment-generator-region-dropdown"]/option[contains(text(), "Cursor")]
    # Region 1
    Element Should be Disabled    //*[@data-testid="moment-generator-region-dropdown"]/option[contains(text(), "Region 1")]
    Click Element    //*[@data-testid="moment-generator-region-dropdown"]/option[contains(text(), "Region 2")]
    Click Element    ${MOMENT_GENERATOR_AUTO_MATCHING_TOGGLE}
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    #Sleep    2
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    moment_rectangle_mask_${key}.png
    PNG Two Pixels Should Have Matched RGBA    moment_rectangle_mask_${key}.png    403,186,410,186
    PNG Two Pixels Should Not Have Matched RGBA    moment_rectangle_mask_${key}.png    403,178,410,186
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    # use the image dropdown to select M17_SWex.fits
    Click Element    data:testid:moment-generator-image-dropdown
    Click Element    //*[@data-testid="moment-generator-image-dropdown"]/option[contains(text(), "0: M17_SWex.hdf5")]
    # use the region dropdown to select Region 3
    Click Element    data:testid:moment-generator-region-dropdown
    Click Element    //*[@data-testid="moment-generator-region-dropdown"]/option[contains(text(), "Region 3")]
    Move Moment Dialog To Top
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    #Sleep    2
    Capture Element Screenshot    ${VIEWER_DIV}    moment_ellipse_mask_${key}.png
    PNG Two Pixels Should Have Matched RGBA    moment_ellipse_mask_${key}.png    228,74,236,66
    PNG Two Pixels Should Not Have Matched RGBA    moment_ellipse_mask_${key}.png    228,74,236,74
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    # use the image dropdown to select M17_SWex.fits
    Click Element    data:testid:moment-generator-image-dropdown
    Click Element    //*[@data-testid="moment-generator-image-dropdown"]/option[contains(text(), "0: M17_SWex.hdf5")]
    # use the region dropdown to select Region 4
    Click Element    data:testid:moment-generator-region-dropdown
    Click Element    //*[@data-testid="moment-generator-region-dropdown"]/option[contains(text(), "Region 4")]
    Move Moment Dialog To Top
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    #Sleep    2
    Capture Element Screenshot    ${VIEWER_DIV}    moment_polygon_mask_${key}.png
    PNG Two Pixels Should Have Matched RGBA    moment_polygon_mask_${key}.png    630,135,630,140
    PNG Two Pixels Should Not Have Matched RGBA    moment_polygon_mask_${key}.png    630,135,671,313
    Remove Files    moment_rectangle_mask_${key}.png    moment_ellipse_mask_${key}.png    moment_polygon_mask_${key}.png
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    [Teardown]    Kill carta_backend And Close Browser


Generate Moment Images With A Custom Rest Frequency
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Image    S255_CH3CN_subcube.fits
    Click Element    data:testid:ellipse-region-shortcut-button
    Click Element At Coordinates    ${VIEWER_DIV}    60    10
    # enable the moment generator dialog
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    # apply a new custom rest frequency for NH2CHO at 349.4795473 GHz
    Double Click Element    id:numericInput-11
    Input Text    id:numericInput-11    349.4795473    clear=False
    # use the coordinate dropdown to select radio velocity as the reference 
    Click Element    css:[data-testid="moment-generator-tab"] [data-testid="spectral-profiler-coordinate-dropdown"]
    Click Element    //*[@data-testid="moment-generator-tab"]//option[contains(text(), "Radio velocity (km/s)")]
    # set velocity range from 0 to 15
    Press Keys    data:testid:moment-generator-spectral-range-from-input    DELETE
    Input Text    data:testid:moment-generator-spectral-range-from-input    0
    Press Keys    data:testid:moment-generator-spectral-range-to-input    DELETE
    Input Text    data:testid:moment-generator-spectral-range-to-input    15
    # set mask mode to include
    Click Element    data:testid:moment-generator-mask-dropdown
    Click Element    //option[contains(text(), "Include")]
    # set mask range from value to 0.05
    Press Keys    data:testid:moment-generator-mask-range-from-input    DELETE
    Input Text    data:testid:moment-generator-mask-range-from-input    0.05
    # select moment 0, 1, and 2
    Click Element    data:testid:moment-generator-clear-select-button
    Click Element    //*[contains(text(), "0: Integrated value of the spectrum")]
    Click Element    //*[contains(text(), "1: Intensity weighted coordinate")]
    Click Element    //*[contains(text(), "2: Intensity weighted dispersion of the coordinate")]
    # generate moment images
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Moment Images Are Generated
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}    
    # check the moment 2 image
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    0.0011296000655354591
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    2.3289730491042175   
    # check the moment 1 image
    Click Element    ${VIEWER_01_CANVAS} 
    # apply jet color for velocity image rendering
    Change Raster Colormap    jet
    # check the new clip min and max
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MIN_CUBE}    value    3.5962982066050144
    Element Attribute Value Should Be    ${RENDER_CONFIG_CLIP_MAX_CUBE}    value    9.133099871367225   
    # get a screenshot to verify rendering
    Mouse Out    ${VIEWER_DIV}
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    moment1_${key}.png
    Set Selenium Speed    0
    PNG Pixel XY Should Match RGBA    moment1_${key}.png    220,345,134,255,112,255
    Remove Files    moment1_${key}.png

    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser



Generate Moment Images With Rest Frame Conversion
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    CO_6_5_z20_cube.fits
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch to radio velocity km/s convention
    Click Element    data:testid:spectral-profiler-0-header-settings-button
    Click Element    data:testid:spectral-profiler-coordinate-dropdown
    Click Element    //*[contains(text(), "Radio velocity (km/s)")]    
    # enable moment map generator
    Click Element    data:testid:moment-generator-button
    # define a velocity range for making a moment 0
    Press Keys    data:testid:moment-generator-spectral-range-from-input    DELETE
    Input Text    data:testid:moment-generator-spectral-range-from-input    285504
    Press Keys    data:testid:moment-generator-spectral-range-to-input    DELETE
    Input Text    data:testid:moment-generator-spectral-range-to-input    285528.8
    # trigger moment 0 generation
    Click Element    data:testid:moment-generator-generate-button
    Wait Until Moment Images Are Generated
    # close spectral profiler settings dialog and widget
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button
    Click Element    data:testid:spectral-profiler-0-header-close-button

    # switch active image back to the cube
    Click Element    data:testid:image-list-0-image-name

    # enable the spectral profiler widget and its settings dialog and apply rest frame conversion
    Click Element    id:SpectralProfilerButton
    Click Element    data:testid:spectral-profiler-0-header-settings-button

    # apply rest frame conversion
    Click Element    //*[normalize-space(text())='Conversion']
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    # enable rest frame conversion x-axis
    Click Element    //*[contains(text(), "X-axis")]
    # switch to redshift mode
    Click Element    data:testid:spectral-profiler-shift-mode-dropdown
    Click Element    //*[normalize-space(text())='Redshift (z)']
    # set z to 20
    Press Keys    data:testid:spectral-profiler-redshift-input    DELETE
    Input Text    data:testid:spectral-profiler-redshift-input    20
    Click Element    //*[contains(text(), "Redshift (z)")]
    # switch to moments tab
    Click Element    //*[normalize-space(text())='Moments']
    # define a velocity range for making a moment 0
    Press Keys    data:testid:moment-generator-spectral-range-from-input    DELETE
    Input Text    data:testid:moment-generator-spectral-range-from-input    -246.2
    Press Keys    data:testid:moment-generator-spectral-range-to-input    DELETE
    Input Text    data:testid:moment-generator-spectral-range-to-input    254.7
    # keep previous moment 0
    Click Element    //*[contains(text(), "Keep previous moment image(s)")]
    Move Moment Dialog To Top
    
    
    # trigger moment 0 generation
    Click Element    data:testid:moment-generator-generate-button
    Wait Until Moment Images Are Generated
    # close spectral profiler settings dialog and widget
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button
    Click Element    data:testid:spectral-profiler-0-header-close-button    
    # compare two moment 0 images to ensure they are identical via region statistics
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Contains    NumPixels
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    4.652928665093e+4 Jy/beam.km/s
    Click Element    data:testid:image-list-1-image-name
    Wait Until Page Contains    NumPixels
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    4.652928665093e+4 Jy/beam.km/s

    # test workspace snapshot
    Mouse Over    ${VIEWER_10_CANVAS}
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser




# TODO: load two images and create a moment image from each


Values Of All Moments
    [Documentation]    The mask is needed for the median coordinate.
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_WIDE_CUBE}
    @{moments}=    Get Dictionary Keys    ${MOMENT_TAGS}    sort_keys=${False}
    Open Moment Generator
    Set Mask    Include    0.3    9
    Select Moments    @{moments}
    Generate Moments
    Moment Images Should Be    ${CO_WIDE_CUBE}    ${moments}    20    30    include=${{[0.3, 9]}}
    # the units
    FOR    ${moment}    ${unit}    IN
    ...    average    Jy/beam    integrated    Jy/beam.km/s    weighted_coord    km/s    weighted_dispersion_coord    km/s
        Select Image In List    ${{list($moments).index($moment) + 1}}
        Title Should Be Moment Image    ${CO_WIDE_CUBE}    ${moment}
        Header Of Active Image Should Be    BUNIT=${unit}
    END
    [Teardown]    Teardown Moment Test


Mask In Another Intensity Unit
    [Documentation]    The range of the mask is in the unit of the profile, but the pixels are in Jy/beam. For a temperature, the factor depends on
    ...                the frequency, and CARTA uses the one of the channel in the middle for all channels.
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    # the frequency of the channel 15, and the beam of 1.4 x 1.4 arcsec
    ${kelvin}=    Convert Intensity    1    Jy/beam    K    ${{2.145432229524e10 + 5e6 * (16 + 2279)}}    ${{[1.4, 1.4]}}
    FOR    ${unit}    ${factor}    IN    mJy/beam    1000    K    ${kelvin}
        Open Moment Generator
        Select Intensity Unit    ${unit}
        Set Mask    Include    ${{5 * ${factor}}}    ${{100 * ${factor}}}
        Element Should Contain    data:testid:moment-generator-mask-range-info    (${unit})
        Select Moments    average    integrated    maximum
        Generate Moments
        Moment Images Should Be    ${CO_CUBE}    ${{['average', 'integrated', 'maximum']}}    25    20    include=${{[5, 100]}}
    END
    [Teardown]    Teardown Moment Test


Mask Of Moment Image
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    # pixels without any value in the range are blank
    Open Moment Generator
    Set Mask    Include    5    100
    Select Moments    average    integrated    maximum
    Generate Moments
    Moment Images Should Be    ${CO_CUBE}    ${{['average', 'integrated', 'maximum']}}    25    20    include=${{[5, 100]}}
    # the order does not matter
    Open Moment Generator
    Set Mask    Include    100    5
    Generate Moments
    Moment Images Should Be    ${CO_CUBE}    ${{['average', 'integrated', 'maximum']}}    25    20    include=${{[5, 100]}}
    Open Moment Generator
    Set Mask    Exclude    -3    4
    Generate Moments
    Moment Images Should Be    ${CO_CUBE}    ${{['average', 'integrated', 'maximum']}}    25    20    exclude=${{[-3, 4]}}
    # the range is not used without a mask
    Open Moment Generator
    Select From List By Label    ${MOMENT_TAB}//*[@data-testid="moment-generator-mask-dropdown"]    None
    Generate Moments
    Moment Images Should Be    ${CO_CUBE}    ${{['average', 'integrated', 'maximum']}}    25    20
    [Teardown]    Teardown Moment Test


Spectral Range Of Moment Image
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    # the frequencies in GHz of the channels 5, 12 and 7
    FOR    ${from}    ${to}    ${channels}    IN
    ...    32.879322    32.914322    ${{[5, 12]}}
    ...    32.914322    32.879322    ${{[5, 12]}}
    ...    32.889322    32.889322    ${{[7, 7]}}
        Open Moment Generator
        Select Moments    integrated    maximum_coord
        Set Moment Range    spectral    ${from}    ${to}
        Generate Moments
        Moment Images Should Be    ${CO_CUBE}    ${{['integrated', 'maximum_coord']}}    25    25    channels=${channels}
    END
    # the same channels in radio velocity
    Open Moment Generator
    Select From List By Label    ${MOMENT_TAB}//*[@data-testid="spectral-profiler-coordinate-dropdown"]    Radio velocity (km/s)
    ${from}=    Get Radio Velocity    32.879322
    ${to}=    Get Radio Velocity    32.914322
    Set Moment Range    spectral    ${from}    ${to}
    Generate Moments
    Moment Images Should Be    ${CO_CUBE}    ${{['integrated', 'maximum_coord']}}    25    25    channels=${{[5, 12]}}
    [Teardown]    Teardown Moment Test


Moment Image Of Region
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    # the moment image is not matched, so that it has its own regions
    Open Moment Generator
    Click Element    ${MOMENT_GENERATOR_AUTO_MATCHING_TOGGLE}
    Close Moment Generator
    # the image has the size of the rectangle
    Create Rectangle Region    25    25    11    21
    Generate Moments Of Region    Region 1
    Moment Images Should Be    ${CO_CUBE}    ${{['integrated']}}    4    8    cube=image[:, 15:36, 20:31]
    Header Of Active Image Should Be    NAXIS1=11    NAXIS2=21
    # only the part in the image
    Select First Image
    Open Region Dialog From Region List    2
    Fill Region Fields    X Coordinate=0    Y Coordinate=25    Width=11    Height=21
    Generate Moments Of Region    Region 1
    Moment Images Should Be    ${CO_CUBE}    ${{['integrated']}}    2    8    cube=image[:, 15:36, 0:6]
    # the pixels outside the ellipse are blank
    Select First Image
    Click Element    ${ELLIPSE_REGION_SHORTCUT_BUTTON}
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    Fill Region Fields    X Coordinate=25    Y Coordinate=25    Semi-major=8    Semi-minor=5
    # the point regions in the moment images are 2 and 3
    Generate Moments Of Region    Region 4
    # the major axis is vertical
    Moment Images Should Be    ${CO_CUBE}    ${{['integrated']}}    4    2
    ...    cube=np.where(((np.arange(51) - 25) / 5) ** 2 + ((np.arange(51)[:, None] - 25) / 8) ** 2 <= 1, image, np.nan)[:, 17:34, 20:31]
    Header Of Active Image Should Be    NAXIS1=11    NAXIS2=17
    [Teardown]    Teardown Moment Test


Blank Pixels In Moment Image
    [Documentation]    11 of the 20 pixels in the row are NaN in each channel. The channels have different beams, so CARTA convolves
    ...                them to one beam first. Only the blank pixels are checked.
    [Setup]    Setup Moment Test
    Open Image With Profiler    small_perplanebeam.fits
    Open Moment Generator
    Select Moments    maximum
    Generate Moments
    Title Should Be Moment Image    small_perplanebeam.fits    maximum
    Create Point Region    8    8
    ${row}=    Get Profile Of Active Image    X
    ${expected}=    Get Values In Image    ${INITIAL_IMAGE_FOLDER}/small_perplanebeam.fits    np.isnan(image[0, 8])
    Should Be Equal    ${{[float(math.isnan(value)) for value in $row]}}    ${expected}
    Should Be Equal As Integers    ${{sum($expected)}}    11
    [Teardown]    Teardown Moment Test


Moment Images Of Polarizations
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${IQUV_CUBE}
    # the number of clicks to get to the next polarization, and its value in the header. The order is I, Q, U, V, Ptotal,
    # Plinear, PFtotal, PFlinear, Pangle. The values of the last ones are the ones that casacore writes
    FOR    ${clicks}    ${stokes}    ${unit}    ${cube}    IN
    ...    0    1    Jy/beam    image[0]
    ...    1    2    Jy/beam    image[1]
    ...    2    4    Jy/beam    image[3]
    ...    2    129    Jy/beam    np.hypot(image[1], image[2])
    ...    3    7    deg    np.degrees(np.arctan2(image[2], image[1]) / 2)
        Go To Next Polarization    ${clicks}
        Open Moment Generator
        Select Moments    integrated    maximum
        Generate Moments
        Moment Images Should Be    ${IQUV_CUBE}    ${{['integrated', 'maximum']}}    8    11    cube=${cube}
        Header Of Active Image Should Be    BUNIT=${unit}.km/s    CRVAL4=${stokes}
    END
    [Teardown]    Teardown Moment Test


Moment Images With Rest Frequency
    [Setup]    Setup Moment Test
    Open Image With Profiler    CO_5_4_z20_cube.fits
    Open Moment Generator
    Select Moments    integrated    maximum_coord
    Fill Input Field    ${MOMENT_TAB}//input[@placeholder="Rest frequency"]    30
    Generate Moments
    Moment Images Should Be    CO_5_4_z20_cube.fits    ${{['integrated', 'maximum_coord']}}    25    25    rest_frequency=30e9
    [Teardown]    Teardown Moment Test


Keep Previous Moment Images
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    Open Moment Generator
    Generate Moments
    Moment Images In Session Should Be    ${CO_CUBE}    integrated
    # the image is replaced
    Open Moment Generator
    Select Moments    maximum
    Generate Moments
    Moment Images In Session Should Be    ${CO_CUBE}    maximum
    Open Moment Generator
    Click Element    ${KEEP_SWITCH}
    Generate Moments
    Moment Images In Session Should Be    ${CO_CUBE}    maximum    maximum1
    # the images of a request have the same number
    Open Moment Generator
    Select Moments    integrated    maximum
    Generate Moments
    Moment Images In Session Should Be    ${CO_CUBE}    maximum    maximum1    integrated2    maximum2
    [Teardown]    Teardown Moment Test


Conditions To Generate Moment Image
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    Create Point Region    20    20
    Open Moment Generator
    Generate Button Should Be Enabled    ${True}
    # a moment is needed
    Select Moments
    Generate Button Should Be Enabled    ${False}
    Mouse Over    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Contains    At least one supported moment is selected.
    Select Moments    integrated
    Generate Button Should Be Enabled    ${True}
    # a point region cannot be used
    ${dropdown}=    Set Variable    ${MOMENT_TAB}//*[@data-testid="moment-generator-region-dropdown"]
    Element Should Be Disabled    ${dropdown}/option[.="Region 1"]
    Select From List By Label    ${dropdown}    Active
    Generate Button Should Be Enabled    ${False}
    Select From List By Label    ${dropdown}    Image
    Generate Button Should Be Enabled    ${True}
    # not while the animation is playing
    Close Moment Generator
    Show Widget    animator-0
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Open Moment Generator
    Generate Button Should Be Enabled    ${False}
    Close Moment Generator
    Show Widget    animator-0
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Open Moment Generator
    Generate Button Should Be Enabled    ${True}
    Close Moment Generator

    # an image without channels
    Load Image    qa_xyProfiler.fits
    Open Moment Generator
    Generate Button Should Be Enabled    ${False}
    Close Moment Generator
    # the wavelength is not linear, so the moments with a coordinate are not available
    Load Image    manga-7443-12703-LOGCUBE.fits
    Open Moment Generator
    Generate Button Should Be Enabled    ${False}
    Open List Of Moments
    FOR    ${moment}    ${is_disabled}    IN
    ...    integrated    ${True}    weighted_coord    ${True}    maximum_coord    ${True}    average    ${False}    maximum    ${False}
        ${class}=    Get Element Attribute    ${MOMENT_ITEM}\[starts-with(normalize-space(), "${MOMENT_TAGS}[${moment}]: ")]    class
        Should Be Equal    ${{'bp6-disabled' in $class}}    ${is_disabled}    msg=The state of ${moment} is wrong
    END
    [Teardown]    Teardown Moment Test


Auto Spatial Matching Of Moment Image
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    Open Moment Generator
    Generate Moments
    Second Image Should Be Matched    ${True}
    Open Moment Generator
    Click Element    ${MOMENT_GENERATOR_AUTO_MATCHING_TOGGLE}
    Generate Moments
    Second Image Should Be Matched    ${False}
    [Teardown]    Teardown Moment Test


Cancel Moment Images
    [Documentation]    The cube has 7 GB, so that there is time to click.
    [Setup]    Setup Moment Test
    Open Image With Profiler    S255_IR_sci.spw25.cube.I.pbcor.fits
    Open Moment Generator
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    ${cancel}=    Set Variable    //*[contains(@class, "task-progress-dialog")]//a[normalize-space()="Cancel"]
    Wait Until Element Is Visible    ${cancel}
    Click Element    ${cancel}
    Wait Until Page Does Not Contain Element    ${cancel}    timeout=10
    Generate Button Should Be Enabled    ${True}
    Close Moment Generator
    # no image is added later
    Sleep    2
    Moment Images In Session Should Be    S255_IR_sci.spw25.cube.I.pbcor.fits
    [Teardown]    Teardown Moment Test


Moment Ranges Selected In Profile
    [Documentation]    A range that is twice as long on the screen has twice the difference.
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    Create Rectangle Region    25    25    11    21
    Show Widget    spectral-profiler-0
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Open Moment Generator
    ${x1}    ${x2}=    Select Moment Range In Profile    spectral    -60    0    60    0
    ${x3}    ${x4}=    Select Moment Range In Profile    spectral    -60    0    0    0
    Should Be True    32.85 < ${x1} < ${x2} < 33.01
    Should Be Equal As Numbers    ${x1}    ${x3}    precision=6
    Should Be True    abs((${x2} - ${x1}) / (${x4} - ${x3}) - 2) < 0.02
    ${y1}    ${y2}=    Select Moment Range In Profile    mask    0    20    0    -20
    ${y3}    ${y4}=    Select Moment Range In Profile    mask    0    20    0    0
    Should Be Equal As Numbers    ${y1}    ${y3}    precision=6
    Should Be True    ${y1} < ${y4} < ${y2}
    Should Be True    abs((${y2} - ${y1}) / (${y4} - ${y3}) - 2) < 0.02
    [Teardown]    Teardown Moment Test


List Of Moments
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    Open Moment Generator
    Selected Moments Should Be    0
    Select Moments    maximum    integrated    average
    Selected Moments Should Be    8    0    -1
    # a click on a selected moment removes it
    Open List Of Moments
    Click Element    ${MOMENT_ITEM}\[starts-with(normalize-space(), "0: ")]
    Selected Moments Should Be    8    -1
    # search by the number
    Press Keys    None    1
    Wait Until Keyword Succeeds    3s    0.2s    Listed Moments Should Be    1    10    11
    Click Element    ${MOMENT_ITEM}\[starts-with(normalize-space(), "10: ")]
    Selected Moments Should Be    8    -1    10
    Click Element    ${MOMENT_TAB}//*[contains(@class, "bp6-tag ") and normalize-space()="-1"]//button
    Selected Moments Should Be    8    10
    Click Element    data:testid:moment-generator-clear-select-button
    Selected Moments Should Be
    [Teardown]    Teardown Moment Test


Moment Generator Restored From Workspace
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    Create Rectangle Region    25    25    11    21
    Open Moment Generator
    Select From List By Label    ${MOMENT_TAB}//*[@data-testid="moment-generator-region-dropdown"]    Region 1
    Select From List By Label    ${MOMENT_TAB}//*[@data-testid="spectral-profiler-coordinate-dropdown"]    Radio velocity (km/s)
    ${from}=    Get Radio Velocity    32.879322
    ${to}=    Get Radio Velocity    32.914322
    Set Moment Range    spectral    ${from}    ${to}
    Set Mask    Include    2    100
    Select Moments    integrated    maximum
    Click Element    ${MOMENT_GENERATOR_AUTO_MATCHING_TOGGLE}
    Generate Moments
    @{settings}=    Create List    0: ${CO_CUBE}    Region 1    Radio velocity (km/s)    ${from}    ${to}    Include    ${2}    ${100}    ${{['0', '8']}}    ${False}
    Moment Generator Should Have Settings    ${settings}

    # the home folder of this test is private, so the workspace is removed with it
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Save Workspace']
    Input Text    //input[@placeholder="Enter workspace name"]    tmp_moment_generator
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Save']
    Dismiss Toast    Workspace saved
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Load Initial Image    ${CO_CUBE}
    Load Workspace    moment_generator
    Moment Images In Session Should Be    ${CO_CUBE}    integrated    maximum
    Moment Generator Should Have Settings    ${settings}
    # the images are not matched, so each one needs its own point region
    FOR    ${index}    ${moment}    IN    1    integrated    2    maximum
        Select Image In List    ${index}
        Moment Images Should Be    ${CO_CUBE}    ${{[$moment]}}    4    8    cube=image[:, 15:36, 20:31]    channels=${{[5, 12]}}    include=${{[2, 100]}}
    END
    [Teardown]    Teardown Moment Test


Moment Image Of Region That Was Not Active
    [Documentation]    The region is selected in the moment generator only. CARTA makes no image and shows no message.
    [Setup]    Setup Moment Test
    Load Initial Image    ${CO_CUBE}
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Create Rectangle Region    25    25    11    21
    # make the cursor the active region before the profiler asks for a profile
    Show Widget    region-list-0
    Click Element    data:testid:region-list-table-row-1
    Drag And Drop    id:SpectralProfilerButton    data:testid:region-list-0-header-title
    Generate Moments Of Region    Region 1
    Moment Images In Session Should Be    ${CO_CUBE}    integrated
    Header Of Active Image Should Be    NAXIS1=11    NAXIS2=21
    [Teardown]    Teardown Moment Test


Keep Previous Moment Images Switch
    [Documentation]    The switch should show whether the images are kept. CARTA shows it as off after the dialog is opened again and
    ...                after a workspace is loaded, but the images are still kept.
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    Open Moment Generator
    Click Element    ${KEEP_SWITCH}
    Switch Should Be On    ${KEEP_SWITCH}
    Generate Moments
    Open Moment Generator
    Run Keyword And Continue On Failure    Switch Should Be On    ${KEEP_SWITCH}
    Generate Moments
    # the images are kept
    Moment Images In Session Should Be    ${CO_CUBE}    integrated1    integrated2
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Save Workspace']
    Input Text    //input[@placeholder="Enter workspace name"]    tmp_keep_moments
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Save']
    Dismiss Toast    Workspace saved
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Load Initial Image    ${CO_CUBE}
    Load Workspace    keep_moments
    Open Moment Generator
    Run Keyword And Continue On Failure    Switch Should Be On    ${KEEP_SWITCH}
    [Teardown]    Teardown Moment Test


Median Coordinate With Excluded Range
    [Documentation]    The median coordinate is not possible with this mask. CARTA makes none of the images, and shows no message.
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    Open Moment Generator
    Set Mask    Exclude    -3    4
    Select Moments    integrated    median_coord
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Moment Image Or Message Should Appear    integrated
    [Teardown]    Teardown Moment Test


Median Coordinate Without Mask
    [Documentation]    The median coordinate is not possible without a mask. CARTA leaves it out, and shows no message.
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    Open Moment Generator
    Select Moments    integrated    median_coord
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Moment Image Or Message Should Appear    median_coord
    [Teardown]    Teardown Moment Test


Moment Image Of Region Outside Image
    [Documentation]    There should be a message that the region has no pixels. CARTA shows none.
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    Create Rectangle Region    -100    -100    11    21
    Open Moment Generator
    Select From List By Label    ${MOMENT_TAB}//*[@data-testid="moment-generator-region-dropdown"]    Region 1
    ${is_enabled}=    Run Keyword And Return Status    Generate Button Should Be Enabled    ${True}
    # a disabled button would be fine too
    IF    ${is_enabled}
        Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
        Moment Image Or Message Should Appear    integrated
    END
    [Teardown]    Teardown Moment Test


Moment Generator After Its Region Is Deleted
    [Documentation]    The generator should use the region in the dropdown. CARTA shows "Active" after the chosen region is deleted, but
    ...                still uses the deleted one, so the button "Generate" is disabled.
    [Setup]    Setup Moment Test
    Open Image With Profiler    ${CO_CUBE}
    Create Rectangle Region    25    25    11    21
    Open Moment Generator
    Select From List By Label    ${MOMENT_TAB}//*[@data-testid="moment-generator-region-dropdown"]    Region 1
    Generate Button Should Be Enabled    ${True}
    Close Moment Generator
    Open Region Dialog From Region List    2
    Click Element    data:testid:region-dialog-delete-button
    Wait Until Page Does Not Contain Element    data:testid:region-list-table-row-2
    # the cursor is active now, so the whole image is used
    Open Moment Generator
    Generate Button Should Be Enabled    ${True}
    Generate Moments
    Moment Images Should Be    ${CO_CUBE}    ${{['integrated']}}    25    25
    [Teardown]    Teardown Moment Test


Moment Images Of Cube In Optical Velocity
    [Documentation]    The coordinates should be the optical velocities of the cube. CARTA uses the radio velocities instead.
    [Setup]    Setup Moment Test
    Open Image With Profiler    M100_combine_CO_cube_optical_velo.fits
    Open Moment Generator
    Set Mask    Include    0.03    10
    Select Moments    weighted_coord    maximum_coord
    Generate Moments
    Moment Images Should Be    M100_combine_CO_cube_optical_velo.fits    ${{['weighted_coord', 'maximum_coord']}}    400    400    cube=image[0]    include=${{[0.03, 10]}}
    [Teardown]    Teardown Moment Test


*** Keywords ***
Setup Moment Test
    [Documentation]    The workspaces are saved in the home folder, so the tests use their own one for CARTA.
    Use Private Preferences
    Setup carta_backend And Open Browser To CARTA

Teardown Moment Test
    Kill carta_backend And Close Browser
    Remove Private Preferences

Open Image With Profiler
    [Documentation]    Load an image and show one image at a time. Dock the spectral profiler next to the region list, so that it does
    ...                not cover the image and the spatial profiles.
    [Arguments]    ${image}
    Load Initial Image    ${image}
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    Drag And Drop    id:SpectralProfilerButton    data:testid:region-list-0-header-title
    Wait Until Page Contains Element    ${SPECTRAL_PROFILER_PLOT}

Open Moment Generator
    [Documentation]    Open the dialog for the first image. The active image is another one after an image is generated.
    Show Widget    spectral-profiler-0
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    Wait Until Page Contains Element    ${MOMENT_TAB}
    Move Moment Dialog To Top
    Select From List By Index    ${MOMENT_TAB}//*[@data-testid="moment-generator-image-dropdown"]    1

Select Intensity Unit
    [Documentation]    Select the unit of the profile in another tab of the open dialog.
    [Arguments]    ${unit}
    ${dialog}=    Set Variable    //*[@data-testid="spectral-profiler-0-floating-settings-0-content"]
    Click Element    ${dialog}//*[@role="tab" and normalize-space()="Conversion"]
    Select From List By Value    data:testid:spectral-profiler-settings-intensity-unit-dropdown    ${unit}
    Click Element    ${dialog}//*[@role="tab" and normalize-space()="Moments"]

Close Moment Generator
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Wait Until Page Does Not Contain Element    ${MOMENT_TAB}
    Move Mouse Off The Plots

Move Moment Dialog To Top
    [Documentation]    The position where the dialog opens varies. Move it up, so that the button "Generate" is in the window.
    ${title}=    Set Variable    data:testid:spectral-profiler-0-floating-settings-0-header-title
    Move Dialog To Height    ${title}    60

Wait Until Moment Images Are Generated
    [Documentation]    Wait until the progress dialog is gone, including its backdrop, which covers the page while it fades out.
    Wait Until Page Does Not Contain Element    css:.task-progress-dialog    timeout=60
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=20

Generate Moments
    [Documentation]    Generate the images with the settings in the dialog, and close it.
    Wait Until Keyword Succeeds    5s    0.2s    Generate Button Should Be Enabled    ${True}
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Does Not Contain    Generating moments    timeout=60
    Close Moment Generator

Generate Moments Of Region
    [Arguments]    ${region}
    Open Moment Generator
    Select From List By Label    ${MOMENT_TAB}//*[@data-testid="moment-generator-region-dropdown"]    ${region}
    Generate Moments

Generate Button Should Be Enabled
    [Arguments]    ${expected}
    Wait Until Keyword Succeeds    3s    0.2s    Generate Button Should Have State    ${expected}

Generate Button Should Have State
    [Arguments]    ${expected}
    ${is_disabled}=    Get Element Attribute    ${MOMENT_GENERATOR_GENERATE_BUTTON}    aria-disabled
    Should Be Equal    ${{$is_disabled != 'true'}}    ${expected}    msg=The state of the button "Generate" is wrong

Set Mask
    [Arguments]    ${mask}    ${from}    ${to}
    Select From List By Label    ${MOMENT_TAB}//*[@data-testid="moment-generator-mask-dropdown"]    ${mask}
    Set Moment Range    mask    ${from}    ${to}

Set Moment Range
    [Documentation]    Fill in the range. The type is "spectral" or "mask".
    [Arguments]    ${type}    ${from}    ${to}
    Fill Input Field    ${MOMENT_TAB}//input[@data-testid="moment-generator-${type}-range-from-input"]    ${from}
    Fill Input Field    ${MOMENT_TAB}//input[@data-testid="moment-generator-${type}-range-to-input"]    ${to}

Get Moment Range
    [Arguments]    ${type}
    ${from}=    Get Value    ${MOMENT_TAB}//input[@data-testid="moment-generator-${type}-range-from-input"]
    ${to}=    Get Value    ${MOMENT_TAB}//input[@data-testid="moment-generator-${type}-range-to-input"]
    RETURN    ${{float($from)}}    ${{float($to)}}

Select Moment Range In Profile
    [Documentation]    Click the button for the selection, and drag from one offset to the other one. They are from the center of the plot
    ...                in screen pixels. Return the range in the dialog.
    [Arguments]    ${type}    ${x1}    ${y1}    ${x2}    ${y2}
    Click Element    ${MOMENT_TAB}//input[@data-testid="moment-generator-${type}-range-from-input"]/ancestor::div[contains(@class, "range-select")]//div[contains(@class, "cursor-select")]//a
    Perform Mouse Actions    ${SPECTRAL_PROFILER_PLOT}    .move_to_element_with_offset($element, ${x1}, ${y1}).click_and_hold().move_to_element_with_offset($element, ${{(${x1} + ${x2}) // 2}}, ${{(${y1} + ${y2}) // 2}}).move_to_element_with_offset($element, ${x2}, ${y2}).release()
    ${from}    ${to}=    Get Moment Range    ${type}
    RETURN    ${from}    ${to}

Open List Of Moments
    Click Element    ${MOMENT_TAB}//input[contains(@class, "bp6-input-ghost")]
    Wait Until Element Is Visible    ${MOMENT_ITEM}

Select Moments
    [Documentation]    Select the moments by their names in the file names, instead of the ones that are selected.
    [Arguments]    @{moments}
    # a tooltip can cover the button while an input or a button above it has the focus
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-title
    Click Element    data:testid:moment-generator-clear-select-button
    IF    $moments
        Open List Of Moments
        FOR    ${moment}    IN    @{moments}
            Click Element    ${MOMENT_ITEM}\[starts-with(normalize-space(), "${MOMENT_TAGS}[${moment}]: ")]
        END
    END
    # close the list
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-title

Selected Moments Should Be
    [Arguments]    @{expected}
    ${tags}=    Get Selected Moments
    Lists Should Be Equal    ${tags}    ${expected}

Get Selected Moments
    ${elements}=    Get WebElements    ${MOMENT_TAB}//*[contains(@class, "bp6-tag ")]
    RETURN    ${{[element.text.strip() for element in $elements]}}

Listed Moments Should Be
    [Arguments]    @{expected}
    ${elements}=    Get WebElements    ${MOMENT_ITEM}
    Should Be Equal    ${{[element.text.split(':')[0].strip() for element in $elements]}}    ${expected}

Switch Should Be On
    [Arguments]    ${switch}
    ${is_on}=    Get Property    ${switch}//input    checked
    Should Be True    ${is_on}    msg=The switch is off

Second Image Should Be Matched
    [Documentation]    The button "XY" of a matched image is green.
    [Arguments]    ${expected}
    Show Widget    layer-list-0
    ${class}=    Get Element Attribute    ${IMAGE_LIST_SECOND_MATCHING_XY}    class
    Should Be Equal    ${{'bp6-intent-success' in $class}}    ${expected}

Get Radio Velocity
    [Documentation]    Return the radio velocity in km/s of a frequency in GHz. The rest frequency is the one of CO 6-5.
    [Arguments]    ${frequency}
    ${velocity}=    Evaluate    round(299792.458 * (1 - ${frequency} / 691.4730763), 3)
    RETURN    ${velocity}

Title Should Be Moment Image
    [Arguments]    ${file}    ${moment}
    Wait Until Keyword Succeeds    5s    0.2s    Element Text Should Be    ${VIEWER_TAB_TITLE}    ${file}.moment.${moment}

Moment Values Should Be
    [Documentation]    Compare the active moment image at three positions with the values that are calculated from the pixels in the FITS file.
    ...                The options are the ones of "Get Values In Moment Image".
    [Arguments]    ${file}    ${moment}    &{options}
    ${positions}    ${values}=    Get Cursor Values
    @{expected}=    Create List
    FOR    ${position}    IN    @{positions}
        ${row}    ${column}=    Get Values In Moment Image    ${INITIAL_IMAGE_FOLDER}/${file}    ${moment}    @{position}    &{options}
        Append To List    ${expected}    ${row}[${{int($position[0])}}]
    END
    Numbers Should Be Close    ${values}    ${expected}

Moment Images Should Be
    [Documentation]    Compare one row and one column of the moment images with the ones that are calculated from the pixels in the file.
    ...                The last one of the images has to be active. The images are checked from the last one to the first one, which is
    ...                active at the end. The options are the ones of "Get Values In Moment Image".
    [Arguments]    ${file}    ${moments}    ${x}    ${y}    &{options}
    Create Point Region    ${x}    ${y}
    Show Widget    animator-0
    FOR    ${index}    ${moment}    IN ENUMERATE    @{{list(reversed($moments))}}
        IF    ${index} > 0
            Click Element    ${ANIMATOR_IMAGE_RADIO_BUTTON}
            Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
        END
        Title Should Be Moment Image    ${file}    ${moment}
        ${row}    ${column}=    Get Values In Moment Image    ${INITIAL_IMAGE_FOLDER}/${file}    ${moment}    ${x}    ${y}    &{options}
        # the pixels are 32-bit numbers
        ${tolerance}=    Evaluate    1e-6 * max(abs(value) for value in $row + $column if value == value)
        Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    8s    0.5s    Profile Of Active Image Should Be    X    ${row}    ${tolerance}
        Run Keyword And Continue On Failure    Wait Until Keyword Succeeds    8s    0.5s    Profile Of Active Image Should Be    Y    ${column}    ${tolerance}
    END

Moment Images In Session Should Be
    [Documentation]    Check the names of all images. The first one is the cube.
    [Arguments]    ${file}    @{expected}
    ${images}=    Evaluate    ['Active', '0: ' + $file] + [f'{i}: {$file}.moment.{name}' for i, name in enumerate($expected, start=1)]
    Show Widget    spectral-profiler-0
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    ${options}=    Get List Items    ${MOMENT_TAB}//*[@data-testid="moment-generator-image-dropdown"]
    Lists Should Be Equal    ${options}    ${images}
    Close Moment Generator

Moment Image Or Message Should Appear
    [Documentation]    CARTA should not ignore a request without telling the user.
    [Arguments]    ${moment}
    Wait Until Page Contains Element    //*[contains(concat(" ", @class, " "), " bp6-toast ")] | //*[@data-testid="moment-generator-image-dropdown"]/option[contains(., ".moment.${moment}")]
    ...    timeout=10    error=There is neither the image "${moment}" nor a message

Moment Generator Should Have Settings
    [Documentation]    The settings are the image, the region, the coordinate, the spectral range, the mask and its range, the moments and
    ...                whether the images are matched automatically.
    [Arguments]    ${expected}
    Show Widget    spectral-profiler-0
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    ${image}=    Get Selected List Label    ${MOMENT_TAB}//*[@data-testid="moment-generator-image-dropdown"]
    ${region}=    Get Selected List Label    ${MOMENT_TAB}//*[@data-testid="moment-generator-region-dropdown"]
    ${coordinate}=    Get Selected List Label    ${MOMENT_TAB}//*[@data-testid="spectral-profiler-coordinate-dropdown"]
    ${from}    ${to}=    Get Moment Range    spectral
    ${mask}=    Get Selected List Label    ${MOMENT_TAB}//*[@data-testid="moment-generator-mask-dropdown"]
    ${mask_from}    ${mask_to}=    Get Moment Range    mask
    ${moments}=    Get Selected Moments
    ${is_matched}=    Get Property    ${MOMENT_TAB}//label[contains(., "Auto spatial matching")]//input    checked
    ${settings}=    Evaluate    [$image, $region, $coordinate, round($from, 3), round($to, 3), $mask, round($mask_from, 6), round($mask_to, 6), $moments, $is_matched]
    Should Be Equal    ${settings}    ${expected}
    Close Moment Generator
