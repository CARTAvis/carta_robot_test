*** Settings ***
Documentation     Check the features in the statistics widget.
...               The tests expect that all extra statistics are enabled in the preferences of the user (Preferences > Statistics).
...               The preferences are shared by the test suites that run in parallel, so do not change them here.
Resource          ../resource.robot


*** Variables ***
# Set in the tests with Set Test Variable. The defaults are None instead of empty, so that a
# teardown after a failed setup changes nothing
${USER_HOME}    ${None}
${PRIVATE_HOME}    ${None}
# the key of the workspace that a test saves
${KEY}    ${None}

# MedAbsDevMed as a CARTA.StatsType value, which is how the preference is saved
@{MAD_STATISTICS}    ${20}
${QUANTILE_CHECKBOX}    Median, Q1, Q3, Quartile (Q3-Q1)
${MAD_CHECKBOX}    MedAbsDevMed

# names of the rows of an image without a beam
@{STANDARD_ROWS}    NumPixels    Sum    FluxDensity    Mean    StdDev    Min    Max    Extrema    RMS    SumSq
@{QUANTILE_ROWS}    Median    Q1    Q3    Quartile (Q3-Q1)

# image_IQU.fits, computed from the pixel values in the file. The region covers the central 5 x 5 pixels
@{IMAGE_CHANNEL_0}    NumPixels=1.21e+2 pixel(s)    Sum=1.260121268267e+1 Jy/pixel    FluxDensity=1.260121268267e+1 Jy
...    Mean=1.041422535758e-1 Jy/pixel    StdDev=9.149344986510e-1 Jy/pixel    Min=-2.039603441954e-1 Jy/pixel
...    Max=1.003138160706e+1 Jy/pixel    Extrema=1.003138160706e+1 Jy/pixel    RMS=9.170782526755e-1 Jy/pixel
...    SumSq=1.017649351052e+2 (Jy/pixel)^2
@{IMAGE_CHANNEL_0_QUANTILES}    Median=3.526239469647e-2 Jy/pixel    Q1=-4.976277425885e-2 Jy/pixel
...    Q3=1.042939200997e-1 Jy/pixel    Quartile (Q3-Q1)=1.540566943586e-1 Jy/pixel
@{IMAGE_CHANNEL_0_MAD}    MedAbsDevMed=7.322302088141e-2 Jy/pixel
@{IMAGE_CHANNEL_1}    NumPixels=1.21e+2 pixel(s)    Sum=9.204025726067e+0 Jy/pixel    StdDev=9.212417010525e-1 Jy/pixel    Median=8.116722456180e-4 Jy/pixel
@{IMAGE_CHANNEL_359}    NumPixels=1.21e+2 pixel(s)    Sum=9.742152462248e+0 Jy/pixel    StdDev=9.220574029099e-1 Jy/pixel    Median=-4.330825991929e-3 Jy/pixel
@{REGION_CHANNEL_0}    NumPixels=2.5e+1 pixel(s)    Sum=1.017042805161e+1 Jy/pixel    StdDev=2.006753961237e+0 Jy/pixel    Median=1.364231109619e-3 Jy/pixel
@{REGION_CHANNEL_1}    NumPixels=2.5e+1 pixel(s)    Sum=1.007201505284e+1 Jy/pixel    StdDev=2.013636166639e+0 Jy/pixel    Median=-4.302978632040e-4 Jy/pixel
@{REGION_CHANNEL_359}    NumPixels=2.5e+1 pixel(s)    Sum=9.325004672166e+0 Jy/pixel    StdDev=2.025234313523e+0 Jy/pixel

# the 3 x 3 pixels at the corner of the image
@{CORNER_REGION}    NumPixels=9e+0 pixel(s)    Sum=5.304769165814e-1 Jy/pixel    StdDev=5.264858604316e-2 Jy/pixel    Median=7.068558037281e-2 Jy/pixel
@{REGION_STOKES_Q}    NumPixels=2.5e+1 pixel(s)    Sum=1.037856093608e-1 Jy/pixel    StdDev=1.742696456454e-1 Jy/pixel    Median=-1.324458140880e-2 Jy/pixel
@{IMAGE_STOKES_U}    NumPixels=1.21e+2 pixel(s)    Sum=-1.068798291730e+0 Jy/pixel    StdDev=1.134593058133e-1 Jy/pixel    Median=-1.124238967896e-2 Jy/pixel

# the first channel of other images, also computed from the pixel values
@{IMAGE_JY_PER_BEAM}    NumPixels=4.096e+3 pixel(s)    Sum=-3.084268244891e+1 Jy/beam    StdDev=1.003027489358e+0 Jy/beam
@{IMAGE_K}    NumPixels=4.096e+3 pixel(s)    Sum=2.878577669585e+1 K    StdDev=9.771618130143e-1 K
@{IMAGE_MJY_PER_SR}    NumPixels=4.096e+3 pixel(s)    Sum=1.153122180488e+1 MJy/sr    StdDev=1.016233111814e+0 MJy/sr
@{IMAGE_MOMENT_0}    NumPixels=1.86478e+5 pixel(s)    Sum=2.197464537811e+4 Jy/beam.km/s
# the polygon in all_region_generated_with_carta_pix.crtf. Do not use the rectangle, since a pixel is almost on its edge
@{MOMENT_0_REGION}    NumPixels=6.368e+3 pixel(s)    Sum=4.716746567267e+2 Jy/beam.km/s    StdDev=4.305722288145e-2 Jy/beam.km/s
@{IMAGE_M17}    NumPixels=2.16248e+5 pixel(s)    Sum=-7.625355903486e+0 Jy/beam    StdDev=4.734296940484e-3 Jy/beam
...    Min=-3.958672657609e-2 Jy/beam    Max=4.523611068726e-2 Jy/beam    Median=-1.255573079106e-5 Jy/beam


