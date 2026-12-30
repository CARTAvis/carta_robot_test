*** Settings ***
Documentation     Check the layouts of the user, the preset layouts, layouts for data types, and moving widgets. The tests use images that they
...               generate, and a private home folder.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py


*** Variables ***
${LAYOUTS}    ${CONFIG}/layouts
${NEW_NAME}    //input[@placeholder="New layout name"]
${INVALID_NAME}    Layout name should not contain
${PROFILE_REGION}    css:[data-testid="spatial-profiler-0-content"] [data-testid="region-dropdown"]
# the tabs of each panel, without the text after a colon: the image viewer, the panel below it, and the panels on the right side from the top to the bottom
@{DEFAULT}    Render Configuration    X Profile    Y Profile    Image List, Animator, Region List
@{CUBE_VIEW}    Animator, Render Configuration, Region List, Image List    X Profile    Y Profile    Z Profile
@{CUBE_ANALYSIS}    Animator, Render Configuration, Region List, Image List    Z Profile    Statistics
@{CONTINUUM_ANALYSIS}    Render Configuration, Region List, Animator, Image List    X Profile    Y Profile    Statistics


*** Test Cases ***
Save, Overwrite, Rename And Delete Layouts
    [Documentation]    Check the questions, the messages, the files of the layouts, and the widgets after a layout is applied.
    [Setup]    Setup Layout Test
    Apply Layout    Cube Analysis
    # a floating widget is a part of the layout
    Click Element    id:HistogramWidgetButton
    Drag And Drop By Offset    data:testid:histogram-0-header-title    -100    50
    ${place}=    Get Place Of Widget    histogram-0
    Save New Layout    first
    Layout Files Should Be    first
    Apply Layout    Default
    Panels Should Be    cube.fits    @{DEFAULT}
    Page Should Not Contain Element    data:testid:histogram-0-header-title
    Apply Layout    first
    Panels Should Be    cube.fits    @{CUBE_ANALYSIS}
    Place Of Widget Should Be    histogram-0    ${place}
    # the first try is cancelled
    Apply Layout    Continuum Analysis
    ${before}=    Get File    ${PRIVATE_HOME}/${LAYOUTS}/first.json
    FOR    ${button}    ${tabs}    IN    Cancel    ${CUBE_ANALYSIS}    OK    ${CONTINUUM_ANALYSIS}
        Save Layout    first
        Answer Question    Are you sure to overwrite the existing layout first?    ${button}
        IF    $button == 'OK'    Dismiss Toast    Layout first saved successfully.
        Click Element    data:testid:layout-dialog-header-close-button
        ${after}=    Get File    ${PRIVATE_HOME}/${LAYOUTS}/first.json
        Should Be Equal    ${{$after == $before}}    ${{$button == 'Cancel'}}    msg=The file is wrong after the answer ${button}
        Apply Layout    Default
        Apply Layout    first
        Panels Should Be    cube.fits    @{tabs}
        Apply Layout    Continuum Analysis
    END
    Rename Layout    first    second name
    Dismiss Toast    Layout first renamed to second name successfully.
    Layout Files Should Be    second name
    Names In Layout Dialog Should Be    second name
    # the layout is still there after a reload
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Click Element    data:testid:file-browser-dialog-header-close-button
    Panels Should Be    No image loaded    @{DEFAULT}
    Apply Layout    second name
    Panels Should Be    No image loaded    @{CONTINUUM_ANALYSIS}
    Names In Layout Dialog Should Be    second name
    Delete Layout    second name    Cancel
    Names In Layout Dialog Should Be    second name
    Delete Layout    second name    OK
    Dismiss Toast    Layout second name deleted successfully.
    Names In Layout Dialog Should Be
    Layout Files Should Be
    # the widgets stay
    Panels Should Be    No image loaded    @{CONTINUUM_ANALYSIS}
    [Teardown]    Teardown Load Image Test

