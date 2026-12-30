*** Settings ***
Documentation     Check the connection to the backend, the modes in which the backend does not store files, code snippets, and layouts for data types.
...               The tests use images that they generate, and a private home folder.
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/RegionLibrary.py


*** Variables ***
${ALERT}    css:.bp6-alert .bp6-alert-contents
${RETRY_BUTTON}    //*[contains(@class, "bp6-alert-footer")]//button[normalize-space()="Retry"]
${LOG}    //*[@data-testid="log-0-content"]
${BACKEND_LOG}    ${None}
${SNIPPET_DIALOG}    //*[contains(@class, "code-snippet-dialog")]
${SAVE_SNIPPET_DIALOG}    //*[contains(@class, "snippet-save-dialog")]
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

File And Theme Shortcuts
    [Documentation]    The keys open the file browser for different files, close the image, change the theme and show the help. They do nothing while the user
    ...                types in an input field.
    [Setup]    Setup Generated Image Test
    Load Sky Image
    Load Sky Image    other.fits    Append Image    Append
    FOR    ${key}    ${button}    IN    o    Load (off)    l    Append (off)    s    Save    g    Load catalog (off)
        Press Keys    None    ALT+${key}
        Wait Until Page Contains Element    css:.file-browser-dialog
        File Browser Buttons Should Be    ${button}
        Click Element    data:testid:file-browser-dialog-header-close-button
        Wait Until Page Does Not Contain Element    css:.file-browser-dialog
    END
    Click Element    ${RENDER_CONFIG_CLIP_MIN_CUBE}
    Press Keys    None    SHIFT+D    SHIFT+?    ALT+o    ALT+w
    Sleep    1    reason=wait for dialogs that should not open
    Page Should Not Contain Element    css:.bp6-dark
    Page Should Not Contain Element    css:.hotkeys-dialog
    Page Should Not Contain Element    css:.file-browser-dialog
    Images Should Be    sky.fits    other.fits    active=other.fits
    Click Element    data:testid:image-view-header-title
    Press Keys    None    ALT+w
    Images Should Be    sky.fits    active=sky.fits
    Press Keys    None    SHIFT+D
    Wait Until Page Contains Element    css:.bp6-dark
    Press Keys    None    SHIFT+D
    Wait Until Page Does Not Contain Element    css:.bp6-dark
    Press Keys    None    SHIFT+?
    Wait Until Element Contains    css:.hotkeys-dialog    Toggle light/dark theme
    Press Keys    None    ESCAPE
    Wait Until Page Does Not Contain Element    css:.hotkeys-dialog
    [Teardown]    Teardown Load Image Test