*** Test Cases ***
Region Statistics
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    Mouse Over    ${VIEWER_DIV}
    Load Region File    region_001.crtf
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    1    NumPixels
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    2.162480000000e+5 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    1    NumBeams
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    9.934964310308e+3 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    1    BeamArea
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    8.185693977695e-11 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    1    BeamAreaPixels
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.176635901708e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    1    Sum
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    -7.625355903486e+0 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    1    FluxDensity
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    -3.503275810852e-1 Jy    
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    1    Mean
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    -3.526208752676e-5 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    1    StdDev
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    4.734296940484e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    1    Min
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -3.958672657609e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    1    Max
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    4.523611068726e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    1    Extrema
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    4.523611068726e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    1    RMS
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    4.734417312403e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    1    SumSq
    #Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    4.847135621611e+0 (Jy/beam)^2
    # dirty workaround for rounding error
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    4.84713562161
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    e+0 (Jy/beam)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    1    Median
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    -1.255573079106e-5 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    1    Q1
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -2.361791906878e-3 Jy/beam   
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    1    Q3
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    2.317330334336e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    1    Quartile (Q3-Q1)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    4.679122241214e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    1    MedAbsDevMed
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    2.339921426028e-3 Jy/beam          

    Set Selenium Speed    ${DELAY}
    Click Element    //*[contains(text(), "Region List")]
    # select the point region in the region list
    Click Element    data:testid:region-list-table-row-2
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    2.162480000000e+5 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    9.934964310308e+3 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    8.185693977695e-11 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.176635901708e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    -7.625355903486e+0 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    -3.503275810852e-1 Jy    
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    -3.526208752676e-5 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    4.734296940484e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -3.958672657609e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    4.523611068726e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    4.523611068726e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    4.734417312403e-3 Jy/beam
    #Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    4.847135621611e+0 (Jy/beam)^2    
    # dirty workaround for rounding error
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    4.84713562161
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    e+0 (Jy/beam)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    -1.255573079106e-5 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -2.361791906878e-3 Jy/beam   
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    2.317330334336e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    4.679122241214e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    2.339921426028e-3 Jy/beam          
    Set Selenium Speed    ${DELAY}
    # select the rectangle region in the region list
    Click Element    data:testid:region-list-table-row-3
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    2.809000000000e+3 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    1.290523600110e+2 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    8.185693977695e-11 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.176635901708e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    2.127695460264e-1 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    9.775155590306e-3 Jy   
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    7.574565540279e-5 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    2.376554257007e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -8.249375037849e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    8.064307272434e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    -8.249375037849e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    2.377338187395e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    1.587572883201e-2 (Jy/beam)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    1.907569239847e-4 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -1.420190441422e-3 Jy/beam 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    1.659563626163e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    3.079754067585e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    1.551616296638e-3 Jy/beam              
    Set Selenium Speed    ${DELAY}
    # select the ellipse region in the region list
    Click Element    data:testid:region-list-table-row-4
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    2.159000000000e+3 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    9.918976335483e+1 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    8.185693977695e-11 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.176635901708e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    -1.074390336353e-1 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    -4.936013117810e-3 Jy   
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    -4.976333192926e-5 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    2.470719745108e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -7.408449426293e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    7.894493639469e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    7.894493639469e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    2.470648700646e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    1.317876269933e-2 (Jy/beam)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    -1.095577463275e-4 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -1.622175681405e-3 Jy/beam 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    1.575139234774e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    3.197314916179e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    1.583802732057e-3 Jy/beam              
    Set Selenium Speed    ${DELAY}
    # select the polygon region in the region list
    Click Element    data:testid:region-list-table-row-5
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    1.858400000000e+4 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    8.537946096277e+2 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    8.185693977695e-11 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.176635901708e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    1.931622987446e+0 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    8.874350487055e-2 Jy   
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    1.039401090963e-4 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    3.979285651505e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -2.238374948502e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11   2    3.493321314454e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    3.493321314454e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    3.980535866045e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    2.944572688717e-1 (Jy/beam)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    1.380642934237e-4 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -2.067582216114e-3 Jy/beam 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    2.228367608041e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    4.295949824154e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    2.147056540707e-3 Jy/beam                       
    Set Selenium Speed    ${DELAY}
    # use the region drondown menu to select region 2 - rectangle region
    Click Element    css:[data-testid="stats-0-content"] [data-testid="region-dropdown"]
    Click Element    //*[@data-testid="stats-0-content"]//*[@data-testid="region-dropdown"]/option[contains(text(), "Region 2")]
    Wait Until Page Does Not Contain    No stats data
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    2.809000000000e+3 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    1.290523600110e+2 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    8.185693977695e-11 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.176635901708e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    2.127695460264e-1 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    9.775155590306e-3 Jy   
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    7.574565540279e-5 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    2.376554257007e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -8.249375037849e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    8.064307272434e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    -8.249375037849e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    2.377338187395e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    1.587572883201e-2 (Jy/beam)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    1.907569239847e-4 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -1.420190441422e-3 Jy/beam 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    1.659563626163e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    3.079754067585e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    1.551616296638e-3 Jy/beam            
    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Image Statistics
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Mouse Over    ${VIEWER_DIV}
    Append Image    HD163296_CO_2_1.mom1.fits
    Append Image    image_Jy_per_pixel.fits
    Append Image    image_K.fits
    Append Image    image_MJy_per_sr.fits
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    4.096000000000e+3 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    1.993279007648e+2 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    4.346944527429e-13 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.054905502082e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    1.153122180488e+1 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    2.439313217493e-13 MJy   
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    2.815239698457e-3 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    1.016233111814e+0 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -3.389632701874e+0 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    3.362840414047e+0 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    -3.389632701874e+0 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    1.016112952303e+0 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    4.229060738407e+3 (MJy/sr)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    1.316378917545e-2 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -6.880956888199e-1 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    7.022411227226e-1 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    1.390336811543e+0 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    6.939437985420e-1 MJy/sr
    Set Selenium Speed    ${DELAY}
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_IMAGE_RADIO_BUTTON}
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    4.096000000000e+3 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    1.993279007648e+2 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    4.346944527429e-13 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.054905502082e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    2.878577669585e+1 K
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    2.590719902626e-2 K*arcsec^2    
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    7.027777513635e-3 K
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    9.771618130143e-1 K
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -3.334778070450e+0 K
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    3.350127696991e+0 K
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    3.350127696991e+0 K
    #Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    9.770677980386e-1 K
    # dirty workaround for rounding error
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    9.77067798038
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    e-1 K
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    3.910293430125e+3 (K)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    3.851861110888e-3 K
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -6.655132174492e-1 K
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    6.465153694153e-1 K
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    1.312028586864e+0 K
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    6.567205485189e-1 K
    Set Selenium Speed    ${DELAY}
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    4.096000000000e+3 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    1.993279007648e+2 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    4.346944527429e-13 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.054905502082e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    -3.764594403670e+1 Jy/pixel
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    -3.764594403670e+1 Jy    
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    -9.190904305835e-3 Jy/pixel
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    9.893811565010e-1 Jy/pixel
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -3.585187673569e+0 Jy/pixel
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    3.350328683853e+0 Jy/pixel
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    -3.585187673569e+0 Jy/pixel
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    9.893030690284e-1 Jy/pixel
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    4.008839423546e+3 (Jy/pixel)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    -1.750006619841e-2 Jy/pixel
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -6.935953497887e-1 Jy/pixel
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    6.700860857964e-1 Jy/pixel
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    1.363681435585e+0 Jy/pixel
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    6.798152988777e-1 Jy/pixel
    Set Selenium Speed    ${DELAY}
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    9.497000000000e+3 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    5.605286751811e+1 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    9.955850017739e-12 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    1.694293337791e+2 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    5.438445809627e+4 km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    NaN    
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    5.726488164290e+0 km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    1.474178491848e+0 km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    2.277516603470e+0 km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    8.805154800415e+0 km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    8.805154800415e+0 km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    5.913175127729e+0 km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    3.320686839461e+5 (km/s)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    5.626516342163e+0 km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    4.339800357819e+0 km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    7.151202201843e+0 km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    2.811401844025e+0 km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    1.400711536407e+0 km/s   
    Set Selenium Speed    ${DELAY}
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    1.864780000000e+5 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    1.100624052758e+3 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    9.955850017739e-12 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    1.694293337791e+2 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    2.197464537811e+4 Jy/beam.km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    1.296979979085e+2 Jy.km/s    
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    1.178404175190e-1 Jy/beam.km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    1.886894357813e-1 Jy/beam.km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    3.175728255883e-3 Jy/beam.km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    2.969475269318e+0 Jy/beam.km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    2.969475269318e+0 Jy/beam.km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    2.224632020120e-1 Jy/beam.km/s
    #Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    9.228773143240e+3 (Jy/beam.km/s)^2
    # dirty workaround for rounding error  
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    9.2287731432  
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    e+3 (Jy/beam.km/s)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    7.054757699370e-2 Jy/beam.km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    4.758770391345e-2 Jy/beam.km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    1.045941635966e-1 Jy/beam.km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    5.700645968318e-2 Jy/beam.km/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    2.664361335337e-2 Jy/beam.km/s
    Set Selenium Speed    ${DELAY}
    # use the image drondown menu to select the last image - image_MJy_per_sr.fits
    Click Element    css:[data-testid="stats-0-content"] [data-testid="image-dropdown"]
    Click Element    //*[@data-testid="stats-0-content"]//*[@data-testid="image-dropdown"]/option[contains(text(), "4: image_MJy_per_sr.fits")]
    Wait Until Page Does Not Contain    No stats data
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    4.096000000000e+3 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    1.993279007648e+2 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    4.346944527429e-13 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.054905502082e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    1.153122180488e+1 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    2.439313217493e-13 MJy   
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    2.815239698457e-3 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    1.016233111814e+0 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -3.389632701874e+0 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    3.362840414047e+0 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    -3.389632701874e+0 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    1.016112952303e+0 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    4.229060738407e+3 (MJy/sr)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    1.316378917545e-2 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -6.880956888199e-1 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    7.022411227226e-1 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    1.390336811543e+0 MJy/sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    6.939437985420e-1 MJy/sr
    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Polarization Statistics
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    # Stokes I
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    1.556500000000e+4 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    5.665087840554e+2 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    2.092363910511e-11 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.747530212785e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    2.190448685885e+1 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    7.972428021692e-1 Jy   
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    1.407291157009e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    5.368401551545e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -1.127102598548e-1 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    1.110765337944e+0 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    1.110765337944e+0 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    5.370073400759e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    4.488586188493e+1 (Jy/beam)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    -9.709040634334e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -2.304210327566e-2 Jy/beam   
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    1.035735383630e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    3.339945711195e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    1.548043545336e-2 Jy/beam
    Set Selenium Speed    ${DELAY}
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    # Stokes Q
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    1.556500000000e+4 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    5.665087840554e+2 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    2.092363910511e-11 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.747530212785e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    -5.825449282802e-1 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    -2.120249399150e-2 Jy   
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    -3.742659352909e-5 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    3.869341538017e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -1.845847629011e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    2.318549528718e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    2.318549528718e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    3.869398247612e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    2.330429591606e-1 (Jy/beam)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    -4.797178917215e-5 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -2.038444625214e-3 Jy/beam  
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    1.906932797283e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    3.945377422497e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    1.973156289750e-3 Jy/beam
    Set Selenium Speed    ${DELAY}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    # Stokes U
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    1.556500000000e+4 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    5.665087840554e+2 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    2.092363910511e-11 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.747530212785e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    1.881971077550e+0 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    6.849682921749e-2 Jy 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    1.209104450723e-4 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    4.009951489450e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -2.090570144355e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    2.131810039282e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    2.131810039282e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    4.011645200536e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    2.504921711513e-1 (Jy/beam)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    1.499849804532e-5 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -2.027818001807e-3 Jy/beam 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    2.099074656144e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    4.126892657951e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    2.061331631012e-3 Jy/beam
    Set Selenium Speed    ${DELAY}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    # Stokes V
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    1.556500000000e+4 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    5.665087840554e+2 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    2.092363910511e-11 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.747530212785e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    2.770419208304e-1 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    1.008330752984e-2 Jy 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    1.779903121301e-5 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    3.931388177192e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -2.024857513607e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    2.312266640365e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    2.312266640365e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    3.931302178691e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    2.405592046061e-1 (Jy/beam)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    2.827995376720e-5 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -1.993071055040e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    1.982650719583e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    3.975721774623e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    1.990441587623e-3 Jy/beam
    Set Selenium Speed    ${DELAY}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    # computed component: Ptotal
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    1.556500000000e+4 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    8.823748966869e+1 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    3.211520268571e+0 Jy 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    5.668968176594e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    3.792677257306e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    1.008910694509e-4 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    2.763405628502e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    2.763405628502e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    6.820606777622e-3 Jy/beam
    # mac mini m1 CI workaround for rounding error
    #Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    7.240943346245e-1 (Jy/beam)^2 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    7.24094334624
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    e-1 (Jy/beam)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    4.613921511918e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    2.890440169722e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    7.531846407801e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    4.641406238079e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    2.076066564769e-3 Jy/beam
    Set Selenium Speed    ${DELAY}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    # computed component: Plinear
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    1.556500000000e+4 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    6.959042694918e+1 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    2.532835730991e+0 Jy 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    4.470955795000e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    3.328183576391e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    1.216378950630e-5 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    2.427288144827e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    2.427288144827e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    5.573646920168e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    4.835351299552e-1 (Jy/beam)^2 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    3.537595504895e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    2.064381027594e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    5.992007441819e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    3.927626414225e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    1.786821288988e-3 Jy/beam
    Set Selenium Speed    ${DELAY}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    # computed component: PFtotal
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    1.556500000000e+4 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    -9.803507982735e+5 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    NaN 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    -6.298431084314e+1 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    6.567556427141e+3 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    -6.482380625000e+5 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    2.890890625000e+5 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    -6.482380625000e+5 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    6.567647471271e+3 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    6.713806058217e+11 (%)^2 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    -1.240839767456e+1 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    -2.810519790649e+1 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    1.347273159027e+1 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    4.157792949677e+1 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    2.096741104126e+1 %
    Set Selenium Speed    ${DELAY}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    # computed component: PFlinear
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    1.556500000000e+4 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    -9.453708281121e+5 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    NaN 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    -6.073696293685e+1 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    6.442443830338e+3 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    -6.428163125000e+5 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    2.838785937500e+5 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    -6.428163125000e+5 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    6.442523179689e+3 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    6.460425230928e+11 (%)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    -8.758791923523e+0 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    -2.223200798035e+1 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    1.007369041443e+1 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    3.230569839478e+1 %
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    1.625531005859e+1 %
    Set Selenium Speed    ${DELAY}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    # computed component: Pangle
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    1.556500000000e+4 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    3.204385152139e+3 degree
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    NaN 
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.058711951262e-1 degree
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    5.203797236507e+1 degree
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    -8.999253082275e+1 degree
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    8.999803161621e+1 degree
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    8.999803161621e+1 degree
    # workaround for rounding error on mac mini m1 CI
    #Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    5.203670794649e+1 degree
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    5.2036707946
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    e+1 degree
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    4.214720232889e+7 (degree)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    3.032717108727e-1 degree
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    -4.510334777832e+1 degree
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    4.612151718140e+1 degree
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    9.122486495972e+1 degree
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    4.564340919256e+1 degree
    # test workspace snapshot
    Test Workspace Snapshot

    Set Selenium Speed    ${DELAY}
    # use the polarization dropdown menu to select Stokes I
    Click Element    css:[data-testid="stats-0-content"] [data-testid="polarization-dropdown"]
    Click Element    //*[@data-testid="stats-0-content"]//*[@data-testid="polarization-dropdown"]/option[contains(text(), "Stokes I")]
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    1.556500000000e+4 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    5.665087840554e+2 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    2.092363910511e-11 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    2.747530212785e+1 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    2.190448685885e+1 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    7.972428021692e-1 Jy   
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    1.407291157009e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    5.368401551545e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    -1.127102598548e-1 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    1.110765337944e+0 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    1.110765337944e+0 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    5.370073400759e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    4.488586188493e+1 (Jy/beam)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    -9.709040634334e-3 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    -2.304210327566e-2 Jy/beam   
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    17    2    1.035735383630e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    18    2    3.339945711195e-2 Jy/beam
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    19    2    1.548043545336e-2 Jy/beam
    [Teardown]    Kill carta_backend And Close Browser