Names And Number Of Layouts
    [Documentation]    CARTA refuses wrong names and more than 10 layouts. The preset layouts cannot be changed.
    [Setup]    Setup Layout Test
    Open Layout Dialog
    Save Button Should Be Enabled    ${False}
    FOR    ${name}    IN    a.b    a/b    a-b    a&b    a:b    a*b    \\    ${SPACE * 3}
        Fill In Name    ${NEW_NAME}    ${name}
        Save Button Should Be Enabled    ${False}
        IF    $name.strip()
            Wait Until Element Contains    css:.bp6-tooltip    ${INVALID_NAME}
            # the key does not save it either
            Press Keys    ${NEW_NAME}    RETURN
        END
    END
    FOR    ${name}    IN    Default    Cube View    Cube Analysis    Continuum Analysis
        Fill In Name    ${NEW_NAME}    ${name}
        Click Element    ${LAYOUT_DIALOG}//a[normalize-space()="Save"]
        Alert Should Be    Layout name cannot be the same as system presets.
        ${row}=    Set Variable    ${LAYOUT_DIALOG}//tr[td[1][normalize-space()="${name}"]]
        Page Should Contain Element    ${row}//a[contains(@class, "bp6-disabled")]    limit=2
    END
    Layout Files Should Be
    # spaces around the name are removed. Other languages are possible
    ${names}=    Evaluate    ['Layout_1', '版面 2', *(f'Layout {number}' for number in range(3, 11))]
    FOR    ${name}    IN    @{names}
        Fill In Name    ${NEW_NAME}    ${SPACE}${name}${SPACE}
        Press Keys    ${NEW_NAME}    RETURN
        Dismiss Toast    Layout ${name} saved successfully.
    END
    Names In Layout Dialog Should Be    @{names}
    Layout Files Should Be    @{names}
    Open Layout Dialog
    Fill In Name    ${NEW_NAME}    one more
    Click Element    ${LAYOUT_DIALOG}//a[normalize-space()="Save"]
    Alert Should Be    Maximum user-defined layout quota exceeded! (10 layouts)
    # an existing one can still be saved
    Fill In Name    ${NEW_NAME}    Layout 5
    Click Element    ${LAYOUT_DIALOG}//a[normalize-space()="Save"]
    Answer Question    Are you sure to overwrite the existing layout Layout 5?    OK
    Dismiss Toast    Layout Layout 5 saved successfully.
    # new names that CARTA refuses
    Click Button Of Layout    Layout 5    edit
    FOR    ${name}    ${message}    IN    Layout 3    Layout name already exists.    Default    Layout name cannot be the same as system presets.
        Fill In Name    ${LAYOUT_DIALOG}//input[@placeholder="Layout 5"]    ${name}
        Click Element    ${LAYOUT_DIALOG}//a[normalize-space()="Rename"]
        Alert Should Be    ${message}
    END
    Fill In Name    ${LAYOUT_DIALOG}//input[@placeholder="Layout 5"]    Layout.5
    Page Should Contain Element    ${LAYOUT_DIALOG}//a[normalize-space()="Rename" and contains(@class, "bp6-disabled")]
    Wait Until Element Contains    css:.bp6-tooltip    ${INVALID_NAME}
    Click Button Of Layout    Layout 5    edit    ${LAYOUT_DIALOG}//tr[td[1]//input[@placeholder="Layout 5"]]
    Click Element    data:testid:layout-dialog-header-close-button
    Layout Files Should Be    @{names}
    # there is a free place after one is deleted
    Delete Layout    版面 2    OK
    Dismiss Toast    Layout 版面 2 deleted successfully.
    Save New Layout    one more
    Layout Files Should Be    one more    @{{[name for name in $names if name != '版面 2']}}
    [Teardown]    Teardown Load Image Test

