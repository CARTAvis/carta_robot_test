*** Settings ***
Documentation     Check the connection to the backend, the modes in which the backend does not store files, code snippets, and layouts for data types.
...               The tests use images that they generate, and a private home folder.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/RegionLibrary.py


*** Variables ***
${CONFIG}    .carta/config
${ALERT}    css:.bp6-alert .bp6-alert-contents
${RETRY_BUTTON}    //*[contains(@class, "bp6-alert-footer")]//button[normalize-space()="Retry"]
${SNIPPET_DIALOG}    //*[contains(@class, "code-snippet-dialog")]
${SAVE_SNIPPET_DIALOG}    //*[contains(@class, "snippet-save-dialog")]
${LAYOUT_DIALOG}    //*[contains(@class, "layout-dialog")]
# replace NAME with the text of the item
${MENU_ITEM}    //a[contains(@class, "bp6-menu-item") and .//*[normalize-space(text())="NAME"]]
# replace TYPE with the short name of the data type, such as "(XY, XY, Z)"
${LAYOUT_OF_TYPE}    ${LAYOUT_DIALOG}//tr[td[1][normalize-space()="TYPE"]]
# the value of a pixel tells its position and its channel
${CUBE_VALUES}    1000 * np.indices(x.shape)[0] + x + y / 100
@{REGIONS}    Rectangle 50 40 21 11 0    Ellipse 30 20 10 5 300


*** Test Cases ***
Resume Session After Lost Connection
    [Documentation]    The backend stops, and a new one is started. CARTA shows the same images, channel and regions as before, the values come from
    ...                the new backend, and the images that CARTA generated are closed.
    [Setup]    Setup Region Test
    Create Cube
    Load Generated Image    cube.fits    Append Image    Append
    Import Test Regions
    # the backend has this image only in its memory
    Generate Moment Image
    Images Should Be    sky.fits    cube.fits    cube.fits.moment.integrated    active=cube.fits.moment.integrated
    Select Image In List    1
    Go To Next Channel    clicks=3
    Cursor Values Should Be    a[3]    folder=${TEST_FOLDER}    a=cube.fits
    Terminate carta_backend
    Wait Until Page Contains    Disconnected from server    timeout=10
    Wait Until Element Contains    ${ALERT}    You have been disconnected from the server. Do you want to reconnect? Please note that temporary images such as moment images, PV images, or fitting model/residual images generated via the GUI will be unloaded.
    # the question comes again as long as there is no backend
    Click Element    ${RETRY_BUTTON}
    Sleep    1
    Wait Until Element Contains    ${ALERT}    You have been disconnected from the server.
    Run carta_backend
    Wait Until Backend Is Ready
    Click Element    ${RETRY_BUTTON}
    # the message is "Connected to CARTA server" in CARTA 6, although the frontend also has "Reconnected to server"
    Wait Until Page Contains    onnected to    timeout=10
    Wait Until Page Does Not Contain Element    ${ALERT}
    Images Should Be    sky.fits    cube.fits    active=cube.fits
    Cursor Values Should Be    a[3]    folder=${TEST_FOLDER}    a=cube.fits
    # the new backend has the other channels
    Go To Next Channel    clicks=1
    Cursor Values Should Be    a[4]    folder=${TEST_FOLDER}    a=cube.fits
    # and the regions
    Show Widget    region-list-0
    Regions Should Be    @{REGIONS}
    Click Element    data:testid:region-list-table-row-2
    Click Element    id:StatisticsWidgetButton
    # the rectangle is at the pixel 50, 40, and the values increase evenly
    Wait Until Keyword Succeeds    10s    0.2s    Mean In Statistics Should Be    ${{4000 + 50 + 40 / 100}}
    [Teardown]    Teardown Load Image Test