Compressed FITS fz statistics
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    tu2310418.fits.fz
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    #Sleep    1.0
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    2.238062400000e+7 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    -8.547324334957e+5 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    NaN  
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    -3.819073290788e-2 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    2.319088077544e+0 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    -3.041755104065e+1 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    7.419943847656e+2 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    7.419943847656e+2 counts/s
    #Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    2.319402466841e+0 counts/s
    # dirty workaround for CI numberic error
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    2.31940246684
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    e+0 counts/s    
    #Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    1.203994271231e+8 (counts/s)^2
    # dirty workaround for CI numberic error
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    1.20399427123
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    e+8 (counts/s)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    -5.502498149872e-2 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    -3.053911030293e-1 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    2.008294910192e-1 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    5.062205940485e-1 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    2.529919818044e-1 counts/s
    [Teardown]    Kill carta_backend And Close Browser


Compressed FITS gz statistics
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    tu2310418.fits.gz
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    Set Selenium Speed    0
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    2    2    2.238062400000e+7 pixel(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    -8.547324334957e+5 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    NaN  
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    -3.819073290788e-2 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    6    2    2.319088077544e+0 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    7    2    -3.041755104065e+1 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    8    2    7.419943847656e+2 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    9    2    7.419943847656e+2 counts/s
    #Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    2.319402466841e+0 counts/s
    # dirty workaround for CI numberic error
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    2.31940246684
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    10    2    e+0 counts/s
    #Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    1.203994271231e+8 (counts/s)^2
    # dirty workaround for CI numberic error
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    1.20399427123
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    11    2    e+8 (counts/s)^2
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    12    2    -5.502498149872e-2 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    13    2    -3.053911030293e-1 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    14    2    2.008294910192e-1 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    15    2    5.062205940485e-1 counts/s
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    16    2    2.529919818044e-1 counts/s
    [Teardown]    Kill carta_backend And Close Browser


Per-plane Beam Statistics
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    small_perplanebeam.fits
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    #Sleep    0.5
    # ch 0 beam stats
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    5.115267667643e+0 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    6.401858302296e-10 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    4.476794077630e+1 pixel(s)        
    # ch 10 beam stats
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_PREVIOUS_BUTTON}
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    3    2    4.794406793021e+0 beam(s)
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    4    2    6.830296259850e-10 sr
    Table Cell Should Contain    ${STATISTICS_WIDGET_TABLE}    5    2    4.776399039259e+1 pixel(s)        
    [Teardown]    Kill carta_backend And Close Browser