Rename Or Delete Layout In Use
    [Documentation]    The initial layout and the layouts for data types get the new name. After the layout is deleted, CARTA starts with the default one.
    [Setup]    Setup Layout Test
    Turn On Preference    Layout    Dynamic layout
    Apply Layout    Cube Analysis
    Save Layout    mine    is_dynamic=${True}
    Dismiss Toast    Layout mine saved successfully.
    Click Element    data:testid:layout-dialog-header-close-button
    Select Preference    Layout    Initial layout    mine
    Preferences Of Layouts Should Be    mine    ${{{'XY,XY,Z': 'mine'}}}
    Rename Layout    mine    yours
    Dismiss Toast    Layout mine renamed to yours successfully.
    Preferences Of Layouts Should Be    yours    ${{{'XY,XY,Z': 'yours'}}}
    # CARTA starts with this layout, and uses it for the cube
    Reload Page
    Set Test Variable    ${IS_FOLDER_OPEN}    ${False}
    Wait Until Page Contains    No file selected.    timeout=20
    Panels Should Be    No image loaded    @{CUBE_ANALYSIS}
    Click Element    data:testid:file-browser-dialog-header-close-button
    Apply Layout    Default
    Load Generated Image    cube.fits
    Panels Should Be    cube.fits    @{CUBE_ANALYSIS}
    Delete Layout    yours    OK
    Dismiss Toast    Layout yours deleted successfully.
    Preferences Of Layouts Should Be    Default    ${{{}}}
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Panels Should Be    No image loaded    @{DEFAULT}
    [Teardown]    Teardown Load Image Test

Dynamic Layout For Several Images
    [Documentation]    If several images are loaded together, the one with the most axes gives the layout, or the first one that was selected. An axis with
    ...                one pixel does not count. The names of unknown axes are used as they are.
    [Setup]    Setup Layout Test
    Create FITS File    ${TEST_FOLDER}/a_image.fits    -32    x + y    100    80    1    &{SKY_IMAGE_HEADER}    &{FREQUENCY_AXIS}
    Create FITS File    ${TEST_FOLDER}/b_cube.fits    -32    x + y    100    80    3    &{SKY_IMAGE_HEADER}    &{FREQUENCY_AXIS}
    Create FITS File    ${TEST_FOLDER}/c_stokes.fits    -32    x + y    100    80    3    &{SKY_IMAGE_HEADER}    CTYPE3='STOKES'    CRVAL3=1.0    CRPIX3=1.0    CDELT3=1.0
    Create FITS File    ${TEST_FOLDER}/d_angle.fits    -32    x + y    100    80    3    &{SKY_IMAGE_HEADER}    CTYPE3='ANGLE'    CRVAL3=0.0    CRPIX3=1.0    CDELT3=1.0
    Turn On Preference    Layout    Dynamic layout
    FOR    ${name}    ${layout}    IN    a_image.fits    Default    b_cube.fits    Cube View    c_stokes.fits    Continuum Analysis    d_angle.fits    Cube Analysis
        Load Generated Image    ${name}
        Open Layout Dialog
        Click Element    ${LAYOUT_DIALOG}//*[@role="tab" and normalize-space()="Dynamic Layout"]
        ${row}=    Set Variable    ${LAYOUT_DIALOG}//tr[td[1][contains(@class, "active")]]
        Select From List By Label    ${row}//select    ${layout}
        Click Element    data:testid:layout-dialog-header-close-button
    END
    ${mapping}=    Get Layouts Of Types
    Should Be Equal    ${mapping}    ${{{'XY,XY': 'Default', 'XY,XY,Z': 'Cube View', 'XY,XY,P': 'Continuum Analysis', 'XY,XY,ANGLE': 'Cube Analysis'}}}
    # the most axes, then an unknown axis before Stokes before spectral
    Load Images And Check Layout    ${DEFAULT}    a_image.fits
    Load Images And Check Layout    ${CUBE_VIEW}    a_image.fits    b_cube.fits
    Load Images And Check Layout    ${CUBE_VIEW}    b_cube.fits    a_image.fits
    Load Images And Check Layout    ${CONTINUUM_ANALYSIS}    c_stokes.fits    b_cube.fits
    Load Images And Check Layout    ${CUBE_ANALYSIS}    b_cube.fits    d_angle.fits    c_stokes.fits
    Turn Off Preference    Layout    Higher dimension priority
    Load Images And Check Layout    ${CUBE_VIEW}    b_cube.fits    a_image.fits
    Load Images And Check Layout    ${DEFAULT}    a_image.fits    b_cube.fits
    Load Images And Check Layout    ${CONTINUUM_ANALYSIS}    c_stokes.fits    d_angle.fits    b_cube.fits
    [Teardown]    Teardown Load Image Test

