*** Settings ***
Documentation     Check the export functionality in CARTA
Resource          ../resource.robot

Library    DateTime
Library    ../utilities/FitsLibrary.py
Library    ../utilities/HistogramLibrary.py
Library    ../utilities/ConversionLibrary.py
Library    ../utilities/PixelLibrary.py


*** Variables ***
# the coordinates are 150, 40 at the pixel 60, 50, and a pixel is 0.5 arcsec wide
&{SKY_HEADER}    CTYPE1='RA---SIN'    CRVAL1=150.0    CRPIX1=61.0    CDELT1=-0.000138888888889    CUNIT1='deg'
...    CTYPE2='DEC--SIN'    CRVAL2=40.0    CRPIX2=51.0    CDELT2=0.000138888888889    CUNIT2='deg'    RADESYS='ICRS'    BUNIT='Jy/beam'
...    BMAJ=0.001111111111    BMIN=0.000555555556    BPA=0.0
&{SPECTRAL_AXIS}    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E9    CUNIT3='Hz'    SPECSYS='LSRK'
${GAUSSIAN}    np.exp(-((x - 60)**2 + (y - 50)**2) / 200)
${RENDER_CONFIG_PLOT}    css:[data-testid="render-config-0-content"] .histogram-plot
${CONTOUR_PLOT}    css:.contour-level-panel .histogram-plot
${STATISTICS}    css:[data-testid="stats-0-content"]
${SCATTER_PLOT}    css:[data-testid="catalog-scatter-plot"]
${CATALOG_HISTOGRAM}    css:[data-testid="catalog-histogram-plot"]
${SETTING}    //*[contains(@class, "image-view-settings")]//*[@role="tabpanel" and not(@aria-hidden="true")]//*[contains(@class, "bp6-form-group")][label[starts-with(normalize-space(), "LABEL")]]


