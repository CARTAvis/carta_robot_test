*** Settings ***
Documentation     Test the functionalities of the spectral line query widget
Resource          ../resource.robot
Library           ../utilities/FitsLibrary.py
Library           ../utilities/PixelLibrary.py


*** Variables ***
# the simulated answer: the species, the quantum numbers, the rest frequency in MHz, and other fields. The frequencies are not sorted, and the
# last line has no intensity
@{LINES}
...    ${{('CS v = 0', '2-1', 100300, {'chemical_name': 'Carbon Monosulfide', 'intintensity': '-3.1'})}}
...    ${{('CH<sub>3</sub>CN v = 0', '5(2)-4(2)', 100100, {'chemical_name': 'Methyl Cyanide', 'intintensity': '-2.5'})}}
...    ${{('CH<sub>3</sub>CN v = 0', '5(1)-4(1)', 100400, {'chemical_name': 'Methyl Cyanide', 'intintensity': '-2.4'})}}
...    ${{('SiO v = 1', '2-1', 100200, {'chemical_name': 'Silicon Monoxide', 'intintensity': '-4.7'})}}
...    ${{('H&alpha;', 'H(40)', 100250, {'chemical_name': 'Hydrogen Recombination Line'})}}
@{SPECIES}    CS v = 0    CH3CN v = 0    CH3CN v = 0    SiO v = 1    Hα
@{FREQUENCIES}    ${100300}    ${100100}    ${100400}    ${100200}    ${100250}
@{INTENSITIES}    -3.1    -2.5    -2.4    -4.7    ${EMPTY}
# replace ROW with the number of the row from the top
${LINE_CHECKBOX}    (//*[contains(@class, "result-table")]//*[contains(@class, "bp6-table-cell-row-ROW")]//label)[last()]
# there are two tables, and only the second one can be used
${ALL_LINES_CHECKBOX}    (//input[@data-testid="filterable-table-header-checkbox"]/parent::label//span)[2]
${DISABLED_PLOT_BUTTON}    //a[contains(@class, "bp6-disabled") and normalize-space()="Plot"]
${LINE_COLOR}    28,110,66
${PROFILE_COLOR}    33,93,176
${CHANNEL_COLOR}    172,47,51
${INTENSITY_SWITCH}    css:.spectral-line-query-widget .intensity-limit .bp6-switch
${INTENSITY_INPUT}    css:.spectral-line-query-widget .intensity-limit input[type="text"]


*** Test Cases ***
Query Splatalogue
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    Click Element    id:SpectralLineQueryWidgetButton
    Wait Until Page Contains    Intensity limit    timeout=10
    Input Text    ${SPECTRAL_LINE_QUERY_FROM_INPUT}    349370    True
    Input Text    ${SPECTRAL_LINE_QUERY_TO_INPUT}    349500    True
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Wait Until Page Does Not Contain Element    ${SPECTRAL_LINE_QUERY_LOADING_ICON}    10
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 436 line(s).
    Click Element    ${SPECTRAL_LINE_QUERY_UNIT_DROPDOWN}
    # set unit to GHz
    Click Element    //*[@data-testid="spectral-line-query-unit-dropdown"]/option[contains(text(), "GHz")]
    Input Text    ${SPECTRAL_LINE_QUERY_FROM_INPUT}    349.370    True
    Input Text    ${SPECTRAL_LINE_QUERY_TO_INPUT}    349.500    True
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Wait Until Page Does Not Contain Element    ${SPECTRAL_LINE_QUERY_LOADING_ICON}    10
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 436 line(s).
    Click Element    ${SPECTRAL_LINE_QUERY_UNIT_DROPDOWN}
    # set unit to cm
    Click Element    //*[@data-testid="spectral-line-query-unit-dropdown"]/option[contains(text(), "cm")]
    Input Text    ${SPECTRAL_LINE_QUERY_FROM_INPUT}    0.08580944500100181    True
    Input Text    ${SPECTRAL_LINE_QUERY_TO_INPUT}    0.08577752732474964    True
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Wait Until Page Does Not Contain Element    ${SPECTRAL_LINE_QUERY_LOADING_ICON}    10
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 436 line(s).
    Click Element    ${SPECTRAL_LINE_QUERY_UNIT_DROPDOWN}
    # set unit to mm
    Click Element    //*[@data-testid="spectral-line-query-unit-dropdown"]/option[contains(text(), "mm")]
    Input Text    ${SPECTRAL_LINE_QUERY_FROM_INPUT}    0.8580944500100181    True
    Input Text    ${SPECTRAL_LINE_QUERY_TO_INPUT}    0.8577752732474964    True
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Wait Until Page Does Not Contain Element    ${SPECTRAL_LINE_QUERY_LOADING_ICON}    10
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 436 line(s).
    Click Element    ${SPECTRAL_LINE_QUERY_MODE_DROPDOWN}
    # set query mode from FROM-TO to CENTER-WIDTH
    Click Element    //*[@data-testid="spectral-line-query-mode-dropdown"]/option[contains(text(), "Center")]
    Input Text    ${SPECTRAL_LINE_QUERY_CENTER_INPUT}    0.8579348616287572    True
    Input Text    ${SPECTRAL_LINE_QUERY_WIDTH_INPUT}    0.00015958838126084451    True
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Wait Until Page Does Not Contain Element    ${SPECTRAL_LINE_QUERY_LOADING_ICON}    10
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 436 line(s).
    Click Element    ${SPECTRAL_LINE_QUERY_UNIT_DROPDOWN}
    Click Element    //*[@data-testid="spectral-line-query-unit-dropdown"]/option[contains(text(), "cm")]
    Input Text    ${SPECTRAL_LINE_QUERY_CENTER_INPUT}    0.08579348616287572    True
    Input Text    ${SPECTRAL_LINE_QUERY_WIDTH_INPUT}    0.000015958838126084451    True
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Wait Until Page Does Not Contain Element    ${SPECTRAL_LINE_QUERY_LOADING_ICON}    10
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 436 line(s).
    Click Element    ${SPECTRAL_LINE_QUERY_UNIT_DROPDOWN}
    Click Element    //*[@data-testid="spectral-line-query-unit-dropdown"]/option[contains(text(), "MHz")]
    Input Text    ${SPECTRAL_LINE_QUERY_CENTER_INPUT}    349435    True
    Input Text    ${SPECTRAL_LINE_QUERY_WIDTH_INPUT}    65    True
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Wait Until Page Does Not Contain Element    ${SPECTRAL_LINE_QUERY_LOADING_ICON}    10
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 436 line(s).        
    Click Element    ${SPECTRAL_LINE_QUERY_UNIT_DROPDOWN}
    Click Element    //*[@data-testid="spectral-line-query-unit-dropdown"]/option[contains(text(), "GHz")]
    Input Text    ${SPECTRAL_LINE_QUERY_CENTER_INPUT}    349.435    True
    Input Text    ${SPECTRAL_LINE_QUERY_WIDTH_INPUT}    0.065    True
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Wait Until Page Does Not Contain Element    ${SPECTRAL_LINE_QUERY_LOADING_ICON}    10
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 436 line(s).       
    [Teardown]    Kill carta_backend And Close Browser


Line Table Filtering And Shifting
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    id:SpectralLineQueryWidgetButton
    Wait Until Page Contains    Intensity limit    timeout=10
    Input Text    ${SPECTRAL_LINE_QUERY_FROM_INPUT}    349370    True
    Input Text    ${SPECTRAL_LINE_QUERY_TO_INPUT}    349500    True
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Wait Until Page Does Not Contain Element    ${SPECTRAL_LINE_QUERY_LOADING_ICON}    10
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 436 line(s).
    # apply a filter to the Species field
    Input Text    data:testid:filterable-table-filter-input-1    CH3CN v \= 0
    Click Element    ${SPECTRAL_LINE_QUERY_FILTER_BUTTON}
    #Sleep    0.5
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 9 filtered line(s) of total 436 line(s). Applied 1 filter(s).
    # set a velocity to compute shifted frequencies
    Input Text    ${SPECTRAL_LINE_QUERY_FREQUENCY_SHIFT_INPUT}    4    True
    Click Element    ${SPECTRAL_LINE_QUERY_FILTER_BUTTON}
    # verify shifted frequency
    Element Text Should Be    data:testid:filterable-table-0-3    349388.6352976394
    # switch from velocity to redshift
    Click Element    ${SPECTRAL_LINE_QUERY_FREQUENCY_SHIFT_REFERENCE}
    Click Element    //*[@data-testid="spectral-line-query-frequency-shift-reference"]/option[contains(text(), "Redshift")]
    # enter an equivalent redshift
    Press Keys    ${SPECTRAL_LINE_QUERY_FREQUENCY_SHIFT_INPUT}    BACKSPACE
    Input Text    ${SPECTRAL_LINE_QUERY_FREQUENCY_SHIFT_INPUT}    0.000013342652821046741    True
    Click Element    ${SPECTRAL_LINE_QUERY_FILTER_BUTTON}
    # verify shifted frequency
    Element Text Should Be    data:testid:filterable-table-0-3    349388.63532873924
    # add another filter to "shifted frequency"
    Input Text    data:testid:filterable-table-filter-input-3    349420..349423
    Click Element    ${SPECTRAL_LINE_QUERY_FILTER_BUTTON}
    #Sleep    0.5
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 2 filtered line(s) of total 436 line(s). Applied 2 filter(s).

    # test workspace snapshot
    Test Workspace Snapshot

    #Sleep    0.5
    Click Element    ${SPECTRAL_LINE_QUERY_RESET_BUTTON}
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 436 line(s).
    [Teardown]    Kill carta_backend And Close Browser


Line Table Column Configuration
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    id:SpectralLineQueryWidgetButton
    Wait Until Page Contains    Intensity limit    timeout=10
    Input Text    ${SPECTRAL_LINE_QUERY_FROM_INPUT}    349370    True
    Input Text    ${SPECTRAL_LINE_QUERY_TO_INPUT}    349500    True
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Wait Until Page Does Not Contain Element    ${SPECTRAL_LINE_QUERY_LOADING_ICON}    10
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 436 line(s).
    # hide Chemical Name column
    Click Element    css:[data-testid="catalog-header-table-switch-2"] + span
    # verify Chemical Name column is hidden so the column becomes Shifted Frequency
    Element Should Contain    data:testid:filterable-table-header-2    Shifted Frequency

    # test workspace snapshot
    Test Workspace Snapshot

    # show Chemical Name column
    Click Element    css:[data-testid="catalog-header-table-switch-2"] + span
    # verify Chemical Name column is displayed again
    Element Should Contain    data:testid:filterable-table-header-2    Chemical Name
    [Teardown]    Kill carta_backend And Close Browser



Line ID Overlay On Spectral Profiler
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    S255_CH3CN_subcube.fits
    # create a point region at the view center
    Create Point Region At Coordinates    ${VIEWER_DIV}    0    0
    # enable region config dialog
    Double Click Element    ${VIEWER_DIV}
    # switch to image coordinate and set a new position for the point region
    Click Element    //*[contains(text(), "Image")]
    Press Keys    //input[@placeholder="X Coordinate"]    DELETE
    Input Text    //input[@placeholder="X Coordinate"]    63
    Press Keys    //input[@placeholder="Y Coordinate"]    DELETE
    Input Text    //input[@placeholder="Y Coordinate"]    43
    Click Element    //*[contains(text(), "Image")]
    # close the region config dialog
    Click Element    data:testid:region-dialog-header-close-button
    Click Element    id:SpectralLineQueryWidgetButton
    Wait Until Page Contains    Intensity limit    timeout=10
    Input Text    ${SPECTRAL_LINE_QUERY_FROM_INPUT}    349370    True
    Input Text    ${SPECTRAL_LINE_QUERY_TO_INPUT}    349500    True
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Wait Until Page Does Not Contain Element    ${SPECTRAL_LINE_QUERY_LOADING_ICON}    10
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 436 line(s).
    # apply a filter to the Species field
    Input Text    data:testid:filterable-table-filter-input-1    CH3CN v \= 0
    Click Element    ${SPECTRAL_LINE_QUERY_FILTER_BUTTON}
    #Sleep    0.5
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 9 filtered line(s) of total 436 line(s). Applied 1 filter(s).
    Input Text    ${SPECTRAL_LINE_QUERY_FREQUENCY_SHIFT_INPUT}    4.5    True
    Click Element    ${SPECTRAL_LINE_QUERY_FILTER_BUTTON}
    # select all filtered lines in the table
    # workaround for Blueprint Table: two duplicated tables are created, and only the second one is interactable
    Click Element    (//input[@data-testid="filterable-table-header-checkbox"]/parent::label//span)[2]
    Click Element    id:SpectralProfilerButton
    Click Element    ${SPECTRAL_LINE_QUERY_PLOT_BUTTON}
    # capture a screenshot of the spectral profile plot
    ${key}=    Generate Random String    8
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check_${key}.png
    Click Element    ${SPECTRAL_LINE_QUERY_CLEAR_BUTTON}
    # bring spectral profile plot to frontend
    Click Element    data:testid:spectral-profiler-0-header-dock-button
    # capture a screenshot of the spectral profile plot
    Capture Element Screenshot    ${SPECTRAL_PROFILER_PLOT}    check2_${key}.png
    Set Selenium Speed    0
    PNG Images Should Be Different    check_${key}.png    check2_${key}.png
    
    # NEED A MORE ROBUST TEST HERE
    
    # with line ID label (note the rgba inconsistency due to anti-aliasing)
    #IF    '${BROWSER}' == 'headlesschrome'
    #PNG Pixel XY Should Match RGBA    check_${key}.png    199,15,129,188,165,255
    #PNG Pixel XY Should Match RGBA    check_${key}.png    415,15,129,188,165,255
    #PNG Pixel XY Should Match RGBA    check_${key}.png    544,15,129,188,165,255
    #PNG Pixel XY Should Match RGBA    check_${key}.png    588,15,129,188,165,255
    #END
    #IF    '${BROWSER}' == 'chrome'
    #PNG Pixel XY Should Match RGBA    check_${key}.png    199,15,13,128,80,255
    #PNG Pixel XY Should Match RGBA    check_${key}.png    415,15,14,129,81,255
    #PNG Pixel XY Should Match RGBA    check_${key}.png    544,15,15,129,82,255
    #PNG Pixel XY Should Match RGBA    check_${key}.png    588,15,14,128,81,255
    #END
    # without line ID label
    #PNG Pixel XY Should Match RGBA    check2_${key}.png    199,15,245,248,250,255
    #PNG Pixel XY Should Match RGBA    check2_${key}.png    415,15,245,248,250,255
    #PNG Pixel XY Should Match RGBA    check2_${key}.png    544,15,245,248,250,255
    #PNG Pixel XY Should Match RGBA    check2_${key}.png    588,15,245,248,250,255    
    
    Remove Files    check_${key}.png    check2_${key}.png
    [Teardown]    Kill carta_backend And Close Browser



Line ID Overlay On Spectral Profiler with Rest Frame Conversion
    [Setup]    Setup carta_backend And Open Browser To CARTA
    Load Initial Image    CO_6_5_z20_cube.fits
    Mouse Over    ${VIEWER_DIV}
    # enable the spectral profiler widget
    Click Element    id:SpectralProfilerButton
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
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-close-button
    # search for CO 6-5 from Splatalogue
    Click Element    id:SpectralLineQueryWidgetButton
    Wait Until Page Contains    Intensity limit    timeout=10
    Input Text    ${SPECTRAL_LINE_QUERY_FROM_INPUT}    691473.07    True
    Input Text    ${SPECTRAL_LINE_QUERY_TO_INPUT}    691473.08    True
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Wait Until Page Does Not Contain Element    ${SPECTRAL_LINE_QUERY_LOADING_ICON}    10
    Element Should Contain    ${SPECTRAL_LINE_QUERY_INFO}    Showing 2 line(s).    
    Element Should Be Disabled    data:testid:spectral-line-query-frequency-shift-input
    # select the two entries
    Click Element    //*[@id="root"]/div/div[17]/div[2]/div/div[2]/div/div[1]/div[2]/div[3]/div[2]/div/div[1]/div[6]/div/div[1]/div[2]/div/div/div[1]/div[2]/div[1]/div[2]/label/span
    # enable line labelling
    Click Element    //*[@id="root"]/div/div[17]/div[2]/div/div[2]/div/div[2]/div[2]/span/a
    # close the spectral line query widget
    Click Element    data:testid:spectral-line-query-0-header-close-button
    # take another screenshot of the spectral plot
    ${key}=    Generate Random String    8
    Capture Element Screenshot    data:testid:spectral-profiler-0-plot    with_label_${key}.png
    PNG Pixel XY Should Match RGBA    with_label_${key}.png    463,167,28,110,66,255
    Remove Files    with_label_${key}.png

    # test workspace snapshot
    Test Workspace Snapshot

    [Teardown]    Kill carta_backend And Close Browser


Values Of Spectral Lines
    [Documentation]    The table shows all fields of the answer without the HTML tags. The frequencies are shifted by a velocity (radio convention) or
    ...                a redshift. The browser gets the lines from the test instead of Splatalogue.
    [Setup]    Setup Line Query Test
    ${lines}=    Evaluate
    ...    [(f'C<sub>{i}</sub>H v = {i}', f'{i}(1)-{i - 1}(1)', f'{100000 + 123.456 * i:.3f}', {'orderedFreq': f'{100000 + 123.456 * i:.3f} (0.0{i}), <span>-</span>', 'measFreq': f'{100000 + 123.5 * i:.1f} (0.{i})', 'chemical_name': f'<i>l</i>-Molecule {i}', 'unres_quantum_numbers': f'{i} 1 {i - 1} 1', 'intintensity': f'-{i}.25', 'sijmu2': f'{i}.5', 'sij': f'{i}.75', 'aij': f'-4.{i}', 'LovasASTIntensity': f'{i}.125', 'lower_state_energy': f'{10 * i}.1', 'lower_state_energy_K': f'{14 * i}.2', 'upper_state_energy': f'{20 * i}.3', 'upper_state_energy_K': f'{28 * i}.4', 'linelist': f'LIST{i}'}) for i in range(1, 5)]
    Query Lines    ${lines}
    ${rest}=    Evaluate    [float(line[2]) for line in $lines]
    Line Column Should Be    Species    ${{[f'C{i}H v = {i}' for i in range(1, 5)]}}
    Line Column Should Be    Chemical Name    ${{[f'l-Molecule {i}' for i in range(1, 5)]}}
    Line Column Should Be    Shifted Frequency    ${rest}
    Line Column Should Be    Rest Frequency    ${rest}
    Line Column Should Be    Rest Frequency Error    ${{[i / 100 for i in range(1, 5)]}}
    Line Column Should Be    Measured Frequency    ${{[100000 + 123.5 * i for i in range(1, 5)]}}
    Line Column Should Be    Measured Frequency Error    ${{[i / 10 for i in range(1, 5)]}}
    Line Column Should Be    Resolved QNs    ${{[line[1] for line in $lines]}}
    FOR    ${column}    ${field}    IN    Unresolved QNs    unres_quantum_numbers    CDMS/JPL Intensity    intintensity    Sij μ^2    sijmu2    Sij    sij
    ...    Log10(Aij)    aij    Lovas/AST Intensity    LovasASTIntensity    E_L (cm^-1)    lower_state_energy    E_L (K)    lower_state_energy_K
    ...    E_U (cm^-1)    upper_state_energy    E_U (K)    upper_state_energy_K    Linelist    linelist
        ${values}=    Evaluate    [line[3][$field] for line in $lines]
        Line Column Should Be    ${column}    ${values}
    END
    FOR    ${velocity}    IN    1500    -250.5
        Set Frequency Shift    ${velocity}
        Line Column Should Be    Shifted Frequency    ${{[value * (1 - ${velocity} / 299792.458) for value in $rest]}}
    END
    # the radio velocity is less than the speed of light, so the old value stays
    Fill Input Field    ${SPECTRAL_LINE_QUERY_FREQUENCY_SHIFT_INPUT}    300000
    Textfield Value Should Be    ${SPECTRAL_LINE_QUERY_FREQUENCY_SHIFT_INPUT}    -250.5
    # this is no valid redshift
    Select From List By Label    ${SPECTRAL_LINE_QUERY_FREQUENCY_SHIFT_REFERENCE}    Redshift
    Textfield Value Should Be    ${SPECTRAL_LINE_QUERY_FREQUENCY_SHIFT_INPUT}    0
    Line Column Should Be    Shifted Frequency    ${rest}
    FOR    ${redshift}    IN    1.5    -0.01
        Set Frequency Shift    ${redshift}
        Line Column Should Be    Shifted Frequency    ${{[value / (1 + ${redshift}) for value in $rest]}}
    END
    Line Column Should Be    Rest Frequency    ${rest}
    [Teardown]    Teardown Load Image Test

Filters And Sorting Of Spectral Lines
    [Documentation]    Try all operators, filters of two columns, and the order of the rows. A line without a value passes no filter of this column.
    [Setup]    Setup Line Query Test
    Query Lines    ${LINES}
    FOR    ${filter}    ${condition}    IN
    ...    > 100250    value > 100250    >\=100250    value >= 100250    < 100250    value < 100250    <\= 100250    value <= 100250
    ...    \=\= 100250    value == 100250    !\= 100250    value != 100250    100200..100300    100200 < value < 100300
    ...    100200...100300    100200 <= value <= 100300    100300 .. 100100    100100 < value < 100300
        Enter Line Filter    Rest Frequency    ${filter}
        Filtered Lines Should Be    ${{[index for index, value in enumerate($FREQUENCIES) if ${condition}]}}
    END
    Enter Line Filter    Rest Frequency    ${EMPTY}
    Enter Line Filter    CDMS/JPL Intensity    !\= 0
    Filtered Lines Should Be    ${{[0, 1, 2, 3]}}
    Enter Line Filter    CDMS/JPL Intensity    > -4
    Filtered Lines Should Be    ${{[0, 1, 2]}}
    # both filters are used. The text is a part of the name
    Enter Line Filter    Species    v \= 0
    Enter Line Filter    CDMS/JPL Intensity    <\= -2.5
    Filtered Lines Should Be    ${{[0, 1]}}    filters=2
    Click Element    ${SPECTRAL_LINE_QUERY_RESET_BUTTON}
    Element Text Should Be    ${SPECTRAL_LINE_QUERY_INFO}    Showing 5 line(s).
    Line Column Should Be    Rest Frequency    ${FREQUENCIES}
    # the filter uses the shifted frequency
    Set Frequency Shift    299.792458
    Enter Line Filter    Shifted Frequency    100199...100200
    Filtered Lines Should Be    ${{[0]}}
    Click Element    ${SPECTRAL_LINE_QUERY_RESET_BUTTON}
    # the rows of all columns are in the new order: ascending, descending, and the one of the answer
    Click Line Column    Rest Frequency
    Line Column Should Be    Rest Frequency    ${{sorted($FREQUENCIES)}}
    Line Column Should Be    Species    ${{[name for value, name in sorted(zip($FREQUENCIES, $SPECIES))]}}
    Click Line Column    Rest Frequency
    Line Column Should Be    Rest Frequency    ${{sorted($FREQUENCIES, reverse=True)}}
    # a filter keeps the order
    Enter Line Filter    Rest Frequency    < 100300
    Click Element    ${SPECTRAL_LINE_QUERY_FILTER_BUTTON}
    Line Column Should Be    Rest Frequency    ${{[100250, 100200, 100100]}}
    Click Element    ${SPECTRAL_LINE_QUERY_RESET_BUTTON}
    Click Line Column    Rest Frequency
    Line Column Should Be    Rest Frequency    ${FREQUENCIES}
    Click Line Column    Species
    Line Column Should Be    Species    ${{sorted($SPECIES, key=str.lower)}}
    [Teardown]    Teardown Load Image Test

Limits And Errors Of Line Queries
    [Documentation]    CARTA refuses a wrong range. The query has the range in MHz and the intensity limit, and an error of the server gives a message.
    [Setup]    Setup Line Query Test
    Answer Queries Of Spectral Lines    ${LINES}
    FOR    ${start}    ${end}    ${message}    IN    0    0    Please specify a frequency range.    -10    100    Invalid frequency range.
    ...    100000    120000.1    Frequency range 100000 MHz to 120000.1 MHz is too wide.    120000.1    100000    Please specify a frequency range within 20 GHz.
        Send Line Query    ${start}    ${end}
        Alert Should Be    ${message}
    END
    ${queries}=    Execute Javascript    return window.lineQueries.length
    Should Be Equal    ${queries}    ${0}    msg=There are queries for wrong ranges
    # the widest range, in the wrong order
    Send Line Query    120000    100000
    Element Text Should Be    ${SPECTRAL_LINE_QUERY_INFO}    Showing 5 line(s).
    Line Query Should Be    100000    120000    intensity=-5
    Select From List By Label    ${SPECTRAL_LINE_QUERY_UNIT_DROPDOWN}    GHz
    Fill Input Field    ${INTENSITY_INPUT}    -3.5
    Send Line Query    100    100.5
    Line Query Should Be    100000    100500    intensity=-3.5
    # without the limit, the lists without intensities are used as well
    Click Element    ${INTENSITY_SWITCH}
    Page Should Not Contain Element    ${INTENSITY_INPUT}
    Select From List By Label    ${SPECTRAL_LINE_QUERY_UNIT_DROPDOWN}    mm
    Send Line Query    3    2.9
    Line Query Should Be    ${{299792.458 / 3}}    ${{299792.458 / 2.9}}    intensity=${None}
    Select From List By Label    ${SPECTRAL_LINE_QUERY_UNIT_DROPDOWN}    MHz
    Select From List By Label    ${SPECTRAL_LINE_QUERY_MODE_DROPDOWN}    Center
    Fill Input Field    ${SPECTRAL_LINE_QUERY_CENTER_INPUT}    100200
    Fill Input Field    ${SPECTRAL_LINE_QUERY_WIDTH_INPUT}    50
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Line Query Should Be    100150    100250    intensity=${None}
    # the server finds no page, or sends no lines
    Set Answer To Line Queries    ${LOGIN URL}/unknown/page
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Alert Should Be    Request failed with status code 404
    Element Text Should Be    ${SPECTRAL_LINE_QUERY_INFO}    Showing 0 line(s).
    Set Answer To Line Queries    data:application/json,null
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Alert Should Be    invalid data received from Splatalogue
    Query Lines    ${{[]}}
    # the next query works
    Query Lines    ${LINES}
    Line Column Should Be    Species    ${SPECIES}
    [Teardown]    Teardown Load Image Test

Selection Of Sorted Lines
    [Documentation]    This test fails because of an issue of CARTA: after sorting, a checkbox selects the line that was in this row before, instead of
    ...                the line that the row shows.
    [Setup]    Setup Line Query Test
    Query Lines    ${LINES}
    Click Line Column    Rest Frequency
    Line Column Should Be    Rest Frequency    ${{sorted($FREQUENCIES)}}
    # the first row has the line at 100100 MHz
    Click Line Checkbox    0
    Element Text Should Be    ${SPECTRAL_LINE_QUERY_INFO}    Showing 5 line(s). Selected 1 line(s).
    Enter Line Filter    Rest Frequency    \=\= 100100
    Filtered Lines Should Be    ${{[1]}}
    Checkbox Should Be Selected    ${LINE_CHECKBOX.replace('ROW', '0')}//input
    [Teardown]    Teardown Load Image Test

Spectral Lines In Two Profilers
    [Documentation]    Each spectral profiler has its own lines, at the shifted frequencies. The button "Plot" is disabled for more than 1000 lines.
    [Setup]    Setup Line Query Test
    Click Element    data:testid:spectral-line-query-0-header-close-button
    Open Two Docked Profilers
    Click Element    id:SpectralLineQueryWidgetButton
    Drag And Drop By Offset    data:testid:spectral-line-query-0-header-title    -190    -100
    # the names are short, so that they do not cover the upper part of the plots
    Query Lines    ${{[('A', '1', 100050), ('B', '2', 100120), ('C', '3', 100300), ('D', '4', 100390)]}}
    FOR    ${row}    IN    1    2    3
        Click Line Checkbox    ${row}
    END
    Click Element    ${SPECTRAL_LINE_QUERY_PLOT_BUTTON}
    Plotted Lines Should Be    0    100120    100300    100390
    Plotted Lines Should Be    1
    # the other profiler gets other lines, which are shifted. The line at 100050 MHz is out of the plot now
    Select Profiler Of Lines    spectral-profiler-1
    Click Line Checkbox    0
    Click Line Checkbox    2
    Set Frequency Shift    200
    Click Element    ${SPECTRAL_LINE_QUERY_PLOT_BUTTON}
    ${factor}=    Evaluate    1 - 200 / 299792.458
    Plotted Lines Should Be    1    ${{100120 * ${factor}}}    ${{100390 * ${factor}}}
    Plotted Lines Should Be    0    100120    100300    100390
    Click Element    ${SPECTRAL_LINE_QUERY_CLEAR_BUTTON}
    Plotted Lines Should Be    1
    Plotted Lines Should Be    0    100120    100300    100390
    # the limit of the number of lines
    Set Frequency Shift    0
    Query Lines    ${{[('L', '1', 100100 + 0.0001 * index) for index in range(1001)]}}
    Click Element    ${ALL_LINES_CHECKBOX}
    Element Text Should Be    ${SPECTRAL_LINE_QUERY_INFO}    Showing 1001 line(s). Selected 1001 line(s).
    Page Should Contain Element    ${DISABLED_PLOT_BUTTON}
    Mouse Over    ${SPECTRAL_LINE_QUERY_PLOT_BUTTON}
    Wait Until Element Contains    css:.bp6-tooltip    Please select no greater than 1000 lines.
    Click Line Checkbox    0
    Page Should Not Contain Element    ${DISABLED_PLOT_BUTTON}
    Click Element    ${SPECTRAL_LINE_QUERY_PLOT_BUTTON}
    Plotted Lines Should Be    1    100100.05
    [Teardown]    Teardown Load Image Test


*** Keywords ***
Setup Line Query Test
    [Documentation]    Load a cube from 100 to 100.4 GHz, and open the widget.
    Setup Generated Image Test
    Create FITS File    ${TEST_FOLDER}/cube.fits    -32    np.arange(41).reshape(-1, 1, 1) + 0 * x    100    80    41    &{SKY_IMAGE_HEADER}
    ...    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E7    CUNIT3='Hz'    SPECSYS='LSRK'
    Load Generated Image    cube.fits
    Mouse Over    ${VIEWER_DIV}
    Click Element    id:SpectralLineQueryWidgetButton
    Wait Until Page Contains Element    ${SPECTRAL_LINE_QUERY_INFO}

Open Two Docked Profilers
    [Documentation]    Open two spectral profilers on the right side, where the widget of the lines does not cover them.
    FOR    ${index}    ${tab}    IN    0    ${X_SPATIAL_PROFILER_TAB}    1    data:testid:layer-list-0-header-title
        Click Element    id:SpectralProfilerButton
        Wait Until Page Contains Element    data:testid:spectral-profiler-${index}-header-dock-button
        Drag And Drop    data:testid:spectral-profiler-${index}-header-dock-button    ${tab}
    END

Query Lines
    [Documentation]    Let the browser return the lines, and click "Query".
    [Arguments]    ${lines}
    Answer Queries Of Spectral Lines    ${lines}
    Send Line Query    100000    100500
    Wait Until Element Contains    ${SPECTRAL_LINE_QUERY_INFO}    Showing ${{len($lines)}} line(s).

Send Line Query
    [Arguments]    ${start}    ${end}
    Select From List By Label    ${SPECTRAL_LINE_QUERY_MODE_DROPDOWN}    Range
    Fill Input Field    ${SPECTRAL_LINE_QUERY_FROM_INPUT}    ${start}
    Fill Input Field    ${SPECTRAL_LINE_QUERY_TO_INPUT}    ${end}
    Click Element    ${SPECTRAL_LINE_QUERY_BUTTON}
    Wait Until Page Does Not Contain Element    ${SPECTRAL_LINE_QUERY_LOADING_ICON}

Line Query Should Be
    [Documentation]    Check the range and the intensity limit in the last query. The range is in MHz.
    [Arguments]    ${start}    ${end}    ${intensity}
    Wait Until Page Does Not Contain Element    ${SPECTRAL_LINE_QUERY_LOADING_ICON}
    ${query}=    Execute Javascript    return JSON.parse(JSON.parse(window.lineQueries.at(-1)).body)
    Should Be Equal    ${query}[userInputFrequenciesUnit]    MHz
    Numbers Should Be Close    ${{[$query['userInputFrequenciesFrom'][0], $query['userInputFrequenciesTo'][0]]}}    ${{[$start, $end]}}    1e-9
    IF    $intensity is None
        Should Be Equal    ${query}[lineIntensity]    None
        Should Be True    $query['lineListDisplayLovasNIST'] and $query['lineListDisplayRecombination']
    ELSE
        Should Be Equal    ${query}[lineIntensity]    CDMS/JPL (log)
        Should Be Equal As Numbers    ${query}[lineIntensityLowerLimit]    ${intensity}
        Should Be True    not $query['lineListDisplayLovasNIST'] and not $query['lineListDisplayRecombination']
    END

Set Frequency Shift
    [Arguments]    ${value}
    Fill Input Field    ${SPECTRAL_LINE_QUERY_FREQUENCY_SHIFT_INPUT}    ${value}
    Textfield Value Should Be    ${SPECTRAL_LINE_QUERY_FREQUENCY_SHIFT_INPUT}    ${value}

Line Column Should Be
    [Documentation]    Compare all rows of a column from the top to the bottom. Numbers are compared as numbers.
    [Arguments]    ${column}    ${expected}
    Wait Until Keyword Succeeds    8x    0.3s    Check Line Column    ${column}    ${expected}

Check Line Column
    [Arguments]    ${column}    ${expected}
    ${index}=    Show Catalog Column    ${column}
    # the ids of the cells do not follow the order of the rows, and the table has several copies of some cells
    ${texts}=    Execute Javascript
    ...    const cells = [...document.querySelectorAll('[data-testid^="filterable-table-"]')].filter(cell => new RegExp(`^filterable-table-\\\\d+-\${arguments[0]}$`).test(cell.dataset.testid));
    ...    return [...new Map(cells.map(cell => [Math.round(cell.getBoundingClientRect().top), cell.innerText])).entries()].sort((a, b) => a[0] - b[0]).map(entry => entry[1]);
    ...    ARGUMENTS    ${index}
    IF    all(isinstance(value, (int, float)) for value in $expected)
        Numbers Should Be Close    ${{[value or 'nan' for value in $texts]}}    ${expected}    1e-12
    ELSE
        Lists Should Be Equal    ${texts}    ${expected}
    END

Enter Line Filter
    [Documentation]    Type a filter for a column. It is used after a click on "Apply filter".
    [Arguments]    ${column}    ${filter}
    ${index}=    Show Catalog Column    ${column}
    Clear Input Field    data:testid:filterable-table-filter-input-${index}
    IF    $filter    Press Keys    None    ${filter}
    Textfield Value Should Be    data:testid:filterable-table-filter-input-${index}    ${filter}

Filtered Lines Should Be
    [Documentation]    Apply the filters, and check the rows. The numbers are the ones of the lines in the answer.
    [Arguments]    ${indices}    ${filters}=1
    Click Element    ${SPECTRAL_LINE_QUERY_FILTER_BUTTON}
    Wait Until Element Contains    ${SPECTRAL_LINE_QUERY_INFO}    Showing ${{len($indices)}} filtered line(s) of total 5 line(s). Applied ${filters} filter(s).
    Line Column Should Be    Species    ${{[$SPECIES[index] for index in $indices]}}
    Line Column Should Be    Rest Frequency    ${{[$FREQUENCIES[index] for index in $indices]}}

Click Line Column
    [Arguments]    ${column}
    ${index}=    Show Catalog Column    ${column}
    Click Element    (//*[@data-testid="filterable-table-header-${index}"])[last()]

Click Line Checkbox
    [Documentation]    The number of the first row is 0. A tooltip can cover the first rows after the mouse was on a column header.
    [Arguments]    ${row}
    Mouse Over    ${SPECTRAL_LINE_QUERY_INFO}
    Wait Until Page Does Not Contain Element    css:.bp6-tooltip
    Click Element    ${LINE_CHECKBOX.replace('ROW', '${row}')}

Select Profiler Of Lines
    [Arguments]    ${profiler}
    Click Element    css:.spectral-line-query-widget .bp6-dialog-footer-actions .bp6-form-group button
    Click Element    //*[contains(@class, "bp6-menu")]//*[normalize-space(text())="${profiler}"]
    Element Text Should Be    css:.spectral-line-query-widget .bp6-dialog-footer-actions .bp6-form-group button    ${profiler}

Plotted Lines Should Be
    [Documentation]    Check the positions of the lines in the plot of a spectral profiler. The profile is from 100 to 100.4 GHz. It starts at the
    ...                marker of the current channel, which is the first one.
    [Arguments]    ${index}    @{frequencies}
    Mouse Over    ${SPECTRAL_LINE_QUERY_INFO}
    Wait Until Keyword Succeeds    5x    0.5s    Check Plotted Lines    ${index}    ${frequencies}

Check Plotted Lines
    [Arguments]    ${index}    ${frequencies}
    ${plot}=    Capture Element Screenshot    css:[data-testid="spectral-profiler-${index}-content"] .annotation-stage    ${TEST_FOLDER}/plot.png
    ${start}=    Get Bounds Of Color    ${plot}    ${CHANNEL_COLOR}
    ${profile}=    Get Bounds Of Color    ${plot}    ${PROFILE_COLOR}
    ${positions}=    Evaluate    [$start[0] + (float(value) - 100000) / 400 * ($profile[2] - $start[0]) for value in $frequencies]
    Color Should Cross Line At    ${plot}    row 14    ${LINE_COLOR}    ${positions}    0    ${{$profile[2] + 3}}    width=1