Polarization Computed Component Statistics Caching
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    IRCp10216_sci.spw0.cube.IQUV.manual.pbcor.fits
    # create an ellipse region
    Click Element    data:testid:ellipse-region-shortcut-button
    Click Element    ${VIEWER_DIV}
    Double Click Element    ${VIEWER_DIV}
    # switch to image Cooridnate and set a new center position and size for the region
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="Semi-major"]    DELETE
    Input Text    //input[@placeholder="Semi-major"]    250
    Press Keys    //input[@placeholder="Semi-minor"]    DELETE
    Input Text    //input[@placeholder="Semi-minor"]    250
    # click the image Cooridnate radio button again to apply changes
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button

    # enable the statistics widget
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div[1]/div[2]/div/div/select
    # select image as region
    Click Element    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div[1]/div[2]/div/div/select/option[2]

    # enable the 2nd statistics widget
    Click Element    id:StatisticsWidgetButton
    Wait Until Page Does Not Contain    No stats data
    Click Element    //*[@id="root"]/div/div[17]/div[2]/div/div[2]/div/div[1]/div[2]/div/div/select
    # select region 1 as region
    Click Element    //*[@id="root"]/div/div[17]/div[2]/div/div[2]/div/div[1]/div[2]/div/div/select/option[3]

    # activate animator widget into view
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    # switch to Stokes V
    Repeat Keyword    3 times    Click Element    ${ANIMATOR_NEXT_BUTTON}

    # trigger channel animation for 3 seconds
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    Sleep   3
    Click Element    ${ANIMATOR_PLAY_STOP_BUTTON}
    # switch to channel 0
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    # switch to polarization Ptotal
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    # switch to channel 3
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    Repeat Keyword    3 times    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Sleep    1
    # check the statistics widget for updated values
    Element Should Contain    //*[@id="root"]/div/div[17]/div[1]/div/div[2]/div/div[2]/table/tbody/tr[4]/td[2]    5.584269910839e-3 Jy/beam
    Element Should Contain    //*[@id="root"]/div/div[17]/div[2]/div/div[2]/div/div[2]/table/tbody/tr[4]/td[2]    5.584269910839e-3 Jy/beam
    [Teardown]    Kill carta_backend And Close Browser


