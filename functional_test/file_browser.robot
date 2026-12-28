*** Settings ***
Documentation     Check features in the file browser dialog
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/FileBrowserLibrary.py
# the exported header is downloaded
Suite Setup       Use Private Download Folder
Suite Teardown    Remove Private Download Folder


*** Variables ***
# the pixels depend on the position, the channel and the polarization
${CUBE}    x + 100 * y + (lambda s, c: 10000 * c + 100000 * s)(*np.indices(x.shape)[:2])
&{HEADER}    CTYPE1='RA---SIN'    CRVAL1=150.0    CRPIX1=61.0    CDELT1=-0.000138888888889    CUNIT1='deg'
...    CTYPE2='DEC--SIN'    CRVAL2=40.0    CRPIX2=51.0    CDELT2=0.000138888888889    CUNIT2='deg'    BUNIT='Jy/beam'
&{CUBE_HEADER}    &{HEADER}    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E6    CUNIT3='Hz'    RESTFRQ=1.0001E11
...    CTYPE4='STOKES'    CRVAL4=1.0    CRPIX4=1.0    CDELT4=1.0
${REGIONS}    SEPARATOR=\n
...    \#CRTFv0
...    centerbox [[20pix, 20pix], [10pix, 6pix]]
...    ellipse [[40pix, 20pix], [5pix, 3pix], 0deg]
...    ann centerbox [[20pix, 35pix], [10pix, 6pix]]
...    ann ellipse [[40pix, 35pix], [5pix, 3pix], 0deg]
${VOTABLE}    SEPARATOR=\n
...    <?xml version="1.0"?>
...    <VOTABLE version="1.3"><RESOURCE><TABLE><DESCRIPTION>A test catalog</DESCRIPTION>
...    <FIELD name="ra" datatype="double" unit="deg"><DESCRIPTION>Longitude</DESCRIPTION></FIELD>
...    <FIELD name="dec" datatype="double" unit="deg"><DESCRIPTION>Latitude</DESCRIPTION></FIELD>
...    <FIELD name="name" datatype="char" arraysize="*"><DESCRIPTION>Name</DESCRIPTION></FIELD>
...    <FIELD name="id" datatype="int"><DESCRIPTION>Number</DESCRIPTION></FIELD>
...    <DATA><TABLEDATA><TR><TD>150</TD><TD>40</TD><TD>a</TD><TD>1</TD></TR></TABLEDATA></DATA></TABLE></RESOURCE></VOTABLE>
${REFRESH_BUTTON}    css:.file-browser-dialog .file-path a:has([data-icon="repeat"])
${HEADER_SEARCH}    css:.header-search-input input
${NAME_OF_FILE}    css:.file-browser-dialog input[placeholder="Enter file name"]
${SAVE_BUTTON}    //*[contains(@class, "file-browser-dialog")]//a[normalize-space()="Save"]
${FILE_TYPE_BUTTON}    //*[contains(@class, "file-browser-dialog")]//button[normalize-space()="FITS" or normalize-space()="CASA"]
${SAVE_REGION}    css:.file-save .region-select select
${SAVE_UNIT}    css:.file-save [data-testid="spectral-profiler-coordinate-dropdown"]
${SAVE_POLARIZATION}    data:testid:save-image-polarization-dropdown
${REST_FREQUENCY}    css:.file-save .freq-input input
${FILE_INFO_TAB_HEADER}    //*[@data-testid="file-info"]//*[@role="tab" and normalize-space()="Header"]
# replace LABEL or NAME with the text
${RANGE}    //*[contains(@class, "file-save")]//*[contains(@class, "bp6-form-group")][label[starts-with(normalize-space(), "LABEL")]]//input
${PREFERENCE}    //*[@data-testid="preference-dialog"]//*[contains(@class, "bp6-form-group")][label[normalize-space()="LABEL"]]
${BREADCRUMB}    //*[contains(@class, "path-breadcrumbs")]//*[contains(@class, "folder-breadcrumb") and normalize-space()="NAME"]
${FILE_INFO_TAB}    //*[@data-testid="file-info"]//*[@role="tab" and normalize-space()="NAME"]


*** Test Cases ***
File Path Display and Edit Test
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # check current file path display
    Click Element    ${FILE_BROWSER_EDIT_PATH_BUTTON}
    ${file_path}    Get Element Attribute    ${FILE_BROWSER_EDIT_PATH_INPUT}    value
    Should End With    ${file_path}    set_QA_e2e_v2
    # edit file path to subfolder
    Click Element    ${FILE_BROWSER_EDIT_PATH_INPUT}
    Input Text    ${FILE_BROWSER_EDIT_PATH_INPUT}    /subfolder    clear=False
    Press Keys    ${FILE_BROWSER_EDIT_PATH_INPUT}    RETURN
    # verify we are in subfolder
    Wait Until Element Contains    ${FILE_LIST}    subsubfolder    timeout=10
    Element Should Contain    ${FILE_LIST}    HD163296_CO_2_1.fits
    # check current file path display
    Click Element    ${FILE_BROWSER_EDIT_PATH_BUTTON}
    ${file_path}    Get Element Attribute    ${FILE_BROWSER_EDIT_PATH_INPUT}    value
    Should End With    ${file_path}    /subfolder
    # invalid path
    Input Text    ${FILE_BROWSER_EDIT_PATH_INPUT}    /subfolder    clear=False
    Press Keys    ${FILE_BROWSER_EDIT_PATH_INPUT}    RETURN        
    # error toast display for invalid path
    Wait Until Page Contains    Error loading file list for directory
    # go to root directory
    Click Element    ${FILE_BROWSER_GO_TO_ROOT_BUTTON}
    # verify we are at root. The path field takes the folder when it opens, so wait for the new list first
    Wait Until Element Does Not Contain    ${FILE_LIST}    subsubfolder    timeout=10
    Click Element    ${FILE_BROWSER_EDIT_PATH_BUTTON}
    ${file_path}    Get Element Attribute    ${FILE_BROWSER_EDIT_PATH_INPUT}    value
    Should Be Equal    ${file_path}    /

    # missing test for the refresh button
    [Teardown]    Kill carta_backend And Close Browser


Filter Mode Test
    [Setup]    Setup carta_backend And Open Browser To CARTA
    # fuzzy search test
    Click Element    ${FILE_BROWSER_FILTER_MODE_BUTTON}
    Click Element    //*[normalize-space(text())='Fuzzy search']
    Input Text    ${FILE_FILTER}    m16
    Wait Until Element Contains    ${FILE_LIST}    m16_f0200w.fits    timeout=5s
    Element Should Contain    ${FILE_LIST}    m16_f0770w.fits
    Element Should Contain    ${FILE_LIST}    m16_f1500w.fits
    Element Should Contain    ${FILE_LIST}    m16_f1130w.fits
    Element Should Contain    ${FILE_LIST}    m16_f0444w-f0470n.fits
    Element Should Contain    ${FILE_LIST}    m16_f0444w.fits
    Element Should Contain    ${FILE_LIST}    m16_f0335m.fits
    Element Should Contain    ${FILE_LIST}    m16_f0187n.fits
    Element Should Contain    ${FILE_LIST}    m16_f0090w.fits   
    Element Should Not Contain    ${FILE_LIST}    m16_f2000w.fits 
    # unix pattern test
    Click Element    ${FILE_BROWSER_FILTER_MODE_BUTTON}
    Click Element    //*[normalize-space(text())='Unix pattern']
    Input Text    ${FILE_FILTER_UNIX_PATTERN}     m16_f1*.fits
    Wait Until Element Contains    ${FILE_LIST}    m16_f1500w.fits    timeout=5s
    Element Should Contain    ${FILE_LIST}    m16_f1130w.fits
    Element Should Not Contain    ${FILE_LIST}    m16_f0200w.fits
    # regex test
    Click Element    ${FILE_BROWSER_FILTER_MODE_BUTTON}
    Click Element    //*[normalize-space(text())='Regular expression']
    Input Text    ${FILE_FILTER_REGEX}    m16_f0[0-4][0-9][0-9]w\.fits
    Wait Until Element Contains    ${FILE_LIST}    m16_f0200w.fits    timeout=5s
    Element Should Contain    ${FILE_LIST}    m16_f0444w.fits
    Element Should Contain    ${FILE_LIST}    m16_f0090w.fits 
    Element Should Not Contain    ${FILE_LIST}    m16_f0335m.fits
    # reset filter
    Click Element    ${FILE_BROWSER_FILTER_MODE_BUTTON}
    Click Element    //*[normalize-space(text())='Fuzzy search']
    [Teardown]    Kill carta_backend And Close Browser


