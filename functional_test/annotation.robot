*** Settings ***
Documentation     Test annotation support in CARTA 
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/PixelLibrary.py
Library           ../utilities/RegionLibrary.py

*** Test Cases ***
Import World Coordinate CASA Annotation Made In CARTA
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Load Region File    all_annotation_generated_with_carta.crtf
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    
    Click Element    //*[contains(text(), "Region List")]
    Click Element    ${X_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    Set Selenium Speed    0
    Verify Region List Table Cell Content    2    5    Annotation 1
    Verify Region List Table Cell Content    2    6    Point - Ann
    Verify Region List Table Cell Content    2    7    17:56:21.8622799970
    Verify Region List Table Cell Content    2    7    -21:57:14.5188997856
    Verify Region List Table Cell Content    2    8    ${EMPTY}
    Verify Region List Table Cell Content    2    9    0.0

    Verify Region List Table Cell Content    3    5    Annotation 2
    Verify Region List Table Cell Content    3    6    Point - Ann
    Verify Region List Table Cell Content    3    7    17:56:21.8622800016
    Verify Region List Table Cell Content    3    7    -21:57:16.0808001164
    Verify Region List Table Cell Content    3    8    ${EMPTY}
    Verify Region List Table Cell Content    3    9    0.0

    Verify Region List Table Cell Content    4    5    Annotation 3
    Verify Region List Table Cell Content    4    6    Point - Ann
    Verify Region List Table Cell Content    4    7    17:56:21.8622800021
    Verify Region List Table Cell Content    4    7    -21:57:17.5664995800
    Verify Region List Table Cell Content    4    8    ${EMPTY}
    Verify Region List Table Cell Content    4    9    0.0

    Verify Region List Table Cell Content    5    5    Annotation 4
    Verify Region List Table Cell Content    5    6    Point - Ann
    Verify Region List Table Cell Content    5    7    17:56:21.8650199954
    Verify Region List Table Cell Content    5    7    -21:57:19.0904003441
    Verify Region List Table Cell Content    5    8    ${EMPTY}
    Verify Region List Table Cell Content    5    9    0.0

    Verify Region List Table Cell Content    6    5    Annotation 5
    Verify Region List Table Cell Content    6    6    Point - Ann
    Verify Region List Table Cell Content    6    7    17:56:21.8677600050
    Verify Region List Table Cell Content    6    7    -21:57:20.6141996342
    Verify Region List Table Cell Content    6    8    ${EMPTY}
    Verify Region List Table Cell Content    6    9    0.0

    Verify Region List Table Cell Content    7    5    Annotation 6
    Verify Region List Table Cell Content    7    6    Point - Ann
    Verify Region List Table Cell Content    7    7    17:56:21.8705000036
    Verify Region List Table Cell Content    7    7    -21:57:22.1379996844
    Verify Region List Table Cell Content    7    8    ${EMPTY}
    Verify Region List Table Cell Content    7    9    0.0

    Verify Region List Table Cell Content    8    5    Annotation 7
    Verify Region List Table Cell Content    8    6    Point - Ann
    Verify Region List Table Cell Content    8    7    17:56:21.8677700042
    Verify Region List Table Cell Content    8    7    -21:57:23.7760999620
    Verify Region List Table Cell Content    8    8    ${EMPTY}
    Verify Region List Table Cell Content    8    9    0.0

    Verify Region List Table Cell Content    9    5    Annotation 8
    Verify Region List Table Cell Content    9    6    Point - Ann
    Verify Region List Table Cell Content    9    7    17:56:21.8705099978
    Verify Region List Table Cell Content    9    7    -21:57:25.3761001160
    Verify Region List Table Cell Content    9    8    ${EMPTY}
    Verify Region List Table Cell Content    9    9    0.0

    Verify Region List Table Cell Content    10    5    Annotation 9
    Verify Region List Table Cell Content    10    6    Line - Ann
    Verify Region List Table Cell Content    10    7    17:56:21.8321745956
    Verify Region List Table Cell Content    10    7    -21:57:29.0332029572
    Verify Region List Table Cell Content    10    8    4.7976272658"
    Verify Region List Table Cell Content    10    9    313.1

    Verify Region List Table Cell Content    11    5    Annotation 10
    Verify Region List Table Cell Content    11    6    Rectangle - Ann
    Verify Region List Table Cell Content    11    7    17:56:21.5419000247
    Verify Region List Table Cell Content    11    7    -21:57:14.6333001431
    Verify Region List Table Cell Content    11    8    3.5048000336"
    Verify Region List Table Cell Content    11    8    1.3713999748"
    Verify Region List Table Cell Content    11    9    331.9

    Verify Region List Table Cell Content    12    5    Annotation 11
    Verify Region List Table Cell Content    12    6    Ellipse - Ann
    Verify Region List Table Cell Content    12    7    17:56:21.5419100234
    Verify Region List Table Cell Content    12    7    -21:57:18.9760995214
    Verify Region List Table Cell Content    12    8    1.6761999130"
    Verify Region List Table Cell Content    12    8    0.7237999916"
    Verify Region List Table Cell Content    12    9    320.8

    Verify Region List Table Cell Content    13    5    Annotation 12
    Verify Region List Table Cell Content    13    6    Polygon - Ann
    Verify Region List Table Cell Content    13    7    17:56:21.5405385943
    Verify Region List Table Cell Content    13    7    -21:57:24.9951559767
    Verify Region List Table Cell Content    13    8    2.4000770569"
    Verify Region List Table Cell Content    13    8    6.0191078186"
    Verify Region List Table Cell Content    13    9    0.0

    Verify Region List Table Cell Content    14    5    Annotation 13
    Verify Region List Table Cell Content    14    6    Polyline - Ann
    Verify Region List Table Cell Content    14    7    17:56:21.1037804120
    Verify Region List Table Cell Content    14    7    -21:57:15.3570443563
    Verify Region List Table Cell Content    14    8    4.4190711975"
    Verify Region List Table Cell Content    14    8    2.6667007446"
    Verify Region List Table Cell Content    14    9    0.0

    Verify Region List Table Cell Content    15    5    Annotation 14
    Verify Region List Table Cell Content    15    6    Vector - Ann
    Verify Region List Table Cell Content    15    7    17:56:21.0298495452
    Verify Region List Table Cell Content    15    7    -21:57:19.3189566166
    Verify Region List Table Cell Content    15    8    5.8607129519"
    Verify Region List Table Cell Content    15    9    296.2

    Verify Region List Table Cell Content    16    5    Annotation 15
    Verify Region List Table Cell Content    16    6    Text - Ann
    Verify Region List Table Cell Content    16    7    17:56:21.1174700257
    Verify Region List Table Cell Content    16    7    -21:57:23.0142000880
    Verify Region List Table Cell Content    16    8    7.8475997925"
    Verify Region List Table Cell Content    16    8    0.9904999733"
    Verify Region List Table Cell Content    16    9    0.0

    Verify Region List Table Cell Content    17    5    Annotation 16
    Verify Region List Table Cell Content    17    6    Compass - Ann
    Verify Region List Table Cell Content    17    7    17:56:21.0654400173
    Verify Region List Table Cell Content    17    7    -21:57:28.1570998702
    Verify Region List Table Cell Content    17    8    2.5808000565"
    Verify Region List Table Cell Content    17    8    2.5808000565"
    Verify Region List Table Cell Content    17    9    0.0

    Verify Region List Table Cell Content    18    5    Annotation 17
    Verify Region List Table Cell Content    18    6    Ruler - Ann
    Verify Region List Table Cell Content    18    7    17:56:20.7231545943
    Verify Region List Table Cell Content    18    7    -21:57:26.1189020202
    Verify Region List Table Cell Content    18    8    4.9764497926"
    Verify Region List Table Cell Content    18    9    146.6

    # annotation 1, 2: filled square point and open square point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    218,66,218,97
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    222,63,221,94

    # annotation 3, 4: filled circle point and open circle point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    221,120,220,150
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    221,123,220,152

    # annotation 5, 6: filled diamond point and open diamond point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    220,180,219,209
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    220,182,219,212   

    # annotation 7, 8: plus point and cross point 
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    220,244,219,275

    # annotation 9: line
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    196,378,263,316

    # annotation 10: rectangle
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    285,37,272,61
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    285,37,332,93
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    285,37,345,69

    # annotation 11: ellipse
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    329,125,296,143
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    329,125,287,175
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    329,125,319,160

    # annotation 12: polygon
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    304,211,286,326
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    304,211,332,313

    # annotation 13: polyline
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,54,394,105
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,54,438,60
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,54,470,103

    # annotation 14: vector
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    498,132,397,182
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    498,132,403,174
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    498,132,407,182

    # annotation 15: text
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,400,228
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,411,225
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,429,231
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,436,229
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,451,235
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,454,233
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,473,224

    # annotation 16: compass
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,438,280
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,388,330
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,442,257
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,380,335

    # annotation 17: ruler
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,250,505,330
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,250,558,330
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,250,507,298
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,250,555,298
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Import Image Coordinate CASA Annotation Made In CARTA
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Load Region File    all_annotation_generated_with_carta_pix.crtf
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    
    Click Element    //*[contains(text(), "Region List")]
    Click Element    ${X_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    Set Selenium Speed    0
    Verify Region List Table Cell Content    2    5    Annotation 1
    Verify Region List Table Cell Content    2    6    Point - Ann
    Verify Region List Table Cell Content    2    7    17:56:21.8622796543
    Verify Region List Table Cell Content    2    7    -21:57:14.5189241998
    Verify Region List Table Cell Content    2    8    ${EMPTY}
    Verify Region List Table Cell Content    2    9    0.0

    Verify Region List Table Cell Content    3    5    Annotation 2
    Verify Region List Table Cell Content    3    6    Point - Ann
    Verify Region List Table Cell Content    3    7    17:56:21.8622814275
    Verify Region List Table Cell Content    3    7    -21:57:16.0808291077
    Verify Region List Table Cell Content    3    8    ${EMPTY}
    Verify Region List Table Cell Content    3    9    0.0

    Verify Region List Table Cell Content    4    5    Annotation 3
    Verify Region List Table Cell Content    4    6    Point - Ann
    Verify Region List Table Cell Content    4    7    17:56:21.8622831143
    Verify Region List Table Cell Content    4    7    -21:57:17.5665392521
    Verify Region List Table Cell Content    4    8    ${EMPTY}
    Verify Region List Table Cell Content    4    9    0.0

    Verify Region List Table Cell Content    5    5    Annotation 4
    Verify Region List Table Cell Content    5    6    Point - Ann
    Verify Region List Table Cell Content    5    7    17:56:21.8650231075
    Verify Region List Table Cell Content    5    7    -21:57:19.0903499894
    Verify Region List Table Cell Content    5    8    ${EMPTY}
    Verify Region List Table Cell Content    5    9    0.0

    Verify Region List Table Cell Content    6    5    Annotation 5
    Verify Region List Table Cell Content    6    6    Point - Ann
    Verify Region List Table Cell Content    6    7    17:56:21.8677631034
    Verify Region List Table Cell Content    6    7    -21:57:20.6141584348
    Verify Region List Table Cell Content    6    8    ${EMPTY}
    Verify Region List Table Cell Content    6    9    0.0

    Verify Region List Table Cell Content    7    5    Annotation 6
    Verify Region List Table Cell Content    7    6    Point - Ann
    Verify Region List Table Cell Content    7    7    17:56:21.8705031294
    Verify Region List Table Cell Content    7    7    -21:57:22.1379684032
    Verify Region List Table Cell Content    7    8    ${EMPTY}
    Verify Region List Table Cell Content    7    9    0.0

    Verify Region List Table Cell Content    8    5    Annotation 7
    Verify Region List Table Cell Content    8    6    Point - Ann
    Verify Region List Table Cell Content    8    7    17:56:21.8677667274
    Verify Region List Table Cell Content    8    7    -21:57:23.7760633416
    Verify Region List Table Cell Content    8    8    ${EMPTY}
    Verify Region List Table Cell Content    8    9    0.0

    Verify Region List Table Cell Content    9    5    Annotation 8
    Verify Region List Table Cell Content    9    6    Point - Ann
    Verify Region List Table Cell Content    9    7    17:56:21.8705068581
    Verify Region List Table Cell Content    9    7    -21:57:25.3760627327
    Verify Region List Table Cell Content    9    8    ${EMPTY}
    Verify Region List Table Cell Content    9    9    0.0

    Verify Region List Table Cell Content    10    5    Annotation 9
    Verify Region List Table Cell Content    10    6    Line - Ann
    Verify Region List Table Cell Content    10    7    17:56:21.8321743762
    Verify Region List Table Cell Content    10    7    -21:57:29.0332162133
    Verify Region List Table Cell Content    10    8    4.7975788400"
    Verify Region List Table Cell Content    10    9    313.1

    Verify Region List Table Cell Content    11    5    Annotation 10
    Verify Region List Table Cell Content    11    6    Rectangle - Ann
    Verify Region List Table Cell Content    11    7    17:56:21.5419044118
    Verify Region List Table Cell Content    11    7    -21:57:14.6332604698
    Verify Region List Table Cell Content    11    8    3.5047599792"
    Verify Region List Table Cell Content    11    8    1.3714300156"
    Verify Region List Table Cell Content    11    9    331.9

    Verify Region List Table Cell Content    12    5    Annotation 11
    Verify Region List Table Cell Content    12    6    Ellipse - Ann
    Verify Region List Table Cell Content    12    7    17:56:21.5419066233
    Verify Region List Table Cell Content    12    7    -21:57:18.9761163063
    Verify Region List Table Cell Content    12    8    1.6761899948"
    Verify Region List Table Cell Content    12    8    0.7238100052"
    Verify Region List Table Cell Content    12    9    320.8

    Verify Region List Table Cell Content    13    5    Annotation 12
    Verify Region List Table Cell Content    13    6    Polygon - Ann
    Verify Region List Table Cell Content    13    7    17:56:21.5405403767
    Verify Region List Table Cell Content    13    7    -21:57:24.9951658948
    Verify Region List Table Cell Content    13    8    2.4000000000"
    Verify Region List Table Cell Content    13    8    6.0190498352"
    Verify Region List Table Cell Content    13    9    0.0

    Verify Region List Table Cell Content    14    5    Annotation 13
    Verify Region List Table Cell Content    14    6    Polyline - Ann
    Verify Region List Table Cell Content    14    7    17:56:21.1037842233
    Verify Region List Table Cell Content    14    7    -21:57:15.3570756371
    Verify Region List Table Cell Content    14    8    4.4190460205"
    Verify Region List Table Cell Content    14    8    2.6666656494"
    Verify Region List Table Cell Content    14    9    0.0

    Verify Region List Table Cell Content    15    5    Annotation 14
    Verify Region List Table Cell Content    15    6    Vector - Ann
    Verify Region List Table Cell Content    15    7    17:56:21.0298493532
    Verify Region List Table Cell Content    15    7    -21:57:19.3189741642
    Verify Region List Table Cell Content    15    8    5.8607238324"
    Verify Region List Table Cell Content    15    9    296.2

    Verify Region List Table Cell Content    16    5    Annotation 15
    Verify Region List Table Cell Content    16    6    Text - Ann
    Verify Region List Table Cell Content    16    7    17:56:21.1174730967
    Verify Region List Table Cell Content    16    7    -21:57:23.0142183987
    Verify Region List Table Cell Content    16    8    7.8476196289"
    Verify Region List Table Cell Content    16    8    0.9904749870"
    Verify Region List Table Cell Content    16    9    0.0

    Verify Region List Table Cell Content    17    5    Annotation 16
    Verify Region List Table Cell Content    17    6    Compass - Ann
    Verify Region List Table Cell Content    17    7    17:56:21.0654433078
    Verify Region List Table Cell Content    17    7    -21:57:28.1570746934
    Verify Region List Table Cell Content    17    8    2.5808450699"
    Verify Region List Table Cell Content    17    8    2.5808450699"
    Verify Region List Table Cell Content    17    9    0.0

    Verify Region List Table Cell Content    18    5    Annotation 17
    Verify Region List Table Cell Content    18    6    Ruler - Ann
    Verify Region List Table Cell Content    18    7    17:56:20.7231550878
    Verify Region List Table Cell Content    18    7    -21:57:26.1189296768
    Verify Region List Table Cell Content    18    8    4.9764956886"
    Verify Region List Table Cell Content    18    9    146.6

    # annotation 1, 2: filled square point and open square point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    218,66,218,97
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    222,63,221,94

    # annotation 3, 4: filled circle point and open circle point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    221,120,220,150
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    221,123,220,152

    # annotation 5, 6: filled diamond point and open diamond point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    220,180,219,209
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    220,182,219,212   

    # annotation 7, 8: plus point and cross point 
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    220,244,219,275

    # annotation 9: line
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    196,378,263,316

    # annotation 10: rectangle
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    285,37,272,61
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    285,37,332,93
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    285,37,345,69

    # annotation 11: ellipse
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    329,125,296,143
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    329,125,287,175
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    329,125,319,160

    # annotation 12: polygon
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    304,211,286,326
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    304,211,332,313

    # annotation 13: polyline
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,54,394,105
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,54,438,60
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,54,470,103

    # annotation 14: vector
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    498,132,397,182
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    498,132,403,174
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    498,132,407,182

    # annotation 15: text
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,400,228
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,411,225
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,429,231
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,436,229
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,451,235
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,454,233
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,473,224

    # annotation 16: compass
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,438,280
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,388,330
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,442,257
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,380,335

    # annotation 17: ruler
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,250,505,330
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,250,558,330
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,250,507,298
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,250,555,299
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Import World Coordinate ds9 Annotation Made In CARTA
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Load Region File    all_annotation_generated_with_carta.reg
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    
    Click Element    //*[contains(text(), "Region List")]
    Click Element    ${X_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    Set Selenium Speed    0
    Verify Region List Table Cell Content    2    5    Annotation 1
    Verify Region List Table Cell Content    2    6    Point - Ann
    Verify Region List Table Cell Content    2    7    17:56:21.8622794349
    Verify Region List Table Cell Content    2    7    -21:57:14.5189226740
    Verify Region List Table Cell Content    2    8    ${EMPTY}
    Verify Region List Table Cell Content    2    9    0.0

    Verify Region List Table Cell Content    3    5    Annotation 2
    Verify Region List Table Cell Content    3    6    Point - Ann
    Verify Region List Table Cell Content    3    7    17:56:21.8622813589
    Verify Region List Table Cell Content    3    7    -21:57:16.0808291077
    Verify Region List Table Cell Content    3    8    ${EMPTY}
    Verify Region List Table Cell Content    3    9    0.0

    Verify Region List Table Cell Content    4    5    Annotation 3
    Verify Region List Table Cell Content    4    6    Point - Ann
    Verify Region List Table Cell Content    4    7    17:56:21.8622830457
    Verify Region List Table Cell Content    4    7    -21:57:17.5665423039
    Verify Region List Table Cell Content    4    8    ${EMPTY}
    Verify Region List Table Cell Content    4    9    0.0

    Verify Region List Table Cell Content    5    5    Annotation 4
    Verify Region List Table Cell Content    5    6    Point - Ann
    Verify Region List Table Cell Content    5    7    17:56:21.8650228745
    Verify Region List Table Cell Content    5    7    -21:57:19.0903499894
    Verify Region List Table Cell Content    5    8    ${EMPTY}
    Verify Region List Table Cell Content    5    9    0.0

    Verify Region List Table Cell Content    6    5    Annotation 5
    Verify Region List Table Cell Content    6    6    Point - Ann
    Verify Region List Table Cell Content    6    7    17:56:21.8677629663
    Verify Region List Table Cell Content    6    7    -21:57:20.6141614866
    Verify Region List Table Cell Content    6    8    ${EMPTY}
    Verify Region List Table Cell Content    6    9    0.0

    Verify Region List Table Cell Content    7    5    Annotation 6
    Verify Region List Table Cell Content    7    6    Point - Ann
    Verify Region List Table Cell Content    7    7    17:56:21.8705030334
    Verify Region List Table Cell Content    7    7    -21:57:22.1379699291
    Verify Region List Table Cell Content    7    8    ${EMPTY}
    Verify Region List Table Cell Content    7    9    0.0

    Verify Region List Table Cell Content    8    5    Annotation 7
    Verify Region List Table Cell Content    8    6    Point - Ann
    Verify Region List Table Cell Content    8    7    17:56:21.8677665629
    Verify Region List Table Cell Content    8    7    -21:57:23.7760633417
    Verify Region List Table Cell Content    8    8    ${EMPTY}
    Verify Region List Table Cell Content    8    9    0.0

    Verify Region List Table Cell Content    9    5    Annotation 8
    Verify Region List Table Cell Content    9    6    Point - Ann
    Verify Region List Table Cell Content    9    7    17:56:21.8705066388
    Verify Region List Table Cell Content    9    7    -21:57:25.3760650216
    Verify Region List Table Cell Content    9    8    ${EMPTY}
    Verify Region List Table Cell Content    9    9    0.0

    Verify Region List Table Cell Content    10    5    Annotation 9
    Verify Region List Table Cell Content    10    6    Line - Ann
    Verify Region List Table Cell Content    10    7    17:56:21.8321743968
    Verify Region List Table Cell Content    10    7    -21:57:29.0332146874
    Verify Region List Table Cell Content    10    8    4.7975781796"
    Verify Region List Table Cell Content    10    9    313.1

    Verify Region List Table Cell Content    11    5    Annotation 10
    Verify Region List Table Cell Content    11    6    Rectangle - Ann
    Verify Region List Table Cell Content    11    7    17:56:21.5419044118
    Verify Region List Table Cell Content    11    7    -21:57:14.6332619957
    Verify Region List Table Cell Content    11    8    3.5048000336"
    Verify Region List Table Cell Content    11    8    1.3713999748"
    Verify Region List Table Cell Content    11    9    331.9

    Verify Region List Table Cell Content    12    5    Annotation 11
    Verify Region List Table Cell Content    12    6    Ellipse - Ann
    Verify Region List Table Cell Content    12    7    17:56:21.5419065685
    Verify Region List Table Cell Content    12    7    -21:57:18.9761147805
    Verify Region List Table Cell Content    12    8    1.6761999130"
    Verify Region List Table Cell Content    12    8    0.7237999916"
    Verify Region List Table Cell Content    12    9    320.8

    Verify Region List Table Cell Content    13    5    Annotation 12
    Verify Region List Table Cell Content    13    6    Polygon - Ann
    Verify Region List Table Cell Content    13    7    17:56:21.5405405138
    Verify Region List Table Cell Content    13    7    -21:57:24.9951639874
    Verify Region List Table Cell Content    13    8    2.3999992371"
    Verify Region List Table Cell Content    13    8    6.0190460205"
    Verify Region List Table Cell Content    13    9    0.0

    Verify Region List Table Cell Content    14    5    Annotation 13
    Verify Region List Table Cell Content    14    6    Polyline - Ann
    Verify Region List Table Cell Content    14    7    17:56:21.1037841959
    Verify Region List Table Cell Content    14    7    -21:57:15.3570764000
    Verify Region List Table Cell Content    14    8    4.4190483093"
    Verify Region List Table Cell Content    14    8    2.6666641235"
    Verify Region List Table Cell Content    14    9    0.0

    Verify Region List Table Cell Content    15    5    Annotation 14
    Verify Region List Table Cell Content    15    6    Vector - Ann
    Verify Region List Table Cell Content    15    7    17:56:21.0298485581
    Verify Region List Table Cell Content    15    7    -21:57:19.3189684421
    Verify Region List Table Cell Content    15    8    5.8607003160"
    Verify Region List Table Cell Content    15    9    296.2

    Verify Region List Table Cell Content    16    5    Annotation 15
    Verify Region List Table Cell Content    16    6    Text - Ann
    Verify Region List Table Cell Content    16    7    17:56:21.1174729871
    Verify Region List Table Cell Content    16    7    -21:57:23.0142206875
    Verify Region List Table Cell Content    16    8    7.8475997925"
    Verify Region List Table Cell Content    16    8    0.9904999733"
    Verify Region List Table Cell Content    16    9    0.0

    Verify Region List Table Cell Content    17    5    Annotation 16
    Verify Region List Table Cell Content    17    6    Compass - Ann
    Verify Region List Table Cell Content    17    7    17:56:21.0654431981
    Verify Region List Table Cell Content    17    7    -21:57:28.1570724046
    Verify Region List Table Cell Content    17    8    2.5808000565"
    Verify Region List Table Cell Content    17    8    2.5808000565"
    Verify Region List Table Cell Content    17    9    0.0

    Verify Region List Table Cell Content    18    5    Annotation 17
    Verify Region List Table Cell Content    18    6    Ruler - Ann
    Verify Region List Table Cell Content    18    7    17:56:20.7231551427
    Verify Region List Table Cell Content    18    7    -21:57:26.1189289139
    Verify Region List Table Cell Content    18    8    4.9764994849"
    Verify Region List Table Cell Content    18    9    146.6

    # annotation 1, 2: filled square point and open square point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    218,66,218,97
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    222,63,221,94

    # annotation 3, 4: filled circle point and open circle point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    221,120,220,150
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    221,123,220,152

    # annotation 5, 6: filled diamond point and open diamond point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    220,180,219,209
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    220,182,219,212   

    # annotation 7, 8: plus point and cross point 
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    220,244,219,275

    # annotation 9: line
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    196,378,263,316

    # annotation 10: rectangle
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    285,37,272,61
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    285,37,332,93
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    285,37,345,69

    # annotation 11: ellipse
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    329,125,296,143
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    329,125,287,175
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    329,125,319,160

    # annotation 12: polygon
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    304,211,286,326
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    304,211,332,313

    # annotation 13: polyline
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,54,394,105
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,54,438,60
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,54,470,103

    # annotation 14: vector
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    498,132,397,182
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    498,132,403,174
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    498,132,407,182

    # annotation 15: text
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,400,228
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,411,225
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,429,231
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,436,229
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,451,235
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,454,233
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,473,224

    # annotation 16: compass
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,438,280
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,388,330
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,442,257
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,380,335

    # annotation 17: ruler
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,250,505,330
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,250,558,330
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,250,513,296
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Import Image Coordinate ds9 Annotation Made In CARTA
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    Load Region File    all_annotation_generated_with_carta_pix.reg
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${VIEWER_DIV}    check_${key}.png
    
    Click Element    //*[contains(text(), "Region List")]
    Click Element    ${X_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0

    Set Selenium Speed    0
    Verify Region List Table Cell Content    2    5    Annotation 1
    Verify Region List Table Cell Content    2    6    Point - Ann
    Verify Region List Table Cell Content    2    7    17:56:21.8622692350
    Verify Region List Table Cell Content    2    7    -21:57:14.5190905229
    Verify Region List Table Cell Content    2    8    ${EMPTY}
    Verify Region List Table Cell Content    2    9    0.0

    Verify Region List Table Cell Content    3    5    Annotation 2
    Verify Region List Table Cell Content    3    6    Point - Ann
    Verify Region List Table Cell Content    3    7    17:56:21.8622710077
    Verify Region List Table Cell Content    3    7    -21:57:16.0805895470
    Verify Region List Table Cell Content    3    8    ${EMPTY}
    Verify Region List Table Cell Content    3    9    0.0

    Verify Region List Table Cell Content    4    5    Annotation 3
    Verify Region List Table Cell Content    4    6    Point - Ann
    Verify Region List Table Cell Content    4    7    17:56:21.8622726948
    Verify Region List Table Cell Content    4    7    -21:57:17.5665896084
    Verify Region List Table Cell Content    4    8    ${EMPTY}
    Verify Region List Table Cell Content    4    9    0.0

    Verify Region List Table Cell Content    5    5    Annotation 4
    Verify Region List Table Cell Content    5    6    Point - Ann
    Verify Region List Table Cell Content    5    7    17:56:21.8650058607
    Verify Region List Table Cell Content    5    7    -21:57:19.0905895562
    Verify Region List Table Cell Content    5    8    ${EMPTY}
    Verify Region List Table Cell Content    5    9    0.0

    Verify Region List Table Cell Content    6    5    Annotation 5
    Verify Region List Table Cell Content    6    6   Point - Ann
    Verify Region List Table Cell Content    6    7    17:56:21.8677749625
    Verify Region List Table Cell Content    6    7    -21:57:20.6140890047
    Verify Region List Table Cell Content    6    8    ${EMPTY}
    Verify Region List Table Cell Content    6    9    0.0

    Verify Region List Table Cell Content    7    5    Annotation 6
    Verify Region List Table Cell Content    7    6    Point - Ann
    Verify Region List Table Cell Content    7    7    17:56:21.8705081611
    Verify Region List Table Cell Content    7    7    -21:57:22.1380881836
    Verify Region List Table Cell Content    7    8    ${EMPTY}
    Verify Region List Table Cell Content    7    9    0.0

    Verify Region List Table Cell Content    8    5    Annotation 7
    Verify Region List Table Cell Content    8    6    Point - Ann
    Verify Region List Table Cell Content    8    7    17:56:21.8677785867
    Verify Region List Table Cell Content    8    7    -21:57:23.7760885160
    Verify Region List Table Cell Content    8    8    ${EMPTY}
    Verify Region List Table Cell Content    8    9    0.0

    Verify Region List Table Cell Content    9    5    Annotation 8
    Verify Region List Table Cell Content    9    6    Point - Ann
    Verify Region List Table Cell Content    9    7    17:56:21.8705118898
    Verify Region List Table Cell Content    9    7    -21:57:25.3760879086
    Verify Region List Table Cell Content    9    8    ${EMPTY}
    Verify Region List Table Cell Content    9    9    0.0

    Verify Region List Table Cell Content    10    5    Annotation 9
    Verify Region List Table Cell Content    10    6    Line - Ann
    Verify Region List Table Cell Content    10    7    17:56:21.8321675415
    Verify Region List Table Cell Content    10    7    -21:57:29.0330963379
    Verify Region List Table Cell Content    10    8    4.7976244157"
    Verify Region List Table Cell Content    10    9    313.1

    Verify Region List Table Cell Content    11    5    Annotation 10
    Verify Region List Table Cell Content    11    6    Rectangle - Ann
    Verify Region List Table Cell Content    11    7    17:56:21.5419044118
    Verify Region List Table Cell Content    11    7    -21:57:14.6331414513
    Verify Region List Table Cell Content    11    8    3.5049999237"
    Verify Region List Table Cell Content    11    8    1.3715000153"
    Verify Region List Table Cell Content    11    9    331.9

    Verify Region List Table Cell Content    12    5    Annotation 11
    Verify Region List Table Cell Content    12    6    Ellipse - Ann
    Verify Region List Table Cell Content    12    7    17:56:21.5419066233
    Verify Region List Table Cell Content    12    7    -21:57:18.9761407204
    Verify Region List Table Cell Content    12    8    1.6760000229"
    Verify Region List Table Cell Content    12    8    0.7239999771"
    Verify Region List Table Cell Content    12    9    320.8

    Verify Region List Table Cell Content    13    5    Annotation 12
    Verify Region List Table Cell Content    13    6    Polygon - Ann
    Verify Region List Table Cell Content    13    7    17:56:21.5405439550
    Verify Region List Table Cell Content    13    7    -21:57:24.9951409081
    Verify Region List Table Cell Content    13    8    2.4000003815"
    Verify Region List Table Cell Content    13    8    6.0189998627"
    Verify Region List Table Cell Content    13    9    0.0

    Verify Region List Table Cell Content    14    5    Annotation 13
    Verify Region List Table Cell Content    14    6    Polyline - Ann
    Verify Region List Table Cell Content    14    7    17:56:21.1037833185
    Verify Region List Table Cell Content    14    7    -21:57:15.3571481162
    Verify Region List Table Cell Content    14    8    4.4194999695"
    Verify Region List Table Cell Content    14    8    2.6669998169"
    Verify Region List Table Cell Content    14    9    0.0

    Verify Region List Table Cell Content    15    5    Annotation 14
    Verify Region List Table Cell Content    15    6    Vector - Ann
    Verify Region List Table Cell Content    15    7    17:56:21.0298367128
    Verify Region List Table Cell Content    15    7    -21:57:19.3187410850
    Verify Region List Table Cell Content    15    8    5.8604994530"
    Verify Region List Table Cell Content    15    9    296.2

    Verify Region List Table Cell Content    16    5    Annotation 15
    Verify Region List Table Cell Content    16    6    Text - Ann
    Verify Region List Table Cell Content    16    7    17:56:21.1174558769
    Verify Region List Table Cell Content    16    7    -21:57:23.0141489702
    Verify Region List Table Cell Content    16    8    7.8474998474"
    Verify Region List Table Cell Content    16    8    0.9904999733"
    Verify Region List Table Cell Content    16    9    0.0

    Verify Region List Table Cell Content    17    5    Annotation 16
    Verify Region List Table Cell Content    17    6    Compass - Ann
    Verify Region List Table Cell Content    17    7    17:56:21.0654483531
    Verify Region List Table Cell Content    17    7    -21:57:28.1571448843
    Verify Region List Table Cell Content    17    8    2.5809999466"
    Verify Region List Table Cell Content    17    8    2.5809999466"
    Verify Region List Table Cell Content    17    9    0.0

    Verify Region List Table Cell Content    18    5    Annotation 17
    Verify Region List Table Cell Content    18    6    Ruler - Ann
    Verify Region List Table Cell Content    18    7    17:56:20.7231534976
    Verify Region List Table Cell Content    18    7    -21:57:26.1188447995
    Verify Region List Table Cell Content    18    8    4.9766758483"
    Verify Region List Table Cell Content    18    9    146.6

    # annotation 1, 2: filled square point and open square point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    218,66,218,97
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    222,63,221,94

    # annotation 3, 4: filled circle point and open circle point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    221,120,220,150
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    221,123,220,152

    # annotation 5, 6: filled diamond point and open diamond point
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    220,180,219,209
    PNG Two Pixels Should Not Have Matched RGBA    check_${key}.png    220,182,219,212   

    # annotation 7, 8: plus point and cross point 
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    220,244,219,275

    # annotation 9: line
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    196,378,263,316

    # annotation 10: rectangle
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    285,37,272,61
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    285,37,332,93
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    285,37,345,69

    # annotation 11: ellipse
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    329,125,296,143
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    329,125,287,175
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    329,125,319,160

    # annotation 12: polygon
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    304,211,286,326
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    304,211,332,313

    # annotation 13: polyline
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,54,394,105
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,54,438,60
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,54,470,103

    # annotation 14: vector
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    498,132,397,182
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    498,132,403,174
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    498,132,407,182

    # annotation 15: text
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,400,228
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,411,225
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,429,231
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,436,229
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,451,235
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,454,233
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    385,233,473,224

    # annotation 16: compass
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,438,280
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,388,330
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,442,257
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    438,329,380,335

    # annotation 17: ruler
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,250,505,330
    PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,250,558,330
    #PNG Two Pixels Should Have Matched RGBA    check_${key}.png    558,250,513,296
    Remove Files    check_${key}.png
    [Teardown]    Kill carta_backend And Close Browser


Creating Annotations And Export As Region Files
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    HD163296_CO_2_1.mom0.fits
    # point
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-point
    Click Element At Coordinates    ${VIEWER_DIV}    -150    -150
    # line
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-line
    Drag And Drop By Offset    ${VIEWER_DIV}    50    -50
    # rectangle
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-rectangle
    Drag And Drop By Offset    ${VIEWER_DIV}    80    60
    # ellipse
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-ellipse
    Drag And Drop By Offset    ${VIEWER_DIV}    50    80
    # polygon
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-polygon
    Click Element At Coordinates    ${VIEWER_DIV}    -110    -110
    Click Element At Coordinates    ${VIEWER_DIV}    120    -15
    Double Click Element    ${VIEWER_DIV}
    # polyline
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-polyline
    Click Element At Coordinates    ${VIEWER_DIV}    110    110
    Click Element At Coordinates    ${VIEWER_DIV}    -60    75
    Double Click Element    ${VIEWER_DIV}
    # vector
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-vector
    Drag And Drop By Offset    ${VIEWER_DIV}    100    100
    # text
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-text
    Drag And Drop By Offset    ${VIEWER_DIV}    -100    -100
    # compass
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-compass
    Click Element At Coordinates    ${VIEWER_DIV}    78    -90
    # ruler
    Click Element    data:testid:annotation-shortcut-dropdown
    Click Element    data:testid:annotation-shortcut-dropdown-ruler
    Drag And Drop By Offset    ${VIEWER_DIV}    -90    45

    # delete region files from previous tests if any
    Remove Files    ${INITIAL_IMAGE_FOLDER}/e2e_check_annotation_world.crtf    ${INITIAL_IMAGE_FOLDER}/e2e_check_annotation_pixel.crtf    ${INITIAL_IMAGE_FOLDER}/e2e_check_annotation_pixel.reg    ${INITIAL_IMAGE_FOLDER}/e2e_check_annotation_world.reg

    # save as a crtf region file in world coordinate
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Export Regions")]
    # not including vector and text due to CI
    Click Element    //*[contains(text(), "Annotation 7")]
    Click Element    //*[contains(text(), "Annotation 8")]
    Input Text    //input[@placeholder="Enter file name"]    e2e_check_annotation_world.crtf
    Click Element    //*[contains(text(), "Export regions")]

    # save as a crtf region file in pixel coordinate
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Export Regions")]
    # not including vector and text due to CI
    Click Element    //*[contains(text(), "Annotation 7")]
    Click Element    //*[contains(text(), "Annotation 8")]
    Click Element    //*[contains(text(), "World")]
    Click Element    //*[contains(text(), "Pixel coordinates")]
    Input Text    //input[@placeholder="Enter file name"]    e2e_check_annotation_pixel.crtf
    Click Element    //*[contains(text(), "Export regions")]

    # save as a ds9 region file in pixel coordinate
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Export Regions")]
    # not including vector and text due to CI
    Click Element    //*[contains(text(), "Annotation 7")]
    Click Element    //*[contains(text(), "Annotation 8")]
    Click Element    data:testid:export-region-file-type-dropdown
    Click Element    //*[contains(text(), "DS9 region file")]
    Input Text    //input[@placeholder="Enter file name"]    e2e_check_annotation_pixel.reg
    Click Element    //*[contains(text(), "Export regions")]

    # save as a ds9 region file in world coordinate
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Export Regions")]
    # not including vector and text due to CI
    Click Element    //*[contains(text(), "Annotation 7")]
    Click Element    //*[contains(text(), "Annotation 8")]
    Click Element    //*[contains(text(), "Pixel")]
    Click Element    //*[contains(text(), "World coordinates")]
    Input Text    //input[@placeholder="Enter file name"]    e2e_check_annotation_world.reg
    Click Element    //*[contains(text(), "Export regions")]

    # compare generated regions files with snapshot region files
    Set Selenium Speed    0
    ${test_world_crtf} =    Get File    ${INITIAL_IMAGE_FOLDER}/e2e_check_annotation_world.crtf
    ${snapshot_world_crtf} =    Get File    ${SNAPSHOT_FOLDER}/e2e_check_annotation_world.crtf
    Should Be Equal As Strings    ${test_world_crtf}    ${snapshot_world_crtf}

    ${test_pixel_crtf} =    Get File    ${INITIAL_IMAGE_FOLDER}/e2e_check_annotation_pixel.crtf
    ${snapshot_pixel_crtf} =    Get File    ${SNAPSHOT_FOLDER}/e2e_check_annotation_pixel.crtf
    Should Be Equal As Strings    ${test_pixel_crtf}    ${snapshot_pixel_crtf}

    ${test_pixel_ds9} =    Get File    ${INITIAL_IMAGE_FOLDER}/e2e_check_annotation_pixel.reg
    ${snapshot_pixel_ds9} =    Get File    ${SNAPSHOT_FOLDER}/e2e_check_annotation_pixel.reg
    Should Be Equal As Strings    ${test_pixel_ds9}    ${snapshot_pixel_ds9}

    ${test_world_ds9} =    Get File    ${INITIAL_IMAGE_FOLDER}/e2e_check_annotation_world.reg
    ${snapshot_world_ds9} =    Get File    ${SNAPSHOT_FOLDER}/e2e_check_annotation_world.reg
    Should Be Equal As Strings    ${test_world_ds9}    ${snapshot_world_ds9}

    Remove Files    ${INITIAL_IMAGE_FOLDER}/e2e_check_annotation_world.crtf    ${INITIAL_IMAGE_FOLDER}/e2e_check_annotation_pixel.crtf    ${INITIAL_IMAGE_FOLDER}/e2e_check_annotation_pixel.reg    ${INITIAL_IMAGE_FOLDER}/e2e_check_annotation_world.reg
    [Teardown]    Kill carta_backend And Close Browser

Text Annotation
    [Documentation]    Check the size, the font, the alignment and the angle of a text on the image. The box of a text has a size in pixels of the screen, and the
    ...    dialog shows it in pixels of the image.
    [Setup]    Setup Region Test
    Zoom Image To Fit
    Import Regions    text.reg    image    \# text(51,41) text={Hello} font="helvetica 20 bold roman" color=yellow
    Region Fields Should Be    1    Enter text annotation=Hello    Font size=20    Font=Helvetica    Font style=Bold    Text alignment=Center    P.A.=0
    ${points}    ${zoom}=    Get Screen Positions    ${{[(50, 40)]}}
    ${x}    ${y}=    Set Variable    ${points}[0]
    # a box of 60 x 40 pixels of the image
    Open Region Dialog    1
    Fill Region Field    Width    60
    Fill Region Field    Height    40
    Fill Region Field    Enter text annotation    HHH
    Close Region Dialog
    Region Fields Should Be    1    X Coordinate=50    Y Coordinate=40    Width=60    Height=40    X Coordinate 2=20    Y Coordinate 2=20    X Coordinate 3=80    Y Coordinate 3=60
    Region Fields Should Be    1    Width=3.6000000000'    Height=2.4000000000'    coordinates=World
    ${left}    ${right}=    Evaluate    [${x} - 30 * ${zoom}, ${x} + 30 * ${zoom}]
    ${top}    ${bottom}=    Evaluate    [${y} - 20 * ${zoom}, ${y} + 20 * ${zoom}]
    # the capital letters are a few pixels away from the edges of the line
    FOR    ${alignment}    ${bounds}    IN
    ...    Upper left    ${{[${left}, ${top}, None, None]}}
    ...    Upper right    ${{[None, ${top}, ${right}, None]}}
    ...    Lower left    ${{[${left}, None, None, ${bottom}]}}
    ...    Lower right    ${{[None, None, ${right}, ${bottom}]}}
        Select Region Setting    1    Text alignment    ${alignment}
        Capture Regions    text.png
        Color Should Have Bounds    ${TEST_FOLDER}/text.png    255,255,0    ${bounds}    tolerance=5
    END
    Select Region Setting    1    Text alignment    Center
    Capture Regions    text.png
    ${small}=    Get Bounds Of Color    ${TEST_FOLDER}/text.png    255,255,0
    Bounds Should Have Center    ${small}    ${x}    ${y}
    # twice the size of the font
    Open Region Dialog    1
    Fill Region Field    Font size    40
    Close Region Dialog
    Capture Regions    large.png
    ${large}=    Get Bounds Of Color    ${TEST_FOLDER}/large.png    255,255,0
    Bounds Should Have Center    ${large}    ${x}    ${y}
    # a rotated text
    Open Region Dialog    1
    Fill Region Field    P.A.    90
    Close Region Dialog
    Capture Regions    rotated.png
    ${rotated}=    Get Bounds Of Color    ${TEST_FOLDER}/rotated.png    255,255,0
    Bounds Should Have Center    ${rotated}    ${x}    ${y}
    IF    $small
        ${small}    ${large}    ${rotated}=    Evaluate    [(b[2] - b[0] + 1, b[3] - b[1] + 1) for b in ($small, $large, $rotated)]
        # the outline of the letters is 2 pixels wide for both sizes
        Values Should Match    ${large}    ${{[2 * size - 2 for size in $small]}}    4
        Values Should Match    ${rotated}    ${{$large[::-1]}}    2.5
    END
    [Teardown]    Teardown Load Image Test

Shapes Of Point Annotations
    [Documentation]    Check the eight shapes on the image. The size is in pixels of the screen, without half of the line width at each side.
    [Setup]    Setup Region Test
    Zoom Image To Fit
    ${positions}=    Evaluate    [(20 + 20 * (index % 4), 55 - 30 * (index // 4)) for index in range(8)]
    ${shapes}=    Create List    circle    circle fill    box    box fill    diamond    diamond fill    cross    x
    ${lines}=    Evaluate    [f"# point({x + 1},{y + 1}) color=yellow width=2 point={shape.split()[0]} 30{' fill=1' if 'fill' in shape else ''}" for (x, y), shape in zip($positions, $shapes)]
    Import Regions    points.reg    image    @{lines}
    Number Of Regions Should Be    8
    Capture Regions    points.png
    ${points}    ${zoom}=    Get Screen Positions    ${positions}
    FOR    ${point}    ${shape}    IN ZIP    ${points}    ${shapes}
        ${region}=    Evaluate    ','.join(str(round(value)) for value in ($point[0] - 25, $point[1] - 25, $point[0] + 25, $point[1] + 25))
        ${paths}=    Get Point Shape    @{point}    ${shape}    30
        IF    'fill' in $shape
            # all pixels inside of the outline have the color
            Color Should Have Bounds    ${TEST_FOLDER}/points.png    255,255,0    ${{[$point[0] - 15.5, $point[1] - 15.5, $point[0] + 15.5, $point[1] + 15.5]}}    ${region}    tolerance=2
            Color Should Fill Shape    ${TEST_FOLDER}/points.png    255,255,0    ${paths}[0]    ${region}
        ELSE
            Color Should Follow Paths    ${TEST_FOLDER}/points.png    255,255,0    ${paths}    ${region}    tolerance=2.3
        END
    END
    # a size in the dialog
    Open Region Dialog    3
    Click Element    data:testid:region-dialog-styling-tab-title
    Fill Region Field    Point size    16
    Close Region Dialog
    Capture Regions    points.png
    ${paths}=    Get Point Shape    @{points}[2]    box    16
    Color Should Follow Paths    ${TEST_FOLDER}/points.png    255,255,0    ${paths}    ${{','.join(str(round(value)) for value in ($points[2][0] - 25, $points[2][1] - 25, $points[2][0] + 25, $points[2][1] + 25))}}    tolerance=2.3
    [Teardown]    Teardown Load Image Test

Vector, Compass And Ruler Annotations
    [Documentation]    Check the lines and the arrowheads on the image, and the length of the ruler. The length of the compass is in pixels of the screen.
    [Setup]    Setup Region Test
    Zoom Image To Fit
    Import Regions    annotations.reg
    ...    image
    ...    \# vector(11,61,40,0) vector=1 color=yellow width=2
    ...    \# compass(81,46,100) compass=icrs {N} {E} 1 1 color=lime width=2 font="helvetica 12 normal roman"
    ...    \# ruler(11,11,31,26) ruler=icrs degrees color=red width=2 font="helvetica 12 normal roman"
    ${points}    ${zoom}=    Get Screen Positions    ${{[(10, 60), (50, 60), (80, 45), (10, 10), (30, 25)]}}
    # the length of the ruler is 25 pixels or 90 arcsec
    Region Size Should Be    3    90
    # vector: the arrowhead is a triangle, whose width at half of its length is half of the full one
    Open Region Dialog    1
    Click Element    data:testid:region-dialog-styling-tab-title
    Fill Region Field    Length px    40    index=2
    Fill Region Field    Width px    30
    Close Region Dialog
    Capture Regions    annotations.png
    ${image}=    Set Variable    ${TEST_FOLDER}/annotations.png
    ${x}    ${y}=    Set Variable    ${points}[1]
    Color Should Have Bounds    ${image}    255,255,0    ${{[$points[0][0], ${y} - 16, ${x}, ${y} + 16]}}    tolerance=3
    Color Should Cross Line At    ${image}    column ${{round(${x} - 20)}}    255,255,0    ${{[${y}]}}    ${{${y} - 40}}    ${{${y} + 40}}    width=17    width_tolerance=3
    Color Should Cross Line At    ${image}    column ${{round(${x} - 60)}}    255,255,0    ${{[${y}]}}    ${{${y} - 40}}    ${{${y} + 40}}    width=2
    # compass: the north is up and the east is left. Compare the widths of the lines close to their ends
    ${x}    ${y}=    Set Variable    ${points}[2]
    Compass Lines Should Have Arrowheads    ${image}    ${x}    ${y}    north=${True}    east=${True}
    FOR    ${arrowhead}    ${north}    ${east}    IN    North    ${True}    ${False}    East    ${False}    ${True}
        Select Region Setting    2    Show arrowhead    ${arrowhead}
        Capture Regions    annotations.png
        Compass Lines Should Have Arrowheads    ${image}    ${x}    ${y}    ${north}    ${east}
    END
    # ruler: a line between the points, and two sides along the axes
    ${start}    ${end}=    Evaluate    $points[3:5]
    ${corner}=    Evaluate    ($end[0], $start[1])
    # away from the texts
    ${quarter}=    Evaluate    [round($start[index] + ($end[index] - $start[index]) / 8) for index in range(2)]
    Color Should Cross Line At    ${image}    column ${quarter}[0]    255,0,0    ${{[$start[1] + ($end[1] - $start[1]) * (${quarter}[0] - $start[0]) / ($end[0] - $start[0]), $start[1]]}}    ${{$end[1] - 10}}    ${{$start[1] + 10}}    position_tolerance=2
    [Teardown]    Teardown Load Image Test

Export And Import Of Annotations
    [Documentation]    The annotations have the same positions and styles after an export and an import, for both file types and both types of coordinates.
    [Setup]    Setup Region Test
    Zoom Image To Fit
    @{regions}=    Create List    Point - Ann 20 30 0 0 0    Vector - Ann 20 60 20 90    Ruler - Ann 20 15 22.3607 116.6    Rectangle - Ann 50 40 10 20 30    Ellipse - Ann 50 60 10 5 300    Polygon - Ann 80 65 20 10 0
    Import Regions    annotations.reg
    ...    image
    ...    \# point(21,31) point=diamond 12 color=red
    ...    \# vector(11,61,20,0) vector=1 color=yellow width=4
    ...    \# ruler(11,11,31,21) ruler=icrs degrees color=green font="times 14 bold roman"
    ...    \# box(51,41,10,20,30) color=orange dash=1 dashlist=6 6
    ...    \# ellipse(51,61,10,5,30) color=white
    ...    \# polygon(71,61,91,61,91,71) color=magenta
    ...    \# text(81,41) text={Hello world} font="times 18 bold italic" color=red textangle=30
    ...    \# compass(81,21,60) compass=icrs {Up} {Left} 0 1 color=yellow font="courier 16 bold roman"
    Check Annotations    ${regions}
    FOR    ${name}    ${coordinates}    IN    pixel.reg    Pixel    world.reg    World    pixel.crtf    Pixel    world.crtf    World
        Export Region File    ${name}    ${coordinates}
        Delete All Regions
        Import Region File    ${name}
        Check Annotations    ${regions}
        # CARTA does not write the dash length to a CASA file, and the font of a ruler to a ds9 file
        IF    $name.endswith('.reg')
            Region Fields Should Be    4    Dash length=6
        ELSE
            Region Fields Should Be    3    Font size=14    Font=Times    Font style=Bold
        END
        # start the next export with the original annotations
        Delete All Regions
        Import Region File    annotations.reg
    END
    [Teardown]    Teardown Load Image Test

Text After Unmatching And Vector On Non-square Pixels
    [Documentation]    This test fails because of two issues of CARTA: the box of a text is twice as large on the screen after the image is unmatched from one
    ...    whose pixels are twice as large, and the end of a vector moves after an export to a ds9 file in world coordinates, if the pixels are not square.
    [Setup]    Setup Region Test
    Create FITS File    ${TEST_FOLDER}/half.fits    -32    0 * x    200    160    &{SKY_IMAGE_HEADER}    CRPIX1=101.0    CRPIX2=81.0    CDELT1=-0.0005    CDELT2=0.0005
    Load Generated Image    half.fits    item=Append Image    button=Append
    Click Matching Button    1    XY
    Show Widget    region-list-0
    Import Regions    text.reg    image    \# textbox(51,41,100,60,0) align=left    \# text(51,41) color=yellow text={Hello} font="helvetica 20 normal roman"
    Region Fields Should Be    1    Text alignment=Left
    # the second image is at the right side
    ${stage}=    Set Variable    xpath:(//*[contains(concat(" ", @class, " "), " region-stage ")])[2]
    ${width}    ${height}=    Get Element Size    ${stage}
    Capture Regions    matched.png    ${stage}
    # the text is at the left side of the box, so it moves with the size of the box
    Color Should Have Bounds    ${TEST_FOLDER}/matched.png    255,255,0    ${{[${width} / 2 - 50, None, None, None]}}    tolerance=4
    Click Matching Button    1    XY
    Capture Regions    unmatched.png    ${stage}
    # the center of the image moves by a few pixels, but a larger box moves the text by 50 pixels
    Run Keyword And Continue On Failure    Color Should Have Bounds    ${TEST_FOLDER}/unmatched.png    255,255,0    ${{[${width} / 2 - 50, None, None, None]}}    tolerance=10
    # vectors on an image with pixels of 7.2 x 3.6 arcsec
    Load Sky Image    CDELT1=-0.002
    Show Widget    region-list-0
    Import Regions    vector.reg    image    \# vector(31,31,20,45) vector=1 color=yellow
    ${end}=    Evaluate    30 + 20 / math.sqrt(2)    modules=math
    Region Fields Should Be    1    X Coordinate=30    Y Coordinate=30    X Coordinate 2=${end}    Y Coordinate 2=${end}
    FOR    ${name}    ${coordinates}    IN    pixel.reg    Pixel    world.crtf    World    world.reg    World
        Export Region File    ${name}    ${coordinates}
        Delete All Regions
        Import Region File    ${name}
        Region Fields Should Be    1    X Coordinate=30    Y Coordinate=30    X Coordinate 2=${end}    Y Coordinate 2=${end}
    END
    [Teardown]    Teardown Load Image Test

Annotations In Workspace
    [Documentation]    A workspace restores the annotations with all their settings, also those that are not in a region file.
    [Setup]    Setup Region Test
    Zoom Image To Fit
    Import Regions    annotations.reg
    ...    image
    ...    \# point(21,31) point=diamond 12 color=red
    ...    \# vector(11,61,20,0) vector=1 color=yellow width=4
    ...    \# ruler(11,11,31,21) ruler=icrs degrees color=green
    ...    \# text(51,41) text={Hello, world} font="times 18 bold italic" color=red textangle=30
    ...    \# compass(81,46,60) compass=icrs {Up} {Left} 0 1 color=yellow
    Change Region Settings    2    Length px;22;2    Width px;14;1
    Change Region Settings    3    Number of decimals;2;1    Text X offset;7;1    X label Y offset;8;1
    Change Region Settings    4    Enter text annotation;x = 1, y = 2;1    Font size;25;1
    Change Region Settings    5    Enter north label;Top;1    North label X offset;12;1    East label Y offset;9;1    Length px;11;1
    Select Region Setting    4    Text alignment    Lower right
    ${expected}=    Create Dictionary
    ...    1=${{['Color=rgb(255, 0, 0)', 'Point size=12']}}
    ...    2=${{['Color=rgb(255, 255, 0)', 'Length 2=22', 'Width=14', 'Line width=4']}}
    ...    3=${{['Color=rgb(0, 128, 0)', 'Number of decimals=2', 'Text X offset=7', 'X label Y offset=8']}}
    ...    4=${{['Enter text annotation=x = 1, y = 2', 'Font=Times', 'Font size=25', 'Font style=Italic Bold', 'Text alignment=Lower right', 'P.A.=30']}}
    ...    5=${{['Enter north label=Top', 'Enter east label=Left', 'North label X offset=12', 'East label Y offset=9', 'Length=11', 'Show arrowhead=East']}}
    FOR    ${number}    ${fields}    IN    &{expected}
        Region Fields Should Be    ${number}    @{fields}
    END
    ${before}=    Get Region List
    Save Workspace And Reload Page    tmp_annotations
    Load Workspace    annotations
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    sky.fits
    Show Widget    region-list-0
    Number Of Regions Should Be    5
    ${after}=    Get Region List
    Should Be Equal    ${after}    ${before}
    FOR    ${number}    ${fields}    IN    &{expected}
        Region Fields Should Be    ${number}    @{fields}
    END
    [Teardown]    Teardown Load Image Test

Font Of Ruler In ds9 Region File
    [Documentation]    This test fails because of an issue of CARTA: the font of a ruler is not written to a ds9 file, unlike the one of a compass.
    [Setup]    Setup Region Test
    Import Regions    annotations.reg
    ...    image
    ...    \# compass(81,21,60) compass=icrs {N} {E} 1 1 font="courier 16 bold roman"
    ...    \# ruler(11,11,31,21) ruler=icrs degrees font="times 14 bold roman"
    FOR    ${name}    ${coordinates}    IN    original    ${EMPTY}    pixel.crtf    Pixel    world.reg    World
        IF    $coordinates
            Export Region File    ${name}    ${coordinates}
            Delete All Regions
            Import Region File    ${name}
        END
        Region Fields Should Be    1    Font size=16    Font=Courier    Font style=Bold
        Region Fields Should Be    2    Font size=14    Font=Times    Font style=Bold
    END
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Select Region Setting
    [Documentation]    Select an option in the dialog of a region.
    [Arguments]    ${number}    ${name}    ${option}
    Open Region Dialog    ${number}
    ${select}=    Set Variable    //*[@data-testid="region-dialog"]//*[contains(@class, "bp6-form-group")][./label[starts-with(normalize-space(), "${name}")]]//select
    ${is_visible}=    Run Keyword And Return Status    Element Should Be Visible    ${select}
    IF    not ${is_visible}    Click Element    data:testid:region-dialog-styling-tab-title
    Select From List By Label    ${select}    ${option}
    Close Region Dialog

Change Region Settings
    [Documentation]    Fill in fields in the dialog of a region. Each one is "name;value;index". See "Fill Region Field".
    [Arguments]    ${number}    @{settings}
    Open Region Dialog    ${number}
    FOR    ${setting}    IN    @{settings}
        ${name}    ${value}    ${index}=    Split String    ${setting}    ;
        ${is_style}=    Evaluate    not $name.startswith('Enter')
        IF    ${is_style}    Click Element    data:testid:region-dialog-styling-tab-title
        Fill Region Field    ${name}    ${value}    ${index}
    END
    Close Region Dialog

Region Size Should Be
    [Documentation]    Check the size in the region list in arcsec.
    [Arguments]    ${number}    ${arcsec}
    ${rows}=    Get Region List
    ${regions}=    Get Regions In Pixels    ${rows}    ${TEST_FOLDER}/sky.fits    1
    Values Should Match    ${{[$regions[${number} - 1][3]]}}    ${{[${arcsec}]}}    0.05

Bounds Should Have Center
    [Arguments]    ${bounds}    ${x}    ${y}
    IF    $bounds    Values Should Match    ${{[($bounds[0] + $bounds[2]) / 2, ($bounds[1] + $bounds[3]) / 2]}}    ${{[$x, $y]}}    3

Compass Lines Should Have Arrowheads
    [Documentation]    The lines are 100 pixels long. The arrowhead has a length and a width of 10 pixels, so its width is larger 5 pixels before the end.
    [Arguments]    ${image}    ${x}    ${y}    ${north}    ${east}
    Color Should Cross Line At    ${image}    row ${{round(${y} - 50)}}    0,255,0    ${{[${x}]}}    ${{${x} - 20}}    ${{${x} + 20}}    width=2
    Color Should Cross Line At    ${image}    column ${{round(${x} - 50)}}    0,255,0    ${{[${y}]}}    ${{${y} - 20}}    ${{${y} + 20}}    width=2
    Color Should Cross Line At    ${image}    row ${{round(${y} - 94)}}    0,255,0    ${{[${x}]}}    ${{${x} - 20}}    ${{${x} + 20}}    width=${{8 if ${north} else 2}}    width_tolerance=2
    Color Should Cross Line At    ${image}    column ${{round(${x} - 94)}}    0,255,0    ${{[${y}]}}    ${{${y} - 20}}    ${{${y} + 20}}    width=${{8 if ${east} else 2}}    width_tolerance=2

Check Annotations
    [Documentation]    Check the annotations of "Export And Import Of Annotations". The size of the text and the compass is in pixels of the screen, so
    ...    only their fields are checked.
    [Arguments]    ${regions}
    Number Of Regions Should Be    8
    ${rows}=    Get Region List
    RegionLibrary.Regions Should Be    ${rows}[:6]    ${TEST_FOLDER}/sky.fits    ${regions}
    Region Fields Should Be    1    Point size=12    Color=rgb(255, 0, 0)
    Region Fields Should Be    2    Line width=4    Color=rgb(255, 255, 0)    X Coordinate=10    X Coordinate 2=30
    Region Fields Should Be    3    Color=rgb(0, 128, 0)
    Region Fields Should Be    4    Color=rgb(255, 165, 0)
    Region Fields Should Be    7    Enter text annotation=Hello world    X Coordinate=80    Y Coordinate=40    Font size=18    Font=Times    Font style=Italic Bold    P.A.=30    Color=rgb(255, 0, 0)
    Region Fields Should Be    8    Enter north label=Up    Enter east label=Left    X Coordinate=80    Y Coordinate=20    Show arrowhead=East    Font size=16    Font=Courier    Font style=Bold