Optional Statistics Preference
    [Documentation]    This test changes the preferences, so it uses its own home folder for CARTA.
    [Setup]    Run Keywords    Use Private Preferences    AND    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Click Element    id:StatisticsWidgetButton
    Statistics Should Be    @{IMAGE_CHANNEL_0}
    Statistics Rows Should Be    @{STANDARD_ROWS}

    # the rows follow the checkboxes while the widget is open
    Toggle Extra Statistics    ${QUANTILE_CHECKBOX}    selected=${True}
    Statistics Should Be    @{IMAGE_CHANNEL_0}    @{IMAGE_CHANNEL_0_QUANTILES}
    Statistics Rows Should Be    @{STANDARD_ROWS}    @{QUANTILE_ROWS}
    Toggle Extra Statistics    ${MAD_CHECKBOX}    selected=${True}
    Statistics Should Be    @{IMAGE_CHANNEL_0}    @{IMAGE_CHANNEL_0_QUANTILES}    @{IMAGE_CHANNEL_0_MAD}
    Statistics Rows Should Be    @{STANDARD_ROWS}    @{QUANTILE_ROWS}    MedAbsDevMed
    Toggle Extra Statistics    ${QUANTILE_CHECKBOX}    selected=${False}
    Statistics Should Be    @{IMAGE_CHANNEL_0}    @{IMAGE_CHANNEL_0_MAD}
    Statistics Rows Should Be    @{STANDARD_ROWS}    MedAbsDevMed
    # only the enabled statistics are exported
    Exported Statistics Should Match Widget    image_IQU.fits    \# channel: 0    \# stokes: Stokes I    \# full image
    Wait Until Keyword Succeeds    5s    0.2s    Saved Extra Statistics Should Be    @{MAD_STATISTICS}

    # the preference is kept after a reload
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Load Initial Image    image_IQU.fits
    Click Element    id:StatisticsWidgetButton
    Statistics Should Be    @{IMAGE_CHANNEL_0}    @{IMAGE_CHANNEL_0_MAD}
    Statistics Rows Should Be    @{STANDARD_ROWS}    MedAbsDevMed
    Toggle Extra Statistics    ${MAD_CHECKBOX}    selected=${False}
    Statistics Rows Should Be    @{STANDARD_ROWS}
    [Teardown]    Run Keywords    Kill carta_backend And Close Browser    AND    Remove Private Preferences


Export Statistics As TSV
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Click Element    id:StatisticsWidgetButton
    Move Statistics Widget Off The Image
    Statistics Should Be    @{IMAGE_CHANNEL_0}    @{IMAGE_CHANNEL_0_QUANTILES}    @{IMAGE_CHANNEL_0_MAD}
    Exported Statistics Should Match Widget    image_IQU.fits    \# channel: 0    \# stokes: Stokes I    \# full image

    # a region
    Create Rectangle Region At Image Center
    Statistics Should Be    @{REGION_CHANNEL_0}
    Exported Statistics Should Match Widget    image_IQU.fits    \# channel: 0    \# stokes: Stokes I
    ...    \# rotbox[[5.000000pix, 5.000000pix], [5.000000pix, 5.000000pix], 0.000000deg]
    ...    \# rotbox(wcs:FK5)[[0:00:00.0000000000, 30:00:00.0000000000], [5.0000000000", 5.0000000000"], 0.000000deg]

    # an image with one Stokes has no Stokes line. The flux density is unknown without a beam, so it has no unit
    Load Image    image_Jy_per_beam_no_beam.fits
    Statistics Should Be    NumPixels=4.096e+3 pixel(s)    Sum=6.130192009333e+1 Jy/beam    FluxDensity=NaN
    ${lines}=    Exported Statistics Should Match Widget    image_Jy_per_beam_no_beam.fits    \# channel: 0    \# full image
    Should Contain    ${lines}    FluxDensity${SPACE}\tNaN\tN/A
    [Teardown]    Kill carta_backend And Close Browser


Export Statistics Of Selected Polarization
    [Documentation]    The widget can show another polarization than the image. The file should name the one of the widget.
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Click Element    id:StatisticsWidgetButton
    Statistics Should Be    @{IMAGE_CHANNEL_0}
    Select From List By Label    css:[data-testid="stats-0-content"] [data-testid="polarization-dropdown"]    Stokes Q
    Statistics Should Be    Sum=-7.872473388852e-1 Jy/pixel    StdDev=1.156397626871e-1 Jy/pixel
    Exported Statistics Should Match Widget    image_IQU.fits    \# channel: 0    \# stokes: Stokes Q    \# full image
    [Teardown]    Kill carta_backend And Close Browser


Statistics Update With Region Editing
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Click Element    id:StatisticsWidgetButton
    Move Statistics Widget Off The Image
    Statistics Should Be    @{IMAGE_CHANNEL_0}
    Create Rectangle Region At Image Center
    Statistics Should Be    @{REGION_CHANNEL_0}
    Statistics Title Should Be    Statistics: Region 1 (Active)

    # move the region
    Open Region Dialog From Region List
    Set Region Properties In Image Coordinate    X Coordinate=3    Y Coordinate=3
    Statistics Should Be    NumPixels=2.5e+1 pixel(s)    Sum=1.076139215985e+1 Jy/pixel    StdDev=2.002226757120e+0 Jy/pixel    Min=-2.039603441954e-1 Jy/pixel    Median=5.082001909614e-2 Jy/pixel
    # move it back and make it smaller
    Open Region Dialog From Region List
    Set Region Properties In Image Coordinate    X Coordinate=5    Y Coordinate=5    Width=3    Height=3
    Statistics Should Be    NumPixels=9e+0 pixel(s)    Sum=1.004161444679e+1 Jy/pixel    StdDev=3.344713063437e+0 Jy/pixel    Min=-1.563994437456e-1 Jy/pixel    Median=3.526239469647e-2 Jy/pixel

    # without the region, the widget shows the statistics of the image
    Open Region Dialog From Region List
    Click Element    data:testid:region-dialog-delete-button
    Statistics Should Be    @{IMAGE_CHANNEL_0}
    Statistics Title Should Be    Statistics: Image (Active)
    Region Options Should Be    Active    Image
    [Teardown]    Kill carta_backend And Close Browser


Statistics Update With Channel
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Create Rectangle Region At Image Center
    # one widget for the image and one for the region
    Click Element    id:StatisticsWidgetButton
    Select From List By Label    css:[data-testid="stats-0-content"] [data-testid="region-dropdown"]    Image
    Click Element    id:StatisticsWidgetButton
    Select From List By Label    css:[data-testid="stats-1-content"] [data-testid="region-dropdown"]    Region 1
    Statistics Should Be    @{IMAGE_CHANNEL_0}    widget=stats-0
    Statistics Should Be    @{REGION_CHANNEL_0}    widget=stats-1

    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Statistics Should Be    @{IMAGE_CHANNEL_1}    widget=stats-0
    Statistics Should Be    @{REGION_CHANNEL_1}    widget=stats-1
    Click Element    ${ANIMATOR_LAST_BUTTON}
    Statistics Should Be    @{IMAGE_CHANNEL_359}    widget=stats-0
    Statistics Should Be    @{REGION_CHANNEL_359}    widget=stats-1
    # back to the first channel
    Click Element    ${ANIMATOR_FIRST_BUTTON}
    Statistics Should Be    @{IMAGE_CHANNEL_0}    widget=stats-0
    Statistics Should Be    @{REGION_CHANNEL_0}    widget=stats-1
    [Teardown]    Kill carta_backend And Close Browser


