*** Settings ***
Documentation     Test conversions of intensity units
Resource          ../resource.robot
Library           ../utilities/ConversionLibrary.py
Library           ../utilities/FitsLibrary.py
Suite Setup       Use Private Download Folder
Suite Teardown    Remove Private Download Folder


*** Variables ***
# a cube with the value 1 in the first channel, 2 in the second one, and so on. The pixels are 0.5 arcsec wide
${CUBE}    1.0 + np.indices(x.shape)[0]
&{SKY}    CTYPE1='RA---SIN'    CRVAL1=150.0    CRPIX1=31.0    CDELT1=-0.000138888888889    CUNIT1='deg'
...    CTYPE2='DEC--SIN'    CRVAL2=40.0    CRPIX2=26.0    CDELT2=0.000138888888889    CUNIT2='deg'    RADESYS='ICRS'
&{HEADER}    &{SKY}    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E10    CUNIT3='Hz'    RESTFRQ=1.02E11    SPECSYS='LSRK'
@{FREQUENCIES}    ${1e11}    ${1.1e11}    ${1.2e11}    ${1.3e11}
# 4 x 2 arcsec
&{BEAM}    BMAJ=0.00111111111111    BMIN=0.000555555555556    BPA=0.0
@{BEAM_UNITS}    Jy/beam    mJy/beam    uJy/beam    MJy/sr    Jy/arcsec^2    mJy/arcsec^2    uJy/arcsec^2    K    mK
@{PIXEL_UNITS}    MJy/pixel    Jy/pixel    mJy/pixel    uJy/pixel    MJy/sr    Jy/arcsec^2    mJy/arcsec^2    uJy/arcsec^2
${UNIT_DROPDOWN}    data:testid:spectral-profiler-settings-intensity-unit-dropdown


*** Test Cases ***
Intensity Unit Conversion from Jy/beam
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_Jy_per_beam.fits
    # create a region
    Click Element    data:testid:rectangle-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    # enable region dialog
    Double Click Element    ${VIEWER_DIV}
    # switch to image Cooridnate and set a new size for the region
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="X Coordinate"]    DELETE
    Input Text    //input[@placeholder="X Coordinate"]    32
    Press Keys    //input[@placeholder="Y Coordinate"]    DELETE
    Input Text    //input[@placeholder="Y Coordinate"]    32
    Press Keys    //input[@placeholder="Width"]    DELETE
    Input Text    //input[@placeholder="Width"]    20
    Press Keys    //input[@placeholder="Height"]    DELETE
    Input Text    //input[@placeholder="Height"]    20
    # click the image Cooridnate radio button again to apply changes
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch channel by click
    Click Element    ${SPECTRAL_PROFILER_PLOT}
    # check default spectral unit (LSRK frequency)
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Cursor: (100.0023 GHz, 2.10e-2)    
    # switch to different intensity units (region statistic: mean)
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[1]    # Jy/beam
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 2.10e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[2]    # mJy/beam
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 2.10e+1)    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[3]    # uJy/beam
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 2.10e+4)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[4]    # MJy/sr
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 4.83e+4)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[5]    # Jy/arcsec^2
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 1.14e+0)                        
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[6]    # mJy/arcsec^2
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 1.14e+3)                        
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[7]    # uJy/arcsec^2
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 1.14e+6)                        
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[8]    # K
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 1.57e+2)                        
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[9]    # mK
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 1.57e+5)                        
    # close the settings dialog
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button
    # set region statistic to flux density
    Click Element    data:testid:spectral-profiler-statistic-dropdown
    Click Element    data:testid:spectral-profiler-statistic-dropdown-fluxdensity
    # enable settings dialog
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    # switch to different intensity units (region statistic: flux density)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[1]    # Jy/beam
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 4.51e-1)        # Jy as flux density
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[2]    # mJy/beam
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 4.51e+2)        # mJy as flux density
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[3]    # uJy/beam
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 4.51e+5)        # uJy as flux density
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[4]    # MJy/sr 
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 4.51e-7)        # MJy as flux density
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[5]    # Jy/arcsec^2
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 4.51e-1)        # Jy as flux density               
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[6]    # mJy/arcsec^2
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 4.51e+2)        # mJy as flux density                
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[7]    # uJy/arcsec^2
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 4.51e+5)        # uJy as flux density
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[8]    # K
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 6.24e+1)        # K arcsec^2 as flux density              
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[9]    # mK
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 6.24e+4)        # mK arcsec^2 as flux density                    
    # check region statistics
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    4.505524855548e-1 Jy

    # test workspace
    Test Workspace Snapshot
    [Teardown]    Kill carta_backend And Close Browser