*** Test Cases ***
Export as TSV or TXT
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image   M17_SWex.fits
    # create an ellipse region
    Click Element    data:testid:ellipse-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    # switch to image Cooridnate and set a new center position and size for the region
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="X Coordinate"]    DELETE
    Input Text    //input[@placeholder="X Coordinate"]    320
    Press Keys    //input[@placeholder="Y Coordinate"]    DELETE
    Input Text    //input[@placeholder="Y Coordinate"]    400
    Press Keys    //input[@placeholder="Semi-major"]    DELETE
    Input Text    //input[@placeholder="Semi-major"]    100
    Press Keys    //input[@placeholder="Semi-minor"]    DELETE
    Input Text    //input[@placeholder="Semi-minor"]    50
    Press Keys    //input[@placeholder="P.A."]    DELETE
    Input Text    //input[@placeholder="P.A."]    30
    # click the image Cooridnate radio button again to apply changes
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button

    # get today's year, month, and day
    ${year}=     Get Current Date    result_format=%Y
    ${month}=    Get Current Date    result_format=%m
    ${day}=      Get Current Date    result_format=%d
    # remove matched tsv/txt files in the download folder
    Remove Files    ${DOWNLOAD_FOLDER}/*-${year}-${month}-${day}-*.tsv
    Remove Files    ${DOWNLOAD_FOLDER}/*-${year}-${month}-${day}-*.txt

    # spectral profiler
    Click Element    id:SpectralProfilerButton
    Click Element    data:testid:spectral-profiler-0-plot
    Mouse Over    data:testid:spectral-profiler-0-plot
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[2]/div[1]/div/div[2]/span[2]/a
    Sleep    1
    Click Element    data:testid:spectral-profiler-0-header-close-button
    # verify the exported file exists in the download folder named as M17_SWex.fits-Z-profile-Region_1-Statistic_Mean-Coordinate_Current-2026-09-23-XX-XX-XX.tsv
    Set Selenium Speed    0
    ${wildcard_filename}=    Set Variable    M17_SWex.fits-Z-profile-Region_1-Statistic_Mean-Coordinate_Current-${year}-${month}-${day}-*-*-*.tsv
    ${pattern}=    Set Variable    ${DOWNLOAD_FOLDER}/${wildcard_filename}
    File Should Exist    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${wildcard_filename}
    ${filepath}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[0]
    ${content}=     Get File    ${filepath}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    \# M17_SWex.fits Z-profile-Region_1-Statistic_Mean-Coordinate_Current
    Should Be Equal    ${lines}[1]    \# xLabel: [LSRK] Frequency (GHz)
    Should Be Equal    ${lines}[2]    \# yLabel: Value (Jy/beam)
    Should Be Equal    ${lines}[3]    \# ellipse[[320.000000pix, 400.000000pix], [100.000000pix, 50.000000pix], 30.000000deg]\t
    Should Be Equal    ${lines}[4]    \# ellipse(wcs:ICRS)[[18:20:21.0000000240, -16:12:10.0000000440], [40.0000000000", 20.0000000000"], 30.000000deg]\t
    Should Be Equal    ${lines}[5]    \# x\ty
    Should Be Equal    ${lines}[6]    86.7513961884\t5.0612240229e-5
    Should Be Equal    ${lines}[-1]    86.74553448357261\t3.0659304364e-5
    Remove Files    ${filepath}
    Set Selenium Speed    ${DELAY}


    # profile smoothing
    Click Element    id:SpectralProfilerButton
    Click Element    data:testid:smoothing-button
    Click Element    data:testid:smoothing-settings-method-dropdown
    Click Element    //*[contains(text(), "Binning")]
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button
    Mouse Over    data:testid:spectral-profiler-0-plot
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[2]/div[1]/div/div[2]/span[2]/a
    Sleep    1
    ## disable smoothing to reset the profile
    Click Element    data:testid:smoothing-button
    Click Element    data:testid:smoothing-settings-method-dropdown
    Click Element    //*[contains(text(), "None")]
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button    
    Click Element    data:testid:spectral-profiler-0-header-close-button
    # verify the exported file exists in the download folder named as M17_SWex.fits-Z-profile-Region_1-Statistic_Mean-Coordinate_Current-smoothed-2026-09-23-15-46-33.tsv
    Set Selenium Speed    0
    ${wildcard_filename}=    Set Variable    M17_SWex.fits-Z-profile-Region_1-Statistic_Mean-Coordinate_Current*-${year}-${month}-${day}-*-*-*.tsv
    ${pattern}=    Set Variable    ${DOWNLOAD_FOLDER}/${wildcard_filename}
    File Should Exist    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${wildcard_filename}
    ${filepath_0}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[0]
    ${filepath_1}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[1]
    ${content}=     Get File    ${filepath_1}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    \# M17_SWex.fits Z-profile-Region_1-Statistic_Mean-Coordinate_Current-smoothed
    Should Be Equal    ${lines}[1]    \# xLabel: [LSRK] Frequency (GHz)
    Should Be Equal    ${lines}[2]    \# yLabel: Value (Jy/beam)
    Should Be Equal    ${lines}[3]    \# ellipse[[320.000000pix, 400.000000pix], [100.000000pix, 50.000000pix], 30.000000deg]\t
    Should Be Equal    ${lines}[4]    \# ellipse(wcs:ICRS)[[18:20:21.0000000240, -16:12:10.0000000440], [40.0000000000", 20.0000000000"], 30.000000deg]\t
    Should Be Equal    ${lines}[5]    \# smooth: Binning\t
    Should Be Equal    ${lines}[6]    \# bin width: 2\t
    Should Be Equal    ${lines}[7]    \# x\ty
    Should Be Equal    ${lines}[8]    86.75127406954942\t4.1163871207e-6
    Should Be Equal    ${lines}[-1]    86.74553448357261\t3.0659304364e-5
    Remove Files    ${filepath_0}
    Remove Files    ${filepath_1}
    Set Selenium Speed    ${DELAY}


    # profile fitting using raw profile without smoothing
    Click Element    id:SpectralProfilerButton
    Click Element    data:testid:profile-fitting-button
    Click Element    data:testid:profile-fitting-auto-detect-button
    Drag And Drop By Offset    data:testid:spectral-profiler-0-floating-settings-0-header-title    0    -100
    Click Element    data:testid:profile-fitting-fit-button
    Mouse Over    data:testid:profile-fitting-result
    Click Element    css:.bp6-button.fitting-result-hover-button
    Sleep    1
    # verify the exported file exists in the download folder named as M17_SWex.fits-Profile_Fitting_Result_Log-2026-10-12-15-13-33
    Set Selenium Speed    0
    ${wildcard_filename}=    Set Variable    M17_SWex.fits-Profile_Fitting_Result_Log-${year}-${month}-${day}-*-*-*.txt
    ${pattern}=    Set Variable    ${DOWNLOAD_FOLDER}/${wildcard_filename}
    File Should Exist    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${wildcard_filename}
    ${filepath}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[0]
    ${content}=     Get File    ${filepath}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    \# image: M17_SWex.fits
    # bug below
    Should Be Equal    ${lines}[1]    \# statistic: Mean
    Should Be Equal    ${lines}[2]    \# ellipse[[320.000000pix, 400.000000pix], [100.000000pix, 50.000000pix], 30.000000deg]
    Should Be Equal    ${lines}[3]    \# ellipse(wcs:ICRS)[[18:20:21.0000000240, -16:12:10.0000000440], [40.0000000000", 20.0000000000"], 30.000000deg]
    Should Be Equal    ${lines}[5]    ${SPACE * 1}Gaussian function fitting with 1 component(s)
    Should Be Equal    ${lines}[-1]    ${SPACE * 1}integral of function ~= 2.805274949399e-06 (Jy/beam * GHz) ± 4.319527945379e-07 (15.4%)
    Remove Files    ${filepath}
    Set Selenium Speed    ${DELAY}
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button
    # export spectral profile as tsv including fitting profile
    Mouse Over    data:testid:spectral-profiler-0-plot
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[2]/div[1]/div/div[2]/span[2]/a
    Sleep    1
    Click Element    data:testid:spectral-profiler-0-header-close-button
    # verify the exported file exists in the download folder named as M17_SWex.fits-Z-profile-Region_1-Statistic_Mean-Coordinate_Current-2026-09-23-21-16-51
    Set Selenium Speed    0
    ${wildcard_filename}=    Set Variable    M17_SWex.fits-Z-profile-Region_1-Statistic_Mean-Coordinate_Current-${year}-${month}-${day}-*-*-*.tsv
    ${pattern}=    Set Variable    ${DOWNLOAD_FOLDER}/${wildcard_filename}
    File Should Exist    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${wildcard_filename}
    ${filepath}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[0]
    ${content}=     Get File    ${filepath}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    \# M17_SWex.fits Z-profile-Region_1-Statistic_Mean-Coordinate_Current
    Should Be Equal    ${lines}[1]    \# xLabel: [LSRK] Frequency (GHz)
    Should Be Equal    ${lines}[2]    \# yLabel: Value (Jy/beam)
    Should Be Equal    ${lines}[3]    \# ellipse[[320.000000pix, 400.000000pix], [100.000000pix, 50.000000pix], 30.000000deg]\t
    Should Be Equal    ${lines}[4]    \# ellipse(wcs:ICRS)[[18:20:21.0000000240, -16:12:10.0000000440], [40.0000000000", 20.0000000000"], 30.000000deg]\t
    Should Be Equal    ${lines}[5]    \# x\ty\tfittingModel\tfittingResidual
    Should Be Equal    ${lines}[6]    86.7513961884\t5.0612240229e-5\t1.512110e-22\t5.061224e-5
    Should Be Equal    ${lines}[-1]    86.74553448357261\t3.0659304364e-5\t8.030038e-54\t3.065930e-5
    Remove Files    ${filepath}
    Set Selenium Speed    ${DELAY}   


    # statistics widget
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Contains Element    data:testid:statistics-table
    Mouse Over    data:testid:statistics-table
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div[2]/div/div/span/a
    Sleep    1
    Click Element    data:testid:stats-0-header-close-button
    # verify the exported file exists in the download folder named as M17_SWex.fits-statistics-2026-09-23-XX-XX-XX.tsv
    Set Selenium Speed    0
    ${wildcard_filename}=    Set Variable    M17_SWex.fits-statistics-${year}-${month}-${day}-*-*-*.tsv
    ${pattern}=    Set Variable    ${DOWNLOAD_FOLDER}/${wildcard_filename}
    File Should Exist    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${wildcard_filename}
    ${filepath}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[0]
    ${content}=     Get File    ${filepath}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    \# M17_SWex.fits statistics
    Should Be Equal    ${lines}[1]    \# channel: 13
    Should Be Equal    ${lines}[2]    \# ellipse[[320.000000pix, 400.000000pix], [100.000000pix, 50.000000pix], 30.000000deg]
    Should Be Equal    ${lines}[3]    \# ellipse(wcs:ICRS)[[18:20:21.0000000240, -16:12:10.0000000440], [40.0000000000", 20.0000000000"], 30.000000deg]
    Should Be Equal    ${lines}[4]    \# Statistic\tValue\tUnit
    Should Be Equal    ${lines}[5]    NumPixels${SPACE * 3}\t1.571700000000e+4\tpixel(s)
    Should Be Equal    ${lines}[-6]    SumSq${SPACE * 7}\t8.832408713057e+0\t(Jy/beam)^2
    Should Be Equal    ${lines}[-5]    Median${SPACE * 6}\t-6.230471655726e-3\tJy/beam
    Should Be Equal    ${lines}[-1]    MedAbsDevMed\t9.752965066582e-3\tJy/beam
    Remove Files    ${filepath}
    Set Selenium Speed    ${DELAY}


    # histogram widget
    Click Element    id:HistogramWidgetButton
    Wait Until Page Contains Element    data:testid:histogram-0-plot
    Mouse Over    data:testid:histogram-0-plot
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[2]/div/div[2]/span[2]/a
    Sleep    1
    Click Element    data:testid:histogram-0-header-close-button
    # verify the exported file exists in the download folder named as M17_SWex.fits-channel-13-histogram-2026-09-23-XX-XX-XX.tsv
    Set Selenium Speed    0
    ${wildcard_filename}=    Set Variable    M17_SWex.fits-channel-13-histogram-${year}-${month}-${day}-*-*-*.tsv
    ${pattern}=    Set Variable    ${DOWNLOAD_FOLDER}/${wildcard_filename}
    File Should Exist    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${wildcard_filename}
    ${filepath}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[0]
    ${content}=     Get File    ${filepath}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    \# M17_SWex.fits channel 13 histogram
    Should Be Equal    ${lines}[1]    \# xLabel: Value (Jy/beam)
    Should Be Equal    ${lines}[2]    \# yLabel: Count
    Should Be Equal    ${lines}[3]    \# ellipse[[320.000000pix, 400.000000pix], [100.000000pix, 50.000000pix], 30.000000deg]
    Should Be Equal    ${lines}[4]    \# ellipse(wcs:ICRS)[[18:20:21.0000000240, -16:12:10.0000000440], [40.0000000000", 20.0000000000"], 30.000000deg]
    # missing wcs region info due to a bug
    Should Be Equal    ${lines}[5]    \# x\ty
    Should Be Equal    ${lines}[6]    -0.053129252046346664\t3.0000000000e+0
    Should Be Equal    ${lines}[-1]    0.18891862127929926\t1.0000000000e+0
    Remove Files    ${filepath}
    Set Selenium Speed    ${DELAY}


    # spatial profiler
    Click Element    data:testid:point-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    Mouse Over    data:testid:spatial-profiler-0-plot
    Click Element    //*[@id="root"]/div/div[16]/div/div[7]/div/div/div/div[2]/div/div[2]/span[2]/a
    Sleep    1
    # verify the exported file exists in the download folder named as M17_SWex.fits-X-profile-2026-09-23-21-22-38.tsv
    Set Selenium Speed    0
    ${wildcard_filename}=    Set Variable    M17_SWex.fits-X-profile-${year}-${month}-${day}-*-*-*.tsv
    ${pattern}=    Set Variable    ${DOWNLOAD_FOLDER}/${wildcard_filename}
    File Should Exist    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${wildcard_filename}
    ${filepath}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[0]
    ${content}=     Get File    ${filepath}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    \# M17_SWex.fits X profile
    Should Be Equal    ${lines}[1]    \# xLabel: X coordinate
    Should Be Equal    ${lines}[2]    \# yLabel: Value (Jy/beam)
    Should Be Equal    ${lines}[3]    \# Point (pixel) [316.663121pix, 366.403073pix]
    Should Be Equal    ${lines}[4]    \# Point (wcs:ICRS) [18:20:21.0926658316, -16:12:23.4387694842]
    Should Be Equal    ${lines}[5]    \# x\ty
    Should Be Equal    ${lines}[6]    0\tNaN
    Should Be Equal    ${lines}[300]    294\t-1.3911651447e-2
    Remove Files    ${filepath}
    Set Selenium Speed    ${DELAY}    


    # image fitting
    Load Image    dice_one.fits
    Click Element    data:testid:fitting-dialog-button
    Click Element    data:testid:image-fitting-fit-button
    Wait Until Element Contains    data:testid:image-fitting-result-tab    Component
    Mouse Over    data:testid:image-fitting-result-tab
    Click Element    //*[@id="bp6-tab-panel_fittingResultTabs_0"]/pre/div[2]/span[2]/a
    Sleep    1
    # verify the exported file exists in the download folder named as dice_one.fits-2D_Fitting_Result-2026-10-12-15-15-43
    Set Selenium Speed    0
    ${wildcard_filename}=    Set Variable    dice_one.fits-2D_Fitting_Result-${year}-${month}-${day}-*-*-*.txt
    ${pattern}=    Set Variable    ${DOWNLOAD_FOLDER}/${wildcard_filename}
    File Should Exist    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${wildcard_filename}
    ${filepath}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[0]
    ${content}=     Get File    ${filepath}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    Component #1:
    Should Be Equal    ${lines}[1]    Center X${SPACE * 8}= 6:12:54.3672095855 ± 0.000183 (s)
    Should Be Equal    ${lines}[-1]    Background${SPACE * 6}= 0.000000 (Jy/beam) (fixed)
    Remove Files    ${filepath}
    Set Selenium Speed    ${DELAY}        
    # check full log txt export
    Click Element    data:testid:image-fitting-full-log-tab-title
    Mouse Over    css:.log-text
    Click Element    //*[@id="bp6-tab-panel_fittingResultTabs_1"]/pre/div[2]/span[2]/a
    Sleep    1
    # verify the exported file exists in the download folder named as dice_one.fits-2D_Fitting_Full_Log-2026-10-12-15-19-32
    Set Selenium Speed    0
    ${wildcard_filename}=    Set Variable    dice_one.fits-2D_Fitting_Full_Log-${year}-${month}-${day}-*-*-*.txt
    ${pattern}=    Set Variable    ${DOWNLOAD_FOLDER}/${wildcard_filename}
    File Should Exist    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${wildcard_filename}
    ${filepath}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[0]
    ${content}=     Get File    ${filepath}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    Image: dice_one.fits
    Should Be Equal    ${lines}[1]    Region: entire image
    Should Be Equal    ${lines}[3]    Generated initial values of 1 component(s)
    Should Be Equal    ${lines}[4]    Component #1:
    Should Be Equal    ${lines}[5]    Center X${SPACE * 8}= 50.018572 (px)
    Should Be Equal    ${lines}[-3]    Integrated flux = 3.807690751210e+1 ± 7.799928056717e-1 (Jy)
    Remove Files    ${filepath}
    Click Element    data:testid:fitting-dialog-header-close-button
    Set Selenium Speed    ${DELAY}            


    # stokes analysis widget
    Load Image    image_IQU.fits
    Click Element    data:testid:point-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    # switch to image Cooridnate and set a new center position and size for the region
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="X Coordinate"]    DELETE
    Input Text    //input[@placeholder="X Coordinate"]    5
    Press Keys    //input[@placeholder="Y Coordinate"]    DELETE
    Input Text    //input[@placeholder="Y Coordinate"]    5
    # click the image Cooridnate radio button again to apply changes
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button    
    Click Element    id:StokesAnalysisWidgetButton
    Drag And Drop By Offset    data:testid:stokes-0-header-title    0    -100
    # qu profile plot
    Mouse Over    css:.profile-plot-qu
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[2]/div[1]/div/div[2]/span[2]/a
    Sleep    2
    # verify the exported file exists in the download folder named as image_IQU.fits-q-2026-09-23-21-55-13.tsv and image_IQU.fits-u-2026-09-23-21-55-13.tsv
    Set Selenium Speed    0
    ${wildcard_filename}=    Set Variable    image_IQU.fits-*-${year}-${month}-${day}-*-*-*.tsv
    ${pattern}=    Set Variable    ${DOWNLOAD_FOLDER}/${wildcard_filename}
    File Should Exist    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${wildcard_filename}
    ${filepath_0}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[0]
    ${filepath_1}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[1]
    ${content}=     Get File    ${filepath_0}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    \# image_IQU.fits Q profile
    Should Be Equal    ${lines}[1]    \# xLabel: [LSRK] Frequency (GHz)
    Should Be Equal    ${lines}[2]    \# yLabel: Value (Jy/pixel)
    Should Be Equal    ${lines}[3]    \# Point (pixel) [5.000000pix, 5.000000pix]
    Should Be Equal    ${lines}[4]    \# Point (wcs:FK5) [0:00:00.0000000000, 30:00:00.0000000000]
    Should Be Equal    ${lines}[5]    \# x\ty
    Should Be Equal    ${lines}[6]    115.27120000000001\t7.5465911627e-1
    Should Be Equal    ${lines}[-1]    115.13316330262583\t6.4677184820e-1
    ${content}=     Get File    ${filepath_1}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    \# image_IQU.fits U profile
    Should Be Equal    ${lines}[1]    \# xLabel: [LSRK] Frequency (GHz)
    Should Be Equal    ${lines}[2]    \# yLabel: Value (Jy/pixel)
    Should Be Equal    ${lines}[3]    \# Point (pixel) [5.000000pix, 5.000000pix]
    Should Be Equal    ${lines}[4]    \# Point (wcs:FK5) [0:00:00.0000000000, 30:00:00.0000000000]
    Should Be Equal    ${lines}[5]    \# x\ty
    Should Be Equal    ${lines}[6]    115.27120000000001\t6.1499863863e-1
    Should Be Equal    ${lines}[-1]    115.13316330262583\t7.8242826462e-1
    Remove Files    ${filepath_0}
    Remove Files    ${filepath_1}
    Set Selenium Speed    ${DELAY}    
    # pi profile plot
    Mouse Over    css:.profile-plot-pi
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[2]/div[2]/div/div[2]/span[2]/a
    Sleep    1
    # verify the exported file exists in the download folder named as image_IQU.fits-PI-profile-2026-10-19-13-34-35.tsv
    Set Selenium Speed    0
    ${wildcard_filename}=    Set Variable    image_IQU.fits-PI-profile-${year}-${month}-${day}-*-*-*.tsv
    ${pattern}=    Set Variable    ${DOWNLOAD_FOLDER}/${wildcard_filename}
    File Should Exist    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${wildcard_filename}
    ${filepath}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[0]
    ${content}=     Get File    ${filepath}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    \# image_IQU.fits PI profile
    Should Be Equal    ${lines}[1]    \# xLabel: [LSRK] Frequency (GHz)
    Should Be Equal    ${lines}[2]    \# yLabel: PI (Jy/pixel)
    Should Be Equal    ${lines}[3]    \# Point (pixel) [5.000000pix, 5.000000pix]
    Should Be Equal    ${lines}[4]    \# Point (wcs:FK5) [0:00:00.0000000000, 30:00:00.0000000000]
    Should Be Equal    ${lines}[5]    \# x\ty
    Should Be Equal    ${lines}[6]    115.27120000000001\t9.7351615666e-1
    Should Be Equal    ${lines}[-1]    115.13316330262583\t1.0151393071e+0
    Remove Files    ${filepath}
    Set Selenium Speed    ${DELAY}
    # pa profile plot
    Mouse Over    css:.profile-plot-pa
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[2]/div[3]/div/div[2]/span[2]/a
    Sleep    1
    # verify the exported file exists in the download folder named as image_IQU.fits-PA-profile-2026-10-19-13-42-28.tsv
    Set Selenium Speed    0
    ${wildcard_filename}=    Set Variable    image_IQU.fits-PA-profile-${year}-${month}-${day}-*-*-*.tsv
    ${pattern}=    Set Variable    ${DOWNLOAD_FOLDER}/${wildcard_filename}
    File Should Exist    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${wildcard_filename}
    ${filepath}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[0]
    ${content}=     Get File    ${filepath}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    \# image_IQU.fits PA profile
    Should Be Equal    ${lines}[1]    \# xLabel: [LSRK] Frequency (GHz)
    Should Be Equal    ${lines}[2]    \# yLabel: PA (Degrees)
    Should Be Equal    ${lines}[3]    \# Point (pixel) [5.000000pix, 5.000000pix]
    Should Be Equal    ${lines}[4]    \# Point (wcs:FK5) [0:00:00.0000000000, 30:00:00.0000000000]
    Should Be Equal    ${lines}[5]    \# x\ty
    Should Be Equal    ${lines}[6]    115.27120000000001\t1.9588909774e+1
    Should Be Equal    ${lines}[-1]    115.13316330262583\t2.5211070171e+1
    Remove Files    ${filepath}
    Set Selenium Speed    ${DELAY}    
    # qu scatter plot
    Mouse Over    css:.profile-plot-qvsu
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[3]/div/div[2]/span[2]/a
    Sleep    1
    # verify the exported file exists in the download folder named as image_IQU.fits-QU-scatter-2026-10-19-13-44-23.tsv
    Set Selenium Speed    0
    ${wildcard_filename}=    Set Variable    image_IQU.fits-QU-scatter-${year}-${month}-${day}-*-*-*.tsv
    ${pattern}=    Set Variable    ${DOWNLOAD_FOLDER}/${wildcard_filename}
    File Should Exist    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${wildcard_filename}
    ${filepath}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[0]
    ${content}=     Get File    ${filepath}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    \# image_IQU.fits Q vs U scatter
    Should Be Equal    ${lines}[1]    \# xLabel: Stokes Q (Jy/pixel)
    Should Be Equal    ${lines}[2]    \# yLabel: Stokes U (Jy/pixel)
    Should Be Equal    ${lines}[3]    \# Point (pixel) [5.000000pix, 5.000000pix]
    Should Be Equal    ${lines}[4]    \# Point (wcs:FK5) [0:00:00.0000000000, 30:00:00.0000000000]
    Should Be Equal    ${lines}[5]    \# x\ty
    Should Be Equal    ${lines}[6]    7.5465911627e-1\t6.1499863863e-1
    Should Be Equal    ${lines}[-1]    6.4677184820e-1\t7.8242826462e-1
    Remove Files    ${filepath}
    Set Selenium Speed    ${DELAY}        
    # test when fractional mode is enabled, use qu scatter plot as an example, not testing other plots
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[1]/div/div[3]/div/label
    # qu scatter plot
    Mouse Over    css:.profile-plot-qvsu
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[3]/div/div[2]/span[2]/a
    Sleep    1
    # verify the exported file exists in the download folder named as image_IQU.fits-fractional-QU-scatter-2026-10-19-13-44-23.tsv
    Set Selenium Speed    0
    ${wildcard_filename}=    Set Variable    image_IQU.fits-fractional-QU-scatter-${year}-${month}-${day}-*-*-*.tsv
    ${pattern}=    Set Variable    ${DOWNLOAD_FOLDER}/${wildcard_filename}
    File Should Exist    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${wildcard_filename}
    ${filepath}=    Join Path    ${DOWNLOAD_FOLDER}    ${files}[0]
    ${content}=     Get File    ${filepath}
    @{lines}=       Split To Lines    ${content}
    Should Be Equal    ${lines}[0]    \# image_IQU.fits Q/I vs U/I scatter
    Should Be Equal    ${lines}[1]    \# xLabel: Q/I (%)
    Should Be Equal    ${lines}[2]    \# yLabel: U/I (%)
    Should Be Equal    ${lines}[3]    \# Point (pixel) [5.000000pix, 5.000000pix]
    Should Be Equal    ${lines}[4]    \# Point (wcs:FK5) [0:00:00.0000000000, 30:00:00.0000000000]
    Should Be Equal    ${lines}[5]    \# x\ty
    Should Be Equal    ${lines}[6]    7.5229828336e+0\t6.1307471166e+0
    Should Be Equal    ${lines}[-1]    6.4169526522e+0\t7.7628689959e+0
    Remove Files    ${filepath}
    Set Selenium Speed    ${DELAY}            

    [Teardown]    Kill carta_backend And Close Browser

Render Config Histogram Data
    [Documentation]    Every bin must agree with the pixels of the shown channel.
    [Setup]    Setup Export Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    (x * y + 40 * x) % 977 + 1000 * np.arange(3).reshape(-1, 1, 1) + 0.25    120    100    3    &{SKY_HEADER}    &{SPECTRAL_AXIS}
    Load Generated Image    cube.fits
    FOR    ${channel}    IN    0    1    2
        ${header}    ${data}=    Export Data    ${RENDER_CONFIG_PLOT}    cube.fits-channel-${channel}-histogram
        Should Be Equal    ${header}    ${{[f'# cube.fits channel ${channel} histogram', '# xLabel: Value (Jy/beam)', '# x\ty']}}
        Histogram Should Be    ${data}    ${TEST_FOLDER}/cube.fits    image[${channel}]
        IF    ${channel} < 2    Show Next Channel    ${{${channel} + 1}}
    END
    [Teardown]    Teardown Export Test

Catalog Scatter Plot Data
    [Documentation]    All rows of the catalog must be exported. After a linear fit, the header has the result of the fit.
    [Setup]    Setup Export Test
    Load Plot Catalog
    Open Catalog Plot    2D scatter    XVALUE    YVALUE
    # a new plot only has the rows that are loaded in the table
    Click Element    data:testid:catalog-plot-widget-plot-button
    ${header}    ${data}=    Wait Until Keyword Succeeds    15s    0.5s    Export Rows Of Scatter Plot    120
    ${title}=    Evaluate    ['# Catalog Scatter: XVALUE vs YVALUE', '# xLabel: XVALUE', '# yLabel: YVALUE']
    Should Be Equal    ${header}    ${{$title + ['# XVALUE\tYVALUE']}}
    Numbers Should Be Close    ${{[row[0] for row in $data]}}    ${X_VALUES}    1e-9
    Numbers Should Be Close    ${{[row[1] for row in $data]}}    ${Y_VALUES}    1e-9
    Click Element    data:testid:catalog-plot-widget-fit-button
    ${header}    ${data}=    Export Rows Of Scatter Plot    120
    Should Be Equal    ${header}[:3]    ${title}
    Should Be Equal    ${header}[-1]    \# XVALUE\tYVALUE
    ${numbers}=    Evaluate    [float(number) for number in re.findall(r'[-+]?\\d\\.\\d+e[-+]\\d+', ' '.join($header[3:-1]))]    modules=re
    ${expected}=    Get Linear Fit
    Numbers Should Be Close    ${numbers}    ${expected}    1e-4
    [Teardown]    Teardown Export Test

Catalog Histogram Data
    [Documentation]    The default number of bins is the square root of the number of rows. The last bin is a little wider than the data.
    [Setup]    Setup Export Test
    Load Plot Catalog
    Open Catalog Plot    Histogram    YVALUE
    # a new plot only has the rows that are loaded in the table
    Click Element    data:testid:catalog-plot-widget-plot-button
    Wait Until Keyword Succeeds    15s    0.5s    Catalog Histogram Should Have Bins    11
    Clear Input Field    data:testid:catalog-plot-widget-bin-input
    Press Keys    None    25    RETURN
    Catalog Histogram Should Have Bins    25
    [Teardown]    Teardown Export Test

Region Description Of All Region Types
    [Documentation]    The header of the exported data has the region in pixels and in world coordinates.
    [Setup]    Setup Export Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    x + y    120    100    &{SKY_HEADER}
    Load Generated Image    image.fits
    Load Regions
    ...    symbol [[70pix, 30pix], .]
    ...    rotbox [[45pix, 60pix], [20pix, 10pix], 30deg]
    ...    ellipse [[80pix, 65pix], [15pix, 8pix], 20deg]
    ...    polygon [[20pix, 20pix], [40pix, 22pix], [30pix, 45pix]]
    ...    line [[50pix, 40pix], [90pix, 80pix]]
    ...    polyline [[10pix, 10pix], [60pix, 15pix], [100pix, 90pix]]
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Contains Element    ${STATISTICS}
    ${header}=    Export Statistics Of Region    3    image.fits
    Pixel Description Should Be    ${header}    rotbox[[45.000000pix, 60.000000pix], [20.000000pix, 10.000000pix], 30.000000deg]
    World Description Should Be    ${header}    rotbox(wcs:ICRS)[[X, Y], [10.000000", 5.000000"], 30.000000deg]    45,60
    ${header}=    Export Statistics Of Region    4    image.fits
    Pixel Description Should Be    ${header}    ellipse[[80.000000pix, 65.000000pix], [15.000000pix, 8.000000pix], 20.000000deg]
    World Description Should Be    ${header}    ellipse(wcs:ICRS)[[X, Y], [7.500000", 4.000000"], 20.000000deg]    80,65
    ${header}=    Export Statistics Of Region    5    image.fits
    Pixel Description Should Be    ${header}    poly[[20.000000pix, 20.000000pix], [40.000000pix, 22.000000pix], [30.000000pix, 45.000000pix]]
    World Description Should Be    ${header}    poly(wcs:ICRS)[[X, Y], [X, Y], [X, Y]]    20,20    40,22    30,45
    Click Element    data:testid:stats-0-header-close-button
    ${header}=    Export Profile Of Region    2
    Pixel Description Should Be    ${header}    Point (pixel) [70.000000pix, 30.000000pix]
    World Description Should Be    ${header}    Point (wcs:ICRS) [X, Y]    70,30
    ${header}=    Export Profile Of Region    6
    Pixel Description Should Be    ${header}    Line (pixel) [[50.000000pix, 40.000000pix], [90.000000pix, 80.000000pix]]
    World Description Should Be    ${header}    Line (wcs:ICRS) [[X, Y], [X, Y]]    50,40    90,80
    ${header}=    Export Profile Of Region    7
    Pixel Description Should Be    ${header}    Polyline (pixel) [[10.000000pix, 10.000000pix], [60.000000pix, 15.000000pix], [100.000000pix, 90.000000pix]]
    World Description Should Be    ${header}    Polyline (wcs:ICRS)[[X, Y], [X, Y], [X, Y]]    10,10    60,15    100,90
    [Teardown]    Teardown Export Test

Region Description In Other Coordinates
    [Documentation]    The world coordinates in the header follow the settings of the image viewer. The region of a matched image is in pixels of
    ...                that image. Without world coordinates in the image, there are only pixels.
    [Setup]    Setup Export Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    x + y    120    100    &{SKY_HEADER}
    &{fine_scale}=    Create Dictionary    CRPIX1=121.0    CRPIX2=101.0    CDELT1=-0.0000694444444445    CDELT2=0.0000694444444445
    Create FITS File    ${TEST_FOLDER}/fine.fits    -32    x + y    240    200    &{{{**$SKY_HEADER, **$fine_scale}}}
    Create FITS File    ${TEST_FOLDER}/plain.fits    -32    x + y    120    100    BUNIT='Jy/beam'
    Load Generated Image    image.fits
    Load Regions    rotbox [[45pix, 60pix], [20pix, 10pix], 30deg]
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Contains Element    ${STATISTICS}
    ${pixels}=    Set Variable    rotbox[[45.000000pix, 60.000000pix], [20.000000pix, 10.000000pix], 30.000000deg]
    ${sizes}=    Set Variable    [10.000000", 5.000000"], 30.000000deg]
    FOR    ${system}    IN    FK5    FK4    Galactic    Ecliptic    ICRS
        Select Viewer Setting    Global    Coordinate system    ${system}
        ${header}=    Export Statistics Of Region    2    image.fits
        Pixel Description Should Be    ${header}    ${pixels}
        World Description Should Be    ${header}    rotbox(wcs:${system.upper()})[[X, Y], ${sizes}    45,60    system=${system}
    END
    Open Viewer Settings Tab    Numbers
    Click Element    ${{$SETTING.replace('LABEL', 'Custom format')}}//label[contains(@class, "bp6-switch")]
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Select Viewer Setting    Numbers    Format (X)    Degrees
    Select Viewer Setting    Numbers    Format (Y)    Degrees
    ${header}=    Export Statistics Of Region    2    image.fits
    Should Contain X Times    ${header}[2]    deg,    1
    World Description Should Be    ${header}    rotbox(wcs:ICRS)[[X, Y], ${sizes}    45,60
    # a pixel of the matched image is half as large
    Load Generated Image    fine.fits    Append Image    Append
    Click Matching Button    1    XY
    ${header}=    Export Statistics Of Region    2    fine.fits
    Pixel Description Should Be    ${header}    rotbox[[90.000000pix, 120.000000pix], [40.000000pix, 20.000000pix], 30.000000deg]
    World Description Should Be    ${header}    rotbox(wcs:ICRS)[[X, Y], ${sizes}    45,60
    Load Generated Image    plain.fits
    Load Regions    rotbox [[45pix, 60pix], [20pix, 10pix], 0deg]
    ${header}=    Export Statistics Of Region    2    plain.fits
    Should Be Equal    ${header}    ${{['# plain.fits statistics', '# ' + $pixels.replace('30.', '0.'), '# Statistic\tValue\tUnit']}}
    [Teardown]    Teardown Export Test

Names Of Exported Files
    [Documentation]    A space is replaced by two underscores. The name is cut after 200 characters, and the time follows. The title in the file has
    ...                the original name.
    [Setup]    Setup Export Test
    ${long}=    Evaluate    'n' * 230 + '.fits'
    FOR    ${name}    ${filter}    IN
    ...    my image.fits    my image.fits
    ...    a#b.fits    a#b.fits
    ...    a%20b.fits    a%20b.fits
    ...    a&b+c.fits    a&b+c.fits
    ...    é中.fits    é中.fits
    ...    ${long}    nnn.fits
        Create FITS File    ${TEST_FOLDER}/${name}    -32    x + y    60    50    &{SKY_HEADER}
        Open File Browser    Open Image
        IF    not ${IS_FOLDER_OPEN}    Go To Folder In File Browser    ${TEST_FOLDER}
        Set Test Variable    ${IS_FOLDER_OPEN}    ${True}
        Select Files    ${filter}    ${name}
        Click File Browser Button    Load
        Wait Until Element Contains    ${VIEWER_TAB_TITLE}    ${name}
        ${file_name}=    Evaluate    $name.replace(' ', '__')
        ${header}    ${data}=    Export Data    ${RENDER_CONFIG_PLOT}    ${{($file_name + '-channel-0-histogram')[:200]}}
        Should Be Equal    ${header}[0]    \# ${name} channel 0 histogram
        Export Image View    Normal (100%)    ${{($file_name + '-image')[:200]}}
    END
    [Teardown]    Teardown Export Test

Contour Dialog Histogram Data
    [Documentation]    This test fails because of an issue of CARTA: the file is called "unknown-unknown", and its title is "unknown unknown".
    [Setup]    Setup Export Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    (x * y + 40 * x) % 977 + 0.25    120    100    &{SKY_HEADER}
    Load Generated Image    image.fits
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Wait Until Page Contains Element    ${CONTOUR_PLOT}
    ${header}    ${data}=    Export Data    ${CONTOUR_PLOT}    *
    Histogram Should Be    ${data}    ${TEST_FOLDER}/image.fits    image
    Should Contain    ${header}    \# xLabel: Value (Jy/beam)
    Should Be Equal    ${header}[0]    \# image.fits channel 0 histogram
    ${files}=    List Files In Directory    ${DOWNLOAD_FOLDER}
    Should Start With    ${files}[0]    image.fits-channel-0-histogram-
    [Teardown]    Teardown Export Test

Image View Export With Several Panels
    [Documentation]    Two images with contours, regions and annotations must look the same as on the screen.
    [Setup]    Setup Export Test
    Load Two Gaussians
    ${plain}=    Capture Viewer
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Input Text    css:[data-testid="contour-config-level-input-form"] input    1.2
    Click Element    data:testid:contour-dailog-styling-tab-title
    Input Text    data:testid:contour-thickness-input    3
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    ${contour}=    Capture Viewer
    Screenshots Should Be Different    ${contour}    ${plain}
    Load Regions    rotbox [[60pix, 50pix], [40pix, 20pix], 30deg]    ellipse [[40pix, 30pix], [15pix, 8pix], 20deg]
    ${regions}=    Capture Viewer
    Screenshots Should Be Different    ${regions}    ${contour}
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-ruler
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, 70, -110).click_and_hold().move_by_offset(100, 20).move_by_offset(100, 20).release()
    Press Keys    None    ESCAPE
    ${screen}=    Capture Viewer
    Screenshots Should Be Different    ${screen}    ${regions}
    FOR    ${scale}    ${resolution}    IN    1    Normal (100%)    4    Highest (400%)
        ${file}=    Export Image View    ${resolution}    a.fits-b.fits-image
        # the second panel is two pixels to the right on the screen, because the panels have a border
        Image View Should Be The Same    ${file}    ${screen}    ${scale}    shift=2
    END
    Remove Files    ${plain}    ${contour}    ${regions}    ${screen}
    [Teardown]    Teardown Export Test

Image View Export With Colorbar Positions And Dark Theme
    [Setup]    Setup Export Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    ${GAUSSIAN}    120    100    &{SKY_HEADER}
    Load Generated Image    image.fits
    ${previous}=    Capture Viewer
    FOR    ${position}    IN    Top    Bottom    Right
        Select Viewer Setting    Colorbar    Position    ${position}
        ${screen}=    Capture Viewer
        Screenshots Should Be Different    ${screen}    ${previous}
        ${file}=    Export Image View    Normal (100%)    image.fits-image
        Image View Should Be The Same    ${file}    ${screen}
        # the colorbar at the top is above the cursor information
        IF    '${position}' == 'Top'    Images Should Show The Same    ${file}    ${screen}    region=0,0,755,38
        Remove Files    ${previous}
        ${previous}=    Set Variable    ${screen}
    END
    Pixel Should Have RGBA    ${file}    2    2    255,255,255,255
    Select Theme    Dark
    ${screen}=    Capture Viewer
    Screenshots Should Be Different    ${screen}    ${previous}
    ${file}=    Export Image View    Normal (100%)    image.fits-image
    # the background of the file is black, and it is dark grey on the screen
    Pixel Should Have RGBA    ${file}    2    2    0,0,0,255
    Image View Should Be The Same    ${file}    ${screen}    tolerance=60
    Remove Files    ${previous}    ${screen}
    [Teardown]    Teardown Export Test

Channel Map Export
    [Documentation]    The exported channel map must be the same as on the screen, but without the red frame around the active channel.
    [Setup]    Setup Export Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    ${GAUSSIAN} * (np.arange(3).reshape(-1, 1, 1) + 1)    120    100    3    &{SKY_HEADER}    &{SPECTRAL_AXIS}
    Load Generated Image    cube.fits
    ${single}=    Capture Viewer
    Click Element    data:testid:image-view-header-channel-map-button
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
    Sleep    1    reason=wait until all channels are drawn
    ${screen}=    Capture Viewer
    Screenshots Should Be Different    ${screen}    ${single}
    FOR    ${scale}    ${resolution}    IN    1    Normal (100%)    2    High (200%)
        ${file}=    Export Image View    ${resolution}    cube.fits-image
        Size Of Image View Should Be    ${file}    ${scale}
        # the inner part of the active channel, the channels on its right, and the ones below it
        FOR    ${region}    IN    48,10,370,206    384,0,755,468    0,222,755,468
            Images Should Show The Same    ${file}    ${screen}    region=${region}    tolerance=${{40 if ${scale} == 1 else 130}}    maximum=${{0 if ${scale} == 1 else 40}}
        END
    END
    Remove Files    ${single}    ${screen}
    [Teardown]    Teardown Export Test

Ways To Export Image View
    [Documentation]    The image can be exported with the shortcut, the toolbar or the menu. The name has all images that are shown.
    [Setup]    Setup Export Test
    Load Two Gaussians
    ${screen}=    Capture Viewer
    Empty Directory    ${DOWNLOAD_FOLDER}
    Perform Mouse Actions    ${VIEWER_DIV}    .key_down(selenium.webdriver.Keys.ALT).send_keys('e').key_up(selenium.webdriver.Keys.ALT)
    ${file}=    Wait For Export    a.fits-b.fits-image    png
    # the second panel is two pixels to the right on the screen, because the panels have a border
    Image View Should Be The Same    ${file}    ${screen}    shift=2
    FOR    ${scale}    ${resolution}    IN    1    Normal (100%)    2    High (200%)    4    Highest (400%)
        Empty Directory    ${DOWNLOAD_FOLDER}
        Click Element    //*[normalize-space(text())='File']
        Mouse Over    //*[normalize-space(text())='Export Image']
        Click Element    //*[normalize-space(text())='${resolution}']
        ${file}=    Wait For Export    a.fits-b.fits-image    png
        Image View Should Be The Same    ${file}    ${screen}    ${scale}    shift=2
    END
    Remove Files    ${screen}
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    ${screen}=    Capture Viewer
    ${file}=    Export Image View    Normal (100%)    b.fits-image
    Image View Should Be The Same    ${file}    ${screen}
    Remove Files    ${screen}
    [Teardown]    Teardown Export Test

Plot Images Of Widgets
    [Documentation]    The exported plots must look the same as on the screen. The lines of the clip values and of the cursor are only on the screen.
    [Setup]    Setup Export Test
    Load Initial Image    image_IQU.fits
    Create Point Region    5    5
    Click Element    id:StokesAnalysisWidgetButton
    Wait Until Page Contains Element    css:.profile-plot-qvsu canvas
    Sleep    1    reason=wait for the profiles
    Plot Image Should Be The Same    css:.profile-plot-pa    image_IQU.fits-PA-profile
    Plot Image Should Be The Same    css:.profile-plot-qvsu    image_IQU.fits-QU-scatter    region=0,60,345,250
    Click Element    data:testid:stokes-0-header-close-button
    Load Plot Catalog
    Plot Image Should Be The Same    ${RENDER_CONFIG_PLOT}    image.fits-channel-0-histogram    region=40,0,480,170    tolerance=90    maximum=5
    Click Element    id:HistogramWidgetButton
    Wait Until Page Contains Element    data:testid:histogram-0-plot
    Plot Image Should Be The Same    css:[data-testid="histogram-0-plot"]    image.fits-channel-0-histogram
    Click Element    data:testid:histogram-0-header-close-button
    Open Catalog Plot    2D scatter    XVALUE    YVALUE
    Plot Image Should Be The Same    ${SCATTER_PLOT}    catalog-scatter-XVALUE-YVALUE
    Click Element    data:testid:catalog-plot-0-header-close-button
    Open Catalog Plot    Histogram    YVALUE
    Plot Image Should Be The Same    ${CATALOG_HISTOGRAM}    catalog-histogram-YVALUE
    [Teardown]    Teardown Export Test

Plot Images With Dark Theme And Transparent Background
    [Setup]    Setup Export Test
    Load Plot Catalog
    Open Catalog Plot    2D scatter    XVALUE    YVALUE
    # the background is light grey, dark grey or transparent
    ${names}=    Create Dictionary    ${RENDER_CONFIG_PLOT}=image.fits-channel-0-histogram    ${SCATTER_PLOT}=catalog-scatter-XVALUE-YVALUE
    Backgrounds Of Plots Should Be    ${names}    246,247,249,255
    Select Theme    Dark
    Backgrounds Of Plots Should Be    ${names}    28,33,39,255
    Plot Image Should Be The Same    ${SCATTER_PLOT}    catalog-scatter-XVALUE-YVALUE
    Enable Transparent Background
    Backgrounds Of Plots Should Be    ${names}    0,0,0,0
    [Teardown]    Teardown Export Test

Zoom To 1x After Image View Export
    [Documentation]    This test fails because of an issue of CARTA: after an export with 200% or 400%, the zoom level is still two or four times higher
    ...                than on the screen, so the image is too small with "Zoom to 1x".
    [Setup]    Setup Export Test
    Load Gaussian With Region
    Click Toolbar Button    zoom-to-1x-fit-button
    ${expected}=    Capture Viewer
    FOR    ${resolution}    IN    Normal (100%)    High (200%)    Highest (400%)
        Click Toolbar Button    zoom-to-fit-button
        ${fit}=    Capture Viewer
        Screenshots Should Be Different    ${fit}    ${expected}
        Export Image View    ${resolution}    image.fits-image
        Click Toolbar Button    zoom-to-1x-fit-button
        ${screen}=    Capture Viewer
        Image View Should Be The Same    ${screen}    ${expected}    message=The image is wrong after an export with ${resolution}
        Remove Files    ${fit}    ${screen}
    END
    Remove Files    ${expected}
    [Teardown]    Teardown Export Test

Colorbar Position After Image View Export
    [Documentation]    This test fails because of an issue of CARTA: after an export with 200% or 400%, the regions are at a wrong position if the
    ...                size of the image changes, for example with another position of the colorbar.
    [Setup]    Setup Export Test
    Load Gaussian With Region
    Select Viewer Setting    Colorbar    Position    Top
    ${expected}=    Capture Viewer
    FOR    ${resolution}    IN    Normal (100%)    High (200%)    Highest (400%)
        Select Viewer Setting    Colorbar    Position    Right
        Click Toolbar Button    zoom-to-fit-button
        Export Image View    ${resolution}    image.fits-image
        Select Viewer Setting    Colorbar    Position    Top
        ${screen}=    Capture Viewer
        Image View Should Be The Same    ${screen}    ${expected}    message=The image is wrong after an export with ${resolution}
        Remove Files    ${screen}
    END
    Remove Files    ${expected}
    [Teardown]    Teardown Export Test

Spectral Lines In Plot Image
    [Documentation]    This test fails because of an issue of CARTA: the spectral lines are dashed in the file if the mean is shown. The browser gets
    ...                the lines from the test instead of Splatalogue, so the test does not need the internet.
    [Setup]    Setup Export Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    np.sin(np.arange(40) / 5).reshape(-1, 1, 1) + 0 * x    120    100    40    &{SKY_HEADER}    &{{{**$SPECTRAL_AXIS, 'CDELT3': '1E7'}}}
    Load Generated Image    cube.fits
    Create Point Region    60    50
    Click Element    id:SpectralProfilerButton
    Wait Until Page Contains Element    ${SPECTRAL_PROFILER_PLOT}
    ${plot}=    Set Variable    css:[data-testid="spectral-profiler-0-content"] .line-plot-component
    ${without_lines}=    Capture Element    ${plot}
    Click Element    id:SpectralLineQueryWidgetButton
    Answer Queries Of Spectral Lines    ${{[('CO', '1-0', 100200), ('CS', '2-1', 100300)]}}
    Input Text    ${SPECTRAL_LINE_QUERY_FROM_INPUT}    100000    True
    Input Text    ${SPECTRAL_LINE_QUERY_TO_INPUT}    100400    True
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Wait Until Element Contains    ${SPECTRAL_LINE_QUERY_INFO}    Showing 2 line(s).
    # there are two tables, and only the second one can be used
    Click Element    (//input[@data-testid="filterable-table-header-checkbox"]/parent::label//span)[2]
    Click Element    ${SPECTRAL_LINE_QUERY_PLOT_BUTTON}
    Click Element    data:testid:spectral-line-query-0-header-close-button
    ${with_lines}=    Capture Element    ${plot}
    Screenshots Should Be Different    ${with_lines}    ${without_lines}
    Remove Files    ${with_lines}    ${without_lines}
    Plot Image Should Be The Same    ${plot}    *    message=The image is wrong without the mean
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Click Element    //*[@role="tab" and normalize-space()="Styling"]
    Click Element    //*[contains(@class, "bp6-form-group")][label[starts-with(normalize-space(), "Show mean/RMS")]]//span[contains(@class, "control-indicator")]
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Plot Image Should Be The Same    ${plot}    *    message=The image is wrong with the mean
    [Teardown]    Teardown Export Test


*** Keywords ***
Setup Export Test
    [Documentation]    The generated images and the exported files are in private folders.
    Use Private Download Folder
    Setup Generated Image Test

Teardown Export Test
    Teardown Load Image Test
    Remove Private Download Folder

Export From
    [Documentation]    Click a button in the toolbar of a widget, which is visible when the mouse is over the widget. Return the path of the file. Its
    ...                name must be "name" and the time.
    [Arguments]    ${widget}    ${icon}    ${name}    ${extension}
    Empty Directory    ${DOWNLOAD_FOLDER}
    Mouse Over    ${widget}
    Click Element    ${widget} [data-icon="${icon}"]
    Mouse Over    data:testid:image-view-header-title
    ${file}=    Wait For Export    ${name}    ${extension}
    RETURN    ${file}

Wait For Export
    [Arguments]    ${name}    ${extension}
    ${files}=    Wait Until Keyword Succeeds    20s    0.3s    Number Of Downloads Should Be    1    *.${extension}
    IF    $name != '*'
        ${time}=    Evaluate    unicodedata.normalize('NFC', $files[0]).removeprefix($name)    modules=unicodedata
        Should Match Regexp    ${time}    ^-20\\d\\d(-\\d\\d){5}\\.${extension}$    msg=The name of the file should be ${name}, but is ${files}[0]
    END
    RETURN    ${DOWNLOAD_FOLDER}/${files}[0]

Export Data
    [Documentation]    Export the data of a plot. Return the lines of the header, and the rows as numbers.
    [Arguments]    ${widget}    ${name}
    ${file}=    Export From    ${widget}    th    ${name}    tsv
    ${content}=    Get File    ${file}
    ${header}=    Evaluate    [line.rstrip() for line in $content.splitlines() if line.startswith('#')]
    ${data}=    Evaluate    [tuple(float(value) for value in line.split('\\t')) for line in $content.splitlines() if not line.startswith('#')]
    RETURN    ${header}    ${data}

Export Image View
    [Arguments]    ${resolution}    ${name}
    Empty Directory    ${DOWNLOAD_FOLDER}
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:export-image-view-button
    Click Element    //*[normalize-space(text())='${resolution}']
    ${file}=    Wait For Export    ${name}    png
    RETURN    ${file}

Show Next Channel
    [Arguments]    ${channel}
    Show Widget    animator-0
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Contains    ${ANIMATOR_SLIDER_INFO}    10${channel}.0000 GHz
    Sleep    0.5    reason=wait for the histogram of the channel

Load Plot Catalog
    [Documentation]    Create and load a catalog with 120 rows. The columns XVALUE and YVALUE are in the variables X_VALUES and Y_VALUES.
    ${x}=    Evaluate    [round(i * 0.25 + math.sin(3 * i), 6) for i in range(120)]    modules=math
    ${y}=    Evaluate    [round(5 - 0.3 * value + math.cos(7 * i), 6) for i, value in enumerate($x)]    modules=math
    Set Test Variable    ${X_VALUES}    ${x}
    Set Test Variable    ${Y_VALUES}    ${y}
    ${fields}=    Evaluate    ''.join(f'<FIELD name="{name}" datatype="double" unit="mag"/>' for name in ('XVALUE', 'YVALUE'))
    ${rows}=    Evaluate    ''.join(f'<TR><TD>{x}</TD><TD>{y}</TD></TR>' for x, y in zip($x, $y))
    Create File    ${TEST_FOLDER}/catalog.vot    <?xml version="1.0"?><VOTABLE version="1.3" xmlns="http://www.ivoa.net/xml/VOTable/v1.3"><RESOURCE><TABLE name="t">${fields}<DATA><TABLEDATA>${rows}</TABLEDATA></DATA></TABLE></RESOURCE></VOTABLE>
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    x + y    120    100    &{SKY_HEADER}
    Load Generated Image    image.fits
    Open File Browser    Import Catalog
    Select Files    catalog.vot    catalog.vot
    Click File Browser Button    Load catalog
    Wait Until Page Contains Element    ${CATALOG_WIDGET_RENDERING_TYPE_DROPDOWN}
    # the widget covers the render configuration
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}

Open Catalog Plot
    [Arguments]    ${type}    ${x}    ${y}=${None}
    Click Element    ${CATALOG_WIDGET_RENDERING_TYPE_DROPDOWN}
    Click Element    //a[normalize-space()="${type}"]
    Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_X_DROPDOWN}
    Click Element    //a[normalize-space()="${x}"]
    IF    $y
        Click Element    ${CATALOG_WIDGET_RENDERING_COLUMN_Y_DROPDOWN}
        Click Element    //a[normalize-space()="${y}"]
    END
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}
    Wait Until Page Contains Element    data:testid:catalog-plot-0-content

Export Rows Of Scatter Plot
    [Arguments]    ${number}
    ${header}    ${data}=    Export Data    ${SCATTER_PLOT}    catalog-scatter-XVALUE-YVALUE
    Length Should Be    ${data}    ${number}
    RETURN    ${header}    ${data}

Get Linear Fit
    [Documentation]    Return the numbers in the order of the header: offset, slope, three covariances, their square roots, sum of squared residuals.
    ${coefficients}    ${residuals}=    Evaluate    numpy.polyfit($X_VALUES, $Y_VALUES, 1, full=True)[:2]    modules=numpy
    ${slope}    ${offset}=    Set Variable    ${coefficients}
    ${mean}=    Evaluate    sum($X_VALUES) / 120
    ${sum}=    Evaluate    sum(value * value for value in $X_VALUES)
    # the variance of the slope
    ${cov11}=    Evaluate    $residuals[0] / 118 / ($sum - 120 * $mean**2)
    ${cov00}=    Evaluate    $cov11 * $sum / 120
    RETURN    ${{[$offset, $slope, $cov00, -$mean * $cov11, $cov11, $cov00**0.5, $cov11**0.5, $residuals[0]]}}

Catalog Histogram Should Have Bins
    [Arguments]    ${bins}
    ${header}    ${data}=    Export Data    ${CATALOG_HISTOGRAM}    catalog-histogram-YVALUE
    Should Be Equal    ${header}    ${{['# Catalog Histogram: YVALUE', '# bin_center\tcount']}}
    ${width}=    Evaluate    (max($Y_VALUES) - min($Y_VALUES)) * 1.001 / ${bins}
    ${indices}=    Evaluate    [int((value - min($Y_VALUES)) // $width) for value in $Y_VALUES]
    Numbers Should Be Close    ${{[row[0] for row in $data]}}    ${{[min($Y_VALUES) + $width * (i + 0.5) for i in range(${bins})]}}    1e-6
    Should Be Equal    ${{[int(row[1]) for row in $data]}}    ${{[$indices.count(i) for i in range(${bins})]}}

Load Regions
    [Documentation]    Import regions in the format of CASA. The first pixel of the image is 0.
    [Arguments]    @{regions}
    Create File    ${TEST_FOLDER}/regions.crtf    ${{chr(10).join(['#CRTFv0 CASA Region Text Format version 0'] + $regions) + chr(10)}}
    Open File Browser    Import Regions
    Select Files    regions.crtf    regions.crtf
    Click File Browser Button    Load region
    Show Widget    region-list-0
    Wait Until Page Contains Element    data:testid:region-list-table-row-${{len($regions) + 1}}

Export Statistics Of Region
    [Documentation]    Return the header of the exported statistics.
    [Arguments]    ${row}    ${image}
    Show Widget    region-list-0
    Click Element    data:testid:region-list-table-row-${row}
    Sleep    0.5    reason=wait for the statistics
    ${file}=    Export From    ${STATISTICS}    th    ${image}-statistics    tsv
    ${content}=    Get File    ${file}
    RETURN    ${{[line.rstrip() for line in $content.splitlines() if line.startswith('#')]}}

Export Profile Of Region
    [Documentation]    Return the header of the exported spatial profile.
    [Arguments]    ${row}
    Show Widget    region-list-0
    Click Element    data:testid:region-list-table-row-${row}
    Sleep    0.5    reason=wait for the profile
    ${profiles}=    Export Spatial Profiles
    ${lines}=    Evaluate    list($profiles.values())[0]
    RETURN    ${{[line.rstrip() for line in $lines if line.startswith('#')]}}

Pixel Description Should Be
    [Arguments]    ${header}    ${expected}
    Should Contain    ${header}    \# ${expected}

World Description Should Be
    [Documentation]    The pairs of coordinates in the line are "[X, Y]" in the expected text. They must be the sky coordinates of the positions, which are
    ...                in pixels of image.fits.
    [Arguments]    ${header}    ${expected}    @{positions}    ${system}=ICRS
    ${lines}=    Evaluate    [line[2:] for line in $header if '(wcs:' in line]
    Length Should Be    ${lines}    1
    ${pattern}=    Evaluate    r'\\[(-?\\d[\\d:.]*?)(?:deg)?, (-?\\d[\\d:.]*?)(?:deg)?\\]'
    ${text}=    Evaluate    re.sub(r'(\\d+\\.\\d+)"', lambda size: f'{float(size[1]):.6f}"', re.sub($pattern, '[X, Y]', $lines[0]))    modules=re
    Should Be Equal    ${text}    ${expected}
    ${pairs}=    Evaluate    re.findall($pattern, $lines[0])    modules=re
    FOR    ${pair}    ${position}    IN ZIP    ${pairs}    ${positions}    mode=STRICT
        ${longitude}    ${latitude}=    Get Coordinates At Position    ${TEST_FOLDER}/image.fits    ${{float($position.split(',')[0])}}    ${{float($position.split(',')[1])}}
        # the axes of ICRS and FK5 differ by about 0.02 arcsec, which is neglected in the conversion
        ${tolerance}=    Set Variable If    '${system}' == 'ICRS'    0.001    0.05
        ${coordinates}=    Convert Sky Coordinates    ${longitude}    ${latitude}    ICRS    ${system}
        Sky Coordinates Should Be Close    ${pair}[0]    ${pair}[1]    ${coordinates}    ${tolerance}
    END

Open Viewer Settings Tab
    [Arguments]    ${tab}
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Click Element    //*[@role="tab" and normalize-space()="${tab}"]
    Sleep    0.3

Select Viewer Setting
    [Documentation]    Select a value from a list in the settings of the image viewer, and close the dialog.
    [Arguments]    ${tab}    ${label}    ${value}
    Open Viewer Settings Tab    ${tab}
    ${select}=    Set Variable    ${{$SETTING.replace('LABEL', $label)}}//select
    Scroll Element Into View    ${select}
    Set Selenium Speed    0
    Select From List By Label    ${select}    ${value}
    Set Selenium Speed    ${DELAY}
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Sleep    0.5

Load Two Gaussians
    [Documentation]    Load two images side by side.
    Create FITS File    ${TEST_FOLDER}/a.fits    -32    ${GAUSSIAN}    120    100    &{SKY_HEADER}
    Create FITS File    ${TEST_FOLDER}/b.fits    -32    2 * ${GAUSSIAN}    120    100    &{SKY_HEADER}
    Load Generated Image    a.fits
    Load Generated Image    b.fits    Append Image    Append

Load Gaussian With Region
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    ${GAUSSIAN}    120    100    &{SKY_HEADER}
    Load Generated Image    image.fits
    Load Regions    rotbox [[60pix, 50pix], [60pix, 40pix], 0deg]

Capture Viewer
    [Documentation]    Take a screenshot of the image viewer without the mouse on it, and return the file name. If the size of the
    ...                image has changed, CARTA shows the new size for a short time.
    Move Mouse Off The Plots
    Sleep    1    reason=wait until the size is hidden
    ${image}=    Capture Element    ${VIEWER_DIV}
    RETURN    ${image}

Capture Element
    [Arguments]    ${element}
    ${key}=    Generate Random String    8
    ${image}=    Capture Element Screenshot    ${element}    ${OUTPUT DIR}/check_${key}.png
    RETURN    ${image}

Screenshots Should Be Different
    [Documentation]    Check that a new setting changes the image, so that the comparison with the exported file is useful.
    [Arguments]    ${image}    ${reference}
    IF    '${PIXEL_TESTING}' == 'True'
        Run Keyword And Expect Error    *pixels of*are different from*    Images Should Show The Same    ${image}    ${reference}    region=0,65,755,468
    END

Size Of Image View Should Be
    [Documentation]    The size of the image view is 757.5 x 470.25 pixels.
    [Arguments]    ${file}    ${scale}
    ${size}=    Get Image Size    ${file}
    Should Be Equal    ${size}    ${{[int(757.5 * ${scale}), int(470.25 * ${scale})]}}

Image View Should Be The Same
    [Documentation]    Compare the file with a screenshot, but without the rows of the cursor information. If a larger image is reduced to the size of
    ...                the screen, thin lines can be between two pixels.
    [Arguments]    ${file}    ${screen}    ${scale}=1    ${tolerance}=${{40 if ${scale} == 1 else 130}}    ${message}=${None}    ${shift}=1
    IF    $file.startswith($DOWNLOAD_FOLDER)    Size Of Image View Should Be    ${file}    ${scale}
    TRY
        Images Should Show The Same    ${file}    ${screen}    region=0,65,755,468    tolerance=${tolerance}    maximum=${{0 if ${scale} == 1 else 40}}    shift=${shift}
    EXCEPT    AS    ${error}
        Fail    ${{f'{$message}: {$error}' if $message else $error}}
    END

Plot Image Should Be The Same
    [Arguments]    ${plot}    ${name}    ${message}=The image of the plot is wrong    ${region}=${None}    ${tolerance}=40    ${maximum}=0
    ${file}=    Export From    ${plot}    floppy-disk    ${name}    png
    Sleep    0.5    reason=wait until the toolbar is hidden
    ${screen}=    Capture Element    ${plot}
    TRY
        Images Should Show The Same    ${file}    ${screen}    region=${region}    tolerance=${tolerance}    maximum=${maximum}
    EXCEPT    AS    ${error}
        Fail    ${message}: ${error}
    END
    Remove Files    ${screen}

Backgrounds Of Plots Should Be
    [Arguments]    ${names}    ${rgba}
    FOR    ${plot}    ${name}    IN    &{names}
        ${file}=    Export From    ${plot}    floppy-disk    ${name}    png
        Pixel Should Have RGBA    ${file}    2    2    ${rgba}
    END

Answer Queries Of Spectral Lines
    [Documentation]    Let the browser return the lines instead of sending a query to Splatalogue. A line has the species, the quantum numbers and the
    ...                frequency in MHz.
    [Arguments]    ${lines}
    ${answer}=    Evaluate    json.dumps([{'species_id': 1, 'name': name, 'resolved_QNs': numbers, 'orderedFreq': f'{frequency} (0.1)'} for name, numbers, frequency in $lines])    modules=json
    Execute Javascript
    ...    const answer = 'data:application/json,' + encodeURIComponent(arguments[0]);
    ...    const open = XMLHttpRequest.prototype.open;
    ...    XMLHttpRequest.prototype.open = function(method, url, ...others) {
    ...        return url.includes('splatalogue') ? open.call(this, 'GET', answer, ...others) : open.call(this, method, url, ...others);
    ...    };
    ...    ARGUMENTS    ${answer}

Enable Transparent Background
    Click Element    data:testid:preference-dialog-button
    Click Element    //*[@data-testid="preference-dialog"]//*[@role="tab" and normalize-space()="Global"]
    Click Element    //*[@data-testid="preference-dialog"]//*[contains(@class, "bp6-form-group")][label[starts-with(normalize-space(), "Transparent image background")]]//label[contains(@class, "bp6-switch")]
    Click Element    data:testid:preference-dialog-header-close-button

Select Theme
    [Arguments]    ${theme}
    Click Element    //*[normalize-space(text())='View']
    Mouse Over    //*[normalize-space(text())='Theme']
    Click Element    //*[normalize-space(text())='${theme}']
