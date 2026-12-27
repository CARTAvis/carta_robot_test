*** Settings ***
Documentation     Test conversions of wcs
Resource          ../resource.robot
Library           ../utilities/ConversionLibrary.py
Library           ../utilities/FitsLibrary.py


*** Variables ***
# an image of 120 x 100 pixels with a width of 0.5 arcsec. The coordinates are 150, 40 at the pixel 60, 50
&{HEADER}    CTYPE1='RA---SIN'    CRVAL1=150.0    CRPIX1=61.0    CUNIT1='deg'    CTYPE2='DEC--SIN'    CRVAL2=40.0    CRPIX2=51.0    CUNIT2='deg'
...    BUNIT='Jy/beam'
&{SCALE}    CDELT1=-0.000138888888889    CDELT2=0.000138888888889
${REGION_DIALOG}    //*[@data-testid="region-dialog"]
${X_WCS}    (${REGION_DIALOG}//input[@placeholder="X WCS coordinate"])[1]
${Y_WCS}    (${REGION_DIALOG}//input[@placeholder="Y WCS coordinate"])[1]


*** Test Cases ***
WCS Conversion from FK5 J2000
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Click Element    data:testid:online-data-query-dialog-button
    # check initial coordinate in AUTO (FK5)
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    17:56:21.2831398356
    Should Be Equal As Strings    ${y_coord}    -21:57:22.3856536834
    # switch to Ecliptic
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[2]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    269.1545027510
    Should Be Equal As Strings    ${y_coord}    1.4803885501
    # switch to FK4
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[3]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    17:53:20.5714838115
    Should Be Equal As Strings    ${y_coord}    -21:56:59.8770223606
    # switch to FK5
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[4]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    17:56:21.2831398356
    Should Be Equal As Strings    ${y_coord}    -21:57:22.3856536834 
    # switch to Galactic
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[5]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    7.2369196314
    Should Be Equal As Strings    ${y_coord}    1.4895372987
    # switch to ICRS
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[6]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    17:56:21.2813601233
    Should Be Equal As Strings    ${y_coord}    -21:57:22.4054064313
    [Teardown]    Kill carta_backend And Close Browser


WCS Conversion from Galactic
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    model_imregrid_galactic.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    data:testid:online-data-query-dialog-button
    # check initial coordinate in AUTO (GAL)
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    84.2007267086
    Should Be Equal As Strings    ${y_coord}    -19.7102272277
    # switch to Ecliptic
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[2]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    345.1884844745
    Should Be Equal As Strings    ${y_coord}    39.1064677066
    # switch to FK4
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[3]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    21:57:48.5633392682
    Should Be Equal As Strings    ${y_coord}    29:44:48.5313454438
    # switch to FK5
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[4]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    22:00:03.0045335688
    Should Be Equal As Strings    ${y_coord}    29:59:14.0468892630
    # switch to Galactic
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[5]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    84.2007267086
    Should Be Equal As Strings    ${y_coord}    -19.7102272277
    # switch to ICRS
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[6]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    22:00:03.0025187998
    Should Be Equal As Strings    ${y_coord}    29:59:14.0290612027
    
    # test workspace
    Test Workspace Snapshot
    [Teardown]    Kill carta_backend And Close Browser


WCS Conversion from FK4 B1950
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    binary_FK4.fits
    Click Element    data:testid:online-data-query-dialog-button
    # check initial coordinate in AUTO (FK4)
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    9:57:20.2590863020
    Should Be Equal As Strings    ${y_coord}    10:14:24.2946741144
    # switch to Ecliptic
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[2]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    148.5878560640
    Should Be Equal As Strings    ${y_coord}    -2.0945812049
    # switch to FK4
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[3]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    9:57:20.2590863020
    Should Be Equal As Strings    ${y_coord}    10:14:24.2946741144
    # switch to FK5
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[4]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    10:00:00.0337629953
    Should Be Equal As Strings    ${y_coord}    9:59:59.4987492977
    # switch to Galactic
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[5]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    227.5431304534
    Should Be Equal As Strings    ${y_coord}    46.1911215465
    # switch to ICRS
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-4"]/li[6]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    10:00:00.0323854281
    Should Be Equal As Strings    ${y_coord}    9:59:59.5165800984
    [Teardown]    Kill carta_backend And Close Browser


WCS Conversion from ICRS
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Click Element    data:testid:online-data-query-dialog-button
    # check initial coordinate in AUTO (ICRS)
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    18:20:21.0138848648
    Should Be Equal As Strings    ${y_coord}    -16:12:10.2000000158
    # switch to Ecliptic
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Sleep    0.2
    # not sure why the listbox id changes to listbox-5 here 
    Click Element    //*[@id="listbox-5"]/li[2]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    274.9233616872
    Should Be Equal As Strings    ${y_coord}    7.1495470092
    # switch to FK4
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-5"]/li[3]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    18:17:27.8654359548
    Should Be Equal As Strings    ${y_coord}    -16:13:32.8026574804
    # switch to FK5
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-5"]/li[4]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    18:20:21.0155529367
    Should Be Equal As Strings    ${y_coord}    -16:12:10.1793714447
    # switch to Galactic
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-5"]/li[5]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    15.0187522929
    Should Be Equal As Strings    ${y_coord}    -0.6683380389
    # switch to ICRS
    Click Element    ${ONLINE_DATA_QUERY_WCS_DROPDOWN}
    Click Element    //*[@id="listbox-5"]/li[6]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    Should Be Equal As Strings    ${x_coord}    18:20:21.0138848648
    Should Be Equal As Strings    ${y_coord}    -16:12:10.2000000158
    [Teardown]    Kill carta_backend And Close Browser


Region Dialog WCS Conversion from FK5 J2000
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    # create a point region
    Click Element    data:testid:point-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    # open region dialog
    Double Click Element    ${VIEWER_DIV}
    # check initial coordinate in AUTO (FK5 J2000)
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    17:56:21.2886455617
    Should Be Equal As Strings    ${y_coord}    -21:57:23.2792706952
    Should Be Equal As Strings    ${image_coord}    Image: (213.968 px, 197.628 px)
    # switch to Ecliptic
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[2]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    269.1545256058
    Should Be Equal As Strings    ${y_coord}    1.4801404628
    Should Be Equal As Strings    ${image_coord}    Image: (213.968 px, 197.628 px)
    # switch to FK4
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[3]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    17:53:20.5766527698
    Should Be Equal As Strings    ${y_coord}    -21:57:00.7710279818
    Should Be Equal As Strings    ${image_coord}    Image: (213.968 px, 197.628 px)
    # switch to FK5
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[4]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    17:56:21.2886455617
    Should Be Equal As Strings    ${y_coord}    -21:57:23.2792706952
    Should Be Equal As Strings    ${image_coord}    Image: (213.968 px, 197.628 px)
    # switch to Galactic
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[5]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    7.2367156081
    Should Be Equal As Strings    ${y_coord}    1.4893942185
    Should Be Equal As Strings    ${image_coord}    Image: (213.968 px, 197.628 px)
    # switch to ICRS
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[6]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    17:56:21.2868658464
    Should Be Equal As Strings    ${y_coord}    -21:57:23.2990234469
    Should Be Equal As Strings    ${image_coord}    Image: (213.968 px, 197.628 px)
    # switch to IMAGE
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[7] 
    Element Should Be Disabled    //*[@id="numericInput-3"]
    Element Should Be Disabled    //*[@id="numericInput-4"]
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${image_coord}    Image: (213.968 px, 197.628 px)
    # switch to IMAGE input options
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[1]/label[1]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-6"]    value    
    Should Be Equal As Strings    ${x_coord}    213.968085106383
    Should Be Equal As Strings    ${y_coord}    197.62765957446808
    [Teardown]    Kill carta_backend And Close Browser


Region Dialog WCS Conversion from Galactic
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    model_imregrid_galactic.fits
    # create a point region
    Click Element    data:testid:point-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    # open region dialog
    Double Click Element    ${VIEWER_DIV}
    # check initial coordinate in AUTO (GAL)
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    84.4050393062
    Should Be Equal As Strings    ${y_coord}    -21.9219635221
    Should Be Equal As Strings    ${image_coord}    Image: (1763.628 px, 1470.323 px)
    # switch to Ecliptic
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[2]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    346.0725092853
    Should Be Equal As Strings    ${y_coord}    36.9984318682
    Should Be Equal As Strings    ${image_coord}    Image: (1763.628 px, 1470.323 px)
    # switch to FK4
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[3]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    22:04:53.9370055236
    Should Be Equal As Strings    ${y_coord}    28:09:29.8874768605
    Should Be Equal As Strings    ${image_coord}    Image: (1763.628 px, 1470.323 px)
    # switch to FK5
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[4]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    22:07:10.5696037016
    Should Be Equal As Strings    ${y_coord}    28:24:10.6539950159
    Should Be Equal As Strings    ${image_coord}    Image: (1763.628 px, 1470.323 px)
    # switch to Galactic
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[5]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    84.4050393062
    Should Be Equal As Strings    ${y_coord}    -21.9219635221
    Should Be Equal As Strings    ${image_coord}    Image: (1763.628 px, 1470.323 px)
    # switch to ICRS
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[6]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    22:07:10.5675998673
    Should Be Equal As Strings    ${y_coord}    28:24:10.6365700164
    Should Be Equal As Strings    ${image_coord}    Image: (1763.628 px, 1470.323 px)
    
    # test workspace
    Test Workspace Snapshot
    
    # switch to IMAGE
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[7]
    Element Should Be Disabled    //*[@id="numericInput-11"]    # numericInput id has been changed after workspace restoration
    Element Should Be Disabled    //*[@id="numericInput-12"]    # numericInput id has been changed after workspace restoration
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${image_coord}    Image: (1763.628 px, 1470.323 px)
    # switch to IMAGE input options
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[1]/label[1]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-16"]    value    # numericInput id has been changed after workspace restoration
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-17"]    value    # numericInput id has been changed after workspace restoration
    Should Be Equal As Strings    ${x_coord}    1763.6276595744675
    Should Be Equal As Strings    ${y_coord}    1470.322695035461
    [Teardown]    Kill carta_backend And Close Browser


Region Dialog WCS Conversion from FK4 B1950
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    binary_FK4.fits
    # create a point region
    Click Element    data:testid:point-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    # open region dialog
    Double Click Element    ${VIEWER_DIV}
    # check initial coordinate in AUTO (FK4 B1950)
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    9:57:21.4629108422
    Should Be Equal As Strings    ${y_coord}    10:10:56.9422469881
    Should Be Equal As Strings    ${image_coord}    Image: (2487.727 px, 2298.148 px)
    # switch to Ecliptic
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[2]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    148.6122318595
    Should Be Equal As Strings    ${y_coord}    -2.1470076186
    Should Be Equal As Strings    ${image_coord}    Image: (2487.727 px, 2298.148 px)
    # switch to FK4
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[3]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    9:57:21.4629108422
    Should Be Equal As Strings    ${y_coord}    10:10:56.9422469881
    Should Be Equal As Strings    ${image_coord}    Image: (2487.727 px, 2298.148 px)
    # switch to FK5
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[4]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    10:00:01.2017165463
    Should Be Equal As Strings    ${y_coord}    9:56:32.1024407761
    Should Be Equal As Strings    ${image_coord}    Image: (2487.727 px, 2298.148 px)
    # switch to Galactic
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[5]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    227.6192320001
    Should Be Equal As Strings    ${y_coord}    46.1673447687
    Should Be Equal As Strings    ${image_coord}    Image: (2487.727 px, 2298.148 px)
    # switch to ICRS
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[6]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    10:00:01.2003381203
    Should Be Equal As Strings    ${y_coord}    9:56:32.1202704993
    Should Be Equal As Strings    ${image_coord}    Image: (2487.727 px, 2298.148 px)
    # switch to IMAGE
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[7]
    Element Should Be Disabled    //*[@id="numericInput-3"]
    Element Should Be Disabled    //*[@id="numericInput-4"]
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${image_coord}    Image: (2487.727 px, 2298.148 px)
    # switch to IMAGE input options
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[1]/label[1]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-6"]    value    
    Should Be Equal As Strings    ${x_coord}    2487.72695035461
    Should Be Equal As Strings    ${y_coord}    2298.147754137116
    [Teardown]    Kill carta_backend And Close Browser



Region Dialog WCS Conversion from ICRS
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    # create a point region
    Click Element    data:testid:point-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    # open region dialog
    Double Click Element    ${VIEWER_DIV}
    # check initial coordinate in AUTO (ICRS)
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    18:20:21.0926658316
    Should Be Equal As Strings    ${y_coord}    -16:12:23.4387694842
    Should Be Equal As Strings    ${image_coord}    Image: (316.663 px, 366.403 px)
    # switch to Ecliptic
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[2]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    274.9235474053
    Should Be Equal As Strings    ${y_coord}    7.1458606916
    Should Be Equal As Strings    ${image_coord}    Image: (316.663 px, 366.403 px)
    # switch to FK4
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[3]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    18:17:27.9395890808
    Should Be Equal As Strings    ${y_coord}    -16:13:46.0469787537
    Should Be Equal As Strings    ${image_coord}    Image: (316.663 px, 366.403 px)
    # switch to FK5
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[4]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    18:20:21.0943339351
    Should Be Equal As Strings    ${y_coord}    -16:12:23.4181408712
    Should Be Equal As Strings    ${image_coord}    Image: (316.663 px, 366.403 px)
    # switch to Galactic
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[5]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    15.0156576674
    Should Be Equal As Strings    ${y_coord}    -0.6703498775
    Should Be Equal As Strings    ${image_coord}    Image: (316.663 px, 366.403 px)
    # switch to ICRS
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[6]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-3"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-4"]    value
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${x_coord}    18:20:21.0926658316
    Should Be Equal As Strings    ${y_coord}    -16:12:23.4387694842
    Should Be Equal As Strings    ${image_coord}    Image: (316.663 px, 366.403 px)
    # switch to IMAGE
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[2]/select/option[7]
    Element Should Be Disabled    //*[@id="numericInput-3"]
    Element Should Be Disabled    //*[@id="numericInput-4"]
    ${image_coord} =    Get Text   //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[3]/div/span[3]    
    Should Be Equal As Strings    ${image_coord}    Image: (316.663 px, 366.403 px)
    # switch to IMAGE input options
    Click Element    //*[@id="bp6-tab-panel_regionDialogTabs_0"]/div/div[2]/div/div/div[1]/label[1]
    ${x_coord} =    Get Element Attribute    //*[@id="numericInput-5"]    value
    ${y_coord} =    Get Element Attribute    //*[@id="numericInput-6"]    value    
    Should Be Equal As Strings    ${x_coord}    316.6631205673759
    Should Be Equal As Strings    ${y_coord}    366.403073286052
    [Teardown]    Kill carta_backend And Close Browser

WCS Sexagesimal to Degree
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    # enable the image viewer settings dialog
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Click Element    id:bp6-tab-title_imageViewSettingsTabs_Numbers
    # customize to show degrees
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Numbers"]/div/div/div/div[5]/div
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Numbers"]/div/div/div/div[6]/div/div[1]/div/div/select/option[3]
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Numbers"]/div/div/div/div[6]/div/div[2]/div/div/select/option[3]
    # close the image viewer settings dialog
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    # update cursor position
    Mouse Over    ${VIEWER_DIV}
    # check text in cursor info bar
    Element Text Should Be    ${VIEWER_CURSOR_INFO_BAR}    WCS: (269.08870, -21.95647); Image: (214, 198); Value: 1.35843 Jy/beam.km/s ; Polarization: Stokes I

    # test workspace
    Test Workspace Snapshot
    [Teardown]    Kill carta_backend And Close Browser


WCS Degree to Sexagesimal
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    model_imregrid_galactic.fits
    # enable the image viewer settings dialog
    Click Element    ${VIEWER_SETTINGS_DIALOG}
    Click Element    id:bp6-tab-title_imageViewSettingsTabs_Numbers
    # customize to show degrees
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Numbers"]/div/div/div/div[5]/div
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Numbers"]/div/div/div/div[6]/div/div[1]/div/div/select/option[1]
    Click Element    //*[@id="bp6-tab-panel_imageViewSettingsTabs_Numbers"]/div/div/div/div[6]/div/div[2]/div/div/select/option[2]
    # close the image viewer settings dialog
    Click Element    ${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}
    # update cursor position
    Mouse Over    ${VIEWER_DIV}
    # check text in cursor info bar
    Element Text Should Be    ${VIEWER_CURSOR_INFO_BAR}    WCS: (5:37:37, -21:55:19); Image: (1764, 1470); Value: 0.0 Jy/beam
    [Teardown]    Kill carta_backend And Close Browser


Coordinates In All Sky Systems
    [Documentation]    Convert the coordinates of a point region from each system of an image to all systems.
    [Setup]    Setup Generated Image Test
    # the system, and its entries in the header. Without RADESYS it is ICRS
    @{images}=    Evaluate    [("ICRS", {"RADESYS": "'ICRS'"}), ("ICRS", {}), ("FK5", {"RADESYS": "'FK5'", "EQUINOX": 2000.0}), ("FK4", {"RADESYS": "'FK4'", "EQUINOX": 1950.0}), ("FK5 J2010", {"RADESYS": "'FK5'", "EQUINOX": 2010.0}), ("Galactic", {"CTYPE1": "'GLON-SIN'", "CTYPE2": "'GLAT-SIN'"}), ("Ecliptic", {"CTYPE1": "'ELON-SIN'", "CTYPE2": "'ELAT-SIN'"})]
    FOR    ${index}    ${image}    IN ENUMERATE    @{images}
        ${cards}=    Evaluate    {**$HEADER, **$SCALE, **$image[1]}
        Create FITS File    ${TEST_FOLDER}/sky_${index}.fits    -32    x    120    100    &{cards}
        Load Generated Image    sky_${index}.fits
        Create Point Region At Reference Pixel
        FOR    ${system}    IN    Auto    ICRS    FK5    FK4    Galactic    Ecliptic
            Select Sky System    ${system}
            # FK5 has the equinox of the image
            ${target}=    Evaluate    $image[0] if $system == 'Auto' or $image[0].startswith($system) else $system
            ${expected}=    Convert Sky Coordinates    150    40    ${image}[0]    ${target}
            ${longitude}    ${latitude}=    Get World Coordinates
            Sky Coordinates Should Be Close    ${longitude}    ${latitude}    ${expected}    tolerance=0.1
        END
        Click Element    data:testid:region-dialog-header-close-button
    END
    [Teardown]    Teardown Load Image Test


Region Position Typed In World Coordinates
    [Setup]    Setup Generated Image Test
    Load Rotated Image    0
    Create Point Region At Reference Pixel
    Typed Position Should Be    150.004    40.003    ICRS    rotation=0
    Typed Position Should Be    149.997    39.998    ICRS    rotation=0
    # pixels of 0.5 x 1 arcsec
    Load Rotated Image    0    CDELT2=0.000277777777778
    Create Point Region At Reference Pixel
    Typed Position Should Be    150.004    40.003    ICRS    rotation=0    scale=${{[0.5, 1]}}
    Load Rotated Image    180
    Create Point Region At Reference Pixel
    Typed Position Should Be    150.004    40.003    ICRS    rotation=180
    Load Rotated Image    30
    Create Point Region At Reference Pixel
    Typed Position Should Be    150.004    40.003    ICRS    rotation=30
    FOR    ${system}    IN    FK5    FK4    Galactic    Ecliptic
        Typed Position Should Be    149.997    40.002    ${system}    rotation=30
        Typed Position Should Be    150.003    39.998    ${system}    rotation=30
    END
    [Teardown]    Teardown Load Image Test


Region Size In Angular Units
    [Setup]    Setup Generated Image Test
    # pixels of 0.5 x 1 arcsec
    Load Rotated Image    0    CDELT2=0.000277777777778
    Create Rectangle Region    60    50    20    10
    Open Region Dialog From Region List    2
    Click Element    ${REGION_DIALOG}//label[normalize-space()="World"]
    Region Size Should Be    10    10
    # the text, and the size in arcsec. Without a unit it is in arcsec
    FOR    ${text}    ${size}    IN    15"    15    0.5'    30    0.005deg    18    0.003 deg    10.8    12    12    7.25    7.25
        Type In Region Dialog    ${REGION_DIALOG}//input[@placeholder="Width"]    ${text}
        Region Size Should Be    ${size}    10
    END
    Type In Region Dialog    ${REGION_DIALOG}//input[@placeholder="Height"]    0.3'
    Region Size Should Be    7.25    18
    # the size in pixels is converted too
    Click Element    ${REGION_DIALOG}//label[normalize-space()="Image"]
    Type In Region Dialog    ${REGION_DIALOG}//input[@placeholder="Width"]    26
    Type In Region Dialog    ${REGION_DIALOG}//input[@placeholder="Height"]    8
    Click Element    ${REGION_DIALOG}//label[normalize-space()="World"]
    Region Size Should Be    13    8
    [Teardown]    Teardown Load Image Test


Invalid Coordinates And Sizes Of Region
    [Documentation]    The region must not change, and the old value must come back.
    [Setup]    Setup Generated Image Test
    Load Rotated Image    0
    Create Rectangle Region    60    50    20    10
    Open Region Dialog From Region List    2
    Click Element    ${REGION_DIALOG}//label[normalize-space()="World"]
    FOR    ${input}    ${text}    IN
    ...    ${X_WCS}    abc    ${X_WCS}    10:00    ${X_WCS}    150.001    ${X_WCS}    10:00:01:00
    ...    ${Y_WCS}    abc    ${Y_WCS}    40:00:75    ${Y_WCS}    40:61:00    ${Y_WCS}    40.001
    ...    ${REGION_DIALOG}//input[@placeholder="Width"]    abc    ${REGION_DIALOG}//input[@placeholder="Width"]    -3"
    ...    ${REGION_DIALOG}//input[@placeholder="Width"]    0    ${REGION_DIALOG}//input[@placeholder="Height"]    20 parsec
        ${old_value}=    Get Value    ${input}
        Type In Region Dialog    ${input}    ${text}
        ${value}=    Get Value    ${input}
        Should Be Equal    ${value}    ${old_value}    msg=The value after "${text}" is wrong
        Region Position Should Be    60    50
        Region Size Should Be    10    5
    END
    # valid ones still work
    Type In Region Dialog    ${Y_WCS}    40:00:05
    Region Position Should Be    60    60
    [Teardown]    Teardown Load Image Test


Region Position Typed In Image Rotated By 90 Degrees
    [Documentation]    This test fails because of an issue of CARTA: a new x coordinate is ignored if only the position along the y axis
    ...                changes, and the same for y. "Region Position Typed In World Coordinates" has the same check for other angles.
    [Setup]    Setup Generated Image Test
    Load Rotated Image    90
    Create Point Region At Reference Pixel
    Typed Position Should Be    150.004    40.003    ICRS    rotation=90
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Load Rotated Image
    [Documentation]    Create and load an image in ICRS. The north is rotated clockwise from the y axis.
    [Arguments]    ${rotation}    &{changes}
    ${is_open}=    Run Keyword And Return Status    Page Should Contain Element    ${REGION_DIALOG}
    IF    ${is_open}    Click Element    data:testid:region-dialog-header-close-button
    ${index}=    Evaluate    len(os.listdir($TEST_FOLDER))    modules=os
    ${cards}=    Evaluate    {**$HEADER, **$SCALE, "RADESYS": "'ICRS'", **$changes}
    ${cos}    ${sin}=    Evaluate    [f'{function(math.radians(${rotation})):.12f}' for function in (math.cos, math.sin)]    modules=math
    ${minus_sin}=    Evaluate    f'{-float($sin):.12f}'
    &{matrix}=    Create Dictionary    PC1_1=${cos}    PC1_2=${minus_sin}    PC2_1=${sin}    PC2_2=${cos}
    Create FITS File    ${TEST_FOLDER}/rotated_${index}.fits    -32    x    120    100    &{cards}    &{matrix}
    Load Generated Image    rotated_${index}.fits

Create Point Region At Reference Pixel
    [Documentation]    Create a point region at 60, 50, and leave its dialog open with world coordinates.
    Create Point Region    60    50
    Open Region Dialog From Region List    2
    Click Element    ${REGION_DIALOG}//label[normalize-space()="World"]
    Wait Until Page Contains Element    ${X_WCS}

Select Sky System
    [Arguments]    ${system}
    Set Selenium Speed    0
    Select From List By Label    ${REGION_DIALOG}//*[contains(@class, "coordinate-panel")]//select    ${system}
    Set Selenium Speed    ${DELAY}

Get World Coordinates
    ${values}=    Execute Javascript    return ['X', 'Y'].map(axis => document.querySelector(`[data-testid="region-dialog"] input[placeholder="\${axis} WCS coordinate"]`).value);
    RETURN    ${values}

Type In Region Dialog
    [Arguments]    ${input}    ${text}
    Clear Input Field    ${input}
    Press Keys    None    ${text}    TAB
    Sleep    0.3

Typed Position Should Be
    [Documentation]    Type the coordinates of a direction, which is given in degrees in ICRS, in another system.
    [Arguments]    ${longitude}    ${latitude}    ${system}    ${rotation}    ${scale}=${{[0.5, 0.5]}}
    Select Sky System    ${system}
    ${coordinates}=    Convert Sky Coordinates    ${longitude}    ${latitude}    ICRS    ${system}
    ${x_text}    ${y_text}=    Format Sky Coordinates    ${coordinates}[0]    ${coordinates}[1]    ${system}
    Type In Region Dialog    ${X_WCS}    ${x_text}
    Type In Region Dialog    ${Y_WCS}    ${y_text}
    ${x}    ${y}=    Get Pixel At Sky Offset    ${longitude}    ${latitude}    ${{[150, 40]}}    ${{[60, 50]}}    ${scale}    ${rotation}
    Region Position Should Be    ${x}    ${y}

Region Position Should Be
    [Documentation]    Compare the center in pixels, which is shown next to the world coordinates.
    [Arguments]    ${x}    ${y}
    ${text}=    Get Text    (${REGION_DIALOG}//*[contains(@class, "info-string")])[1]
    ${position}=    Evaluate    [float(value) for value in re.search(r'\\((\\S+) px, (\\S+) px\\)', $text).groups()]    modules=re
    # 0.1 arcsec
    Values Should Match    ${position}    ${{[$x, $y]}}    0.2

Region Size Should Be
    [Documentation]    Compare the size in arcsec.
    [Arguments]    ${width}    ${height}
    ${actual}=    Create List
    FOR    ${name}    IN    Width    Height
        ${value}=    Get Value    ${REGION_DIALOG}//input[@placeholder="${name}"]
        Should End With    ${value}    "
        Append To List    ${actual}    ${{$value[:-1]}}
    END
    Values Should Match    ${actual}    ${{[$width, $height]}}    1e-3