Intensity Unit Conversion from K
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_K.fits
    # create a region
    Click Element    data:testid:rectangle-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    # enable region dialog
    Double Click Element    ${VIEWER_DIV}
    # switch to image Cooridnate and set a new size for the region
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="X Coordinate"]    DELETE
    Input Text    //input[@placeholder="X Coordinate"]    32
    Press Keys    //input[@placeholder="Y Coordinate"]    DELETE
    Input Text    //input[@placeholder="Y Coordinate"]    32
    Press Keys    //input[@placeholder="Width"]    DELETE
    Input Text    //input[@placeholder="Width"]    20
    Press Keys    //input[@placeholder="Height"]    DELETE
    Input Text    //input[@placeholder="Height"]    20
    # click the image Cooridnate radio button again to apply changes
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch channel by click
    Click Element    ${SPECTRAL_PROFILER_PLOT}
    # check default spectral unit (LSRK frequency)
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Cursor: (100.0023 GHz, 3.29e-2)    
    # switch to different intensity units (region statistic: mean)
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[1]    # K
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 3.29e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[2]    # mK
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 3.29e+1)    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[3]    # Jy/beam
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 4.40e-6)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[4]    # mJy/beam
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 4.40e-3)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[5]    # uJy/beam
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 4.40e+0)                        
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[6]    # MJy/sr
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 1.01e+1)                        
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[7]    # Jy/arcsec^2
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 2.38e-4)                       
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[8]    # mJy/arcsec^2
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 2.38e-1)                        
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[9]    # uJy/arcsec^2
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 2.38e+2)
    # close the settings dialog
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button
    # set region statistic to flux density
    Click Element    data:testid:spectral-profiler-statistic-dropdown
    Click Element    data:testid:spectral-profiler-statistic-dropdown-fluxdensity
    # enable settings dialog
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    # switch to different intensity units (region statistic: flux density)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[1]    # K
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 1.31e-2)        # K arcsec^2 as flux density
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[2]    # mK
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 1.31e+1)        # mK arcsec^2 as flux density
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[3]    # Jy/beam
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 9.43e-5)        # Jy as flux density
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[4]    # mJy/beam
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 9.43e-2)        # mJy as flux density
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[5]    # uJy/beam
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 9.43e+1)        # uJy as flux density                
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[6]    # MJy/sr
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 9.43e-11)        # MJy as flux density                
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[7]    # Jy/arcsec^2
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 9.43e-5)        # Jy as flux density                
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[8]    # mJy/arcsec^2
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 9.43e-2)        # mJy as flux density               
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[9]    # uJy/arcsec^2
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 9.43e+1)        # uJy as flux density                   
    # check region statistics
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    1.306214382631e-2 K*arcsec^2                        
    [Teardown]    Kill carta_backend And Close Browser


Intensity Unit Conversion from MJy/sr
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_MJy_per_sr_no_beam.fits
    # create a region
    Click Element    data:testid:rectangle-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    # enable region dialog
    Double Click Element    ${VIEWER_DIV}
    # switch to image Cooridnate and set a new size for the region
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="X Coordinate"]    DELETE
    Input Text    //input[@placeholder="X Coordinate"]    32
    Press Keys    //input[@placeholder="Y Coordinate"]    DELETE
    Input Text    //input[@placeholder="Y Coordinate"]    32
    Press Keys    //input[@placeholder="Width"]    DELETE
    Input Text    //input[@placeholder="Width"]    20
    Press Keys    //input[@placeholder="Height"]    DELETE
    Input Text    //input[@placeholder="Height"]    20
    # click the image Cooridnate radio button again to apply changes
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch channel by click
    Click Element    ${SPECTRAL_PROFILER_PLOT}
    # check default spectral unit (LSRK frequency)
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Cursor: (100.0023 GHz, 8.87e-2)    
    # switch to different intensity units (statistic: mean)
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[1]    # MJy/sr
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 8.87e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[2]    # Jy/arcsec^2
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 2.08e-6)    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[6]    # Jy/pixel
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 1.88e-9)
    # close the settings dialog
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button
    # set region statistic to flux density
    Click Element    data:testid:spectral-profiler-statistic-dropdown
    Click Element    data:testid:spectral-profiler-statistic-dropdown-fluxdensity
    # enable settings dialog
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    # switch to different intensity units (region statistic: flux density)    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[1]    # MJy/sr
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 8.27e-13)       # MJy as flux density
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[2]    # Jy/arcsec^2
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 8.27e-7)        # Jy as flux density    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[6]    # Jy/pixel
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, 8.27e-7)        # Jy as flux density
    # check region statistics
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    8.273431717313e-13 MJy       
    [Teardown]    Kill carta_backend And Close Browser


