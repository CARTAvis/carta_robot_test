*** Settings ***
Documentation     Test conversions of spectral conventions
Resource          ../resource.robot
Library           ../utilities/ConversionLibrary.py
Library           ../utilities/FitsLibrary.py
Suite Setup       Use Private Download Folder
Suite Teardown    Remove Private Download Folder


*** Variables ***
# the pixel values are 1. In the direction 270, 30 the difference between LSRK and LSRD is large
&{SKY}    CTYPE1='RA---SIN'    CRVAL1=270.0    CRPIX1=31.0    CDELT1=-0.000138888888889    CUNIT1='deg'
...    CTYPE2='DEC--SIN'    CRVAL2=30.0    CRPIX2=26.0    CDELT2=0.000138888888889    CUNIT2='deg'    RADESYS='ICRS'    BUNIT='Jy/beam'
&{FREQUENCY_AXIS}    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E9    CUNIT3='Hz'
# the position of ALMA
@{SITE}    ${2225142.18}    ${-5440307.37}    ${-2481029.85}
&{SITE_CARDS}    OBSGEO-X=2225142.18    OBSGEO-Y=-5440307.37    OBSGEO-Z=-2481029.85
${COORDINATE_DROPDOWN}    data:testid:spectral-profiler-coordinate-dropdown
# replace AXIS with "x" or "y"
${REST_FRAME_SWITCH}    //*[@data-testid="spectral-profiler-AXIS-axis-rest-frame-toggle"]/ancestor-or-self::label
${SYSTEM_DROPDOWN}    data:testid:spectral-profiler-system-dropdown