Dynamic Loading Button Rendering
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Click Element    ${FILE_BROWSER_FILTER_MODE_BUTTON}
    Click Element    //*[normalize-space(text())='Fuzzy search']
    Input Text    ${FILE_FILTER}    m16
    Wait Until Element Contains    ${FILE_LIST}    m16_f0200w.fits    timeout=5s

    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
    Click Element    //*[normalize-space(text())='m16_f1500w.fits']
    Page Should Contain Element    //*[normalize-space(text())='Load']
    Click Element    //*[normalize-space(text())='m16_f1130w.fits']    modifier=COMMAND
    Page Should Contain Element    //*[normalize-space(text())='Load selected']
    Page Should Contain Element    //*[normalize-space(text())='Load as hypercube']
    Page Should Contain Element    //*[normalize-space(text())='Load as time series']
    Page Should Contain Element    //*[normalize-space(text())='Load with RGB blending']
    Click Element    //*[normalize-space(text())='m16_f0770w.fits']    modifier=COMMAND
    Page Should Contain Element    //*[normalize-space(text())='Load selected']
    Page Should Contain Element    //*[normalize-space(text())='Load as hypercube']
    Page Should Contain Element    //*[normalize-space(text())='Load as time series']
    Page Should Contain Element    //*[normalize-space(text())='Load with RGB blending']    
    Click Element    //*[normalize-space(text())='m16_f0444w.fits']    modifier=COMMAND
    Page Should Contain Element    //*[normalize-space(text())='Load selected']
    Page Should Contain Element    //*[normalize-space(text())='Load as hypercube']
    Page Should Contain Element    //*[normalize-space(text())='Load as time series']
    Page Should Contain Element    //*[normalize-space(text())='Load with multi-color blending']
    Click Element    //*[normalize-space(text())='m16_f0335m.fits']    modifier=COMMAND
    Page Should Not Contain Element    //*[normalize-space(text())='Load as hypercube']
    ELSE
    Click Element    //*[normalize-space(text())='m16_f1500w.fits']
    Page Should Contain Element    //*[normalize-space(text())='Load']
    Click Element    //*[normalize-space(text())='m16_f1130w.fits']    modifier=CTRL
    Page Should Contain Element    //*[normalize-space(text())='Load selected']
    Page Should Contain Element    //*[normalize-space(text())='Load as hypercube']
    Page Should Contain Element    //*[normalize-space(text())='Load as time series']
    Page Should Contain Element    //*[normalize-space(text())='Load with RGB blending']
    Click Element    //*[normalize-space(text())='m16_f0770w.fits']    modifier=CTRL
    Page Should Contain Element    //*[normalize-space(text())='Load selected']
    Page Should Contain Element    //*[normalize-space(text())='Load as hypercube']
    Page Should Contain Element    //*[normalize-space(text())='Load as time series']
    Page Should Contain Element    //*[normalize-space(text())='Load with RGB blending']
    Click Element    //*[normalize-space(text())='m16_f0444w.fits']    modifier=CTRL
    Page Should Contain Element    //*[normalize-space(text())='Load selected']
    Page Should Contain Element    //*[normalize-space(text())='Load as hypercube']
    Page Should Contain Element    //*[normalize-space(text())='Load as time series']
    Page Should Contain Element    //*[normalize-space(text())='Load with multi-color blending']
    Click Element    //*[normalize-space(text())='m16_f0335m.fits']    modifier=CTRL
    Page Should Not Contain Element    //*[normalize-space(text())='Load as hypercube']
    END
    [Teardown]    Kill carta_backend And Close Browser


File List Generation Mode Test
    [Documentation]    The modes in the preferences are the content (default), the extension and all files.
    [Setup]    Setup Load Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    x    10    10
    Copy File    ${TEST_FOLDER}/image.fits    ${TEST_FOLDER}/no_extension
    Create File    ${TEST_FOLDER}/text.fits    This is no image
    Create File    ${TEST_FOLDER}/text.txt    This is no image
    Copy Directory    ${INITIAL_IMAGE_FOLDER}/contour_test_nan.image    ${TEST_FOLDER}/casa.image
    Go To Folder In File Browser    ${TEST_FOLDER}
    Click Column Header    Filename
    Names In File List Should Be    casa.image    image.fits    no_extension
    Select File List Mode    Filter by extension
    Names In File List Should Be    casa.image    image.fits    text.fits
    Select File List Mode    All files
    Names In File List Should Be    casa.image    image.fits    no_extension    text.fits    text.txt
    # the type is only known after a click
    FOR    ${index}    ${name}    ${type}    IN    2    no_extension    FITS    0    casa.image    CASA
        ${rows}=    Get File List
        Should Be Equal    ${rows}[${index}][1]    ${{'' if $type == 'CASA' else 'Unknown'}}
        Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', $name)}}
        Wait Until Element Contains    data:testid:file-info    Name = ${name}
        ${row}=    Get File Row    ${TEST_FOLDER}/${name}    ${type}
        ${rows}=    Get File List
        Should Be Equal    ${rows}[${index}]    ${row}
    END
    Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', 'text.txt')}}
    Wait Until Element Contains    data:testid:file-info    Unsupported format.
    File Browser Buttons Should Be    Load (off)
    Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', 'casa.image')}}
    Click File Browser Button    Load
    Images Should Be    casa.image    active=casa.image
    [Teardown]    Teardown Load Image Test


File Header Search Test
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Click Element    ${FILE_BROWSER_FILTER_MODE_BUTTON}
    Click Element    //*[normalize-space(text())='Fuzzy search']
    Input Text    ${FILE_FILTER}    S255
    Wait Until Element Contains    ${FILE_LIST}    S255_CH3CN_subcube.fits    timeout=5s

    Click Element    //*[normalize-space(text())='S255_CH3CN_subcube.fits']
    Wait Until Element Contains    data:testid:header-entry-0    Name
    Click Element    id:bp6-tab-title_file-info-tabs_image-header
    Mouse Over    //*[@id="root"]/div/div[7]/div/div[1]/div[3]/div/div[3]/div[1]/div[2]/div/div[2]
    Click Element    //*[@id="root"]/div/div[7]/div/div[1]/div[3]/div/div[3]/div[1]/div[2]/div/div[3]/span/button
    Input Text    //*[@id="root"]/div/div[7]/div/div[1]/div[3]/div/div[3]/div[1]/div[2]/div/div[3]/div/div[2]/div/div/div/input    CTYPE

    Element Should Contain    //*[@id="root"]/div/div[7]/div/div[1]/div[3]/div/div[3]/div[1]/div[2]/div/div[3]/div/div[2]/div/div/div/span[2]/div/span    1 of 4
    [Teardown]    Kill carta_backend And Close Browser