Detach, Dock And Maximize Widgets
    [Documentation]    A widget keeps its settings when it is moved. A maximized panel fills the window, and gets its old size back.
    [Setup]    Setup Layout Test
    Create Point Region    20    30
    Select From List By Label    ${PROFILE_REGION}    Region 1
    # the detached widget is above the others, and the other panels fill the space
    Click Element    data:testid:spatial-profiler-0-header-dock-button
    Wait Until Page Contains Element    css:.floating-widget [data-testid="spatial-profiler-0-content"]
    Panels Should Be    cube.fits    Render Configuration    Y Profile    Image List, Animator, Region List
    Panels Should Fill Window
    Selected Region Should Be    Region 1
    Drag And Drop By Offset    data:testid:spatial-profiler-0-header-title    -80    60
    # dock it in another panel
    Drag And Drop    data:testid:spatial-profiler-0-header-dock-button    data:testid:render-config-0-header-title
    Panels Should Be    cube.fits    X Profile, Render Configuration    Y Profile    Image List, Animator, Region List
    Page Should Not Contain Element    css:.floating-widget
    Panels Should Fill Window
    Selected Region Should Be    Region 1
    # a profile panel and the image viewer in the full window
    ${width}    ${height}=    Execute Javascript    return [window.innerWidth, window.innerHeight]
    FOR    ${id}    IN    spatial-profiler-0    image-view
        ${before}=    Get Place Of Panel    ${id}
        Click Element    data:testid:${id}-header-maximize-button
        # below the menu
        Place Of Panel Should Be    ${id}    ${{[5, 48, $width - 10, $height - 53]}}
        IF    $id == 'image-view'
            ${size}=    Get Element Size    ${STAGE}
            Should Be True    $size[0] > 0.8 * $width and $size[1] > 0.7 * $height    msg=The image is not larger: ${size}
        ELSE
            Element Should Not Be Visible    data:testid:image-view-header-title
        END
        Click Element    data:testid:${id}-header-maximize-button
        Place Of Panel Should Be    ${id}    ${before}
    END
    Selected Region Should Be    Region 1
    Cursor Values Should Be    a[0]    folder=${TEST_FOLDER}    a=cube.fits
    [Teardown]    Teardown Load Image Test

Preset Layouts
    [Documentation]    Check the widgets of each preset layout. The images stay, and the floating widgets are closed.
    [Setup]    Setup Layout Test
    FOR    ${name}    ${tabs}    IN    Cube View    ${CUBE_VIEW}    Cube Analysis    ${CUBE_ANALYSIS}    Continuum Analysis    ${CONTINUUM_ANALYSIS}    Default    ${DEFAULT}
        Click Element    id:HistogramWidgetButton
        Wait Until Page Contains Element    data:testid:histogram-0-header-title
        Apply Layout    ${name}
        Panels Should Be    cube.fits    @{tabs}
        Page Should Not Contain Element    data:testid:histogram-0-header-title
        Panels Should Fill Window
        # the image and the profile are drawn in the new panels
        Cursor Values Should Be    a[0]    folder=${TEST_FOLDER}    a=cube.fits
    END
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Setup Layout Test
    [Documentation]    Load a small cube.
    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    x + 100 * y + 10000 * np.arange(3).reshape(-1, 1, 1)    100    80    3    &{SKY_IMAGE_HEADER}    &{FREQUENCY_AXIS}
    Load Generated Image    cube.fits

Panels Should Be
    [Documentation]    Check the tabs of all panels. The first panel is the image viewer.
    [Arguments]    @{expected}
    Wait Until Keyword Succeeds    8x    0.3s    Check Panels    ${expected}

Check Panels
    [Arguments]    ${expected}
    ${panels}=    Execute Javascript
    ...    return [...document.querySelectorAll('.flexlayout__tabset')].map(panel => [...panel.querySelectorAll('[data-testid$="-header-title"]')].map(tab => tab.innerText.split(':')[0]).join(', '))
    Should Be Equal    ${panels}    ${expected}