*** Test Cases ***
Spectral Axis Conversion from FREQ
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    # set cursor position
    Mouse Over    ${VIEWER_DIV}
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch channel by click
    Click Element    ${SPECTRAL_PROFILER_PLOT}
    # check default spectral unit (frequency)
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Cursor: (349.425009 GHz, 1.29e-1)
    # switch to different spectral units
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[1]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (-287.700 km/s, 1.29e-1)

    # test workspace snapshot
    Test Workspace Snapshot

    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[2]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (-287700.185 m/s, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[3]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (-287.424 km/s, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[4]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (-287424.354 m/s, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[5]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (349.425009 GHz, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[6]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (349425.009 MHz, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[7]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (349425009.287 kHz, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[8]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (349425009287.017 Hz, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[9]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.00085795936 m, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[10]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.85795936 mm, 1.29e-1)    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[11]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (857.95936 um, 1.29e-1)    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[12]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (857959.362 nm, 1.29e-1)   
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[13]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (8579593.619 Angstrom, 1.29e-1)   
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[14]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.000000736094 m^2, 1.29e-1) 
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[15]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.73609427 mm^2, 1.29e-1) 
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[16]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (736094.267 um^2, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[17]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (736094266672.881 nm^2, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[18]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (73609426667288.125 Angstrom^2, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[19]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.00085771267 m, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[20]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.85771267 mm, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[21]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (857.71267 um, 1.29e-1)                               
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[22]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (857712.67 nm, 1.29e-1)                             
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[23]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (8577126.704 Angstrom, 1.29e-1)            
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[24]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.000000735671 m^2, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[25]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.73567103 mm^2, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[26]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (735671.025 um^2, 1.29e-1)        
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[27]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (735671025033.546 nm^2, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[28]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (73567102503354.563 Angstrom^2, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[29]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (Channel 112, 1.29e-1)
    [Teardown]    Kill carta_backend And Close Browser


Spectral Axis Conversion from VRAD
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M100_combine_CO_cube.image.asVelo.fits
    # set cursor position
    Mouse Over    ${VIEWER_DIV}
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch channel by click
    Click Element    ${SPECTRAL_PROFILER_PLOT}
    # check default spectral unit (frequency)
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Cursor: (1554.999 km/s, -1.18e-2)
    # switch to different spectral units
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[1]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (1554.999 km/s, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[2]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (1554999.483 m/s, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[3]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (1563.107 km/s, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[4]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (1563107.194 m/s, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[5]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (114.6733 GHz, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[6]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (114673.299 MHz, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[7]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (114673299.303 kHz, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[8]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (114673299303.228 Hz, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[9]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.0026143179 m, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[10]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (2.6143179 mm, -1.18e-2)    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[11]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (2614.3179 um, -1.18e-2)    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[12]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (2614317.891 nm, -1.18e-2)   
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[13]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (26143178.911 Angstrom, -1.18e-2)   
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[14]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.000006834658 m^2, -1.18e-2) 
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[15]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (6.834658 mm^2, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[16]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (6834658.036 um^2, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[17]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (6834658035730.334 nm^2, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[18]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (683465803573033.5 Angstrom^2, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[19]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.0026135662 m, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[20]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (2.6135662 mm, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[21]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (2613.5662 um, -1.18e-2)                             
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[22]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (2613566.189 nm, -1.18e-2)                             
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[23]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (26135661.89 Angstrom, -1.18e-2)            
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[24]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.000006830728 m^2, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[25]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (6.830728 mm^2, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[26]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (6830728.224 um^2, -1.18e-2)        
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[27]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (6830728224043.915 nm^2, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[28]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (683072822404391.625 Angstrom^2, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[29]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (Channel 31, -1.18e-2)
    [Teardown]    Kill carta_backend And Close Browser


Spectral Axis Conversion from VOPT
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M100_combine_CO_cube_optical_velo.fits
    # set cursor position
    Mouse Over    ${VIEWER_DIV}
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch channel by click
    Click Element    ${SPECTRAL_PROFILER_PLOT}
    # check default spectral unit (frequency)
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Cursor: (1563.029 km/s, -1.18e-2)
    # switch to different spectral units
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[1]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (1554.922 km/s, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[3]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (1563.029 km/s, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[6]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (114673.329 MHz, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[10]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (2.6143172 mm, -1.18e-2) 
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[15]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (6.834654 mm^2, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[20]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (2.6135655 mm, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[25]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (6.830725 mm^2, -1.18e-2)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[29]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (Channel 31, -1.18e-2)
    [Teardown]    Kill carta_backend And Close Browser


Spectral Axis Conversion from WAVE
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    jw03368-o043_t029_miri_ch1-long_s3d.fits
    # set cursor position
    Mouse Over    ${VIEWER_DIV}
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch channel by click
    Click Element    ${SPECTRAL_PROFILER_PLOT}
    # check default spectral unit (frequency)
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Cursor: (7.032 um, 9.86e+1)
    # switch to different spectral units
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[1]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (42632.601 GHz, 9.86e+1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[7]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (7.032 um, 9.86e+1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[12]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (49.449 um^2, 9.86e+1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[17]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (7.029978 um, 9.86e+1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[22]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (49.4206 um^2, 9.86e+1)      
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[25]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (Channel 627, 9.86e+1)    
    [Teardown]    Kill carta_backend And Close Browser


Spectral Axis Conversion from AWAV
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    ADP.2016-07-12T14_02_12.047_subimage.fits
    # set cursor position
    Mouse Over    ${VIEWER_DIV}
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch channel by click
    Click Element    ${SPECTRAL_PROFILER_PLOT}
    # check default spectral unit (frequency)
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Cursor: (480.592 nm, 1.06e+3)
    # switch to different spectral units
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[1]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (623613.725 GHz, 1.06e+3)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[7]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.480734 um, 1.06e+3)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[12]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.231105 um^2, 1.06e+3)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[17]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.480592 um, 1.06e+3)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[22]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.230969 um^2, 1.06e+3)      
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[1]/div/div/select/option[25]
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (Channel 45, 1.06e+3)    
    [Teardown]    Kill carta_backend And Close Browser


Spectral Reference Frame Conversion
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    # set cursor position
    Mouse Over    ${VIEWER_DIV}
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch channel by click
    Click Element    ${SPECTRAL_PROFILER_PLOT}
    # check default spectral unit (LSRK frequency)
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Cursor: (349.425009 GHz, 1.29e-1)    
    # switch to different spectral reference frames
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}    
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[2]/div/div/select/option[1]    # LSRK
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (349.425009 GHz, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[2]/div/div/select/option[2]    # LSRD     
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (349.42272 GHz, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[2]/div/div/select/option[3]    # BARYCENT     
    # the sun moves around the barycenter by 0.012 km/s, so this depends on the date. ERFA gives the same value
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (349.409411 GHz, 1.29e-1)
    Click Element    //*[@id="bp6-tab-panel_spectralSettingTabs_0"]/div[2]/div/div/select/option[4]    # TOPOCENT     
    # astropy gives 349.442741 GHz for 2016-09-09T09:46:12.768, a difference of 6 m/s
    Element Text Should Be    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (349.442734 GHz, 1.29e-1)
    # test workspace snapshot
    Test Workspace Snapshot
    [Teardown]    Kill carta_backend And Close Browser


Rest Frame Conversion - Insufficient Header
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    12CO-2.S115Q.FITS
    # create a rectangle region
    Click Element    data:testid:rectangle-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # enable the settings dialog
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    # check that the rest frame conversion is disabled, as the header contains velocity info only without frequency info
    Element Should Be Disabled    data:testid:spectral-profiler-x-axis-rest-frame-toggle
    Element Should Be Disabled    data:testid:spectral-profiler-y-axis-rest-frame-toggle
    [Teardown]    Kill carta_backend And Close Browser


Rest Frame Conversion - High-z Multi-CO Cube
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    CO_multiline_z20_cube.fits
    # create a rectangle region
    Click Element    data:testid:rectangle-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    # switch to image Cooridnate and set a new center position and size for the region
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="X Coordinate"]    DELETE
    Input Text    //input[@placeholder="X Coordinate"]    25
    Press Keys    //input[@placeholder="Y Coordinate"]    DELETE
    Input Text    //input[@placeholder="Y Coordinate"]    25
    Press Keys    //input[@placeholder="Width"]    DELETE
    Input Text    //input[@placeholder="Width"]    3
    Press Keys    //input[@placeholder="Height"]    DELETE
    Input Text    //input[@placeholder="Height"]    3
    # click the image Cooridnate radio button again to apply changes
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch channel to the CO(6-5) line
    # click coordinates (40, 0) is specific to the headless mode so that the peak of the CO(6-5) line is selected
    Click Element At Coordinates    ${SPECTRAL_PROFILER_PLOT}    40    0
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Element Should Contain    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (32.92432 GHz, 2.91e+1)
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
    # check that the x-axis and y-axis are converted to rest frame
    Element Should Contain    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (691.411 GHz (rest frame), 1.38e+0)    
    # switch to air wavelength in mm
    Click Element    data:testid:spectral-profiler-coordinate-dropdown
    Click Element    //*[contains(text(), "Air wavelength (mm)")]
    # check that the x-axis is now in air wavelength mm
    Element Should Contain    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (0.4334706 mm (rest frame), 1.38e+0)
    # switch to radio velocity 
    Click Element    data:testid:spectral-profiler-coordinate-dropdown
    Click Element    //*[contains(text(), "Radio velocity (km/s)")]
    # check that the x-axis is now in radio velocity
    Element Should Contain    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (27.014 km/s (rest frame), 1.38e+0)
    # disable rest frame conversion for x-axis and y-axis
    Click Element    //*[contains(text(), "X-axis")]
    Click Element    //*[contains(text(), "Y-axis")]
    # switch to frequency GHz
    Click Element    data:testid:spectral-profiler-coordinate-dropdown
    Click Element    //*[contains(text(), "Frequency (GHz)")]
    # check that the x-axis and y-axis are now in observed frame
    Element Should Contain    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (32.92432 GHz, 2.91e+1)
    [Teardown]    Kill carta_backend And Close Browser


Rest Frame Conversion - Matching High-z CO Cubes
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    CO_6_5_z20_cube.fits
    # create a rectangle region
    Click Element    data:testid:rectangle-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    # switch to image Cooridnate and set a new center position and size for the region
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="X Coordinate"]    DELETE
    Input Text    //input[@placeholder="X Coordinate"]    25
    Press Keys    //input[@placeholder="Y Coordinate"]    DELETE
    Input Text    //input[@placeholder="Y Coordinate"]    25
    Press Keys    //input[@placeholder="Width"]    DELETE
    Input Text    //input[@placeholder="Width"]    3
    Press Keys    //input[@placeholder="Height"]    DELETE
    Input Text    //input[@placeholder="Height"]    3
    # click the image Cooridnate radio button again to apply changes
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button    
    # Append another cube  
    Append Image    CO_5_4_z20_cube.fits
    Mouse Over    ${VIEWER_10_CANVAS}
    # enable spatial and spectral matching
    Click Element    data:testid:image-list-0-matching-xy
    Click Element    data:testid:image-list-0-matching-z
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # enable multi-profile plot mode
    Click Element    //*[@data-testid="spectral-profiler-0-content"]//*[contains(text(), "Image")]
    Click Element    data:testid:spectral-profiler-image-dropdown
    Click Element    //*[contains(text(), "0: CO_6_5_z20_cube.fits (matched)")]    
    # switch channel to the lines
    Click Element At Coordinates    ${SPECTRAL_PROFILER_PLOT}    55    0
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    # check spectral profiler cursor info
    Element Should Contain    data:testid:spectral-profiler-info-0    Data: (285515.745 km/s, 3.05e+1), CO_6_5_z20_cube.fits, Region 1, Statistic Mean, Coordinate Current
    Element Should Contain    data:testid:spectral-profiler-info-1    Data: (285515.07 km/s, 2.46e+1), CO_5_4_z20_cube.fits, Region 1, Statistic Mean, Coordinate Current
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
    # check that the x-axis and y-axis are converted to rest frame
    Element Should Contain    data:testid:spectral-profiler-info-0    Data: (-18.509 km/s (rest frame), 1.45e+0), CO_6_5_z20_cube.fits, Region 1, Statistic Mean, Coordinate Current
    Element Should Contain    data:testid:spectral-profiler-info-1    Data: (-32.690 km/s (rest frame), 1.17e+0), CO_5_4_z20_cube.fits, Region 1, Statistic Mean, Coordinate Current   

    # test workspace snapshot
    Test Workspace Snapshot    
    [Teardown]    Kill carta_backend And Close Browser



Rest Frame Conversion - Local Universe CO Cube
    [Documentation]    CARTA saves the shift mode and the velocity convention as preferences, so this test uses its own home folder for CARTA.
    [Setup]    Run Keywords    Use Private Preferences    AND    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    CO_6_5_z0_vrad_-500kms_cube.fits
    # create a rectangle region
    Click Element    data:testid:rectangle-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    # switch to image Cooridnate and set a new center position and size for the region
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="X Coordinate"]    DELETE
    Input Text    //input[@placeholder="X Coordinate"]    25
    Press Keys    //input[@placeholder="Y Coordinate"]    DELETE
    Input Text    //input[@placeholder="Y Coordinate"]    25
    Press Keys    //input[@placeholder="Width"]    DELETE
    Input Text    //input[@placeholder="Width"]    3
    Press Keys    //input[@placeholder="Height"]    DELETE
    Input Text    //input[@placeholder="Height"]    3
    # click the image Cooridnate radio button again to apply changes
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # switch channel to the CO(6-5) line
    # click coordinates (39, 0) is specific to the headless mode so that the peak of the CO(6-5) line is selected
    Click Element At Coordinates    ${SPECTRAL_PROFILER_PLOT}    39    0
    Mouse Out    ${SPECTRAL_PROFILER_PLOT}
    Element Should Contain    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (692.61633 GHz, 1.40e+0)
    # enable the settings dialog
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    # enable rest frame conversion x-axis
    Click Element    //*[contains(text(), "X-axis")]
    # enable rest frame conversion y-axis
    Click Element    //*[contains(text(), "Y-axis")]
    # set velocity to -500 km/s
    Click Element    data:testid:spectral-profiler-shift-mode-dropdown
    Click Element    //*[contains(text(), "Radial velocity (km/s)")]
    # use radio velocity convention
    Click Element    data:testid:spectral-profiler-velocity-convention-dropdown
    Click Element    //*[normalize-space(text())='Radio']
    Press Keys    data:testid:spectral-profiler-radial-velocity-input    DELETE
    Input Text    data:testid:spectral-profiler-radial-velocity-input    -500
    Click Element    //*[contains(text(), "Effective redshift (z)")]
    # check spectral cursor info
    Element Should Contain    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (691.46309 GHz (rest frame), 1.40e+0)
    # switch to radio velocity convention
    Click Element    data:testid:spectral-profiler-coordinate-dropdown
    Click Element    //*[contains(text(), "Radio velocity (km/s)")]
    # check spectral cursor info
    Element Should Contain    ${SPECTRAL_PROFILER_CURSOR_INFO}    Data: (4.328 km/s (rest frame), 1.40e+0)
    # check the effective redshift value in radio velocity convention
    Element Should Contain    data:testid:spectral-profiler-effective-redshift    -0.0016650434823774363
    # change velocity convention to optical
    Click Element    data:testid:spectral-profiler-velocity-convention-dropdown
    Click Element    //*[normalize-space(text())='Optical']
    Press Keys    data:testid:spectral-profiler-radial-velocity-input    DELETE
    Input Text    data:testid:spectral-profiler-radial-velocity-input    -500
    Element Should Contain    data:testid:spectral-profiler-effective-redshift    -0.0016678204759907602
    # change velocity convention to Relativistic
    Click Element    data:testid:spectral-profiler-velocity-convention-dropdown
    Click Element    //*[normalize-space(text())='Relativistic']
    Press Keys    data:testid:spectral-profiler-radial-velocity-input    DELETE
    Input Text    data:testid:spectral-profiler-radial-velocity-input    -500
    Element Should Contain    data:testid:spectral-profiler-effective-redshift    -0.001666431980149669

    # test workspace snapshot
    Test Workspace Snapshot
    [Teardown]    Run Keywords    Kill carta_backend And Close Browser    AND    Remove Private Preferences


Spectral Conversion With CTYPE Having Suffix
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # the test image has CTYPE3 = WAVE-LOG
    Load Initial Image    manga-7443-12703-LOGCUBE.fits
    Mouse Over    ${VIEWER_DIV}
    # enable spectral profiler widget
    Click Element    id:SpectralProfilerButton
    # enable settings dialog
    Click Element    data:testid:spectral-profiler-0-header-settings-button
    # check conversion options
    Click Element    data:testid:spectral-profiler-coordinate-dropdown
    Element Should Contain    data:testid:spectral-profiler-coordinate-dropdown    Frequency (GHz)
    Element Should Contain    data:testid:spectral-profiler-coordinate-dropdown    Vacuum wavelength (Angstrom) (Native WCS)
    Element Should Contain    data:testid:spectral-profiler-coordinate-dropdown    Air wavelength (Angstrom)
    Element Should Contain    data:testid:spectral-profiler-coordinate-dropdown    Channel
    Element Should Contain    data:testid:spectral-profiler-settings-intensity-unit-dropdown    1E-17 erg/s/cm^2/Ang/spaxel

    [Teardown]    Kill carta_backend And Close Browser


Spectral Values From Five Kinds Of Axes
    [Documentation]    Convert the values of an axis to all types with the formulas of the FITS standard.
    [Setup]    Setup Generated Image Test
    # the type and the unit, the header, the rest frequency, and the unit of the wavelengths
    @{axes}=    Evaluate    [("Frequency", "Hz", "FREQ", 1e11, 1e9, 1.02e11, "mm"), ("Radio velocity", "m/s", "VRAD", -2e6, 1e6, 1.02e11, "um^2"), ("Optical velocity", "m/s", "VOPT", -2e6, 1e6, 1.02e11, "mm"), ("Vacuum wavelength", "m", "WAVE", 5e-7, 1e-9, 5.97e14, "nm"), ("Air wavelength", "Angstrom", "AWAV", 5000.0, 10.0, 5.97e14, "Angstrom")]
    FOR    ${kind}    ${unit}    ${code}    ${first}    ${step}    ${rest_frequency}    ${length}    IN    @{{[item for axis in $axes for item in axis]}}
        Load Spectral Cube    CTYPE3='${code}'    CRVAL3=${first}    CRPIX3=1.0    CDELT3=${step}    CUNIT3='${unit}'    RESTFRQ=${rest_frequency}    SPECSYS='LSRK'
        ${values}=    Evaluate    [$first + $step * channel for channel in range(4)]
        FOR    ${new_kind}    ${new_unit}    IN    Frequency    GHz    Radio velocity    km/s    Optical velocity    km/s
        ...    Vacuum wavelength    ${length}    Air wavelength    ${length}
            Select Spectral Option    ${COORDINATE_DROPDOWN}    ${new_kind} (${new_unit})
            ${expected}=    Convert Spectral Values    ${values}    ${kind}    ${unit}    ${new_kind}    ${new_unit}    ${rest_frequency}
            Spectral Profile Should Be    x=${expected}    x_label=${new_kind} (${new_unit})    tolerance=1e-9
        END
    END
    [Teardown]    Teardown Load Image Test


Reference Frames Offered For Header
    [Documentation]    LSRK and LSRD can always be converted. The motion of the earth needs the time and the site.
    [Setup]    Setup Generated Image Test
    Load Spectral Cube    &{FREQUENCY_AXIS}    RESTFRQ=1.02E11    SPECSYS='LSRK'
    Spectral Systems Should Be    LSRK    LSRD
    Frequency In Other Frame Should Be    LSRK    LSRD
    Load Spectral Cube    &{FREQUENCY_AXIS}    RESTFRQ=1.02E11    SPECSYS='LSRD'
    Spectral Systems Should Be    LSRK    LSRD
    Frequency In Other Frame Should Be    LSRD    LSRK
    Load Spectral Cube    &{FREQUENCY_AXIS}    RESTFRQ=1.02E11    SPECSYS='BARYCENT'
    Spectral Systems Should Be    BARYCENT
    Load Spectral Cube    &{FREQUENCY_AXIS}    RESTFRQ=1.02E11
    Spectral Systems Should Be    Unknown
    Element Should Be Disabled    ${SYSTEM_DROPDOWN}
    Load Spectral Cube    &{FREQUENCY_AXIS}    RESTFRQ=1.02E11    SPECSYS='LSRK'    DATE-OBS='2020-06-15T12:00:00'    &{SITE_CARDS}
    Spectral Systems Should Be    LSRK    LSRD    BARYCENT    TOPOCENT
    Frequency In Other Frame Should Be    LSRK    BARYCENT
    [Teardown]    Teardown Load Image Test


Topocentric Frequency With MJD-OBS
    [Documentation]    Compare the shift with the motion of the earth around the sun, and the one of the site.
    [Setup]    Setup Generated Image Test
    FOR    ${date}    ${mjd}    IN    2020-03-15T12:00:00    58923.5    2020-09-15T06:00:00    59107.25
        Load Spectral Cube    &{FREQUENCY_AXIS}    RESTFRQ=1.02E11    SPECSYS='LSRK'    DATE-OBS='${date}'    MJD-OBS=${mjd}    &{SITE_CARDS}
        Frequency In Other Frame Should Be    LSRK    TOPOCENT    ${date}
    END
    [Teardown]    Teardown Load Image Test


Topocentric Frequency With DATE-OBS
    [Documentation]    The motion of the earth is the one at the time of DATE-OBS. "Topocentric Frequency With MJD-OBS" has the same check
    ...                with MJD-OBS.
    [Setup]    Setup Generated Image Test
    FOR    ${date}    IN    2020-03-15T12:00:00    2020-09-15T06:00:00
        Load Spectral Cube    &{FREQUENCY_AXIS}    RESTFRQ=1.02E11    SPECSYS='LSRK'    DATE-OBS='${date}'    &{SITE_CARDS}
        Run Keyword And Continue On Failure    Frequency In Other Frame Should Be    LSRK    TOPOCENT    ${date}
    END
    [Teardown]    Teardown Load Image Test


Rest Frame Of All Spectral Types
    [Documentation]    With a redshift z, the frequency in the rest frame is higher by 1 + z, and the intensity is lower by the same factor.
    [Setup]    Setup Generated Image Test
    @{frequencies}=    Evaluate    [1e11 + 1e9 * channel for channel in range(4)]
    Load Spectral Cube    &{FREQUENCY_AXIS}    RESTFRQ=2.05E11    SPECSYS='LSRK'
    Click Element    ${{$REST_FRAME_SWITCH.replace('AXIS', 'x')}}
    Click Element    ${{$REST_FRAME_SWITCH.replace('AXIS', 'y')}}
    Select Spectral Option    data:testid:spectral-profiler-shift-mode-dropdown    Redshift (z)
    FOR    ${redshift}    IN    1    0.25
        # letters can get lost if the plot is drawn again at the same time
        Wait Until Keyword Succeeds    5x    0.3s    Type Redshift    ${redshift}
        FOR    ${kind}    ${unit}    IN    Frequency    GHz    Radio velocity    km/s    Optical velocity    km/s
        ...    Vacuum wavelength    mm    Air wavelength    um^2
            Select Spectral Option    ${COORDINATE_DROPDOWN}    ${kind} (${unit})
            ${expected}=    Convert Spectral Values    ${frequencies}    Frequency    Hz    ${kind}    ${unit}    ${2.05e11}    redshift=${redshift}
            Spectral Profile Should Be    x=${expected}    y=${{[1 / (1 + float($redshift))] * 4}}    x_label=${unit}    tolerance=1e-6
        END
    END
    # there is no rest frame for the number of a channel, so the correction of the x-axis is turned off
    Select Spectral Option    ${COORDINATE_DROPDOWN}    Channel
    Checkbox Should Not Be Selected    ${{$REST_FRAME_SWITCH.replace('AXIS', 'x')}}//input
    Spectral Profile Should Be    x=${{[0, 1, 2, 3]}}    y=${{[0.8] * 4}}
    [Teardown]    Teardown Load Image Test


Cursor Information Without Rest Frequency
    [Documentation]    This test fails because of an issue of CARTA: it shows a velocity of 299492.6658 km/s if there is no rest frequency.
    [Setup]    Setup Generated Image Test
    Load Spectral Cube    &{FREQUENCY_AXIS}    RESTFRQ=1.02E11    SPECSYS='LSRK'
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    Frequency (LSRK): 100.0000 GHz
    # 299792.458 * (1 - 100 / 102)
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    Velocity: 5878.2835 km/s
    Load Spectral Cube    &{FREQUENCY_AXIS}    SPECSYS='LSRK'
    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    Frequency (LSRK): 100.0000 GHz
    ${coordinates}=    Get List Items    ${COORDINATE_DROPDOWN}
    Should Not Contain    ${coordinates}    Radio velocity (km/s)
    Element Should Not Contain    ${VIEWER_CURSOR_INFO_BAR}    Velocity
    [Teardown]    Teardown Load Image Test


Cursor Information Of Wavelength
    [Documentation]    This test fails because of an issue of CARTA: a wavelength in m is shown with four decimal places, as "0.0000 m".
    [Setup]    Setup Generated Image Test
    Load Spectral Cube    CTYPE3='WAVE'    CRVAL3=5000.0    CRPIX3=1.0    CDELT3=10.0    CUNIT3='Angstrom'    SPECSYS='LSRK'
    Cursor Wavelength Should Be    5e-7
    Load Spectral Cube    CTYPE3='WAVE'    CRVAL3=5E-7    CRPIX3=1.0    CDELT3=1E-9    CUNIT3='m'    SPECSYS='LSRK'
    Cursor Wavelength Should Be    5e-7
    [Teardown]    Teardown Load Image Test


Velocity Axes Of AIPS Cubes
    [Documentation]    AIPS has its own names for velocity axes. FELO is the optical and VELO the radio velocity, and HEL, LSR or OBS is the reference frame. The
    ...                channels of FELO have equal steps in frequency. This test fails because of issues of CARTA: FELO-LSR and FELO-OBS are not used as
    ...                velocities, FELO-HEL neither if the header is long, VELO-HEL has no sky coordinates, and the optical velocities are up to 0.8 km/s off.
    [Setup]    Setup Generated Image Test
    # the numbers of the cube of the VLA that is the first file below, for generated cubes with 56 channels and a short header
    &{axis}=    Create Dictionary    CRVAL3=2260000.0    CDELT3=-10462.39258    CRPIX3=29.0    RESTFREQ=1420405752.0    EPOCH=2000.0
    @{generated}=    Create List
    FOR    ${type}    ${reference}    IN    FELO-HEL    2    FELO-LSR    1    VELO-HEL    258
        Create FITS File    ${TEST_FOLDER}/${type}.fits    -32    1.0 + np.indices(x.shape)[0]    60    50    56    &{SKY}    &{axis}    CTYPE3='${type}'    VELREF=${reference}
        Append To List    ${generated}    ${TEST_FOLDER}    ${type}.fits    ${type}    ${2260000.0}    ${-10462.39258}    ${29}    ${56}
    END
    FOR    ${folder}    ${name}    ${type}    ${velocity}    ${step}    ${reference_channel}    ${channels}    IN
    ...    ${VLA_FOLDER}    N520CD.NAT20.LMV.fits    FELO-HEL    ${2260000.0}    ${-10462.39258}    ${29}    ${56}
    ...    ${VLA_FOLDER}    N4038_LMV_cutout.fits    FELO-OBS    ${1937360.4375}    ${-5207.520996}    ${-9}    ${91}
    ...    @{generated}
        Load Image From Folder    ${folder}    ${name}    ${name}
        Run Keyword And Continue On Failure    Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    WCS:    message=${name} has no sky coordinates
        ${frequencies}=    Get Frequencies Of AIPS Axis    ${type}    ${velocity}    ${step}    ${reference_channel}    ${channels}
        Run Keyword And Continue On Failure    Spectral Axis Should Have Frequencies    ${name}    ${frequencies}    ${1420405752.0}
    END
    [Teardown]    Teardown Load Image Test


Rest Frequency In RESTFREQ Keyword
    [Documentation]    AIPS and other older programs write the rest frequency to RESTFREQ, and the FITS standard has the name RESTFRQ. Both must give the same axes and
    ...                the same mean velocities. This test fails because of an issue of CARTA: RESTFREQ is only used for the cursor info. The spectral profile of a cube
    ...                in frequency cannot be shown in velocity and the other way round, and the image of the mean velocity is in Hz.
    [Setup]    Setup Generated Image Test
    # the line has its maximum near the channel 20, and moves by 0.1 channels per pixel
    ${line}=    Set Variable    np.exp(-(np.indices(x.shape)[0] - 20 - 0.1 * (x - 30)) ** 2 / 20)
    &{frequency_axis}=    Create Dictionary    CTYPE3='FREQ'    CRVAL3=1.41E9    CRPIX3=1.0    CDELT3=48000.0    CUNIT3='Hz'    SPECSYS='LSRK'
    &{velocity_axis}=    Create Dictionary    CTYPE3='VRAD'    CRVAL3=2200000.0    CRPIX3=1.0    CDELT3=-10000.0    CUNIT3='m/s'    SPECSYS='LSRK'
    ${from_frequency}=    Evaluate    [1.41e9 + 48000 * channel for channel in range(56)]
    ${from_velocity}=    Evaluate    [1420405752 * (1 - (2.2e6 - 1e4 * channel) / 299792458) for channel in range(56)]
    # the mean velocity in km/s, where "a" has the pixels
    ${velocity}=    Set Variable    299792.458 * (1 - (1.41e9 + 48000 * np.indices(a.shape)[0]) / 1420405752)
    ${mean_velocity}=    Set Variable    (a * ${velocity}).sum(axis=0) / a.astype(float).sum(axis=0)
    @{keywords}=    Create List    RESTFRQ    RESTFREQ
    FOR    ${keyword}    IN    @{keywords}
        Create FITS File    ${TEST_FOLDER}/${keyword}_velocity.fits    -32    ${line}    60    50    56    &{SKY}    &{velocity_axis}    ${keyword}=1420405752.0
        Create FITS File    ${TEST_FOLDER}/${keyword}_frequency.fits    -32    ${line}    60    50    56    &{SKY}    &{frequency_axis}    ${keyword}=1420405752.0
        FOR    ${name}    ${frequencies}    ${text}    IN    ${keyword}_velocity.fits    ${from_velocity}    Frequency: 1409.9822 MHz
        ...    ${keyword}_frequency.fits    ${from_frequency}    Velocity: 2196.2499 km/s
            Load Generated Image    ${name}
            Element Should Contain    ${VIEWER_CURSOR_INFO_BAR}    ${text}
            Run Keyword And Continue On Failure    Spectral Axis Should Have Frequencies    ${name}    ${frequencies}    ${1420405752.0}
        END
    END
    # the mean velocity of the cube in frequency
    FOR    ${keyword}    IN    @{keywords}
        ${name}=    Set Variable    ${keyword}_frequency.fits
        Load Generated Image    ${name}
        Click Element    id:SpectralProfilerButton
        # the tooltip of the button can cover the widget
        Move Mouse Off The Plots
        Open Moment Generator
        ${value}=    Get Element Attribute    ${MOMENT_TAB}//input[@placeholder="Rest frequency"]    value
        Run Keyword And Continue On Failure    Should Be Equal    ${value}    1.420405752    msg=The rest frequency of ${keyword}
        Select Moments    weighted_coord
        Generate Moments
        Wait Until Element Contains    ${VIEWER_TAB_TITLE}    ${name}.moment.weighted_coord
        Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
        Click Element    id:StatisticsWidgetButton
        @{expected}=    Get Statistics Of Pixels    ${mean_velocity}    km/s    a=${TEST_FOLDER}/${name}
        Run Keyword And Continue On Failure    Statistics Should Be    @{expected}    tolerance=1e-4
        Click Element    data:testid:stats-0-header-close-button
    END
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Load Spectral Cube
    [Documentation]    Create and load a cube with four channels. Open the settings of the spectral profiler for the first one.
    [Arguments]    &{cards}
    ${index}=    Evaluate    len(os.listdir($TEST_FOLDER))    modules=os
    Create FITS File    ${TEST_FOLDER}/cube_${index}.fits    -32    1.0 + 0 * x    60    50    4    &{SKY}    &{cards}
    Load Generated Image    cube_${index}.fits
    IF    ${index}    Move Cursor To Edge Of Image    ELSE    Open Spectral Profiler

Select Spectral Option
    [Documentation]    Select an option. "(Native WCS)" follows the label of the type in the header.
    [Arguments]    ${dropdown}    ${label}
    Set Selenium Speed    0
    ${options}=    Get List Items    ${dropdown}
    ${matching}=    Evaluate    [option for option in $options if option in ($label, $label + ' (Native WCS)')]
    Should Not Be Empty    ${matching}    msg="${label}" is not in the list ${options}
    Select From List By Label    ${dropdown}    ${matching}[0]
    Set Selenium Speed    ${DELAY}

Spectral Systems Should Be
    [Arguments]    @{expected}
    ${systems}=    Get List Items    ${SYSTEM_DROPDOWN}
    Lists Should Be Equal    ${systems}    ${expected}    ignore_order=True

Frequency In Other Frame Should Be
    [Documentation]    Convert the frequencies of the cube to another reference frame. The date is only needed for the topocentric one.
    [Arguments]    ${system}    ${new_system}    ${date}=${None}
    Select Spectral Option    ${COORDINATE_DROPDOWN}    Frequency (GHz)
    Select Spectral Option    ${SYSTEM_DROPDOWN}    ${new_system}
    ${expected}=    Create List
    FOR    ${frequency}    IN    100    101    102    103
        ${value}=    Convert Reference Frame    ${frequency}    ${system}    ${new_system}    270    30    ${date}    ${SITE}
        Append To List    ${expected}    ${value}
    END
    # 0.03 km/s
    Spectral Profile Should Be    x=${expected}    x_label=[${new_system}] Frequency (GHz)    tolerance=1e-7

Type Redshift
    [Arguments]    ${redshift}
    Fill Input Field    data:testid:spectral-profiler-redshift-input    ${redshift}
    Sleep    0.3
    Element Attribute Value Should Be    data:testid:spectral-profiler-redshift-input    value    ${redshift}

Cursor Wavelength Should Be
    [Documentation]    Compare the wavelength next to the cursor, which can be in any unit, with a value in m.
    [Arguments]    ${expected}
    ${text}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
    ${value}    ${unit}=    Evaluate    re.search(r'wavelength \\(LSRK\\): (\\S+) (\\w+)', $text).groups()    modules=re
    ${wavelength}=    Evaluate    float($value) * {'m': 1, 'mm': 1e-3, 'um': 1e-6, 'nm': 1e-9, 'Angstrom': 1e-10}[$unit]
    Numbers Should Be Close    ${{[$wavelength]}}    ${{[$expected]}}    1e-3

Get Frequencies Of AIPS Axis
    [Documentation]    Return the frequencies of all channels in Hz. The velocity and the step in m/s belong to the reference channel. The values are the same as
    ...                the ones of WCSLIB.
    [Arguments]    ${type}    ${velocity}    ${step}    ${reference_channel}    ${channels}    ${rest_frequency}=${1420405752.0}
    ${beta}=    Evaluate    ${velocity} / 299792458
    IF    $type.startswith('FELO')
        ${frequency}=    Evaluate    ${rest_frequency} / (1 + ${beta})
        ${width}=    Evaluate    -${step} / 299792458 * ${rest_frequency} / (1 + ${beta}) ** 2
    ELSE
        ${frequency}=    Evaluate    ${rest_frequency} * (1 - ${beta})
        ${width}=    Evaluate    -${step} / 299792458 * ${rest_frequency}
    END
    RETURN    ${{[$frequency + $width * (channel + 1 - $reference_channel) for channel in range($channels)]}}

Spectral Axis Should Have Frequencies
    [Documentation]    Check the x axis of the spectral profile in three conventions. The optical velocities may be off by 0.01 km/s.
    [Arguments]    ${name}    ${frequencies}    ${rest_frequency}
    Open Spectral Profiler
    ${optical}=    Convert Spectral Values    ${frequencies}    Frequency    Hz    Optical velocity    km/s    ${rest_frequency}
    ${radio}=    Convert Spectral Values    ${frequencies}    Frequency    Hz    Radio velocity    km/s    ${rest_frequency}
    FOR    ${label}    ${expected}    ${tolerance}    IN    Optical velocity (km/s)    ${optical}    5e-6    Radio velocity (km/s)    ${radio}    5e-6
    ...    Frequency (GHz)    ${{[frequency / 1e9 for frequency in $frequencies]}}    3e-8
        Select Spectral Option    ${COORDINATE_DROPDOWN}    ${label}
        Spectral Profile Should Be    x=${expected}    x_label=${label}    tolerance=${tolerance}
    END
    [Teardown]    Close Spectral Profiler And Settings

Close Spectral Profiler And Settings
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