Read-Only Mode
    [Documentation]    CARTA opens images, region files and workspaces, but it does not offer to write files on the server. The backend refuses to
    ...                write them.
    [Setup]    Setup Region Test
    Import Test Regions
    Save Workspace And Reload Page    saved
    Terminate carta_backend
    Add Option Of Backend    --read_only_mode
    Run carta_backend
    Wait Until Backend Is Ready
    ${before}=    Get Files On Server
    Go To    ${LOGIN URL}/?workspace=saved
    Images Should Be    sky.fits    active=sky.fits
    Show Widget    region-list-0
    Regions Should Be    @{REGIONS}
    # the file browser is in another folder after the page is loaded
    Open File Browser    Import Regions
    Go To Folder In File Browser    ${TEST_FOLDER}
    Select Files    regions.reg    regions.reg
    Click File Browser Button    Load region
    Regions Should Be    @{REGIONS}    @{REGIONS}
    Click Element    //*[normalize-space(text())='File']
    FOR    ${item}    IN    Open Image    Append Image    Import Regions    Import Catalog    Export Image    Open Workspace
        Menu Item Should Be Disabled    ${item}    ${False}
    END
    FOR    ${item}    ${reason}    IN
    ...    Save Image    Not allowed in read-only mode
    ...    Export Regions    Not allowed in read-only mode
    ...    Save Workspace    Cannot save workspace in read-only mode.
        Menu Item Should Be Disabled    ${item}    ${True}
        Mouse Over    ${MENU_ITEM.replace('NAME', '${item}')}
        Wait Until Element Contains    css:.bp6-tooltip    ${reason}
        Mouse Over    ${MENU_ITEM.replace('NAME', 'Close Image')}
        Wait Until Page Does Not Contain Element    css:.bp6-tooltip
    END
    Press Keys    None    ESCAPE
    # the buttons for all regions and for one region
    Page Should Contain Element    css:[data-testid="region-list-0-content"] .bp6-disabled [data-icon="cloud-upload"]
    Open Region Dialog From Region List    2
    Page Should Contain Element    css:[data-testid="region-dialog"] .bp6-disabled [data-icon="cloud-upload"]
    Click Element    data:testid:region-dialog-header-close-button
    Save Layout    refused
    Alert Should Be    Saving user-defined layout failed! The server is in read-only mode, so it cannot save layouts.
    Page Should Not Contain Element    ${LAYOUT_DIALOG}//td//*[normalize-space(text())="refused"]
    Click Element    data:testid:layout-dialog-header-close-button
    # other programs can not write files either
    Backend Should Refuse    PUT    preferences    {"theme": "dark"}
    Backend Should Refuse    DELETE    preferences    {"keys": ["telemetryMode"]}
    Backend Should Refuse    PUT    layout    {"layoutName": "refused", "layout": {}}
    Backend Should Refuse    PUT    snippet    {"snippetName": "refused", "snippet": {}}
    Backend Should Refuse    PUT    workspace    {"workspaceName": "refused", "workspace": {}}
    Backend Should Refuse    DELETE    workspace    {"workspaceName": "saved"}
    ${after}=    Get Files On Server
    Should Be Equal    ${after}    ${before}    msg=The files on the server are not the same    values=False
    [Teardown]    Teardown Load Image Test

Backend Without Database
    [Documentation]    The browser keeps the preferences, layouts and workspaces, and the backend writes nothing to the home folder.
    [Setup]    Run Keywords    Add Option Of Backend    --no_database    AND    Setup Region Test
    ${before}=    Get Files On Server
    Import Test Regions
    ${before_import}=    Get Files On Server
    Click Element    //*[normalize-space(text())='View']
    Mouse Over    ${MENU_ITEM.replace('NAME', 'Theme')}
    Click Element    ${MENU_ITEM.replace('NAME', 'Dark')}
    Save Layout    kept_layout
    Wait Until Page Contains Element    ${LAYOUT_DIALOG}//td//*[normalize-space(text())="kept_layout"]
    Click Element    data:testid:layout-dialog-header-close-button
    Save Workspace And Reload Page    kept_workspace
    Page Should Contain Element    css:.bp6-dark
    Click Element    data:testid:file-browser-dialog-header-close-button
    Open Layout Dialog
    Page Should Contain Element    ${LAYOUT_DIALOG}//td//*[normalize-space(text())="kept_layout"]
    Go To    ${LOGIN URL}/?workspace=kept_workspace
    Images Should Be    sky.fits    active=sky.fits
    Show Widget    region-list-0
    Regions Should Be    @{REGIONS}
    # only the region file of the test is new
    ${after}=    Get Files On Server
    Should Be Equal    ${after}    ${before_import}    msg=The files on the server are not the same    values=False
    Should Be Equal    ${{len($after)}}    ${{len($before) + 1}}
    # a shared workspace is on a server
    Go To    ${LOGIN URL}/?key=unknown
    Wait Until Page Contains    This server does not keep workspaces, so it cannot open shared workspaces    timeout=20
    [Teardown]    Teardown Load Image Test