Panels Should Fill Window
    [Documentation]    The panels do not overlap, and there is only a small space between them.
    ${boxes}=    Execute Javascript
    ...    return [...document.querySelectorAll('.flexlayout__tabset')].map(panel => { const box = panel.getBoundingClientRect(); return [box.left, box.top, box.right, box.bottom]; })
    ${width}    ${height}=    Execute Javascript    return [window.innerWidth, window.innerHeight]
    FOR    ${a}    ${b}    IN    @{{[box for index, a in enumerate($boxes) for b in $boxes[:index] for box in (a, b)]}}
        Should Be True    min($a[2], $b[2]) <= max($a[0], $b[0]) or min($a[3], $b[3]) <= max($a[1], $b[1])    msg=The panels ${a} and ${b} overlap
    END
    ${area}=    Evaluate    sum((right - left) * (bottom - top) for left, top, right, bottom in $boxes)
    # the menu needs 48 pixels
    Should Be True    ${area} > 0.97 * ${width} * (${height} - 48)    msg=There is an empty space beside the panels ${boxes}

Get Place Of Panel
    [Documentation]    Return the left, top, width and height of the docked panel that has the widget.
    [Arguments]    ${id}
    ${place}=    Execute Javascript
    ...    const box = document.querySelector('[data-testid="${id}-header-title"]').closest('.flexlayout__tabset').getBoundingClientRect();
    ...    return [box.left, box.top, box.width, box.height];
    RETURN    ${place}

Place Of Panel Should Be
    [Arguments]    ${id}    ${expected}
    Wait Until Keyword Succeeds    8x    0.3s    Check Place Of Panel    ${id}    ${expected}

Check Place Of Panel
    [Arguments]    ${id}    ${expected}
    ${place}=    Get Place Of Panel    ${id}
    Values Should Match    ${place}    ${expected}    1.5

Selected Region Should Be
    [Documentation]    Check the region of the X profile.
    [Arguments]    ${expected}
    ${label}=    Get Selected List Label    ${PROFILE_REGION}
    Should Be Equal    ${label}    ${expected}

Get Place Of Widget
    [Documentation]    Return the left, top, width and height of a floating widget.
    [Arguments]    ${id}
    ${place}=    Execute Javascript
    ...    const box = document.querySelector('[data-testid="${id}-header-title"]').closest('.floating-widget').getBoundingClientRect();
    ...    return [box.left, box.top, box.width, box.height];
    RETURN    ${place}

Place Of Widget Should Be
    [Arguments]    ${id}    ${expected}
    Wait Until Page Contains Element    data:testid:${id}-header-title
    ${place}=    Get Place Of Widget    ${id}
    Values Should Match    ${place}    ${expected}    1

Save New Layout
    [Arguments]    ${name}
    Save Layout    ${name}
    Dismiss Toast    Layout ${name} saved successfully.
    Click Element    data:testid:layout-dialog-header-close-button

Layout Files Should Be
    [Documentation]    Check the files in the home folder.
    [Arguments]    @{names}
    Wait Until Keyword Succeeds    5x    0.3s    Check Layout Files    ${names}

Check Layout Files
    [Arguments]    ${names}
    ${files}=    Evaluate    sorted(path.stem for path in pathlib.Path($PRIVATE_HOME, $LAYOUTS).glob('*.json'))    modules=pathlib
    Should Be Equal    ${{[unicodedata.normalize('NFC', name) for name in $files]}}    ${{sorted($names)}}

Names In Layout Dialog Should Be
    [Documentation]    Check the names of the layouts of the user, which are below the preset ones. The dialog is closed after that.
    [Arguments]    @{expected}
    ${is_open}=    Run Keyword And Return Status    Page Should Contain Element    ${LAYOUT_DIALOG}
    IF    not ${is_open}    Open Layout Dialog
    ${elements}=    Get WebElements    ${LAYOUT_DIALOG}//table[@data-testid="layout-table"]//tr/td[1][not(.//input)]
    Should Be Equal    ${{[element.text for element in $elements]}}    ${{['Default', 'Cube View', 'Cube Analysis', 'Continuum Analysis', *$expected]}}
    Click Element    data:testid:layout-dialog-header-close-button