Intensity Unit Conversion from Jy/pixel
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_Jy_per_pixel_no_beam.fits
    # create a region
    Click Element    data:testid:rectangle-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    # enable region dialog
    Double Click Element    ${VIEWER_DIV}
    # switch to image Cooridnate and set a new size for the region
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="X Coordinate"]    DELETE
    Input Text    //input[@placeholder="X Coordinate"]    32
    Press Keys    //input[@placeholder="Y Coordinate"]    DELETE
    Input Text    //input[@placeholder="Y Coordinate"]    32
    Press Keys    //input[@placeholder="Width"]    DELETE
    Input Text    //input[@placeholder="Width"]    20
    Press Keys    //input[@placeholder="Height"]    DELETE
    Input Text    //input[@placeholder="Height"]    20
    # click the image Cooridnate radio button again to apply changes
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch channel by click
    Click Element    ${SPECTRAL_PROFILER_PLOT}
    # check default spectral unit (LSRK frequency)
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Cursor: (100.0023 GHz, -4.50e-2)  
    # switch to different intensity units (statistic: mean)
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[2]    # Jy/pixel
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, -4.50e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[5]    # MJy/sr
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, -2.13e+6)    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[6]    # Jy/arcsec^2
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, -5.00e+1)
    # close the settings dialog
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button
    # set region statistic to flux density
    Click Element    data:testid:spectral-profiler-statistic-dropdown
    Click Element    data:testid:spectral-profiler-statistic-dropdown-fluxdensity
    # enable settings dialog
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    # switch to different intensity units (region statistic: flux density)    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[2]    # Jy/pixel
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, -1.98e+1)       # Jy as flux density
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[5]    # MJy/sr
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, -1.98e-5)       # MJy as flux density   
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[6]    # Jy/arcsec^2
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, -1.98e+1)       # Jy as flux density
    # check region statistics
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    -1.983184228744e+1 Jy        
    [Teardown]    Kill carta_backend And Close Browser


Intensity Unit Conversion from Jy/arcsec2
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_Jy_per_arcsec2_no_beam.fits
    # create a region
    Click Element    data:testid:rectangle-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    # enable region dialog
    Double Click Element    ${VIEWER_DIV}
    # switch to image Cooridnate and set a new size for the region
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="X Coordinate"]    DELETE
    Input Text    //input[@placeholder="X Coordinate"]    32
    Press Keys    //input[@placeholder="Y Coordinate"]    DELETE
    Input Text    //input[@placeholder="Y Coordinate"]    32
    Press Keys    //input[@placeholder="Width"]    DELETE
    Input Text    //input[@placeholder="Width"]    20
    Press Keys    //input[@placeholder="Height"]    DELETE
    Input Text    //input[@placeholder="Height"]    20
    # click the image Cooridnate radio button again to apply changes
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch channel by click
    Click Element    ${SPECTRAL_PROFILER_PLOT}
    # check default spectral unit (LSRK frequency)
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Cursor: (100.0023 GHz, -3.97e-4)  
    # switch to different intensity units (statistic: mean)
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[1]    # Jy/arcsec^2
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, -3.97e-4)
    # close the settings dialog
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button
    # set region statistic to flux density
    Click Element    data:testid:spectral-profiler-statistic-dropdown
    Click Element    data:testid:spectral-profiler-statistic-dropdown-fluxdensity
    # enable settings dialog
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    # switch to different intensity units (region statistic: flux density)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[1]    # Jy/arcsec^2
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (100.0023 GHz, -1.57e-4)       # Jy as flux density
    # check region statistics
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    -1.574543138500e-4 Jy            
    [Teardown]    Kill carta_backend And Close Browser