Code Snippets
    [Documentation]    Run a snippet, save it, run it from the menu, and delete it. A wrong snippet is not run, or gives a message.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/sky.fits    -32    x + 100 * y    100    80    &{SKY_IMAGE_HEADER}
    Click Element    data:testid:file-browser-dialog-header-close-button
    Page Should Not Contain Element    //*[normalize-space(text())='Snippets']
    Turn On Preference    Global    Enable code snippets
    Open Snippet Menu
    Click Element    ${MENU_ITEM.replace('NAME', 'Create New Snippet')}
    Wait Until Page Contains Element    id:codeArea
    # no valid code
    Enter Code    const file = await app.openFile(
    Execute Button Should Be Disabled    ${True}
    Enter Code    app.unknownFunction();
    Click Element    ${SNIPPET_DIALOG}//a[normalize-space()="Execute"]
    Wait Until Page Contains    Error encountered while executing snippet. See JavaScript console for details.    timeout=20
    Enter Code    const file = await app.openFile("${TEST_FOLDER}", "sky.fits"); file.regionSet.addRectangularRegion({x: 50, y: 40}, 21, 11);
    Click Element    ${SNIPPET_DIALOG}//a[normalize-space()="Execute"]
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    sky.fits
    Click Element    ${SNIPPET_DIALOG}//a[normalize-space()="Save"]
    Input Text    ${SAVE_SNIPPET_DIALOG}//input[@placeholder="Enter snippet name"]    open sky
    Press Keys    ${SAVE_SNIPPET_DIALOG}//label[starts-with(normalize-space(), "Categories")]/following-sibling::div//input    Folder/Test    RETURN
    Click Element    ${SAVE_SNIPPET_DIALOG}//a[normalize-space()="Save"]
    Wait Until Page Contains    Snippet open sky saved successfully.
    ${snippet}=    Evaluate    json.load(open($PRIVATE_HOME + '/${CONFIG}/snippets/open sky.json'))    modules=json
    Should Be Equal    ${snippet}[categories]    ${{['Folder/Test']}}
    Should Contain    ${snippet}[code]    addRectangularRegion
    # the snippet is in the menu after a reload, and opens the image again
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Click Element    data:testid:file-browser-dialog-header-close-button
    Open Snippet Menu
    Mouse Over    ${MENU_ITEM.replace('NAME', 'Folder')}
    Mouse Over    ${MENU_ITEM.replace('NAME', 'Test')}
    Click Element    ${MENU_ITEM.replace('NAME', 'open sky')}//button[contains(@class, "snippet-run-button")]
    Images Should Be    sky.fits    active=sky.fits
    Press Keys    None    ESCAPE
    Cursor Values Should Be    a    folder=${TEST_FOLDER}    a=sky.fits
    Enlarge Region List
    Regions Should Be    Rectangle 50 40 21 11 0
    # delete it
    Open Snippet Menu
    Mouse Over    ${MENU_ITEM.replace('NAME', 'Folder')}
    Mouse Over    ${MENU_ITEM.replace('NAME', 'Test')}
    Click Element    ${MENU_ITEM.replace('NAME', 'open sky')}
    Wait Until Page Contains Element    id:codeArea
    Textarea Should Contain    id:codeArea    addRectangularRegion
    Click Element    ${SNIPPET_DIALOG}//a[normalize-space()="Delete"]
    Alert Should Be    Are you sure you want to delete this snippet?
    Wait Until Page Contains    Snippet open sky deleted successfully.
    File Should Not Exist    ${PRIVATE_HOME}/${CONFIG}/snippets/open sky.json
    [Teardown]    Teardown Load Image Test

Layouts For Data Types
    [Documentation]    With a dynamic layout, CARTA changes the layout for each type of image: two spatial axes, or two spatial axes and a spectral axis.
    [Setup]    Setup Generated Image Test
    Create Cube
    Load Sky Image
    Turn On Preference    Layout    Dynamic layout
    Apply Layout    Continuum Analysis
    Save Layout    for_images    is_dynamic=${True}
    Wait Until Page Contains    Layout for_images saved successfully.
    Click Element    data:testid:layout-dialog-header-close-button
    # there is no layout for cubes yet
    Load Generated Image    cube.fits
    Widgets Should Be    spatial-profiler=2    stats=1    spectral-profiler=0
    Apply Layout    Cube Analysis
    Save Layout    for_cubes    is_dynamic=${True}
    Wait Until Page Contains    Layout for_cubes saved successfully.
    Click Element    data:testid:layout-dialog-header-close-button
    Widgets Should Be    spatial-profiler=0    stats=1    spectral-profiler=1
    Load Generated Image    sky.fits
    Widgets Should Be    spatial-profiler=2    stats=1    spectral-profiler=0
    Load Generated Image    cube.fits
    Widgets Should Be    spatial-profiler=0    stats=1    spectral-profiler=1
    ${mapping}=    Get Layouts Of Types
    Should Be Equal    ${mapping}    ${{{'XY,XY': 'for_images', 'XY,XY,Z': 'for_cubes'}}}
    # use the other layout for cubes. It is applied at once
    Open Layout Dialog
    Click Element    ${LAYOUT_DIALOG}//*[@role="tab" and normalize-space()="Dynamic Layout"]
    Select From List By Label    ${LAYOUT_OF_TYPE.replace('TYPE', '(XY, XY, Z)')}//select    for_images
    Widgets Should Be    spatial-profiler=2    stats=1    spectral-profiler=0
    # remove the layout of images
    Click Element    ${LAYOUT_OF_TYPE.replace('TYPE', '(XY, XY)')}//a[.//*[@data-icon="trash"]]
    Sleep    0.5
    ${mapping}=    Get Layouts Of Types
    Should Be Equal    ${mapping}    ${{{'XY,XY,Z': 'for_images'}}}
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Create Cube
    [Documentation]    Create a cube of 6 channels with the sky coordinates of "Load Sky Image".
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    ${CUBE_VALUES}    100    80    6    &{SKY_IMAGE_HEADER}
    ...    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E6    CUNIT3='Hz'    RESTFRQ=1E11    SPECSYS='LSRK'

Import Test Regions
    [Documentation]    The first pixel in the region file is 1.
    Show Widget    region-list-0
    Create Region File    ${TEST_FOLDER}/regions.reg    image    box(51,41,21,11,0)    ellipse(31,21,10,5,30)
    Import Region File    regions.reg
    Regions Should Be    @{REGIONS}

Generate Moment Image
    Click Element    id:SpectralProfilerButton
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    Move Dialog To Height    data:testid:spectral-profiler-0-floating-settings-0-header-title    60
    Wait Until Element Is Enabled    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    moment    timeout=20
    Wait Until Page Does Not Contain Element    css:.task-progress-dialog    timeout=20
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Click Element    ${SPECTRAL_PROFILER_CLOSE_BUTTON}

Go To Next Channel
    [Arguments]    ${clicks}
    Show Widget    animator-0
    Click Element    ${ANIMATOR_CHANNEL_RADIO_BUTTON}
    Repeat Keyword    ${clicks}    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10

Mean In Statistics Should Be
    [Arguments]    ${expected}
    ${text}=    Get Text    //*[@data-testid="stats-0-content"]//tr[td[1][normalize-space()="Mean"]]/td[2]
    ${mean}=    Evaluate    float($text.split()[0])
    Should Be Equal As Numbers    ${mean}    ${expected}    precision=3

Add Option Of Backend
    [Documentation]    The option is used from the next start of the backend.
    [Arguments]    ${option}
    Skip If    '${PACKAGE_TESTING}' != 'False'    The backend is started manually, so its options are fixed.
    Set Test Variable    ${CARTA_PROCESS}    ${CARTA_PROCESS} ${option}

Wait Until Backend Is Ready
    Wait Until Keyword Succeeds    20s    0.3s    Evaluate    urllib.request.urlopen($LOGIN_URL + '/config', timeout=5).read()    modules=urllib.request

Get Files On Server
    [Documentation]    Return the text of the files that CARTA keeps for the user, and the files in the folder of the images. The log is left out.
    ${files}=    Evaluate
    ...    {str(path): hash(path.read_bytes()) for folder in ($PRIVATE_HOME + '/${CONFIG}', $TEST_FOLDER) for path in pathlib.Path(folder).rglob('*') if path.is_file()}
    ...    modules=pathlib
    Should Not Be Empty    ${files}
    RETURN    ${files}

Menu Item Should Be Disabled
    [Documentation]    Check an item of the open menu.
    [Arguments]    ${item}    ${expected}
    ${class}=    Get Element Attribute    ${MENU_ITEM.replace('NAME', '${item}')}    class
    Should Be Equal    ${{'bp6-disabled' in $class.split()}}    ${expected}    msg=Is the item "${item}" disabled?

Backend Should Refuse
    [Documentation]    Send a request to change the user data.
    [Arguments]    ${method}    ${path}    ${body}
    ${connection}=    Evaluate    http.client.HTTPConnection($SERVER, timeout=10)    modules=http.client
    Call Method    ${connection}    request    ${method}    /api/database/${path}    ${body}
    ${response}=    Call Method    ${connection}    getresponse
    Should Be Equal As Integers    ${response.status}    400    msg=${method} ${path}

Open Snippet Menu
    Click Element    //*[normalize-space(text())='Snippets']
    Wait Until Page Contains Element    ${MENU_ITEM.replace('NAME', 'Create New Snippet')}
    Sleep    0.3

Enter Code
    [Documentation]    Replace the code at once, since the editor completes brackets.
    [Arguments]    ${code}
    ${editor}=    Get WebElement    id:codeArea
    Execute Javascript    Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, 'value').set.call(arguments[0], arguments[1]);
    ...    arguments[0].dispatchEvent(new Event('input', {bubbles: true}));    ARGUMENTS    ${editor}    ${code}
    Textarea Value Should Be    ${editor}    ${code}