Statistics Of Unsupported Region Types
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    # the regions are a point, a line, a rectangle, an ellipse, a polygon and a polyline
    Load Region File    all_region_generated_with_carta_pix.crtf
    Click Element    id:StatisticsWidgetButton
    # only closed regions can be selected
    Region Options Should Be    Active    Image    Region 3    Region 4    Region 5
    Click Element    //*[contains(text(), "Region List")]
    # a closed region between the other types, so that the widget has to change each time
    FOR    ${row}    IN    2    3    7
        Click Element    data:testid:region-list-table-row-6
        Statistics Title Should Be    Statistics: Region 5 (Active)
        Statistics Should Be    @{MOMENT_0_REGION}
        Click Element    data:testid:region-list-table-row-${row}
        Statistics Title Should Be    Statistics: Image
        Statistics Should Be    @{IMAGE_MOMENT_0}
    END
    [Teardown]    Kill carta_backend And Close Browser


Statistics Of Region Outside Image
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Click Element    id:StatisticsWidgetButton
    Move Statistics Widget Off The Image
    Create Rectangle Region At Image Center
    Statistics Should Be    @{REGION_CHANNEL_0}
    Open Region Dialog From Region List
    Set Region Properties In Image Coordinate    X Coordinate=50    Y Coordinate=50
    # there are no pixels, so the other statistics are unknown and have no unit
    Statistics Should Be    NumPixels=0e+0 pixel(s)    Sum=NaN    FluxDensity=NaN    Mean=NaN    StdDev=NaN    Min=NaN    Max=NaN
    ...    Extrema=NaN    RMS=NaN    SumSq=NaN    Median=NaN    Q1=NaN    Q3=NaN    Quartile (Q3-Q1)=NaN    MedAbsDevMed=NaN
    # partly outside: only the 3 x 3 pixels at the corner are in the image
    Open Region Dialog From Region List
    Set Region Properties In Image Coordinate    X Coordinate=0    Y Coordinate=0
    Statistics Should Be    @{CORNER_REGION}
    Open Region Dialog From Region List
    Set Region Properties In Image Coordinate    X Coordinate=5    Y Coordinate=5
    Statistics Should Be    @{REGION_CHANNEL_0}
    [Teardown]    Kill carta_backend And Close Browser


Fixed And Active Selections
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_IQU.fits
    Create Rectangle Region At Image Center
    Append Image    image_Jy_per_beam.fits
    # the first widget follows the active image, region and polarization. The second one has a fixed selection
    Click Element    id:StatisticsWidgetButton
    Click Element    id:StatisticsWidgetButton
    Select In Statistics Widget    image    0: image_IQU.fits    widget=stats-1
    Select In Statistics Widget    region    Region 1    widget=stats-1
    Select In Statistics Widget    polarization    Stokes Q    widget=stats-1
    Statistics Should Be    @{IMAGE_JY_PER_BEAM}    widget=stats-0
    Statistics Title Should Be    Statistics: Image (Active)    widget=stats-0
    Statistics Should Be    @{REGION_STOKES_Q}    widget=stats-1
    Statistics Title Should Be    Statistics: Region 1    widget=stats-1

    # change the active image and region
    Click Element    ${IMAGE_LIST_FIRST_IMAGE_NAME}
    Click Element    //*[contains(text(), "Region List")]
    Click Element    data:testid:region-list-table-row-2
    Statistics Should Be    @{REGION_CHANNEL_0}    widget=stats-0
    Statistics Title Should Be    Statistics: Region 1 (Active)    widget=stats-0
    Statistics Should Be    @{REGION_STOKES_Q}    widget=stats-1
    Statistics Title Should Be    Statistics: Region 1 (Active)    widget=stats-1
    # the first row is the cursor, so no region is active
    Click Element    data:testid:region-list-table-row-1
    Statistics Should Be    @{IMAGE_CHANNEL_0}    widget=stats-0
    Statistics Title Should Be    Statistics: Image (Active)    widget=stats-0
    Statistics Should Be    @{REGION_STOKES_Q}    widget=stats-1
    Statistics Title Should Be    Statistics: Region 1    widget=stats-1

    # change the active polarization to Stokes U
    Click Element    //*[contains(text(), "Animator")]
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Repeat Keyword    2    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Statistics Should Be    @{IMAGE_STOKES_U}    widget=stats-0
    Statistics Should Be    @{REGION_STOKES_Q}    widget=stats-1
    [Teardown]    Kill carta_backend And Close Browser


Closing And Replacing Images
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    image_K.fits
    Append Image    image_Jy_per_beam.fits
    Append Image    image_MJy_per_sr.fits
    Click Element    id:StatisticsWidgetButton
    Statistics Should Be    @{IMAGE_MJY_PER_SR}
    Select In Statistics Widget    image    1: image_Jy_per_beam.fits
    Statistics Should Be    @{IMAGE_JY_PER_BEAM}
    # close the selected image. The widget follows the active image, which is now the first one
    Click Element    ${IMAGE_LIST_SECOND_IMAGE_NAME}
    Close Image
    Statistics Should Be    @{IMAGE_K}
    Selection In Statistics Widget Should Be    image    Active
    Close Image
    Statistics Should Be    @{IMAGE_MJY_PER_SR}
    Close Image
    Wait Until Element Contains    data:testid:stats-0-content    No stats data
    Statistics Title Should Be    Statistics

    # the widget works again with a new image, also when that one is selected and then replaced
    Load Image    image_K.fits
    Statistics Should Be    @{IMAGE_K}
    Select In Statistics Widget    image    0: image_K.fits
    Load Image    image_Jy_per_beam.fits
    Statistics Should Be    @{IMAGE_JY_PER_BEAM}
    [Teardown]    Kill carta_backend And Close Browser