Compose LEL With Keyboard and Mouse Test
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Click Element    //*[normalize-space(text())='subfolder']
    # switch to the image arithmetic mode from the default file filtering mode
    Click Element    //button[contains(., "Filter")]
    Click Element    //*[contains(text(), "Image arithmetic")]
    # compose LEL with mouse click
    Click Element    //*[normalize-space(text())='dice_one.fits']
    ${LEL}    Get Element Attribute    //input[@placeholder="Enter an image arithmetic expression"]     value
    Should Be Equal    ${LEL}    "dice_one.fits"
    Input Text    //input[@placeholder="Enter an image arithmetic expression"]     +     clear=False
    Click Element    //*[normalize-space(text())='dice_four.fits']
    ${LEL}    Get Element Attribute    //input[@placeholder="Enter an image arithmetic expression"]     value
    Should Be Equal    ${LEL}    "dice_one.fits"+"dice_four.fits"
    [Teardown]    Kill carta_backend And Close Browser


Columns Of File List
    [Setup]    Setup Load Image Test
    Create FITS File    ${TEST_FOLDER}/small.fits    -32    x    10    10
    Create FITS File    ${TEST_FOLDER}/large.fits    -32    x    600    500
    Copy Directory    ${INITIAL_IMAGE_FOLDER}/contour_test_nan.image    ${TEST_FOLDER}/casa.image
    Copy Directory    ${INITIAL_IMAGE_FOLDER}/contour_test.miriad    ${TEST_FOLDER}/miriad.image
    Create Directory    ${TEST_FOLDER}/empty
    Create Directory    ${TEST_FOLDER}/folder
    Create FITS File    ${TEST_FOLDER}/folder/1.fits    -32    x    10    10
    Create FITS File    ${TEST_FOLDER}/folder/2.fits    -32    x    10    10
    # one file is from today
    Set Date Of File    large.fits    2020-01-26
    Set Date Of File    casa.image    2023-11-05
    Go To Folder In File Browser    ${TEST_FOLDER}
    Click Column Header    Filename
    @{rows}=    Create List
    FOR    ${name}    ${type}    IN
    ...    empty    ${EMPTY}
    ...    folder    ${EMPTY}
    ...    casa.image    CASA
    ...    large.fits    FITS
    ...    miriad.image    Miriad
    ...    small.fits    FITS
        ${row}=    Get File Row    ${TEST_FOLDER}/${name}    ${type}
        Append To List    ${rows}    ${row}
    END
    File List Should Be    ${rows}
    [Teardown]    Teardown Load Image Test


Sort File List
    [Documentation]    Folders are always above the files.
    [Setup]    Setup Load Image Test
    # the order is different for each column
    Create FITS File    ${TEST_FOLDER}/a.fits    -32    x    100    100
    Create FITS File    ${TEST_FOLDER}/B.fits    -32    x    300    200
    Create FITS File    ${TEST_FOLDER}/c.fits    -32    x    10    10
    Copy Directory    ${INITIAL_IMAGE_FOLDER}/contour_test_nan.image    ${TEST_FOLDER}/d.image
    FOR    ${name}    ${items}    IN    folder1    ${2}    Folder2    ${10}    folder3    ${1}
        FOR    ${index}    IN RANGE    ${items}
            Create File    ${TEST_FOLDER}/${name}/${index}.txt
        END
    END
    FOR    ${name}    ${date}    IN
    ...    a.fits    2021-03-04    B.fits    2020-05-06    c.fits    2023-01-02    d.image    2022-10-11
    ...    folder1    2019-07-08    Folder2    2024-01-02    folder3    2021-12-30
        Set Date Of File    ${name}    ${date}
    END
    Go To Folder In File Browser    ${TEST_FOLDER}
    Click Column Header    Filename
    Names In File List Should Be    folder1    Folder2    folder3    a.fits    B.fits    c.fits    d.image
    Click Column Header    Filename
    Names In File List Should Be    folder3    Folder2    folder1    d.image    c.fits    B.fits    a.fits
    Click Column Header    Size
    Names In File List Should Be    folder3    folder1    Folder2    c.fits    a.fits    d.image    B.fits
    Click Column Header    Size
    Names In File List Should Be    Folder2    folder1    folder3    B.fits    d.image    a.fits    c.fits
    Click Column Header    Date
    Names In File List Should Be    folder1    folder3    Folder2    B.fits    a.fits    d.image    c.fits
    Click Column Header    Date
    Names In File List Should Be    Folder2    folder3    folder1    c.fits    d.image    a.fits    B.fits
    # the order of the files with the same type is not defined
    Click Column Header    Type
    Wait Until Keyword Succeeds    5s    0.2s    File In List Should Be    3    d.image
    Click Column Header    Type
    Wait Until Keyword Succeeds    5s    0.2s    File In List Should Be    6    d.image
    # the order is remembered
    Click Column Header    Size
    Reload Page
    Wait Until Page Contains    No file selected.    timeout=20
    Go To Folder In File Browser    ${TEST_FOLDER}
    Names In File List Should Be    folder3    folder1    Folder2    c.fits    a.fits    d.image    B.fits
    [Teardown]    Teardown Load Image Test


Refresh File List
    [Setup]    Setup Load Image Test
    Create FITS File    ${TEST_FOLDER}/a.fits    -32    x    10    10
    Create Directory    ${TEST_FOLDER}/folder
    Go To Folder In File Browser    ${TEST_FOLDER}
    Click Column Header    Filename
    Names In File List Should Be    folder    a.fits
    Create FITS File    ${TEST_FOLDER}/b.fits    -32    x    10    10
    Remove File    ${TEST_FOLDER}/a.fits
    Sleep    1
    Names In File List Should Be    folder    a.fits
    Click Element    ${REFRESH_BUTTON}
    Names In File List Should Be    folder    b.fits
    # an empty folder
    Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', 'folder')}}
    Wait Until Element Contains    ${FILE_LIST}    There are no files or subdirectories in this folder
    Create FITS File    ${TEST_FOLDER}/folder/c.fits    -32    x    10    10
    Click Element    ${REFRESH_BUTTON}
    Names In File List Should Be    c.fits
    # the folder does not exist anymore
    Remove Directory    ${TEST_FOLDER}/folder    recursive=True
    Click Element    ${REFRESH_BUTTON}
    Dismiss Toast    Error loading file list for directory ${TEST_FOLDER}[1:]/folder
    Click Element    ${{$BREADCRUMB.replace('NAME', os.path.basename($TEST_FOLDER))}}
    Names In File List Should Be    b.fits
    [Teardown]    Teardown Load Image Test