Intensity Unit Conversion from Jy/beam with Per-Plane-Beam
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    small_perplanebeam.fits
    # create a region
    Click Element    data:testid:rectangle-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    # enable region dialog
    Double Click Element    ${VIEWER_DIV}
    # switch to image Cooridnate and set a new size for the region
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="X Coordinate"]    DELETE
    Input Text    //input[@placeholder="X Coordinate"]    10
    Press Keys    //input[@placeholder="Y Coordinate"]    DELETE
    Input Text    //input[@placeholder="Y Coordinate"]    10
    Press Keys    //input[@placeholder="Width"]    DELETE
    Input Text    //input[@placeholder="Width"]    15
    Press Keys    //input[@placeholder="Height"]    DELETE
    Input Text    //input[@placeholder="Height"]    15
    # click the image Cooridnate radio button again to apply changes
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch channel by click
    Click Element    ${SPECTRAL_PROFILER_PLOT}
    # check default spectral unit (TOPO frequency)
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Cursor: (90.7361654 GHz, 4.67e-3)
    # switch to different intensity units (statistic: mean)
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[1]    # Jy/beam
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (90.7361654 GHz, 4.67e-3)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[4]    # MJy/sr
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (90.7361654 GHz, 6.83e+0)    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[5]    # Jy/arcsec^2
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (90.7361654 GHz, 1.61e-4)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[8]    # K
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (90.7361654 GHz, 2.70e-2)
    # close the settings dialog
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button
    # set region statistic to flux density
    Click Element    data:testid:spectral-profiler-statistic-dropdown
    Click Element    data:testid:spectral-profiler-statistic-dropdown-fluxdensity
    # enable settings dialog
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    # switch to different intensity units (region statistic: flux density)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[1]    # Jy/beam
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (90.7361654 GHz, 1.32e-2)        # Jy as flux density
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[4]    # MJy/sr
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (90.7361654 GHz, 1.32e-8)        # MJy as flux density
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[5]    # Jy/arcsec^2
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (90.7361654 GHz, 1.32e-2)        # Jy as flux density
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[3]/div/div/select/option[8]    # K
    Wait Until Element Contains    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (90.7361654 GHz, 2.22e+0)        # K arcsec^2 as flux density
    # check region statistics
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    1.319290442279e-2 Jy                     
    [Teardown]    Kill carta_backend And Close Browser


Intensity Of Channels In All Units
    [Documentation]    The temperature depends on the frequency of the channel.
    [Setup]    Setup Generated Image Test
    FOR    ${unit}    IN    Jy/beam    mJy/beam    K
        ${name}=    Create Cube    ${unit}    &{HEADER}    &{BEAM}
        Load Generated Image    ${name}
        Open Spectral Profiler If Needed
        Intensity Units Should Be    ${BEAM_UNITS}
        FOR    ${new_unit}    IN    @{BEAM_UNITS}
            Converted Intensity Should Be    ${unit}    ${new_unit}    beams=${{[4, 2]}}
        END
    END
    [Teardown]    Teardown Load Image Test


Intensity With Beams Of Channels And Polarizations
    [Setup]    Setup Generated Image Test
    # the beams of the polarization I, then the ones of Q
    ${beams}=    Evaluate    [[(4 + c + 10 * p, 2 + c, 0) for c in range(4)] for p in range(2)]
    Create FITS File    ${TEST_FOLDER}/beams.fits    -32    1.0 + np.indices(x.shape)[1]    60    50    4    2    &{HEADER}    BUNIT='Jy/beam'
    ...    CTYPE4='STOKES'    CRVAL4=1.0    CRPIX4=1.0    CDELT4=1.0    CASAMBM=T
    Append Beam Table    ${TEST_FOLDER}/beams.fits    ${beams}
    Load Generated Image    beams.fits
    Open Spectral Profiler If Needed
    FOR    ${polarization}    IN RANGE    2
        IF    ${polarization}
            # the settings cover the animator, so move them aside for a moment
            Drag And Drop By Offset    data:testid:spectral-profiler-0-floating-settings-0-header-title    -560    0
            Go To Next Polarization    1
            Drag And Drop By Offset    data:testid:spectral-profiler-0-floating-settings-0-header-title    560    0
        END
        FOR    ${new_unit}    IN    K    MJy/sr    Jy/arcsec^2
            Converted Intensity Should Be    Jy/beam    ${new_unit}    beams=${{[beam[:2] for beam in $beams[$polarization]]}}
        END
    END
    [Teardown]    Teardown Load Image Test