Execute Button Should Be Disabled
    [Arguments]    ${expected}
    ${class}=    Get Element Attribute    ${SNIPPET_DIALOG}//a[normalize-space()="Execute"]    class
    Should Be Equal    ${{'bp6-disabled' in $class.split()}}    ${expected}

Open Layout Dialog
    Click Element    //*[normalize-space(text())='View']
    Click Element    ${MENU_ITEM.replace('NAME', 'Layout')}
    Wait Until Page Contains Element    ${LAYOUT_DIALOG}

Save Layout
    [Documentation]    The dialog stays open. A dynamic layout is used for all images with the axes of the active one.
    [Arguments]    ${name}    ${is_dynamic}=${False}
    Open Layout Dialog
    Input Text    //input[@placeholder="New layout name"]    ${name}
    IF    ${is_dynamic}    Click Element    ${LAYOUT_DIALOG}//label[contains(@class, "bp6-switch")]
    Click Element    ${LAYOUT_DIALOG}//a[normalize-space()="Save"]

Apply Layout
    [Arguments]    ${name}
    Open Layout Dialog
    ${row}=    Set Variable    ${LAYOUT_DIALOG}//tr[td[1][normalize-space()="${name}"]]
    Mouse Over    ${row}
    Click Element    ${row}//a[normalize-space()="Apply"]
    Click Element    data:testid:layout-dialog-header-close-button
    Sleep    0.5