Filter Files And Folders
    [Setup]    Setup Load Image Test
    Create Directory    ${TEST_FOLDER}/sub1
    Create Directory    ${TEST_FOLDER}/Sub2
    FOR    ${name}    IN    ab.fits    B.FITS    cab.fits    d1.fit    sub1/x.fits    Sub2/ab.fits
        Create FITS File    ${TEST_FOLDER}/${name}    -32    x    10    10
    END
    Go To Folder In File Browser    ${TEST_FOLDER}
    Click Column Header    Filename
    # the letters can have others between them
    Set Filter Type    Fuzzy search
    Filtered Files Should Be    ${FILE_FILTER}    bfi    ab.fits    B.FITS    cab.fits
    Filtered Files Should Be    ${FILE_FILTER}    AFT    ab.fits    cab.fits
    Filtered Files Should Be    ${FILE_FILTER}    sb    sub1    Sub2
    Filtered Files Should Be    ${FILE_FILTER}    xyz
    # the pattern is for the whole name. It ignores the case
    Set Filter Type    Unix pattern
    Names In File List Should Be    sub1    Sub2    ab.fits    B.FITS    cab.fits    d1.fit
    Filtered Files Should Be    ${FILE_FILTER_UNIX_PATTERN}    *b.fits    ab.fits    B.FITS    cab.fits
    Filtered Files Should Be    ${FILE_FILTER_UNIX_PATTERN}    SUB*    sub1    Sub2
    Filtered Files Should Be    ${FILE_FILTER_UNIX_PATTERN}    ab
    # the case matters
    Set Filter Type    Regular expression
    Filtered Files Should Be    ${FILE_FILTER_REGEX}    ^a|1    sub1    ab.fits    d1.fit
    Filtered Files Should Be    ${FILE_FILTER_REGEX}    FITS$    B.FITS
    # an incomplete expression is not used
    Filtered Files Should Be    ${FILE_FILTER_REGEX}    [a    sub1    Sub2    ab.fits    B.FITS    cab.fits    d1.fit
    # the filter is removed in another folder
    Filtered Files Should Be    ${FILE_FILTER_REGEX}    Sub    Sub2
    Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', 'Sub2')}}
    Names In File List Should Be    ab.fits
    ${filter}=    Get Value    ${FILE_FILTER_REGEX}
    Should Be Empty    ${filter}
    # the type is remembered
    Reload Page
    Wait Until Page Contains Element    ${FILE_FILTER_REGEX}    timeout=20
    [Teardown]    Teardown Load Image Test


Paths In File Browser
    [Setup]    Setup Load Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    x    10    10
    Create Directory    ${TEST_FOLDER}/sub/deep
    Create FITS File    ${TEST_FOLDER}/sub/deep/deep.fits    -32    x    10    10
    Evaluate    os.symlink($TEST_FOLDER + '/sub', $TEST_FOLDER + '/link')
    Go To Folder In File Browser    ${TEST_FOLDER}/sub/deep/
    Folder In File Browser Should Be    ${TEST_FOLDER}/sub/deep
    Names In File List Should Be    deep.fits
    # each folder of the path is a link
    ${folders}=    Get WebElements    css:.file-browser-dialog .path-breadcrumbs .folder-breadcrumb
    ${names}=    Evaluate    [folder.text for folder in $folders]
    Should Be Equal    ${names}[-3:]    ${{[os.path.basename($TEST_FOLDER), 'sub', 'deep']}}
    Click Element    ${{$BREADCRUMB.replace('NAME', 'sub')}}
    Folder In File Browser Should Be    ${TEST_FOLDER}/sub
    Names In File List Should Be    deep
    # a symbolic link is a folder
    Click Element    ${{$BREADCRUMB.replace('NAME', os.path.basename($TEST_FOLDER))}}
    Click Column Header    Filename
    Names In File List Should Be    link    sub    image.fits
    Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', 'link')}}
    Folder In File Browser Should Be    ${TEST_FOLDER}/link
    Names In File List Should Be    deep
    # the folder stays the same with a wrong path
    FOR    ${path}    IN    ${TEST_FOLDER}/missing    ${TEST_FOLDER}/image.fits
        Go To Folder In File Browser    ${path}
        Dismiss Toast    Error loading file list for directory ${path}
        Folder In File Browser Should Be    ${TEST_FOLDER}/link
        Names In File List Should Be    deep
    END
    [Teardown]    Teardown Load Image Test


Last Used Folder
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    x    10    10
    ${switch}=    Set Variable    ${{$PREFERENCE.replace('LABEL', 'Save last used directory')}}//input
    FOR    ${is_saved}    ${folder}    IN
    ...    ${False}    ${INITIAL_IMAGE_FOLDER}
    ...    ${True}    ${TEST_FOLDER}
    ...    ${False}    ${INITIAL_IMAGE_FOLDER}
        Close File Browser
        Open Preferences
        # the checkbox itself is not visible
        ${checkbox}=    Get WebElement    ${switch}
        ${is_on}=    Execute Javascript    return arguments[0].checked    ARGUMENTS    ${checkbox}
        IF    ${is_on} != ${is_saved}    Execute Javascript    arguments[0].click()    ARGUMENTS    ${checkbox}
        Close Preferences
        Load Generated Image    image.fits
        Reload Page
        Wait Until Page Contains    No file selected.    timeout=20
        Folder In File Browser Should Be    ${folder}
        Set Test Variable    ${IS_FOLDER_OPEN}    ${False}
    END
    [Teardown]    Teardown Load Image Test


Search Text In Header
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    x    60    50    &{CUBE_HEADER}    TELESCOP='a.b(c)'    OBSERVER='ctype'
    ${lines}=    Get Header Lines    ${TEST_FOLDER}/image.fits
    Go To Folder In File Browser    ${TEST_FOLDER}
    Select Files    image    image.fits
    Wait Until Element Contains    data:testid:file-info    Name = image.fits
    Click Element    ${FILE_INFO_TAB_HEADER}
    Open Header Search
    # the text can be in the name or the value, and the case does not matter. Special characters have no meaning
    FOR    ${text}    IN    ctype    CTYPE    .b(    = '    zzz    =
        ${count}=    Evaluate    '\\n'.join($lines).lower().count($text.lower())
        Fill Header Search    ${text}
        Header Match Should Be    ${{min(1, $count)}}    ${count}
    END
    # go through the matches. The first one follows the last one
    ${matches}=    Evaluate    [line for line in $lines if 'ctype' in line.lower()]
    Length Should Be    ${matches}    5
    Fill Header Search    ctype
    FOR    ${index}    IN    0    1    2    3    4    0
        Header Match Should Be    ${{int($index) + 1}}    5    ${matches}[${index}]
        Press Keys    None    RETURN
    END
    Header Match Should Be    2    5    ${matches}[1]
    FOR    ${button}    ${index}    IN    left    0    left    4    right    0    right    1
        Click Element    css:.header-search button:has([data-icon="caret-${button}"])
        Header Match Should Be    ${{int($index) + 1}}    5    ${matches}[${index}]
    END
    [Teardown]    Teardown Load Image Test


Exported Header
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    x    60    50    4    2    &{CUBE_HEADER}    OBJECT='A # and 100%'
    Go To Folder In File Browser    ${TEST_FOLDER}
    Select Files    image    image.fits
    Wait Until Element Contains    data:testid:file-info    Name = image.fits
    Click Element    ${FILE_INFO_TAB_HEADER}
    Mouse Over    data:testid:file-info
    Click Element    css:.header-search-button button:has([data-icon="th"])
    ${files}=    Wait Until Keyword Succeeds    10s    0.5s    Number Of Downloads Should Be    1    image.fits-Header.txt
    ${text}=    Get File    ${DOWNLOAD_FOLDER}/${files}[0]
    Header Text Should Be    ${text}    ${TEST_FOLDER}/image.fits
    [Teardown]    Teardown Load Image Test


Information Of HDUs And Double Click
    [Setup]    Setup Load Image Test
    Select Files    spire500_ext    spire500_ext.fits
    ${select}=    Set Variable    css:[data-testid="file-info"] select
    Wait Until Page Contains Element    ${select}
    ${options}=    Get List Items    ${select}
    Should Be Equal    ${options}    ${{['1: image', '6: error', '7: coverage']}}
    Element Should Contain    data:testid:file-info    Extension name = image
    Select From List By Label    ${select}    6: error
    Wait Until Element Contains    data:testid:file-info    Extension name = error
    Element Should Contain    data:testid:file-info    HDU = 6
    Click Element    ${FILE_INFO_TAB_HEADER}
    Wait Until Element Contains    data:testid:file-info    EXTNAME = error
    Select From List By Label    ${select}    7: coverage
    Wait Until Element Contains    data:testid:file-info    EXTNAME = coverage
    Close File Browser
    # a double click opens the image, or appends it
    Open File Browser    Open Image
    Filter Files    disk_
    Sleep    0.8
    Double Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', 'disk_0.fits')}}
    Wait Until File Browser Is Closed
    Images Should Be    disk_0.fits    active=disk_0.fits
    Open File Browser    Append Image
    Filter Files    disk_
    Sleep    0.8
    Double Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', 'disk_1.fits')}}
    Wait Until File Browser Is Closed
    Images Should Be    disk_0.fits    disk_1.fits    active=disk_1.fits
    Open File Browser    Open Image
    Filter Files    disk_
    Sleep    0.8
    Double Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', 'disk_2.fits')}}
    Wait Until File Browser Is Closed
    Images Should Be    disk_2.fits    active=disk_2.fits
    [Teardown]    Teardown Load Image Test


Double Click After Selecting HDU
    [Documentation]    The selected HDU of a file must not be used for another file.
    ...                The double click is before the information of the second file arrives, as it is with a slow connection.
    [Setup]    Setup Load Image Test
    Select Files    spire500_ext    spire500_ext.fits
    Wait Until Page Contains Element    css:[data-testid="file-info"] select
    Select From List By Label    css:[data-testid="file-info"] select    7: coverage
    Wait Until Element Contains    data:testid:file-info    Extension name = coverage
    Filter Files    disk_
    Sleep    0.8
    ${file}=    Get WebElement    ${{$FILE_LIST_ENTRY.replace('NAME', 'disk_0.fits')}}
    Execute Javascript    for (const type of ['click', 'click', 'dblclick']) arguments[0].dispatchEvent(new MouseEvent(type, {bubbles: true}))    ARGUMENTS    ${file}
    Sleep    1
    Page Should Not Contain    Error loading file
    Wait Until File Browser Is Closed
    Images Should Be    disk_0.fits    active=disk_0.fits
    [Teardown]    Teardown Load Image Test


Information Of Catalogs
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    x    60    50    &{HEADER}
    Copy File    ${INITIAL_IMAGE_FOLDER}/fake_catalog.fits    ${TEST_FOLDER}/table.fits
    Create File    ${TEST_FOLDER}/votable.xml    ${VOTABLE}
    Create File    ${TEST_FOLDER}/other.txt    no catalog
    Load Generated Image    image.fits
    Open File Browser    Import Catalog
    Folder In File Browser Should Be    ${TEST_FOLDER}
    Click Column Header    Filename
    # an image can have a table as well, so that it is in the list
    @{rows}=    Create List
    FOR    ${name}    ${type}    IN    image.fits    FITS    table.fits    FITS    votable.xml    VOTable
        ${row}=    Get File Row    ${TEST_FOLDER}/${name}    ${type}
        Append To List    ${rows}    ${row}
    END
    File List Should Be    ${rows}
    Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', 'votable.xml')}}
    Wait Until Element Contains    data:testid:file-info    votable.xml
    Element Should Contain    data:testid:file-info    A test catalog
    Click Element    ${{$FILE_INFO_TAB.replace('NAME', 'Catalog Header')}}
    Wait Until Element Contains    data:testid:file-info    Data Type
    ${text}=    Get Text    css:[data-testid="file-info"] .bp6-table-quadrant-main .bp6-table-body-cells
    Should Be Equal    ${{$text.split()}}    ${{'ra deg double Longitude dec deg double Latitude name string Name id int32 Number'.split()}}
    File Browser Buttons Should Be    Load catalog
    [Teardown]    Teardown Load Image Test


Select Regions For Export
    [Setup]    Setup Generated Image Test
    Load Image With Regions
    Open File Browser    Export Regions
    Selected Regions Should Be    Region 1    Region 2    Annotation 3    Annotation 4
    Click Region Checkbox    Region 2
    Click Region Checkbox    Annotation 3
    Selected Regions Should Be    Region 1    Annotation 4
    # the first click removes a partial selection
    Click Region Checkbox    Select all
    Selected Regions Should Be
    File Browser Buttons Should Be    Export regions (off)
    Click Region Checkbox    Select all
    Selected Regions Should Be    Region 1    Region 2    Annotation 3    Annotation 4
    # the other type does not change
    FOR    ${type}    ${others}    IN
    ...    annotations    ${{['Region 1', 'Region 2']}}
    ...    regions    ${{['Annotation 3', 'Annotation 4']}}
        Click Region Checkbox    Select all ${type}
        Selected Regions Should Be    @{others}
        Click Region Checkbox    Select all ${type}
        Run Keyword And Continue On Failure    Selected Regions Should Be    Region 1    Region 2    Annotation 3    Annotation 4
        Close File Browser
        Open File Browser    Export Regions
        Selected Regions Should Be    Region 1    Region 2    Annotation 3    Annotation 4
    END
    [Teardown]    Teardown Load Image Test


Names Of Exported Region Files
    [Setup]    Setup Generated Image Test
    Load Image With Regions
    Open File Browser    Export Regions
    File Browser Buttons Should Be    Export regions (off)
    FOR    ${name}    ${state}    IN    name.crtf    ${EMPTY}    ../name.crtf    ${SPACE}(off)    a\\b    ${SPACE}(off)
        Fill Name Of File    ${name}
        File Browser Buttons Should Be    Export regions${state}
    END
    # the selected regions are in the file
    Click Region Checkbox    Annotation 3
    Click Region Checkbox    Annotation 4
    Export Regions To    name.crtf
    Dismiss Toast    Exported regions for image.fits using world coordinates
    Wait Until File Browser Is Closed
    ${old}=    Get File    ${TEST_FOLDER}/name.crtf
    Should Be Equal    ${{[line.split('[')[0].strip() for line in $old.splitlines()[1:] if line]}}    ${{['centerbox', 'ellipse']}}
    # the question before the file is replaced
    Open File Browser    Export Regions
    Click Region Checkbox    Region 1
    Export Regions To    name.crtf
    Answer Overwrite Question    Cancel
    ${new}=    Get File    ${TEST_FOLDER}/name.crtf
    Should Be Equal    ${new}    ${old}
    Export Regions To    name.crtf
    Answer Overwrite Question    Yes
    Dismiss Toast    Exported regions for image.fits using world coordinates
    Wait Until File Browser Is Closed
    ${new}=    Get File    ${TEST_FOLDER}/name.crtf
    Should Be Equal    ${{[line.split('[')[0].strip() for line in $new.splitlines()[1:] if line]}}    ${{['ellipse', 'ann centerbox', 'ann ellipse']}}
    # the text is in the file browser
    Open File Browser    Import Regions
    Names In File List Should Be    name.crtf    regions.crtf    sort=True
    Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', 'name.crtf')}}
    Wait Until Element Contains    data:testid:file-info    ellipse
    ${text}=    Get Text    css:[data-testid="file-info"] pre
    Should Be Equal    ${{$text.split()}}    ${{$new.split()}}
    Click File Browser Button    Load region
    # three regions are added
    Open File Browser    Export Regions
    ${labels}=    Get WebElements    css:.select-region .region-list label
    Length Should Be    ${labels}    7
    [Teardown]    Teardown Load Image Test


Save Image As FITS And CASA
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    ${CUBE}    30    20    6    4    &{CUBE_HEADER}
    Load Generated Image    cube.fits
    # the name of the image is the default
    Open File Browser    Save Image
    ${name}=    Get Value    ${NAME_OF_FILE}
    Should Be Equal    ${name}    cube.fits
    Save Image    saved.fits
    Saved Image Should Be    ${TEST_FOLDER}/saved.fits    ${TEST_FOLDER}/cube.fits    image
    Coordinates Should Be    ${TEST_FOLDER}/saved.fits    1    RA---SIN    ${{150 + 60 * 0.000138888888889}}    ${{150 + 59 * 0.000138888888889}}
    Coordinates Should Be    ${TEST_FOLDER}/saved.fits    2    DEC--SIN    ${{40 - 50 * 0.000138888888889}}
    Coordinates Should Be    ${TEST_FOLDER}/saved.fits    3    FREQ    1e11    1.00001e11
    Coordinates Should Be    ${TEST_FOLDER}/saved.fits    4    STOKES    1    2
    Header Value Should Be    ${TEST_FOLDER}/saved.fits    RESTFRQ    1.0001e11
    # a CASA image is a folder
    Open File Browser    Save Image
    Select File Type    CASA
    Save Image    saved.image
    File Should Exist    ${TEST_FOLDER}/saved.image/table.dat
    Load Generated Image    saved.image
    Header Of Active Image Should Be    NAXIS1=30    NAXIS2=20    NAXIS3=6    NAXIS4=4    BUNIT=Jy/beam
    Cursor Values Should Be    a[0, 0]    folder=${TEST_FOLDER}    a=cube.fits
    # the type of the image is the default
    Open File Browser    Save Image
    Element Should Contain    ${FILE_TYPE_BUTTON}    CASA
    Select File Type    FITS
    Save Image    again.fits
    Saved Image Should Be    ${TEST_FOLDER}/again.fits    ${TEST_FOLDER}/cube.fits    image
    [Teardown]    Teardown Load Image Test


Save Region Of Image
    [Documentation]    The image has the size of the region. The pixels outside an ellipse are NaN.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    ${CUBE}    30    20    6    4    &{CUBE_HEADER}
    Create File    ${TEST_FOLDER}/regions.crtf    \#CRTFv0\ncenterbox [[9.5pix, 7.5pix], [10pix, 6pix]]\nellipse [[15pix, 10pix], [3pix, 5pix], 0deg]\nline [[1pix, 1pix], [5pix, 5pix]]\n
    Load Generated Image    image.fits
    Open File Browser    Import Regions
    Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', 'regions.crtf')}}
    Click File Browser Button    Load region
    # a line has no pixels
    Open File Browser    Save Image
    ${options}=    Get List Items    ${SAVE_REGION}
    Should Be Equal    ${options}    ${{['Image', '1 (RECTANGLE)', '2 (ELLIPSE)']}}
    Select From List By Label    ${SAVE_REGION}    ${options}[1]
    Save Image    rectangle.fits
    Saved Image Should Be    ${TEST_FOLDER}/rectangle.fits    ${TEST_FOLDER}/image.fits    image[:, :, 5:11, 5:15]
    Coordinates Should Be    ${TEST_FOLDER}/rectangle.fits    1    RA---SIN    ${{150 + 55 * 0.000138888888889}}
    Coordinates Should Be    ${TEST_FOLDER}/rectangle.fits    2    DEC--SIN    ${{40 - 45 * 0.000138888888889}}
    Open File Browser    Save Image
    Select From List By Label    ${SAVE_REGION}    ${options}[2]
    Save Image    ellipse.fits
    Saved Image Should Be    ${TEST_FOLDER}/ellipse.fits    ${TEST_FOLDER}/image.fits
    ...    np.where(((np.arange(30) - 15) / 5) ** 2 + ((np.arange(20)[:, None] - 10) / 3) ** 2 <= 1, image, np.nan)[:, :, 7:14, 10:21]
    # the region is not remembered
    Open File Browser    Save Image
    Save Image    whole.fits
    Saved Image Should Be    ${TEST_FOLDER}/whole.fits    ${TEST_FOLDER}/image.fits    image
    [Teardown]    Teardown Load Image Test


Save Channel Range
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    ${CUBE}    30    20    6    4    &{CUBE_HEADER}
    Load Generated Image    cube.fits
    Open File Browser    Save Image
    Channel Range Should Be    100    100.005
    Fill Channel Range    100.001    100.003
    Save Image    range.fits
    Saved Image Should Be    ${TEST_FOLDER}/range.fits    ${TEST_FOLDER}/cube.fits    image[:, 1:4]
    Coordinates Should Be    ${TEST_FOLDER}/range.fits    3    FREQ    1.00001e11    1.00002e11    1.00003e11
    # the image cannot be saved with a wrong range
    Open File Browser    Save Image
    Channel Range Should Be    100    100.005
    FOR    ${start}    ${end}    ${state}    IN
    ...    100.003    100.001    ${SPACE}(off)
    ...    99    100.001    ${SPACE}(off)
    ...    100.001    101    ${SPACE}(off)
    ...    100.004    100.004    ${EMPTY}
        Fill Channel Range    ${start}    ${end}
        File Browser Buttons Should Be    Save${state}
    END
    Save Image    channel.fits
    Saved Image Should Be    ${TEST_FOLDER}/channel.fits    ${TEST_FOLDER}/cube.fits    image[:, 4:5]
    # another unit
    Open File Browser    Save Image
    Select From List By Label    ${SAVE_UNIT}    Channel
    Channel Range Should Be    0    5
    Fill Channel Range    2    3
    Save Image    channels.fits
    Saved Image Should Be    ${TEST_FOLDER}/channels.fits    ${TEST_FOLDER}/cube.fits    image[:, 2:4]
    [Teardown]    Teardown Load Image Test


Save Channel Range From Or To Zero
    [Documentation]    The channels have the velocities -2, -1, 0, 1, 2 and 3 km/s.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    ${CUBE}    30    20    6    4    &{HEADER}    CTYPE3='VRAD'    CRVAL3=-2000.0    CRPIX3=1.0
    ...    CDELT3=1000.0    CUNIT3='m/s'    RESTFRQ=1.42E9    CTYPE4='STOKES'    CRVAL4=1.0    CRPIX4=1.0    CDELT4=1.0
    Load Generated Image    cube.fits
    FOR    ${unit}    ${start}    ${end}    ${channels}    IN
    ...    Radio velocity (km/s)    0    2    2:5
    ...    Radio velocity (km/s)    -2    0    0:3
    ...    Channel    0    0    0:1
        Open File Browser    Save Image
        Select From List By Label    ${SAVE_UNIT}    ${unit}
        Fill Channel Range    ${start}    ${end}
        ${name}=    Set Variable    ${unit}[0]_${start}_${end}.fits
        Save Image    ${name}
        Run Keyword And Continue On Failure    Saved Image Should Be    ${TEST_FOLDER}/${name}    ${TEST_FOLDER}/cube.fits    image[:, ${channels}]
    END
    [Teardown]    Teardown Load Image Test


Save Polarizations And Header Settings
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    ${CUBE}    30    20    6    4    &{CUBE_HEADER}
    Load Generated Image    cube.fits
    # the numbers of the polarizations are 1 to 4
    FOR    ${label}    ${polarizations}    ${numbers}    IN
    ...    Stokes Q    1:2    ${{[2]}}
    ...    Stokes Q, U, V    1:4    ${{[2, 3, 4]}}
    ...    Stokes I, V    0:4:3    ${{[1, 4]}}
    ...    Stokes Q, V    1:4:2    ${{[2, 4]}}
        Open File Browser    Save Image
        Select Polarizations    ${label}
        Save Image    ${label}.fits
        Saved Image Should Be    ${TEST_FOLDER}/${label}.fits    ${TEST_FOLDER}/cube.fits    image[${polarizations}]
        Coordinates Should Be    ${TEST_FOLDER}/${label}.fits    4    STOKES    @{numbers}
    END
    # the axes with one pixel are removed
    Open File Browser    Save Image
    Select Polarizations    Stokes U
    Click Element    css:.file-save .drop-degenerate
    Save Image    dropped.fits
    Saved Image Should Be    ${TEST_FOLDER}/dropped.fits    ${TEST_FOLDER}/cube.fits    image[2]
    Coordinates Should Be    ${TEST_FOLDER}/dropped.fits    1    RA---SIN    ${{150 + 60 * 0.000138888888889}}
    Coordinates Should Be    ${TEST_FOLDER}/dropped.fits    3    FREQ    1e11    1.00001e11
    # the setting is not remembered
    Open File Browser    Save Image
    Select Polarizations    Stokes U
    Fill Save Setting    ${REST_FREQUENCY}    101
    Save Image    frequency.fits
    Saved Image Should Be    ${TEST_FOLDER}/frequency.fits    ${TEST_FOLDER}/cube.fits    image[2:3]
    Header Value Should Be    ${TEST_FOLDER}/frequency.fits    RESTFRQ    1.01e11
    Coordinates Should Be    ${TEST_FOLDER}/frequency.fits    3    FREQ    1e11    1.00001e11
    [Teardown]    Teardown Load Image Test


Save Polarizations Of Another Image
    [Documentation]    The image that is saved has to agree with the polarizations that the file browser shows.
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/four.fits    -32    ${CUBE}    30    20    6    4    &{CUBE_HEADER}
    Create FITS File    ${TEST_FOLDER}/two.fits    -32    ${CUBE}    30    20    6    2    &{CUBE_HEADER}
    Load Generated Image    four.fits
    Open File Browser    Save Image
    Select Polarizations    Stokes Q, U, V
    Save Image    first.fits
    Load Generated Image    two.fits
    Open File Browser    Save Image
    ${label}=    Get Selected List Label    ${SAVE_POLARIZATION}
    Should Be Equal    ${{' '.join($label.split())}}    Stokes I, Q
    Save Image    second.fits
    Saved Image Should Be    ${TEST_FOLDER}/second.fits    ${TEST_FOLDER}/two.fits    image
    [Teardown]    Teardown Load Image Test


Names Of Saved Images
    [Setup]    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/source.fits    -32    x    30    20    &{HEADER}
    Create FITS File    ${TEST_FOLDER}/other.fits    -32    y    10    10
    Create Directory    ${TEST_FOLDER}/folder
    Create Directory    ${TEST_FOLDER}/locked
    Evaluate    os.chmod($TEST_FOLDER + '/locked', 0o500)
    Load Generated Image    source.fits
    Open File Browser    Save Image
    Clear Input Field    ${NAME_OF_FILE}
    File Browser Buttons Should Be    Save (off)
    # the file browser stays open with the message
    ${folder}=    Set Variable    ${TEST_FOLDER}[1:]
    FOR    ${name}    ${message}    IN
    ...    source.fits    Cannot overwrite the source image.
    ...    folder    Cannot overwrite existing directory.
    ...    missing/a.fits    Directory ${folder}/missing does not exist or is not writable
    ...    locked/a.fits    Directory ${folder}/locked does not exist or is not writable
        Fill Name Of File    ${name}
        Click Element    ${SAVE_BUTTON}
        Dismiss Toast    ${message}
        Page Should Contain Element    ${NAME_OF_FILE}
    END
    Directory Should Be Empty    ${TEST_FOLDER}/locked
    # a click on a file uses its name
    Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', 'other.fits')}}
    Wait Until Element Contains    data:testid:file-info    Source
    ${name}=    Get Value    ${NAME_OF_FILE}
    Should Be Equal    ${name}    other.fits
    Click Element    ${SAVE_BUTTON}
    Answer Overwrite Question    Cancel
    ${size}=    Get File Size    ${TEST_FOLDER}/other.fits
    Should Be Equal    ${size}    ${5760}
    Click Element    ${SAVE_BUTTON}
    Answer Overwrite Question    Yes
    Dismiss Toast    other.fits saved.
    Wait Until File Browser Is Closed
    Saved Image Should Be    ${TEST_FOLDER}/other.fits    ${TEST_FOLDER}/source.fits    image
    # spaces around the name are removed
    Open File Browser    Save Image
    Fill Name Of File    ${SPACE}two words.fits${SPACE}
    Click Element    ${SAVE_BUTTON}
    Dismiss Toast    two words.fits saved.
    Saved Image Should Be    ${TEST_FOLDER}/two words.fits    ${TEST_FOLDER}/source.fits    image
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Open Preferences
    Click Element    data:testid:preference-dialog-button
    Click Element    //*[@data-testid="preference-dialog"]//*[@role="tab" and normalize-space()="Global"]
    Wait Until Page Contains Element    ${{$PREFERENCE.replace('LABEL', 'File list')}}

Close Preferences
    Click Element    data:testid:preference-dialog-header-close-button

Select File List Mode
    [Documentation]    Select the mode in the preferences, and open the file browser again.
    [Arguments]    ${label}
    Close File Browser
    Open Preferences
    Select From List By Label    ${{$PREFERENCE.replace('LABEL', 'File list')}}//select    ${label}
    Close Preferences
    Open File Browser    Open Image
    Go To Folder In File Browser    ${TEST_FOLDER}

Close File Browser
    Click Element    data:testid:file-browser-dialog-header-close-button
    Wait Until File Browser Is Closed

Set Date Of File
    [Arguments]    ${name}    ${date}
    Evaluate    os.utime($TEST_FOLDER + '/' + $name, (time.mktime(time.strptime($date + ' 12', '%Y-%m-%d %H')),) * 2)    modules=os,time

Click Column Header
    [Documentation]    Sort the file list. Another click reverses the order.
    [Arguments]    ${name}
    Click Element    xpath:(//*[@data-testid="file-list"]//*[contains(@class, "sort-label") and normalize-space()="${name}"])[last()]

Get File List
    [Documentation]    Return the rows of the file list with the name, type, size and date.
    ${rows}=    Execute Javascript
    ...    const rows = {}, find = (cell, name) => +[...cell.classList].find(x => x.startsWith(name)).split('-').pop();
    ...    document.querySelectorAll('[data-testid="file-list"] .bp6-table-quadrant-main .bp6-table-body-cells .bp6-table-cell').forEach(cell => {
    ...    const row = rows[find(cell, 'bp6-table-cell-row-')] ??= []; row[find(cell, 'bp6-table-cell-col-')] = cell.innerText.trim(); });
    ...    return Object.values(rows);
    RETURN    ${rows}

File List Should Be
    [Arguments]    ${expected}
    Wait Until Keyword Succeeds    5s    0.2s    File List Should Be Now    ${expected}

File List Should Be Now
    [Arguments]    ${expected}
    ${rows}=    Get File List
    Should Be Equal    ${rows}    ${expected}

Names In File List Should Be
    [Arguments]    @{names}    ${sort}=${False}
    Wait Until Keyword Succeeds    5s    0.2s    Names In File List Should Be Now    ${names}    ${sort}

Names In File List Should Be Now
    [Arguments]    ${names}    ${sort}
    ${rows}=    Get File List
    ${actual}=    Evaluate    [row[0] for row in $rows]
    Should Be Equal    ${{sorted($actual) if $sort else $actual}}    ${names}

File In List Should Be
    [Arguments]    ${index}    ${name}
    ${rows}=    Get File List
    Should Be Equal    ${rows}[${index}][0]    ${name}

Set Filter Type
    [Arguments]    ${type}
    Click Element    //*[contains(@class, "file-browser-dialog")]//button[.//*[@data-icon="filter"]]
    Click Element    //*[contains(@class, "bp6-menu-item") and normalize-space()="${type}"]
    Wait Until Element Contains    //*[contains(@class, "file-browser-dialog")]//button[.//*[@data-icon="filter"]]    ${type}

Filtered Files Should Be
    [Arguments]    ${input}    ${filter}    @{names}
    Filter Files    ${filter}    ${input}
    # the filter is applied after 0.5 seconds
    Sleep    0.8
    Names In File List Should Be    @{names}
    IF    not $names    Element Should Contain    ${FILE_LIST}    There are no files or subdirectories matching the filter expression

Open Header Search
    Mouse Over    data:testid:file-info
    Click Element    css:.header-search-button button:has([data-icon="search-text"])
    Wait Until Page Contains Element    ${HEADER_SEARCH}

Fill Header Search
    [Arguments]    ${text}
    Clear Input Field    ${HEADER_SEARCH}
    Press Keys    None    ${text}

Header Match Should Be
    [Documentation]    Check the numbers in the search field, and the line of the selected match.
    [Arguments]    ${number}    ${count}    ${line}=${None}
    Wait Until Keyword Succeeds    3s    0.1s    Header Match Should Be Now    ${number}    ${count}    ${line}

Header Match Should Be Now
    [Arguments]    ${number}    ${count}    ${line}
    ${text}=    Get Text    css:.header-search-iter
    Should Be Equal    ${{$text.replace('\\xa0', ' ').strip()}}    ${number} of ${count}
    IF    $line
        ${selected}=    Execute Javascript    return document.querySelector('.header-list .info-highlight-selected').parentElement.innerText
        Should Be Equal    ${selected}    ${line}
    END

Load Image With Regions
    [Documentation]    Load two regions and two annotations. Their names have the numbers 1 to 4.
    Create FITS File    ${TEST_FOLDER}/image.fits    -32    x + y    60    50    &{HEADER}
    Create File    ${TEST_FOLDER}/regions.crtf    ${REGIONS}
    Load Generated Image    image.fits
    Open File Browser    Import Regions
    Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', 'regions.crtf')}}
    Click File Browser Button    Load region

Click Region Checkbox
    [Arguments]    ${label}
    # there is a wide space after the icon
    Click Element    //*[contains(@class, "select-region")]//label[normalize-space(translate(., "\u2002", " "))="${label}" or normalize-space(translate(., "\u2002", " "))="${label} (Active)"]

Selected Regions Should Be
    [Arguments]    @{names}
    Wait Until Keyword Succeeds    3s    0.2s    Selected Regions Should Be Now    ${names}

Selected Regions Should Be Now
    [Arguments]    ${names}
    ${selected}=    Execute Javascript
    ...    return [...document.querySelectorAll('.select-region .region-list label')].filter(x => x.querySelector('input').checked).map(x => x.innerText.replace('(Active)', '').trim())
    Should Be Equal    ${selected}    ${names}
    ${count}=    Get Length    ${names}
    IF    ${count}    Element Should Contain    css:.select-region .select-status    Selected ${count} / 4 element

Export Regions To
    [Arguments]    ${name}
    Fill Name Of File    ${name}
    Click Element    //*[contains(@class, "file-browser-dialog")]//a[normalize-space()="Export regions"]

Fill Name Of File
    [Arguments]    ${name}
    Clear Input Field    ${NAME_OF_FILE}
    Input Text    ${NAME_OF_FILE}    ${name}

Answer Overwrite Question
    [Arguments]    ${answer}
    Wait Until Element Contains    css:.bp6-alert .bp6-alert-contents    This file exists. Are you sure to overwrite it?
    Click Element    //*[contains(@class, "bp6-alert-footer")]//button[normalize-space()="${answer}"]
    Wait Until Page Does Not Contain Element    css:.bp6-alert

Select File Type
    [Arguments]    ${type}
    Click Element    ${FILE_TYPE_BUTTON}
    Click Element    //*[contains(@class, "bp6-menu-item") and normalize-space()="${type}"]
    Wait Until Element Contains    ${FILE_TYPE_BUTTON}    ${type}

Save Image
    [Documentation]    Save the image with the settings in the open file browser.
    [Arguments]    ${name}
    Fill Name Of File    ${name}
    Click Element    ${SAVE_BUTTON}
    Dismiss Toast    ${name} saved.
    Wait Until File Browser Is Closed

Fill Save Setting
    [Documentation]    Replace the value. If it was deleted first, CARTA would use an empty value for a moment.
    [Arguments]    ${input}    ${value}
    ${input}=    Get WebElement    ${input}
    Execute Javascript    arguments[0].scrollIntoView(); arguments[0].focus(); arguments[0].select();    ARGUMENTS    ${input}
    Press Keys    None    ${value}    TAB

Fill Channel Range
    [Arguments]    ${start}    ${end}
    Fill Save Setting    ${{$RANGE.replace('LABEL', 'Range from')}}    ${start}
    Fill Save Setting    ${{$RANGE.replace('LABEL', 'Range to')}}    ${end}

Channel Range Should Be
    [Arguments]    ${start}    ${end}
    Sleep    0.3
    ${actual_start}=    Get Value    ${{$RANGE.replace('LABEL', 'Range from')}}
    ${actual_end}=    Get Value    ${{$RANGE.replace('LABEL', 'Range to')}}
    Numbers Should Be Close    ${{[$actual_start, $actual_end]}}    ${{[$start, $end]}}    1e-9

Select Polarizations
    [Documentation]    The labels in the list have more spaces.
    [Arguments]    ${label}
    ${labels}=    Get List Items    ${SAVE_POLARIZATION}
    ${index}=    Evaluate    [' '.join(text.split()) for text in $labels].index($label)
    Select From List By Index    ${SAVE_POLARIZATION}    ${index}