Surface Brightness And Intensity Per Pixel
    [Setup]    Setup Generated Image Test
    # with a beam, a surface brightness can be converted to all units
    ${name}=    Create Cube    MJy/sr    &{HEADER}    &{BEAM}
    Load Generated Image    ${name}
    Open Spectral Profiler If Needed
    ${units}=    Create List    MJy/sr    Jy/arcsec^2    mJy/arcsec^2    uJy/arcsec^2    Jy/beam    mJy/beam    uJy/beam    K    mK
    ...    MJy/pixel    Jy/pixel    mJy/pixel    uJy/pixel
    Intensity Units Should Be    ${units}
    FOR    ${new_unit}    IN    @{units}
        Converted Intensity Should Be    MJy/sr    ${new_unit}    beams=${{[4, 2]}}    pixel=${{[0.5, 0.5]}}
    END
    # pixels of 0.5 x 1 arcsec
    ${changed}=    Copy Dictionary    ${HEADER}
    Set To Dictionary    ${changed}    CDELT2=0.000277777777778
    ${name}=    Create Cube    Jy/pixel    &{changed}
    Load Generated Image    ${name}
    Open Spectral Profiler If Needed
    Intensity Units Should Be    ${PIXEL_UNITS}
    FOR    ${new_unit}    IN    @{PIXEL_UNITS}
        Converted Intensity Should Be    Jy/pixel    ${new_unit}    pixel=${{[0.5, 1]}}
    END
    [Teardown]    Teardown Load Image Test


Flux Density Of Region In All Units
    [Documentation]    The flux density of a region is in Jy for all units with Jy. For a temperature it is the integral over the area.
    [Setup]    Setup Generated Image Test
    FOR    ${unit}    IN    Jy/beam    K
        ${name}=    Create Cube    ${unit}    &{HEADER}    &{BEAM}
        Load Generated Image    ${name}
        # it covers 11 x 7 pixels
        Create Rectangle Region    30    25    11    7
        Open Spectral Profiler    statistic=fluxdensity
        FOR    ${new_unit}    IN    @{BEAM_UNITS}
            Select From List By Value    ${UNIT_DROPDOWN}    ${new_unit}
            ${flux_unit}    ${expected}=    Get Flux Densities    ${{[77 * value for value in range(1, 5)]}}    ${unit}    ${new_unit}    ${FREQUENCIES}    ${{[4, 2]}}    ${{[0.5, 0.5]}}
            Spectral Profile Should Be    y=${expected}    y_label=(${flux_unit})    tolerance=2e-4
        END
        # it covers the image
        Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    END
    [Teardown]    Teardown Load Image Test


Flux Density With Non-Square Pixels
    [Documentation]    The number of pixels in the beam depends on the area of a pixel, which is 0.5 x 1 arcsec.
    [Setup]    Setup Generated Image Test
    ${changed}=    Copy Dictionary    ${HEADER}
    Set To Dictionary    ${changed}    CDELT2=0.000277777777778
    ${name}=    Create Cube    Jy/beam    &{changed}    &{BEAM}
    Load Generated Image    ${name}
    # it covers 11 x 7 pixels
    Create Rectangle Region    30    25    11    7
    Open Spectral Profiler    statistic=fluxdensity
    FOR    ${new_unit}    IN    Jy/beam    MJy/sr    K
        Select From List By Value    ${UNIT_DROPDOWN}    ${new_unit}
        ${flux_unit}    ${expected}=    Get Flux Densities    ${{[77 * value for value in range(1, 5)]}}    Jy/beam    ${new_unit}    ${FREQUENCIES}    ${{[4, 2]}}    ${{[0.5, 1]}}
        Spectral Profile Should Be    y=${expected}    y_label=(${flux_unit})    tolerance=2e-4
    END
    [Teardown]    Teardown Load Image Test


