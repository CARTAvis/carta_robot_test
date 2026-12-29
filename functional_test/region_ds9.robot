*** Settings ***
Documentation     Test region of interest support in CARTA 
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/PixelLibrary.py
Library           ../utilities/RegionLibrary.py


*** Test Cases ***
Import World Coordinate ds9 Region Made In ds9
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Load Region File    all_region_generated_with_ds9.reg
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    
    Click Element    //*[contains(text(), "Region List")]
    Click Element    ${X_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    Set Selenium Speed    0
    Verify Region List Table Cell Content    2    5    Region 1
    Verify Region List Table Cell Content    2    6    Ellipse
    Verify Region List Table Cell Content    2    7    17:56:21.6479279877
    Verify Region List Table Cell Content    2    7    -21:57:15.8104802550
    Verify Region List Table Cell Content    2    8    1.0000000000"
    Verify Region List Table Cell Content    2    8    1.0000000000"
    Verify Region List Table Cell Content    2    9    0.0
    
    Verify Region List Table Cell Content    3    5    Region 2
    Verify Region List Table Cell Content    3    6    Ellipse
    Verify Region List Table Cell Content    3    7    17:56:21.7054319929
    Verify Region List Table Cell Content    3    7    -21:57:19.7107203749
    Verify Region List Table Cell Content    3    8    0.9000000000"
    Verify Region List Table Cell Content    3    8    2.4500000000"
    Verify Region List Table Cell Content    3    9    270.0
    
    Verify Region List Table Cell Content    4    5    Region 3
    Verify Region List Table Cell Content    4    6    Rectangle
    Verify Region List Table Cell Content    4    7    17:56:21.5293200005
    Verify Region List Table Cell Content    4    7    -21:57:26.2105199833
    Verify Region List Table Cell Content    4    8    4.9000000000"
    Verify Region List Table Cell Content    4    8    2.7000000000"
    Verify Region List Table Cell Content    4    9    360.0

    Verify Region List Table Cell Content    5    5    Region 4
    Verify Region List Table Cell Content    5    6    Polygon
    Verify Region List Table Cell Content    5    7    17:56:21.6659046396
    Verify Region List Table Cell Content    5    7    -21:57:29.9356134124
    Verify Region List Table Cell Content    5    8    1.9999904633"
    Verify Region List Table Cell Content    5    8    3.3498060226"
    Verify Region List Table Cell Content    5    9    0.0

    Verify Region List Table Cell Content    6    5    Region 5
    Verify Region List Table Cell Content    6    6    Line
    Verify Region List Table Cell Content    6    7    17:56:20.9093646471
    Verify Region List Table Cell Content    6    7    -21:57:17.1356442971
    Verify Region List Table Cell Content    6    8    5.9435115276"
    Verify Region List Table Cell Content    6    9    43.0

    Verify Region List Table Cell Content    7    5    Annotation 6
    Verify Region List Table Cell Content    7    6    Vector - Ann
    Verify Region List Table Cell Content    7    7    17:56:21.2651633747
    Verify Region List Table Cell Content    7    7    -21:57:15.7105185930
    Verify Region List Table Cell Content    7    8    4.5329991666"
    Verify Region List Table Cell Content    7    9    7.0

    Verify Region List Table Cell Content    8    5    Annotation 7
    Verify Region List Table Cell Content    8    6    Polyline - Ann
    Verify Region List Table Cell Content    8    7    17:56:21.3316565126
    Verify Region List Table Cell Content    8    7    -21:57:21.1856425240
    Verify Region List Table Cell Content    8    8    3.2000076294"
    Verify Region List Table Cell Content    8    8    4.6497558594"
    Verify Region List Table Cell Content    8    9    0.0

    Verify Region List Table Cell Content    9    5    Annotation 8
    Verify Region List Table Cell Content    9    6    Text - Ann
    Verify Region List Table Cell Content    9    7    17:56:21.0261599764
    Verify Region List Table Cell Content    9    7    -21:57:25.9106398420
    Verify Region List Table Cell Content    9    8    1.1115722656"
    Verify Region List Table Cell Content    9    8    0.5000000000"
    Verify Region List Table Cell Content    9    9    0.0

    Verify Region List Table Cell Content    10    5    Region 9
    Verify Region List Table Cell Content    10    6    Point
    Verify Region List Table Cell Content    10    7    17:56:21.0189840214
    Verify Region List Table Cell Content    10    7    -21:57:29.4605998495
    Verify Region List Table Cell Content    10    8    ${EMPTY}
    Verify Region List Table Cell Content    10    9    0.0

    Verify Region List Table Cell Content    11    5    Region 10
    Verify Region List Table Cell Content    11    6    Point
    Verify Region List Table Cell Content    11    7    17:56:20.8141199666
    Verify Region List Table Cell Content    11    7    -21:57:28.2106799170
    Verify Region List Table Cell Content    11    8    ${EMPTY}
    Verify Region List Table Cell Content    11    9    0.0

    Verify Region List Table Cell Content    12    5    Region 11
    Verify Region List Table Cell Content    12    6   Point
    Verify Region List Table Cell Content    12    7    17:56:21.0189840159
    Verify Region List Table Cell Content    12    7    -21:57:30.5405999647
    Verify Region List Table Cell Content    12    8    ${EMPTY}
    Verify Region List Table Cell Content    12    9    0.0

    Verify Region List Table Cell Content    13    5    Region 12
    Verify Region List Table Cell Content    13    6    Point
    Verify Region List Table Cell Content    13    7    17:56:20.8141199674
    Verify Region List Table Cell Content    13    7    -21:57:29.2906798413
    Verify Region List Table Cell Content    13    8    ${EMPTY}
    Verify Region List Table Cell Content    13    9    0.0

    Verify Region List Table Cell Content    14    5    Annotation 13
    Verify Region List Table Cell Content    14    6    Ruler - Ann
    Verify Region List Table Cell Content    14    7    17:56:21.2615758083
    Verify Region List Table Cell Content    14    7    -21:57:29.0606406413
    Verify Region List Table Cell Content    14    8    3.7791013191"
    Verify Region List Table Cell Content    14    9    334.1

    Verify Region List Table Cell Content    15    5    Annotation 14
    Verify Region List Table Cell Content    15    6    Compass - Ann
    Verify Region List Table Cell Content    15    7    17:56:20.6991120194
    Verify Region List Table Cell Content    15    7    -21:57:14.7607192644
    Verify Region List Table Cell Content    15    8    2.0000000000"
    Verify Region List Table Cell Content    15    8    2.0000000000"
    Verify Region List Table Cell Content    15    9    0.0

    # region 1: ellipse
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    280,69,260,88
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    280,69,280,108
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    280,69,299,88

    # region 2: ellipse
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,117,246,165
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,117,264,213
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,117,282,165

    # region 3: rectangle
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,266,264,318
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,266,360,318
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,266,360,266

    # region 4: polygon
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,255,371
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,281,397
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,294,372
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,294,333
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,276,362
    
    # region 5: line
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    443,73,520,156

    # annotation 6: vector
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    389,130,383,121
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    389,130,393,120
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    389,130,379,43

    # annotation 7: polyline
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    335,149,346,204
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    335,149,396,238

    # annotation 8: text
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    439,286,444,284
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    439,286,450,289
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    439,286,453,282
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    439,286,460,289

    # region 9, 10 ,11, 12: point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    451,356,451,377
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    451,356,507,331
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    451,356,507,353

    # annotation 13: ruler
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    369,315,369,380
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    369,315,400,315
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    366,352,390,350

    # annotation 14: compass
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    538,67,538,27
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    538,67,501,68
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    538,67,537,68
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    538,67,492,68
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Import World Coordinate ds9 Region Made In ds9 Without Header
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Load Region File    all_region_generated_with_ds9_no_header.reg
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    
    Click Element    //*[contains(text(), "Region List")]
    Click Element    ${X_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    Set Selenium Speed    0
    Verify Region List Table Cell Content    2    5    Region 1
    Verify Region List Table Cell Content    2    6    Ellipse
    Verify Region List Table Cell Content    2    7    17:56:21.6479279877
    Verify Region List Table Cell Content    2    7    -21:57:15.8104802550
    Verify Region List Table Cell Content    2    8    1.0000000000"
    Verify Region List Table Cell Content    2    8    1.0000000000"
    Verify Region List Table Cell Content    2    9    0.0
    
    Verify Region List Table Cell Content    3    5    Region 2
    Verify Region List Table Cell Content    3    6    Ellipse
    Verify Region List Table Cell Content    3    7    17:56:21.7054319929
    Verify Region List Table Cell Content    3    7    -21:57:19.7107203749
    Verify Region List Table Cell Content    3    8    0.9000000000"
    Verify Region List Table Cell Content    3    8    2.4500000000"
    Verify Region List Table Cell Content    3    9    270.0
    
    Verify Region List Table Cell Content    4    5    Region 3
    Verify Region List Table Cell Content    4    6    Rectangle
    Verify Region List Table Cell Content    4    7    17:56:21.5293200005
    Verify Region List Table Cell Content    4    7    -21:57:26.2105199833
    Verify Region List Table Cell Content    4    8    4.9000000000"
    Verify Region List Table Cell Content    4    8    2.7000000000"
    Verify Region List Table Cell Content    4    9    360.0

    Verify Region List Table Cell Content    5    5    Region 4
    Verify Region List Table Cell Content    5    6    Polygon
    Verify Region List Table Cell Content    5    7    17:56:21.6659046396
    Verify Region List Table Cell Content    5    7    -21:57:29.9356134124
    Verify Region List Table Cell Content    5    8    1.9999904633"
    Verify Region List Table Cell Content    5    8    3.3498060226"
    Verify Region List Table Cell Content    5    9    0.0

    Verify Region List Table Cell Content    6    5    Region 5
    Verify Region List Table Cell Content    6    6    Line
    Verify Region List Table Cell Content    6    7    17:56:20.9093646471
    Verify Region List Table Cell Content    6    7    -21:57:17.1356442971
    Verify Region List Table Cell Content    6    8    5.9435115276"
    Verify Region List Table Cell Content    6    9    43.0

    Verify Region List Table Cell Content    7    5    Annotation 6
    Verify Region List Table Cell Content    7    6    Vector - Ann
    Verify Region List Table Cell Content    7    7    17:56:21.2651633747
    Verify Region List Table Cell Content    7    7    -21:57:15.7105185930
    Verify Region List Table Cell Content    7    8    4.5329991666"
    Verify Region List Table Cell Content    7    9    7.0

    Verify Region List Table Cell Content    8    5    Annotation 7
    Verify Region List Table Cell Content    8    6    Polyline - Ann
    Verify Region List Table Cell Content    8    7    17:56:21.3316565126
    Verify Region List Table Cell Content    8    7    -21:57:21.1856425240
    Verify Region List Table Cell Content    8    8    3.2000076294"
    Verify Region List Table Cell Content    8    8    4.6497558594"
    Verify Region List Table Cell Content    8    9    0.0

    Verify Region List Table Cell Content    9    5    Annotation 8
    Verify Region List Table Cell Content    9    6    Text - Ann
    Verify Region List Table Cell Content    9    7    17:56:21.0261599764
    Verify Region List Table Cell Content    9    7    -21:57:25.9106398420
    Verify Region List Table Cell Content    9    8    1.1115722656"
    Verify Region List Table Cell Content    9    8    0.5000000000"
    Verify Region List Table Cell Content    9    9    0.0

    Verify Region List Table Cell Content    10    5    Region 9
    Verify Region List Table Cell Content    10    6    Point
    Verify Region List Table Cell Content    10    7    17:56:21.0189840214
    Verify Region List Table Cell Content    10    7    -21:57:29.4605998495
    Verify Region List Table Cell Content    10    8    ${EMPTY}
    Verify Region List Table Cell Content    10    9    0.0

    Verify Region List Table Cell Content    11    5    Region 10
    Verify Region List Table Cell Content    11    6    Point
    Verify Region List Table Cell Content    11    7    17:56:20.8141199666
    Verify Region List Table Cell Content    11    7    -21:57:28.2106799170
    Verify Region List Table Cell Content    11    8    ${EMPTY}
    Verify Region List Table Cell Content    11    9    0.0

    Verify Region List Table Cell Content    12    5    Region 11
    Verify Region List Table Cell Content    12    6    Point
    Verify Region List Table Cell Content    12    7    17:56:21.0189840159
    Verify Region List Table Cell Content    12    7    -21:57:30.5405999647
    Verify Region List Table Cell Content    12    8    ${EMPTY}
    Verify Region List Table Cell Content    12    9    0.0

    Verify Region List Table Cell Content    13    5    Region 12
    Verify Region List Table Cell Content    13    6    Point
    Verify Region List Table Cell Content    13    7    17:56:20.8141199674
    Verify Region List Table Cell Content    13    7    -21:57:29.2906798413
    Verify Region List Table Cell Content    13    8    ${EMPTY}
    Verify Region List Table Cell Content    13    9    0.0

    Verify Region List Table Cell Content    14    5    Annotation 13
    Verify Region List Table Cell Content    14    6    Ruler - Ann
    Verify Region List Table Cell Content    14    7    17:56:21.2615758083
    Verify Region List Table Cell Content    14    7    -21:57:29.0606406413
    Verify Region List Table Cell Content    14    8    3.7791013191"
    Verify Region List Table Cell Content    14    9    334.1

    Verify Region List Table Cell Content    15    5    Annotation 14
    Verify Region List Table Cell Content    15    6    Compass - Ann
    Verify Region List Table Cell Content    15    7    17:56:20.6991120194
    Verify Region List Table Cell Content    15    7    -21:57:14.7607192644
    Verify Region List Table Cell Content    15    8    2.0000000000"
    Verify Region List Table Cell Content    15    8    2.0000000000"
    Verify Region List Table Cell Content    15    9    0.0

    # region 1: ellipse
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    280,69,260,88
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    280,69,280,108
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    280,69,299,88

    # region 2: ellipse
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,117,246,165
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,117,264,213
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,117,282,165

    # region 3: rectangle
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,266,264,318
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,266,360,318
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,266,360,266

    # region 4: polygon
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,255,371
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,281,397
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,294,372
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,294,333
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,276,362
    
    # region 5: line
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    443,73,520,156

    # annotation 6: vector
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    389,130,383,121
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    389,130,393,120
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    389,130,379,43

    # annotation 7: polyline
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    335,149,346,204
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    335,149,396,238

    # annotation 8: text
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    439,286,444,284
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    439,286,450,289
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    439,286,453,282
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    439,286,460,289

    # region 9, 10 ,11, 12: point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    451,356,451,377
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    451,356,507,331
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    451,356,507,353

    # annotation 13: ruler
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    369,315,369,380
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    369,315,400,315
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    366,352,390,350

    # annotation 14: compass
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    538,67,538,27
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    538,67,501,68
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    538,67,537,68
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    538,67,492,68
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Import Image Coordinate ds9 Region Made In ds9
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Load Region File    all_region_generated_with_ds9_pix.reg
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    
    Click Element    //*[contains(text(), "Region List")]
    Click Element    ${X_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    Set Selenium Speed    0
    Verify Region List Table Cell Content    2    5    Region 1
    Verify Region List Table Cell Content    2    6    Ellipse
    Verify Region List Table Cell Content    2    7    17:56:21.6479280152
    Verify Region List Table Cell Content    2    7    -21:57:15.8104802550
    Verify Region List Table Cell Content    2    8    1.0000000000"
    Verify Region List Table Cell Content    2    8    1.0000000000"
    Verify Region List Table Cell Content    2    9    0.0
    
    Verify Region List Table Cell Content    3    5    Region 2
    Verify Region List Table Cell Content    3    6    Ellipse
    Verify Region List Table Cell Content    3    7    17:56:21.7054319929
    Verify Region List Table Cell Content    3    7    -21:57:19.7107203749
    Verify Region List Table Cell Content    3    8    0.9000000000"
    Verify Region List Table Cell Content    3    8    2.4500000000"
    Verify Region List Table Cell Content    3    9    270.0
    
    Verify Region List Table Cell Content    4    5    Region 3
    Verify Region List Table Cell Content    4    6    Rectangle
    Verify Region List Table Cell Content    4    7    17:56:21.5293200005
    Verify Region List Table Cell Content    4    7    -21:57:26.2105199833
    Verify Region List Table Cell Content    4    8    4.9000000000"
    Verify Region List Table Cell Content    4    8    2.7000000000"
    Verify Region List Table Cell Content    4    9    360.0

    Verify Region List Table Cell Content    5    5    Region 4
    Verify Region List Table Cell Content    5    6    Polygon
    Verify Region List Table Cell Content    5    7    17:56:21.6659046670
    Verify Region List Table Cell Content    5    7    -21:57:29.9356134124
    Verify Region List Table Cell Content    5    8    1.9999897003"
    Verify Region List Table Cell Content    5    8    3.3498060226"
    Verify Region List Table Cell Content    5    9    0.0

    Verify Region List Table Cell Content    6    5    Region 5
    Verify Region List Table Cell Content    6    6    Line
    Verify Region List Table Cell Content    6    7    17:56:20.9093646471
    Verify Region List Table Cell Content    6    7    -21:57:17.1356442971
    Verify Region List Table Cell Content    6    8    5.9435115276"
    Verify Region List Table Cell Content    6    9    43.0

    Verify Region List Table Cell Content    7    5    Annotation 6
    Verify Region List Table Cell Content    7    6    Vector - Ann
    Verify Region List Table Cell Content    7    7    17:56:21.2651633472
    Verify Region List Table Cell Content    7    7    -21:57:15.7105185931
    Verify Region List Table Cell Content    7    8    4.5329992592"
    Verify Region List Table Cell Content    7    9    7.0

    Verify Region List Table Cell Content    8    5    Annotation 7
    Verify Region List Table Cell Content    8    6    Polyline - Ann
    Verify Region List Table Cell Content    8    7    17:56:21.3316565126
    Verify Region List Table Cell Content    8    7    -21:57:21.1856425240
    Verify Region List Table Cell Content    8    8    3.2000076294"
    Verify Region List Table Cell Content    8    8    4.6497558594"
    Verify Region List Table Cell Content    8    9    0.0

    Verify Region List Table Cell Content    9    5    Annotation 8
    Verify Region List Table Cell Content    9    6    Text - Ann
    Verify Region List Table Cell Content    9    7    17:56:21.0261599764
    Verify Region List Table Cell Content    9    7    -21:57:25.9106398420
    Verify Region List Table Cell Content    9    8    1.1115722656"
    Verify Region List Table Cell Content    9    8    0.5000000000"
    Verify Region List Table Cell Content    9    9    0.0

    Verify Region List Table Cell Content    10    5    Region 9
    Verify Region List Table Cell Content    10    6    Point
    Verify Region List Table Cell Content    10    7    17:56:21.0189840214
    Verify Region List Table Cell Content    10    7    -21:57:29.4605998495
    Verify Region List Table Cell Content    10    8    ${EMPTY}
    Verify Region List Table Cell Content    10    9    0.0

    Verify Region List Table Cell Content    11    5    Region 10
    Verify Region List Table Cell Content    11    6    Point
    Verify Region List Table Cell Content    11    7    17:56:20.8141199666
    Verify Region List Table Cell Content    11    7    -21:57:28.2106799170
    Verify Region List Table Cell Content    11    8    ${EMPTY}
    Verify Region List Table Cell Content    11    9    0.0

    Verify Region List Table Cell Content    12    5    Region 11
    Verify Region List Table Cell Content    12    6    Point
    Verify Region List Table Cell Content    12    7    17:56:21.0189840159
    Verify Region List Table Cell Content    12    7    -21:57:30.5405999647
    Verify Region List Table Cell Content    12    8    ${EMPTY}
    Verify Region List Table Cell Content    12    9    0.0

    Verify Region List Table Cell Content    13    5    Region 12
    Verify Region List Table Cell Content    13    6    Point
    Verify Region List Table Cell Content    13    7    17:56:20.8141199674
    Verify Region List Table Cell Content    13    7    -21:57:29.2906798413
    Verify Region List Table Cell Content    13    8    ${EMPTY}
    Verify Region List Table Cell Content    13    9    0.0

    Verify Region List Table Cell Content    14    5    Annotation 13
    Verify Region List Table Cell Content    14    6    Ruler - Ann
    Verify Region List Table Cell Content    14    7    17:56:21.2615758083
    Verify Region List Table Cell Content    14    7    -21:57:29.0606406413
    Verify Region List Table Cell Content    14    8    3.7791013191"
    Verify Region List Table Cell Content    14    9    334.1

    Verify Region List Table Cell Content    15    5    Annotation 14
    Verify Region List Table Cell Content    15    6    Compass - Ann
    Verify Region List Table Cell Content    15    7    17:56:20.6991120194
    Verify Region List Table Cell Content    15    7    -21:57:14.7607207903
    Verify Region List Table Cell Content    15    8    2.0000000000"
    Verify Region List Table Cell Content    15    8    2.0000000000"
    Verify Region List Table Cell Content    15    9    0.0

    # region 1: ellipse
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    280,69,260,88
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    280,69,280,108
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    280,69,299,88

    # region 2: ellipse
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,117,246,165
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,117,264,213
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,117,282,165

    # region 3: rectangle
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,266,264,318
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,266,360,318
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    264,266,360,266

    # region 4: polygon
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,255,371
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,281,397
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,294,372
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,294,333
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    255,334,276,362
    
    # region 5: line
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    443,73,520,156

    # annotation 6: vector
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    389,130,383,121
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    389,130,393,120
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    389,130,379,43

    # annotation 7: polyline
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    335,149,346,204
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    335,149,396,238

    # annotation 8: text
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    439,286,444,284
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    439,286,450,289
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    439,286,453,282
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    439,286,460,289

    # region 9, 10 ,11, 12: point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    451,356,451,377
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    451,356,507,331
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    451,356,507,353

    # annotation 13: ruler
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    369,315,369,380
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    369,315,400,315
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    366,352,390,350

    # annotation 14: compass
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    538,67,538,27
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    538,67,501,68
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    538,67,537,68
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    538,67,492,68
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser




Import World Coordinate ds9 Region Made In CARTA
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Load Region File    all_region_generated_with_carta.reg
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    
    Click Element    //*[contains(text(), "Region List")]
    Click Element    ${X_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    Set Selenium Speed    0
    Verify Region List Table Cell Content    2    5    Region 1
    Verify Region List Table Cell Content    2    6    Point
    Verify Region List Table Cell Content    2    7    17:56:21.7651252790
    Verify Region List Table Cell Content    2    7    -21:57:15.4625335483
    Verify Region List Table Cell Content    2    8    ${EMPTY}
    Verify Region List Table Cell Content    2    9    0.0
    
    Verify Region List Table Cell Content    3    5    Region 2
    Verify Region List Table Cell Content    3    6    Line
    Verify Region List Table Cell Content    3    7    17:56:21.7537540129
    Verify Region List Table Cell Content    3    7    -21:57:18.9042935714
    Verify Region List Table Cell Content    3    8    4.4959880675"
    Verify Region List Table Cell Content    3    9    61.6
    
    Verify Region List Table Cell Content    4    5    Region 3
    Verify Region List Table Cell Content    4    6    Rectangle
    Verify Region List Table Cell Content    4    7    17:56:21.7366960920
    Verify Region List Table Cell Content    4    7    -21:57:22.9790196182
    Verify Region List Table Cell Content    4    8    4.2724998474"
    Verify Region List Table Cell Content    4    8    1.8197999954"
    Verify Region List Table Cell Content    4    9    25.9

    Verify Region List Table Cell Content    5    5    Region 4
    Verify Region List Table Cell Content    5    6    Ellipse
    Verify Region List Table Cell Content    5    7    17:56:21.7224837722
    Verify Region List Table Cell Content    5    7    -21:57:29.4669359245
    Verify Region List Table Cell Content    5    8    2.1363000870"
    Verify Region List Table Cell Content    5    8    0.9098999977"
    Verify Region List Table Cell Content    5    9    42.7

    Verify Region List Table Cell Content    6    5    Region 5
    Verify Region List Table Cell Content    6    6    Polygon
    Verify Region List Table Cell Content    6    7    17:56:21.1395390631
    Verify Region List Table Cell Content    6    7    -21:57:16.6889465414
    Verify Region List Table Cell Content    6    8    6.0131866455"
    Verify Region List Table Cell Content    6    8    3.9560470581"
    Verify Region List Table Cell Content    6    9    0.0

    Verify Region List Table Cell Content    7    5    Region 6
    Verify Region List Table Cell Content    7    6    Polyline
    Verify Region List Table Cell Content    7    7    17:56:21.0798220560
    Verify Region List Table Cell Content    7    7    -21:57:21.3175143654
    Verify Region List Table Cell Content    7    8    7.9912071228"
    Verify Region List Table Cell Content    7    8    2.8483497620"
    Verify Region List Table Cell Content    7    9    0.0

    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    248,82,214,129
    
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    214,129,288,169

    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    210,231,225,262
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    210,231,300,226
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    210,231,285,195
    
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    231,325,245,367
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    231,325,288,386
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    231,325,273,345
    
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    390,68,360,130
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    390,68,423,144
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    390,68,476,128
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    390,68,441,67
    
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    358,218,410,169
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    358,218,464,223
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    358,218,511,180

    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Import Image Coordinate ds9 Region Made In CARTA
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Load Region File    all_region_generated_with_carta_pix.reg
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    
    Click Element    //*[contains(text(), "Region List")]
    Click Element    ${X_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    Set Selenium Speed    0
    Verify Region List Table Cell Content    2    5    Region 1
    Verify Region List Table Cell Content    2    6    Point
    Verify Region List Table Cell Content    2    7    17:56:21.7651256081
    Verify Region List Table Cell Content    2    7    -21:57:15.4626098422
    Verify Region List Table Cell Content    2    8    ${EMPTY}
    Verify Region List Table Cell Content    2    9    0.0
    
    Verify Region List Table Cell Content    3    5    Region 2
    Verify Region List Table Cell Content    3    6    Line
    Verify Region List Table Cell Content    3    7    17:56:21.7537538964
    Verify Region List Table Cell Content    3    7    -21:57:18.9043614731
    Verify Region List Table Cell Content    3    8    4.4965009452"
    Verify Region List Table Cell Content    3    9    61.6
    
    Verify Region List Table Cell Content    4    5    Region 3
    Verify Region List Table Cell Content    4    6    Rectangle
    Verify Region List Table Cell Content    4    7    17:56:21.7367040713
    Verify Region List Table Cell Content    4    7    -21:57:22.9791142213
    Verify Region List Table Cell Content    4    8    4.2724998474"
    Verify Region List Table Cell Content    4    8    1.8200000763"
    Verify Region List Table Cell Content    4    9    25.9

    Verify Region List Table Cell Content    5    5    Region 4
    Verify Region List Table Cell Content    5    6    Ellipse
    Verify Region List Table Cell Content    5    7    17:56:21.7224773834
    Verify Region List Table Cell Content    5    7    -21:57:29.4671167423
    Verify Region List Table Cell Content    5    8    2.1364999771"
    Verify Region List Table Cell Content    5    8    0.9100000381"
    Verify Region List Table Cell Content    5    9    42.7

    Verify Region List Table Cell Content    6    5    Region 5
    Verify Region List Table Cell Content    6    6    Polygon
    Verify Region List Table Cell Content    6    7    17:56:21.1395428470
    Verify Region List Table Cell Content    6    7    -21:57:16.6891502464
    Verify Region List Table Cell Content    6    8    6.0134994507"
    Verify Region List Table Cell Content    6    8    3.9559997559"
    Verify Region List Table Cell Content    6    9    0.0

    Verify Region List Table Cell Content    7    5    Region 6
    Verify Region List Table Cell Content    7    6    Polyline
    Verify Region List Table Cell Content    7    7    17:56:21.0798272384
    Verify Region List Table Cell Content    7    7    -21:57:21.3173957286
    Verify Region List Table Cell Content    7    8    7.9910003662"
    Verify Region List Table Cell Content    7    8    2.8485000610"
    Verify Region List Table Cell Content    7    9    0.0

    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    248,82,214,129
    
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    214,129,288,169

    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    210,231,225,262
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    210,231,300,226
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    210,231,285,195
    
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    231,325,245,367
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    231,325,288,386
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    231,325,273,345
    
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    390,68,360,130
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    390,68,423,144
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    390,68,476,128
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    390,68,441,67
    
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    358,218,410,169
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    358,218,464,223
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    358,218,511,180

    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser

Shapes, Units And Coordinate Systems Of ds9 Region File
    [Documentation]    Import files with regions at known positions. The pixels of a ds9 file start at 1, those of CARTA at 0. The angle of
    ...    an ellipse is from the x axis in ds9, and from the y axis in CARTA.
    [Setup]    Setup Region Test
    Import Regions    pixels.reg
    ...    image
    ...    point(21,31)
    ...    circle(51,41,5)
    ...    ellipse(51,41,10,5,30)
    ...    box(31,41,10,20,30)
    ...    line(11,11,31,21)
    ...    polygon(61,61,81,61,81,71)
    Regions Should Be
    ...    Point 20 30 0
    ...    Ellipse 50 40 5 5 0
    ...    Ellipse 50 40 10 5 300
    ...    Rectangle 30 40 10 20 30
    ...    Line 20 15 22.3607 116.6
    ...    Polygon 70 65 20 10 0
    # units of positions and sizes
    Import Regions    units.reg
    ...    fk5; circle(<30,20>, 18")
    ...    icrs
    ...    circle(<30,30 h:m:s>, 0.3')
    ...    ellipse(<30,40 hms>, 0.01, 0.005, 0)
    ...    box(<30,50>, 0.02d, 36", 45)
    ...    physical
    ...    circle(31,61,5)
    Regions Should Be
    ...    Ellipse 30 20 5 5 0
    ...    Ellipse 30 30 5 5 0
    ...    Ellipse 30 40 10 5 270
    ...    Rectangle 30 50 20 10 45
    ...    Ellipse 30 60 5 5 0
    # coordinate systems, whose conversions differ by up to 0.6 arcsec
    Import Regions    systems.reg
    ...    galactic
    ...    circle(<60,20 Galactic>, 18")
    ...    ecliptic
    ...    circle(<60,30 Ecliptic>, 18")
    ...    fk4
    ...    circle(<60,40 FK4>, 18")
    ...    J2000
    ...    circle(<60,50 FK5>, 18")
    Regions Should Be
    ...    Ellipse 60 20 5 5 0
    ...    Ellipse 60 30 5 5 0
    ...    Ellipse 60 40 5 5 0
    ...    Ellipse 60 50 5 5 0
    ...    tolerance=0.17
    # global properties are used, if a region does not have its own ones
    Import Regions    global.reg
    ...    global color=red width=3 dash=1 dashlist=6 6
    ...    image
    ...    circle(31,41,5)
    ...    circle(61,41,5) # color=#00ff00 width=5 text={own properties}
    Region Names Should Be    Region 1    own properties
    Region Fields Should Be    1    Color=rgb(255, 0, 0)    Line width=3    Dash length=6
    Region Fields Should Be    2    Color=rgb(0, 255, 0)    Line width=5    Dash length=6
    [Teardown]    Teardown Load Image Test

Special Characters In Names Of ds9 Regions
    [Documentation]    This test fails because of an issue of CARTA: the characters , ; # ( and ) are lost, a text is cut at =, and a region with
    ...    the word "global" in its name is not imported.
    [Setup]    Setup Region Test
    ${names}=    Create List    it's [C II]    5" beam    core, north    flux = 3 mJy    A;B    A#1    50% (max)    global peak
    # a file as ds9 writes it
    Import Regions    names.reg    image    @{{[f'circle({10 * index + 11},41,3) # text={{{name}}}' for index, name in enumerate($names)]}}
    Run Keyword And Continue On Failure    Region Names Should Be    @{names}
    # names that are entered in CARTA, then exported and imported
    Import Regions    circles.reg    image    @{{[f'circle({10 * index + 11},41,3)' for index in range(8)]}}
    FOR    ${index}    ${name}    IN ENUMERATE    @{names}    start=1
        Open Region Dialog    ${index}
        Fill Region Field    Enter a region name    ${name}
        Close Region Dialog
    END
    Region Names Should Be    @{names}
    Export Region File    exported.reg    World
    Delete All Regions
    Import Region File    exported.reg
    Region Names Should Be    @{names}
    [Teardown]    Teardown Load Image Test

Size In Pixels At Sky Position In ds9 Region File
    [Documentation]    This test fails because of an issue of CARTA: the radius is 286479 pixels instead of 5.
    [Setup]    Setup Region Test
    Import Regions    sizes.reg    image    circle(31,41,5p)    circle(61,41,5i)
    Regions Should Be    Ellipse 30 40 5 5 0    Ellipse 60 40 5 5 0
    Import Regions    world_sizes.reg    icrs    circle(<30,40>,5p)    circle(<60,40>,5i)
    Regions Should Be    Ellipse 30 40 5 5 0    Ellipse 60 40 5 5 0
    [Teardown]    Teardown Load Image Test

Regions In Other Projections
    [Documentation]    The backend converts the sky coordinates of a region file to pixels. Compare the pixels with the formulas of the FITS standard.
    ...                The first images are rotated by 30 degrees, and have pixels of 0.1 x 0.15 degrees. The others cover the sky with pixels of 2.5 degrees.
    [Setup]    Setup Generated Image Test
    Enlarge Region List
    &{rotated}=    Create Dictionary    CDELT1=-0.1    CDELT2=0.15    PC1_1=0.866025403784    PC1_2=-0.5    PC2_1=0.5    PC2_2=0.866025403784
    &{all_sky}=    Create Dictionary    CDELT1=-2.5    CDELT2=2.5
    FOR    ${projection}    ${latitude}    ${cards}    IN    SIN    85    ${rotated}    ZEA    85    ${rotated}    NCP    85    ${rotated}    CAR    40    ${rotated}
    ...    MOL    0    ${all_sky}    AIT    0    ${all_sky}    HPX    0    ${all_sky}
        ${name}=    Set Variable    ${projection}.fits
        ${header}=    Evaluate    {**$SKY_IMAGE_HEADER, **$cards, 'CTYPE1': "'RA---${projection}'", 'CTYPE2': "'DEC--${projection}'", 'CRVAL2': '${latitude}.0'}
        Create FITS File    ${TEST_FOLDER}/${name}    -32    x    100    80    &{header}
        Load Generated Image    ${name}
        Create Region File    ${TEST_FOLDER}/${projection}.reg    icrs    point(<62,31>)    circle(<41,52>, 1200")    image=${TEST_FOLDER}/${name}
        Import Region File    ${projection}.reg
        FOR    ${number}    ${x}    ${y}    IN    1    62    31    2    41    52
            Open Region Dialog    ${number}
            ${fields}=    Get Region Fields
            Close Region Dialog
            Run Keyword And Continue On Failure    Values Should Match    ${{[$fields['X Coordinate'], $fields['Y Coordinate']]}}    ${{[${x}, ${y}]}}    0.02
        END
    END
    [Teardown]    Teardown Load Image Test


Invalid Regions In ds9 Region File
    [Documentation]    CARTA imports the valid regions, and shows a message if there are none.
    [Setup]    Setup Region Test
    Import Regions    mixed.reg    image    circle(51,41)    annulus(51,41,5,10)    -circle(21,21,5)    circle(31,41,5)    circle(a,b,5)    box(61,41,10,20,0)
    Regions Should Be    Ellipse 30 40 5 5 0    Rectangle 60 40 10 20 0
    Delete All Regions
    Import Of Regions Should Fail    annulus.reg    DS9 annulus region not supported.    image    annulus(51,41,5,10)
    Number Of Regions Should Be    0
    Import Of Regions Should Fail    text.reg    Invalid DS9 region syntax: hello    hello
    Number Of Regions Should Be    0
    [Teardown]    Teardown Load Image Test

ds9 Regions On Image With Non-square Pixels
    [Documentation]    This test fails because of an issue of CARTA: the pixel sizes along the two axes are exchanged for ellipses. A circle with a radius
    ...    of 36 arcsec is 72 arcsec wide and 18 arcsec high from its center. A pixel is 7.2 x 3.6 arcsec, and the image is shown with the correct ratio.
    [Setup]    Setup Region Test    CDELT1=-0.002
    Import Regions    shapes.reg
    ...    icrs
    ...    box(<20,40>, 72", 36", 0) # color=red
    ...    ellipse(<50,40>, 54", 36", 0) # color=lime
    ...    circle(<80,40>, 36") # color=yellow
    Zoom Image To Fit
    Capture Regions    shapes.png
    ${width}    ${height}=    Get Element Size    ${STAGE}
    # pixels of the screen for one arcsec
    ${scale}=    Evaluate    min(${width} / 720, ${height} / 288)
    ${y}=    Evaluate    ${height} / 2 - 0.5 * 3.6 * ${scale} - 0.5
    ${left}    ${center}    ${right}=    Evaluate    [${width} / 2 + (x - 49.5) * 7.2 * ${scale} - 0.5 for x in (20, 50, 80)]
    ${box}=    Get Rectangle Path    ${left}    ${y}    ${{72 * ${scale}}}    ${{36 * ${scale}}}
    Color Should Follow Paths    ${TEST_FOLDER}/shapes.png    255,0,0    ${{[$box]}}    tolerance=2.5
    ${ellipse}=    Get Ellipse Path    ${center}    ${y}    ${{54 * ${scale}}}    ${{36 * ${scale}}}
    Run Keyword And Continue On Failure    Color Should Follow Paths    ${TEST_FOLDER}/shapes.png    0,255,0    ${{[$ellipse]}}    tolerance=2.5
    ${circle}=    Get Ellipse Path    ${right}    ${y}    ${{36 * ${scale}}}    ${{36 * ${scale}}}
    Color Should Follow Paths    ${TEST_FOLDER}/shapes.png    255,255,0    ${{[$circle]}}    tolerance=2.5
    [Teardown]    Teardown Load Image Test

Comments In ds9 Region File
    [Documentation]    This test fails because of an issue of CARTA: a region followed by a comment is not imported, since the words of the comment are
    ...    counted as parameters of the region. CARTA shows, for example, "circle syntax error" or "DS9 box annulus region not supported".
    [Setup]    Setup Region Test
    Import Regions    comments.reg
    ...    \# a comment in its own line
    ...    image
    ...    circle(21,41,5) # comment
    ...    ellipse(51,41,10,5,30) # comment
    ...    box(81,41,10,20,30) # comment
    Regions Should Be    Ellipse 20 40 5 5 0    Ellipse 50 40 10 5 300    Rectangle 80 40 10 20 30
    [Teardown]    Teardown Load Image Test