Turn On Preference
    [Documentation]    Click a switch that is off in the preference dialog.
    [Arguments]    ${tab}    ${label}
    Click Element    data:testid:preference-dialog-button
    Click Element    //*[@data-testid="preference-dialog"]//*[@role="tab" and normalize-space()="${tab}"]
    ${field}=    Set Variable    //*[@data-testid="preference-dialog"]//*[contains(@class, "bp6-form-group")][label[normalize-space()="${label}"]]
    Checkbox Should Not Be Selected    ${field}//input
    Click Element    ${field}//*[contains(@class, "bp6-control-indicator")]
    Checkbox Should Be Selected    ${field}//input
    Click Element    data:testid:preference-dialog-header-close-button

Widgets Should Be
    [Documentation]    Check how many widgets of the types there are.
    [Arguments]    &{expected}
    FOR    ${type}    ${number}    IN    &{expected}
        Wait Until Keyword Succeeds    5s    0.2s    Page Should Contain Element    css:[data-testid^="${type}-"][data-testid$="-header-title"]    limit=${number}
    END

Get Layouts Of Types
    ${preferences}=    Evaluate    json.load(open($PRIVATE_HOME + '/${CONFIG}/preferences.json'))    modules=json
    RETURN    ${preferences}[dynamicLayout]