Statistics Of Region In Another Unit
    [Documentation]    The standard deviation, the RMS and the other statistics have the unit of the pixels. The sum of squares has the square of it,
    ...                so that its factor is a square as well. The left half of the region has twice the value of the right half.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/halves.fits    -32    (${CUBE}) * np.where(x < 30, 2, 1)    60    50    4    &{HEADER}    &{BEAM}    BUNIT='Jy/beam'
    Load Generated Image    halves.fits
    # it covers 10 x 7 pixels, of which 35 are in each half
    Create Rectangle Region    29.5    25    10    7
    Open Spectral Profiler
    FOR    ${statistic}    ${value}    ${power}    IN
    ...    rms    ${{2.5 ** 0.5}}    1    stddev    ${{(70 * 0.25 / 69) ** 0.5}}    1    mean    1.5    1    sum    105    1    max    2    1    sumsq    175    2
        # bring the profiler to the front of its settings
        Click Element    data:testid:spectral-profiler-0-header-title
        Click Element    data:testid:spectral-profiler-statistic-dropdown
        Click Element    data:testid:spectral-profiler-statistic-dropdown-${statistic}
        FOR    ${new_unit}    IN    Jy/beam    mJy/beam    MJy/sr    K
            Wait Until Keyword Succeeds    5s    0.2s    Select From List By Value    ${UNIT_DROPDOWN}    ${new_unit}
            ${factors}=    Convert Intensities    ${{[1, 1, 1, 1]}}    Jy/beam    ${new_unit}    ${FREQUENCIES}    ${{[4, 2]}}    ${{[0.5, 0.5]}}
            ${expected}=    Evaluate    [${value} * (channel * factor) ** ${power} for channel, factor in enumerate($factors, 1)]
            ${label}=    Set Variable If    ${power} == 2    (${new_unit})^2    (${new_unit})
            Run Keyword And Continue On Failure    Spectral Profile Should Be    y=${expected}    y_label=${label}    tolerance=4e-4
        END
    END
    [Teardown]    Teardown Load Image Test


Spellings Of Intensity Units And Spectral Axes
    [Documentation]    The conversion must work for other spellings of the units, and if the frequency is in GHz or comes from the velocity.
    [Setup]    Setup Generated Image Test
    # the unit in the header, and the same one in CARTA
    FOR    ${spelling}    ${unit}    IN    JY/BEAM    Jy/beam    Jy beam-1    Jy/beam    mjy/beam    mJy/beam    Kelvin    K    MJY/SR    MJy/sr
        ${name}=    Create Cube    ${spelling}    &{HEADER}    &{BEAM}
        Load Generated Image    ${name}
        Open Spectral Profiler If Needed
        Converted Intensity Should Be    ${unit}    mJy/arcsec^2    beams=${{[4, 2]}}
        Converted Intensity Should Be    ${unit}    K    beams=${{[4, 2]}}
    END
    ${changed}=    Copy Dictionary    ${HEADER}
    Set To Dictionary    ${changed}    CRVAL3=100.0    CDELT3=10.0    CUNIT3='GHz'
    ${name}=    Create Cube    Jy/beam    &{changed}    &{BEAM}
    Load Generated Image    ${name}
    Open Spectral Profiler If Needed
    Converted Intensity Should Be    Jy/beam    K    beams=${{[4, 2]}}
    Set To Dictionary    ${changed}    CTYPE3='VRAD'    CRVAL3=-2E7    CDELT3=1E7    CUNIT3='m/s'
    ${name}=    Create Cube    Jy/beam    &{changed}    &{BEAM}
    Load Generated Image    ${name}
    Open Spectral Profiler If Needed
    ${frequencies}=    Evaluate    [1.02e11 * (1 - velocity / 299792.458) for velocity in (-20000, -10000, 0, 10000)]
    Converted Intensity Should Be    Jy/beam    K    beams=${{[4, 2]}}    frequencies=${frequencies}
    [Teardown]    Teardown Load Image Test