Statistics Widgets Restored From Workspace
    [Setup]    Setup carta_backend And Open Browser To CARTA
    ${KEY}=    Generate Random String    8
    Set Test Variable    ${KEY}
    Load Initial Image    image_IQU.fits
    Create Rectangle Region At Image Center
    Append Image    image_Jy_per_beam.fits
    # one widget with a fixed selection and one that follows the active image
    Click Element    id:StatisticsWidgetButton
    Select In Statistics Widget    image    0: image_IQU.fits
    Select In Statistics Widget    region    Region 1
    Select In Statistics Widget    polarization    Stokes Q
    Click Element    id:StatisticsWidgetButton
    Statistics Should Be    @{REGION_STOKES_Q}    widget=stats-0
    Statistics Should Be    @{IMAGE_JY_PER_BEAM}    widget=stats-1

    # save the workspace with a unique name
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Save Workspace']
    Input Text    //input[@placeholder="Enter workspace name"]    tmp_${KEY}
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Save']
    Dismiss Toast    Workspace saved

    # reload CARTA, so that there is no statistics widget
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Load Initial Image    image_K.fits
    Page Should Not Contain Element    data:testid:stats-0-content
    Load Workspace    ${KEY}
    Wait Until Page Contains Element    data:testid:stats-1-content    timeout=10
    Statistics Should Be    @{REGION_STOKES_Q}    widget=stats-0
    Selection In Statistics Widget Should Be    image    0: image_IQU.fits
    Selection In Statistics Widget Should Be    region    Region 1
    Selection In Statistics Widget Should Be    polarization    Stokes Q
    Statistics Title Should Be    Statistics: Region 1
    Statistics Should Be    @{IMAGE_JY_PER_BEAM}    widget=stats-1
    FOR    ${dropdown}    IN    image    region
        Selection In Statistics Widget Should Be    ${dropdown}    Active    widget=stats-1
    END
    Selection In Statistics Widget Should Be    polarization    Current    widget=stats-1
    [Teardown]    Run Keywords    Kill carta_backend And Close Browser    AND    Remove File    %{HOME}/.carta/config/workspaces/tmp_${KEY}*


Region Statistics Of Matched Images
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_13CO_2-1_subimage.fits
    # 21 x 21 pixels around the reference position, which the three images have at different pixels
    Create Rectangle Region At Image Center    x=143    y=102    width=21    height=21
    Append Image    HD163296_C18O_2-1_subimage.fits
    Append Image    HD163296_CO_2_1_subimage.fits
    Click Element    id:StatisticsWidgetButton
    # without matching, the other images do not have the region
    Select In Statistics Widget    image    1: HD163296_C18O_2-1_subimage.fits
    Region Options Should Be    Active    Image
    Click Element    ${IMAGE_LIST_SECOND_MATCHING_XY}
    # the tooltip of the button covers the next button
    Mouse Over    data:testid:stats-0-header-title
    Wait Until Page Does Not Contain Element    css:.bp6-tooltip
    Click Element    ${IMAGE_LIST_THIRD_MATCHING_XY}
    Region Options Should Be    Active    Image    Region 1
    Select In Statistics Widget    region    Region 1
    Statistics Should Be    NumPixels=4.41e+2 pixel(s)    Sum=-6.409129430540e-1 Jy/beam    StdDev=3.325277943476e-3 Jy/beam    Median=-9.619438787922e-4 Jy/beam
    # the names of the images now have a "(matched)" suffix, so select them by the file ID
    Select From List By Value    css:[data-testid="stats-0-content"] [data-testid="image-dropdown"]    2
    Select In Statistics Widget    region    Region 1
    Statistics Should Be    NumPixels=4.41e+2 pixel(s)    Sum=5.612418910659e-1 Jy/beam    StdDev=5.054770802798e-3 Jy/beam    Median=1.462785643525e-3 Jy/beam
    Select From List By Value    css:[data-testid="stats-0-content"] [data-testid="image-dropdown"]    0
    Select In Statistics Widget    region    Region 1
    Statistics Should Be    NumPixels=4.41e+2 pixel(s)    Sum=1.183511672112e+0 Jy/beam    StdDev=2.471765739031e-3 Jy/beam    Median=2.552155405283e-3 Jy/beam
    [Teardown]    Kill carta_backend And Close Browser


Statistics Of Image Formats
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    M17_SWex.fits
    # append the images, so that the widget cannot show the values of the previous one
    Append Image    M17_SWex.hdf5
    Append Image    M17_SWex.image
    Append Image    M17_SWex.miriad
    Click Element    id:StatisticsWidgetButton
    FOR    ${image}    IN    0: M17_SWex.fits    1: M17_SWex.hdf5    2: M17_SWex.image    3: M17_SWex.miriad
        Select In Statistics Widget    image    ${image}
        Statistics Should Be    @{IMAGE_M17}
    END
    [Teardown]    Kill carta_backend And Close Browser


*** Keywords ***
Use Private Preferences
    [Documentation]    Let CARTA use a new home folder, in which no extra statistics are enabled. The environment variable is
    ...                only changed for this robot process and the backend that it starts, not for other test suites.
    Skip If    '${PACKAGE_TESTING}' != 'False'    The backend is started manually, so it uses the shared preferences.
    ${private_home}=    Evaluate    tempfile.mkdtemp(prefix='carta_e2e_home_')    modules=tempfile
    Set Test Variable    ${PRIVATE_HOME}    ${private_home}
    Set Test Variable    ${USER_HOME}    %{HOME}
    Create File    ${PRIVATE_HOME}/.carta/config/preferences.json    {"version": 2, "telemetryConsentShown": true, "telemetryMode": "none"}
    Set Environment Variable    HOME    ${PRIVATE_HOME}

Remove Private Preferences
    IF    $USER_HOME    Set Environment Variable    HOME    ${USER_HOME}
    IF    $PRIVATE_HOME    Remove Directory    ${PRIVATE_HOME}    recursive=True

Saved Extra Statistics Should Be
    [Arguments]    @{statistics}
    ${content}=    Get File    ${PRIVATE_HOME}/.carta/config/preferences.json
    ${saved_statistics}=    Evaluate    json.loads($content)['statistics']    modules=json
    Lists Should Be Equal    ${saved_statistics}    ${statistics}

Toggle Extra Statistics
    [Documentation]    Click a checkbox in the Statistics tab of the preference dialog, and check its new state.
    [Arguments]    ${label}    ${selected}
    ${checkbox}=    Set Variable    //*[@data-testid="preference-dialog"]//label[contains(@class, "statistics-checkbox") and normalize-space()="${label}"]
    Click Element    data:testid:preference-dialog-button
    Click Element    //*[@data-testid="preference-dialog"]//*[@role="tab" and normalize-space()="Statistics"]
    IF    ${selected}
        Checkbox Should Not Be Selected    ${checkbox}/input
        Click Element    ${checkbox}
        Checkbox Should Be Selected    ${checkbox}/input
    ELSE
        Checkbox Should Be Selected    ${checkbox}/input
        Click Element    ${checkbox}
        Checkbox Should Not Be Selected    ${checkbox}/input
    END
    Click Element    data:testid:preference-dialog-header-close-button

Move Statistics Widget Off The Image
    Drag And Drop By Offset    data:testid:stats-0-header-title    630    0