Answer Question
    [Arguments]    ${question}    ${button}
    ${alert}=    Set Variable    css:.bp6-alert .bp6-alert-contents
    Wait Until Element Contains    ${alert}    ${question}
    Click Element    //*[contains(@class, "bp6-alert-footer")]//button[normalize-space()="${button}"]
    Wait Until Page Does Not Contain Element    ${alert}

Fill In Name
    [Arguments]    ${input}    ${name}
    Clear Input Field    ${input}
    Press Keys    ${input}    ${name}
    Textfield Value Should Be    ${input}    ${name}

Save Button Should Be Enabled
    [Arguments]    ${expected}
    ${class}=    Get Element Attribute    ${LAYOUT_DIALOG}//a[normalize-space()="Save"]    class
    Should Be Equal    ${{'bp6-disabled' not in $class.split()}}    ${expected}

Rename Layout
    [Documentation]    Click the pencil, and enter the new name.
    [Arguments]    ${name}    ${new_name}
    Open Layout Dialog
    Click Button Of Layout    ${name}    edit
    Fill In Name    ${LAYOUT_DIALOG}//input[@placeholder="${name}"]    ${new_name}
    Click Element    ${LAYOUT_DIALOG}//a[normalize-space()="Rename"]

Click Button Of Layout
    [Documentation]    The buttons are visible if the mouse is over the row.
    [Arguments]    ${name}    ${icon}    ${row}=${LAYOUT_DIALOG}//tr[td[1][normalize-space()="${name}"]]
    Mouse Over    ${row}
    Click Element    ${row}//a[.//*[@data-icon="${icon}"]]

Delete Layout
    [Arguments]    ${name}    ${answer}
    Open Layout Dialog
    Click Button Of Layout    ${name}    trash
    Answer Question    Do you delete layout ${name}?    ${answer}
    Click Element    data:testid:layout-dialog-header-close-button

Preferences Of Layouts Should Be
    [Documentation]    Check the initial layout and the layouts for data types, in the file and in the dialog.
    [Arguments]    ${initial}    ${mapping}
    Close Layout Dialog
    Wait Until Keyword Succeeds    5x    0.3s    Check Preferences Of Layouts    ${initial}    ${mapping}
    Click Element    data:testid:preference-dialog-button
    Click Element    //*[@data-testid="preference-dialog"]//*[@role="tab" and normalize-space()="Layout"]
    ${shown}=    Get Selected List Label    ${PREFERENCE.replace('LABEL', 'Initial layout')}//select
    Click Element    data:testid:preference-dialog-header-close-button
    Should Be Equal    ${shown}    ${initial}

Check Preferences Of Layouts
    [Arguments]    ${initial}    ${mapping}
    ${preferences}=    Evaluate    json.load(open($PRIVATE_HOME + '/${CONFIG}/preferences.json'))    modules=json
    Should Be Equal    ${{$preferences.get('layout')}}    ${initial}
    Should Be Equal    ${{$preferences.get('dynamicLayout')}}    ${mapping}

Close Layout Dialog
    ${is_open}=    Run Keyword And Return Status    Page Should Contain Element    ${LAYOUT_DIALOG}
    IF    ${is_open}    Click Element    data:testid:layout-dialog-header-close-button

Load Images And Check Layout
    [Documentation]    Load images together, which are selected in this order. The last tabs in the list are the ones of the image list.
    [Arguments]    ${tabs}    @{names}
    # another layout, so that the right one is a change
    Apply Layout    Default
    IF    len($names) == 1
        Load Generated Image    ${names}[0]
    ELSE
        Load Generated Images    .fits    @{names}
    END
    Wait Until Keyword Succeeds    20x    0.3s    Check Panels Below Viewer    ${tabs}

Check Panels Below Viewer
    [Arguments]    ${expected}
    ${panels}=    Execute Javascript
    ...    return [...document.querySelectorAll('.flexlayout__tabset')].slice(1).map(panel => [...panel.querySelectorAll('[data-testid$="-header-title"]')].map(tab => tab.innerText.split(':')[0]).join(', '))
    Should Be Equal    ${panels}    ${expected}