Log Widget
    [Documentation]    Check the messages for each level. A click on a tag hides the messages with no other tag, also those that come later.
    [Setup]    Setup Region Test
    # the first file gives a warning, since one line is wrong. The second one has no region, which is an error
    Create Region File    ${TEST_FOLDER}/partly.reg    image    box(51,41,21,11,0)    circle(51,41
    Create Region File    ${TEST_FOLDER}/wrong.reg    image    box(51,41
    Import Region File    partly.reg
    Regions Should Be    Rectangle 50 40 21 11 0
    Open File Browser    Import Regions
    Select Files    wrong.reg    wrong.reg
    Click Element    css:.file-browser-dialog .bp6-dialog-footer a
    Wait Until Page Contains    Invalid DS9 region syntax: box
    Click Element    data:testid:file-browser-dialog-header-close-button
    Wait Until Page Does Not Contain Element    css:.file-browser-dialog
    Click Element    id:LogWidgetButton
    # make the widget larger, so that there is space for all tags
    Drag And Drop By Offset    //*[@data-testid="log-0-content"]/following-sibling::div/div[contains(@style, "se-resize")]    300    150
    ${warning}=    Set Variable    ${{['import server-sent', 'circle syntax error. Invalid DS9 region syntax: circle', 'warning']}}
    ${error}=    Set Variable    ${{['import server-sent', 'box syntax error. Invalid DS9 region syntax: box', 'danger']}}
    ${sky}=    Set Variable    ${{['file', 'Loaded file sky.fits with dimensions 100×80', 'none']}}
    # the first messages are about the start of CARTA
    Log Entries Should End With    ${sky}    ${warning}    ${error}
    Tags Should Be    ast    compute    network    file    import    server-sent
    Element Should Not Contain    ${LOG}    Current frontend version
    Select From List By Label    ${LOG}//select    Debug
    Element Should Contain    ${LOG}    Current frontend version
    Tags Should Be    version    ast    compute    network    file    import    server-sent
    Select From List By Label    ${LOG}//select    Warning
    Log Entries Should Be    ${warning}    ${error}
    Tags Should Be    import    server-sent
    Select From List By Label    ${LOG}//select    Error
    Log Entries Should Be    ${error}
    Select From List By Label    ${LOG}//select    Critical
    Element Should Contain    ${LOG}    No log entries
    Tags Should Be
    Select From List By Label    ${LOG}//select    Info
    # hide messages
    Click Tag    file
    Click Tag    import
    Element Should Not Contain    ${LOG}    Loaded file sky.fits
    Log Entries Should End With    ${warning}    ${error}
    Click Tag    server-sent
    Element Should Not Contain    ${LOG}    Invalid DS9 region syntax
    Tags Should Be    ast    compute    network    file (off)    import (off)    server-sent (off)
    Load Sky Image    other.fits
    Element Should Not Contain    ${LOG}    Loaded file
    Click Tag    file
    ${other}=    Set Variable    ${{['file', 'Loaded file other.fits with dimensions 100×80', 'none']}}
    Log Entries Should End With    ${sky}    ${other}
    # remove all messages
    Click Element    ${LOG}//button[.//*[@data-icon="trash"]]
    Element Should Contain    ${LOG}    No log entries
    Tags Should Be
    Load Generated Image    sky.fits
    Log Entries Should Be    ${sky}
    [Teardown]    Teardown Load Image Test

Top-Level Folder
    [Documentation]    CARTA does not open a folder or an image outside of the top-level folder: with the path in the file browser, with the URL, or with image
    ...                arithmetic.
    [Setup]    Setup Generated Image Test
    Create Directory    ${TEST_FOLDER}/top/start
    Create FITS File    ${TEST_FOLDER}/outside.fits    -32    x    100    80
    Create FITS File    ${TEST_FOLDER}/top/upper.fits    -32    1 + y    100    80
    Create FITS File    ${TEST_FOLDER}/top/start/inside.fits    -32    x    100    80
    Restart Backend    ${{$CARTA_PROCESS.replace($INITIAL_IMAGE_FOLDER, $TEST_FOLDER + '/top/start')}} --top_level_folder ${TEST_FOLDER}/top
    Open URL    ${LOGIN URL}
    Wait Until Element Contains    ${FILE_LIST}    inside.fits
    FOR    ${folder}    IN    ..    start/../..    ${TEST_FOLDER}    /etc
        Go To Folder In File Browser    ${folder}
        Wait Until Page Contains    Error loading file list for directory ${folder}
        Element Should Contain    ${FILE_LIST}    inside.fits
        Element Should Not Contain    css:.file-browser-dialog    outside.fits
    END
    Go To Folder In File Browser    /
    Wait Until Element Contains    ${FILE_LIST}    upper.fits
    Element Should Contain    ${FILE_LIST}    start
    Element Should Not Contain    ${FILE_LIST}    outside.fits
    # the paths in the URL are relative to the top-level folder
    FOR    ${query}    ${message}    IN
    ...    file\=../outside.fits    Forbidden path.
    ...    folder\=..&file\=outside.fits    Forbidden path.
    ...    folder\=start&file\=../../outside.fits    Forbidden path.
    ...    file\=${TEST_FOLDER}/outside.fits    Directory ${TEST_FOLDER} does not exist.
        Open URL    ${LOGIN URL}/?${query}
        Alert Should Be    Error loading file: ${message}
        Element Text Should Be    ${VIEWER_TAB_TITLE}    No image loaded
    END
    Open URL    ${LOGIN URL}/?folder=start&file=../upper.fits
    Images Should Be    upper.fits    active=upper.fits
    Open File Browser    Append Image
    Go To Folder In File Browser    /start
    Switch To Image Arithmetic
    FOR    ${name}    IN    ../../outside.fits    ${TEST_FOLDER}/outside.fits
        Clear Input Field    ${ARITHMETIC_INPUT}
        Input Text    ${ARITHMETIC_INPUT}    "inside.fits"+"${name}"
        Click Element    //a[normalize-space()="Append expression"]
        Alert Should Be    Image expression cannot use ${name}: names must be inside the top-level folder.
    END
    Clear Input Field    ${ARITHMETIC_INPUT}
    Input Text    ${ARITHMETIC_INPUT}    "inside.fits"*"../upper.fits"
    Click File Browser Button    Append expression
    Images Should Be    upper.fits    "inside.fits"*"../upper.fits"    active="inside.fits"*"../upper.fits"
    Cursor Values Should Be    a * b    folder=${TEST_FOLDER}/top    a=start/inside.fits    b=upper.fits
    [Teardown]    Teardown Load Image Test

Images Opened At Start
    [Documentation]    The backend prints an address that opens the files of its command line, or a folder in the file browser.
    [Setup]    Setup Generated Image Test
    Create Directory    ${TEST_FOLDER}/folder one
    Create FITS File    ${TEST_FOLDER}/a.fits    -32    x    100    80
    Create FITS File    ${TEST_FOLDER}/b.fits    -32    y    100    80
    Create FITS File    ${TEST_FOLDER}/folder one/c + d.fits    -32    x + y    100    80
    ${command}=    Set Variable    ${CARTA_PROCESS}
    FOR    ${paths}    IN    ${{['a.fits']}}    ${{['a.fits', 'b.fits']}}    ${{['folder one/c + d.fits', 'b.fits']}}    ${{['folder one']}}    ${{['missing.fits']}}
        ${arguments}=    Evaluate    shlex.join(map(($TEST_FOLDER + "/{}").format, $paths))    modules=shlex
        Restart Backend    ${{$command.replace($INITIAL_IMAGE_FOLDER, $arguments)}}
        ${log}=    Get File    ${BACKEND_LOG}
        ${query}=    Evaluate    re.search(r'CARTA is accessible at http://[^/]+(/\\S*)', $log)[1]    modules=re
        Open URL    ${LOGIN URL}${query}
        IF    $paths[0].endswith('.fits') and $paths[0] != 'missing.fits'
            ${names}=    Evaluate    [os.path.basename(path) for path in $paths]    modules=os
            Images Should Be    @{names}    active=${names}[-1]
            Page Should Not Contain Element    css:.file-browser-dialog
        ELSE
            Wait Until Page Contains    No file selected.    timeout=20
            Element Text Should Be    ${VIEWER_TAB_TITLE}    No image loaded
            IF    $paths[0] == 'folder one'    Element Should Contain    ${FILE_LIST}    c + d.fits
        END
    END
    [Teardown]    Teardown Load Image Test

Configuration File And Timeouts
    [Documentation]    The backend reads options from a file in the home folder. The command line has priority. It stops if no browser is connected for a time, and
    ...                closes the connection of a browser that is not used.
    [Setup]    Setup Generated Image Test
    ${command}=    Set Variable    ${CARTA_PROCESS}
    Set Backend Configuration    {"port": [1], "omp_threads": 99, "read_only_mode": true, "exit_timeout": 3, "verbosity": "many"}
    Restart Backend    ${command}
    ${log}=    Get File    ${BACKEND_LOG}
    Should Contain    ${log}    These options had invalid values, and will be ignored: verbosity
    Should Contain    ${log}    Listening on port ${CARTA_PORT}
    Should Contain    ${log}    and ${N_OMP_THREADS} OpenMP worker threads
    Backend Should Refuse    PUT    preferences    {"theme": "dark"}
    Open URL    ${LOGIN URL}
    Wait Until Page Contains    No file selected.    timeout=20
    Sleep    4    reason=the backend should not stop while the browser is connected
    Process Should Be Running    handle=carta
    Go To    about:blank
    # Chrome can keep the connection of a page that it can go back to
    Close Browser
    Backend Should Stop    1    6
    # without the file
    Restart Backend    ${command} --no_user_config
    ${config}=    Evaluate    urllib.request.urlopen($LOGIN_URL + '/config', timeout=5).read().decode()    modules=urllib.request
    Should Not Contain    ${config}    readOnly
    # no browser is connected after the start
    Set Backend Configuration    {"initial_timeout": 4}
    Restart Backend    ${command}
    Backend Should Stop    2    7
    Restart Backend    ${command} --initial_timeout 60
    Sleep    6    reason=the backend would stop with the time in the file
    Process Should Be Running    handle=carta
    [Teardown]    Teardown Load Image Test

Unused Connection
    [Documentation]    The backend closes the connection if the user does nothing for the time "idle_timeout". The page asks to connect again.
    [Setup]    Run Keywords    Add Option Of Backend    --idle_timeout 8    AND    Setup Generated Image Test
    Load Sky Image
    # the time starts again with each action. The backend checks it every 5 seconds
    FOR    ${index}    IN RANGE    7
        Hover Over Image    ${{10 * ${index}}}    20
        Sleep    2
    END
    Page Should Not Contain Element    ${ALERT}
    Wait Until Element Contains    ${ALERT}    You have been disconnected from the server.    timeout=20
    Process Should Be Running    handle=carta
    Click Element    ${RETRY_BUTTON}
    Wait Until Page Does Not Contain Element    ${ALERT}
    Images Should Be    sky.fits    active=sky.fits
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

Restart Backend
    [Documentation]    Start the backend with another command. The variable BACKEND_LOG has the path of a file with its messages.
    [Arguments]    ${command}
    Terminate carta_backend
    Set Test Variable    ${BACKEND_LOG}    ${TEST_FOLDER}/log.txt
    Set Test Variable    ${CARTA_PROCESS}    ${command} > '${BACKEND_LOG}'
    Run carta_backend
    Wait Until Backend Is Ready

Wait Until Backend Is Ready
    Wait Until Keyword Succeeds    20s    0.3s    Evaluate    urllib.request.urlopen($LOGIN_URL + '/config', timeout=5).read()    modules=urllib.request

Set Backend Configuration
    [Arguments]    ${text}
    Create File    ${PRIVATE_HOME}/.carta/backend.json    ${text}

Backend Should Stop
    [Documentation]    The backend should stop itself after a time in this range, in seconds.
    [Arguments]    ${min}    ${max}
    ${start}=    Evaluate    time.monotonic()    modules=time
    ${result}=    Wait For Process    handle=carta    timeout=${{${max} + 5}}s
    ${time}=    Evaluate    time.monotonic() - $start    modules=time
    Should Not Be Equal    ${result}    ${None}    msg=The backend did not stop
    Should Be True    ${min} <= ${time} <= ${max}    msg=The backend stopped after ${time} seconds

Get Log Entries
    [Documentation]    Return the tags, the message and the color of each entry in the log widget.
    ${entries}=    Execute Javascript
    ...    return [...document.querySelectorAll('[data-testid="log-0-content"] .log-entry-list > div:has(code)')].map(entry => {
    ...        const tags = [...entry.querySelectorAll('.bp6-tag')];
    ...        const color = (tags[0].className.match(/intent-([a-z]+)/) || [null, 'none'])[1];
    ...        return [tags.map(tag => tag.innerText).join(' '), entry.querySelector('code').innerText, color];
    ...    });
    RETURN    ${entries}

Log Entries Should Be
    [Arguments]    @{expected}
    ${entries}=    Get Log Entries
    Should Be Equal    ${entries}    ${expected}

Log Entries Should End With
    [Arguments]    @{expected}
    ${entries}=    Get Log Entries
    Should Be Equal    ${{$entries[-len($expected):]}}    ${expected}

Tags Should Be
    [Documentation]    Check the tags below the log in any order. "(off)" follows a hidden tag.
    [Arguments]    @{expected}
    ${tags}=    Execute Javascript
    ...    return [...document.querySelectorAll('[data-testid="log-0-content"] .tag-list .bp6-tag')].map(tag => tag.innerText + (tag.classList.contains('tag-hidden') ? ' (off)' : ''));
    Should Be Equal    ${{sorted($tags)}}    ${{sorted($expected)}}

Click Tag
    [Arguments]    ${tag}
    Click Element    ${LOG}//*[contains(@class, "tag-list")]//*[contains(@class, "bp6-tag") and normalize-space()="${tag}"]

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