Get Statistics
    [Documentation]    Return the names and the values of the table in a widget, such as {"Sum": "1.260121268267e+1 Jy/pixel"}.
    [Arguments]    ${widget}=stats-0
    # read the table in one step, since it can change between two steps
    ${rows}=    Execute Javascript
    ...    return Array.from(document.querySelectorAll('[data-testid="' + arguments[0] + '-content"] [data-testid="statistics-table"] tbody tr')).map(row => Array.from(row.cells).map(cell => cell.textContent.trim()));
    ...    ARGUMENTS    ${widget}
    ${statistics}=    Evaluate    dict($rows)
    RETURN    ${statistics}

Statistics Should Be
    [Documentation]    Wait until a widget shows the given statistics. Pass each one as "name=value unit".
    ...                The relative tolerance is the precision of the 32-bit pixel values, which CARTA also uses
    ...                for the squares in RMS and SumSq.
    [Arguments]    @{expected}    ${widget}=stats-0
    Wait Until Keyword Succeeds    10s    0.2s    Statistics Should Match    ${widget}    @{expected}

Statistics Should Match
    [Arguments]    ${widget}    @{expected}
    ${statistics}=    Get Statistics    ${widget}
    FOR    ${item}    IN    @{expected}
        ${name}    ${expected_text}=    Split String    ${item}    =    max_split=1
        Dictionary Should Contain Key    ${statistics}    ${name}
        ${value}    ${unit}=    Evaluate    ($statistics[$name] + ' ').split(' ', 1)
        ${expected_value}    ${expected_unit}=    Evaluate    ($expected_text + ' ').split(' ', 1)
        ${is_close}=    Evaluate    $value == $expected_value or math.isclose(float($value), float($expected_value), rel_tol=1e-7)    modules=math
        Should Be True    ${is_close}    msg=${name} is ${statistics}[${name}] instead of ${expected_text}
        Should Be Equal    ${unit.strip()}    ${expected_unit.strip()}    msg=Wrong unit of ${name}
    END

Statistics Rows Should Be
    [Arguments]    @{names}
    Wait Until Keyword Succeeds    10s    0.2s    Statistics Rows Should Match    @{names}

Statistics Rows Should Match
    [Arguments]    @{names}
    ${statistics}=    Get Statistics
    ${rows}=    Evaluate    list($statistics)
    Lists Should Be Equal    ${rows}    ${names}

Statistics Title Should Be
    [Arguments]    ${title}    ${widget}=stats-0
    Wait Until Keyword Succeeds    10s    0.2s    Element Text Should Be    data:testid:${widget}-header-title    ${title}

Export Statistics
    [Documentation]    Export the data of the first widget. Return the lines of the file, and remove the file.
    [Arguments]    ${image}
    ${pattern}=    Set Variable    ${image}-statistics-20??-??-??-??-??-??*.tsv
    @{existing_files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${pattern}
    # the button shows up when the mouse is on the table
    Mouse Over    css:[data-testid="stats-0-content"] [data-testid="statistics-table"]
    Click Element    css:[data-testid="stats-0-content"] .stats-export-data [data-icon="th"]
    ${file}=    Wait Until Keyword Succeeds    10s    0.2s    There Should Be One New File    ${pattern}    ${existing_files}
    ${content}=    Get File    ${DOWNLOAD_FOLDER}/${file}
    Remove File    ${DOWNLOAD_FOLDER}/${file}
    @{lines}=    Split To Lines    ${content}
    RETURN    ${lines}

There Should Be One New File
    [Arguments]    ${pattern}    ${existing_files}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${pattern}
    ${new_files}=    Evaluate    [f for f in $files if f not in $existing_files]
    Length Should Be    ${new_files}    1
    RETURN    ${new_files}[0]

Exported Statistics Should Match Widget
    [Documentation]    Export the data, and check the comments and that the rows are the same as in the widget.
    [Arguments]    ${image}    @{comments}
    ${statistics}=    Get Statistics
    ${lines}=    Export Statistics    ${image}
    @{expected}=    Create List    \# ${image} statistics    @{comments}    \# Statistic\tValue\tUnit
    FOR    ${name}    ${text}    IN    &{statistics}
        ${value}    ${unit}=    Evaluate    ($text + ' ').split(' ', 1)
        ${row}=    Evaluate    '\\t'.join([$name.ljust(12), $value, $unit.strip() or 'N/A'])
        Append To List    ${expected}    ${row}
    END
    Lists Should Be Equal    ${lines}    ${expected}
    RETURN    ${lines}

Select In Statistics Widget
    [Documentation]    Select an option by its label. The dropdown is "image", "region" or "polarization".
    [Arguments]    ${dropdown}    ${label}    ${widget}=stats-0
    Select From List By Label    css:[data-testid="${widget}-content"] [data-testid="${dropdown}-dropdown"]    ${label}

Selection In Statistics Widget Should Be
    [Arguments]    ${dropdown}    ${label}    ${widget}=stats-0
    List Selection Should Be    css:[data-testid="${widget}-content"] [data-testid="${dropdown}-dropdown"]    ${label}

Region Options Should Be
    [Arguments]    @{expected}
    @{regions}=    Get List Items    css:[data-testid="stats-0-content"] [data-testid="region-dropdown"]
    Lists Should Be Equal    ${regions}    ${expected}

Create Rectangle Region At Image Center
    [Documentation]    Create a rectangle region. By default, it covers the central 5 x 5 pixels of image_IQU.fits.
    [Arguments]    ${x}=5    ${y}=5    ${width}=5    ${height}=5
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    Drag And Drop By Offset    ${VIEWER_DIV}    60    60
    Double Click Element    ${VIEWER_DIV}
    Set Region Properties In Image Coordinate    X Coordinate=${x}    Y Coordinate=${y}    Width=${width}    Height=${height}

Open Region Dialog From Region List
    [Documentation]    Open the dialog of the first region. The first row of the list is the cursor.
    Click Element    //*[contains(text(), "Region List")]
    Double Click Element    data:testid:region-list-table-row-2
    Wait Until Page Contains Element    data:testid:region-dialog-delete-button

Set Region Properties In Image Coordinate
    [Documentation]    Fill in the open region dialog and close it. Pass each property as "placeholder=value".
    [Arguments]    @{properties}
    Click Element    //*[@data-testid="region-dialog"]//*[contains(text(), "Image")]
    FOR    ${property}    IN    @{properties}
        ${name}    ${value}=    Split String    ${property}    =
        Press Keys    //*[@data-testid="region-dialog"]//input[@placeholder="${name}"]    DELETE
        Input Text    //*[@data-testid="region-dialog"]//input[@placeholder="${name}"]    ${value}
    END
    # click the radio button again to apply the last change
    Click Element    //*[@data-testid="region-dialog"]//*[contains(text(), "Image")]
    Click Element    data:testid:region-dialog-header-close-button