Temperature Of Cube With Velocity In km/s
    [Documentation]    This test fails because of an issue of CARTA: the frequency of a channel is calculated from the velocity as if it were in
    ...                m/s. "Spellings Of Intensity Units And Spectral Axes" has the same check with m/s.
    [Setup]    Setup Generated Image Test
    ${changed}=    Copy Dictionary    ${HEADER}
    Set To Dictionary    ${changed}    CTYPE3='VRAD'    CRVAL3=-20000.0    CDELT3=10000.0    CUNIT3='km/s'
    ${name}=    Create Cube    Jy/beam    &{changed}    &{BEAM}
    Load Generated Image    ${name}
    Open Spectral Profiler If Needed
    ${frequencies}=    Evaluate    [1.02e11 * (1 - velocity / 299792.458) for velocity in (-20000, -10000, 0, 10000)]
    Converted Intensity Should Be    Jy/beam    K    beams=${{[4, 2]}}    frequencies=${frequencies}
    [Teardown]    Teardown Load Image Test


Conversion From Jy/arcsec2
    [Documentation]    This test fails because of an issue of CARTA: the backend writes the unit as "Jy/arcsec2", but the frontend expects
    ...                "Jy/arcsec^2", so that there is no other unit.
    [Setup]    Setup Generated Image Test
    ${name}=    Create Cube    Jy/arcsec^2    &{HEADER}    &{BEAM}
    Load Generated Image    ${name}
    Open Spectral Profiler If Needed
    ${units}=    Get List Items    ${UNIT_DROPDOWN}
    Should Contain    ${units}    MJy/sr
    Converted Intensity Should Be    Jy/arcsec^2    MJy/sr
    Converted Intensity Should Be    Jy/arcsec^2    K
    [Teardown]    Teardown Load Image Test


Selected Unit Of Intensity
    [Documentation]    The values must be in the unit that is selected in the settings, also if the unit of the image is not in the list. This
    ...                test fails because of an issue of CARTA for "MJy/beam" and "mJy/sr": the first unit in the list is shown.
    [Setup]    Setup Generated Image Test
    FOR    ${unit}    IN    mJy/beam    MJy/beam    mJy/sr
        ${name}=    Create Cube    ${unit}    &{HEADER}    &{BEAM}
        Load Generated Image    ${name}
        Open Spectral Profiler If Needed
        ${selected}=    Get Selected List Value    ${UNIT_DROPDOWN}
        ${expected}=    Convert Intensities    ${{[1, 2, 3, 4]}}    ${unit}    ${selected}    ${FREQUENCIES}    ${{[4, 2]}}
        Run Keyword And Continue On Failure    Spectral Profile Should Be    y=${expected}    y_label=(${selected})    tolerance=2e-4
    END
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Create Cube
    [Documentation]    Create a cube with four channels in the private folder. Return its name.
    [Arguments]    ${unit}    &{header}
    ${index}=    Evaluate    len(os.listdir($TEST_FOLDER))    modules=os
    Create FITS File    ${TEST_FOLDER}/cube_${index}.fits    -32    ${CUBE}    60    50    4    &{header}    BUNIT='${unit}'
    RETURN    cube_${index}.fits

Open Spectral Profiler If Needed
    ${is_open}=    Run Keyword And Return Status    Page Should Contain Element    ${SPECTRAL_PROFILER_PLOT}
    IF    ${is_open}    Move Cursor To Edge Of Image    ELSE    Open Spectral Profiler

Intensity Units Should Be
    [Arguments]    ${expected}
    Wait Until Keyword Succeeds    5s    0.2s    Intensity Units Should Be Now    ${expected}

Intensity Units Should Be Now
    [Arguments]    ${expected}
    ${units}=    Get List Items    ${UNIT_DROPDOWN}
    Lists Should Be Equal    ${units}    ${expected}    ignore_order=True

Converted Intensity Should Be
    [Documentation]    Select a unit, and compare the values of the four channels, which are 1, 2, 3 and 4 in the unit of the image. The
    ...                tolerance is for the rounded constant that CARTA uses for the temperature.
    [Arguments]    ${unit}    ${new_unit}    ${beams}=${{[4, 2]}}    ${pixel}=${{[0.5, 0.5]}}    ${frequencies}=${FREQUENCIES}
    Wait Until Keyword Succeeds    5s    0.2s    Select From List By Value    ${UNIT_DROPDOWN}    ${new_unit}
    ${expected}=    Convert Intensities    ${{[1, 2, 3, 4]}}    ${unit}    ${new_unit}    ${frequencies}    ${beams}    ${pixel}
    Spectral Profile Should Be    y=${expected}    y_label=(${new_unit})    tolerance=2e-4
