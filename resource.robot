*** Settings ***
Documentation     A resource file with reusable keywords and variables.
...
...               The system specific keywords created here form our own
...               domain specific language. They utilize keywords provided
...               by the imported SeleniumLibrary, Process, OperatingSystem,
...               and String.
Library           SeleniumLibrary
Library           Process
Library           OperatingSystem
Library           String
Library           Collections
Library           utilities/SystemMonitor.py
Library           utilities/OcrLibrary.py
Library           utilities/PixelTesting.py

*** Variables ***
############ edit the following only to fit your env ######################
${CARTA_BACKEND_EXECUTABLE}    /Users/kswang/carta_build/carta-backend/build/carta_backend
${CARTA_FRONTEND_FOLDER}    /Users/kswang/carta_build/carta-frontend/build
${CARTA_PYTHON_FOLDER}    /Users/kswang/carta_build/carta-python
${INITIAL_IMAGE_FOLDER}    /Users/kswang/set_QA_e2e_v2
${DOWNLOAD_FOLDER}    /Users/kswang/Downloads
${SNAPSHOT_FOLDER}    ./snapshot
${CARTA_PORT}    3003
${PYTHON3_EXECUTABLE}    /opt/miniconda3/bin/python
${N_OMP_THREADS}    4
${PACKAGE_TESTING}    False
${PIXEL_TESTING}    True
###########################################################################
${CARTA_PROCESS}    ${CARTA_BACKEND_EXECUTABLE} ${INITIAL_IMAGE_FOLDER} --frontend_folder ${CARTA_FRONTEND_FOLDER} --port ${CARTA_PORT} --omp_threads ${N_OMP_THREADS} --debug_no_auth --no_browser --enable_scripting
${SERVER}         localhost:${CARTA_PORT}
${BROWSER}        headlesschrome
${CHROMEDRIVER_PATH}    '/usr/local/bin/chromedriver'
#${BROWSER}        chrome
${DELAY}          0.1
${LOGIN URL}      http://${SERVER}
${TITLE}          CARTA
${WINDOW_SIZE_X}    1280
${WINDOW_SIZE_Y}    943
${WINDOW_SIZE_dY}    0

${PROGRESS_CLOUD}    data:testid:progress-cloud

${FILE_LIST}    data:testid:file-list
${QA_FOLDER}    //*[contains(text(), "set_QA_e2e_v2")]
# unchanged files of ASKAP surveys, and cutouts of them
${ASKAP_FOLDER}    ${INITIAL_IMAGE_FOLDER}/set_ASKAP
# images of the VLA, two of them written by AIPS and unchanged, and cutouts of a mosaic of MeerKAT
${VLA_FOLDER}    ${INITIAL_IMAGE_FOLDER}/set_VLA
${MEERKAT_FOLDER}    ${INITIAL_IMAGE_FOLDER}/set_MeerKAT
# replace NAME with the name of a file or a folder
${FILE_LIST_ENTRY}    //*[@data-testid="file-list"]//*[normalize-space(text())="NAME"]
${FILE_INFO_TEXT}    css:[data-testid="file-info"] .header-list
${FILE_FILTER}    //input[@placeholder="Filter by filename with fuzzy search"]
${FILE_FILTER_UNIX_PATTERN}    //input[@placeholder="Filter by filename using unix-style pattern"]         
${FILE_FILTER_REGEX}    //input[@placeholder="Filter by filename using regular expression"]

${NAME_OF_FILE}    css:.file-browser-dialog input[placeholder="Enter file name"]
${SAVE_BUTTON}    //*[contains(@class, "file-browser-dialog")]//a[normalize-space()="Save"]
${LOAD_BUTTON}    //*[contains(text(), "Load")]
${APPEND_BUTTON}    //*[contains(text(), "Append")]
${CLOSE_BUTTON}    //*[contains(text(), "Close")]
${LOAD_CATALOG_BUTTON}    //*[contains(text(), "Load catalog")]
${LOAD_REGION_BUTTON}    //*[contains(text(), "Load region")]


${VIEWER_TAB_TITLE}    css:[data-testid="image-view-header-title"] span
${VIEWER_CURSOR_INFO_BAR}    data:testid:viewer-cursor-info-bar
${VIEWER_DIV}    data:testid:viewer-div
${VIEWER_00_ZOOM_IN_BUTTON}    css:#image-panel-0-0 [data-testid="zoom-in-button"]
${VIEWER_10_ZOOM_IN_BUTTON}    css:#image-panel-1-0 [data-testid="zoom-in-button"]
${VIEWER_11_ZOOM_IN_BUTTON}    css:#image-panel-1-1 [data-testid="zoom-in-button"]
${VIEWER_10_MATCH_BUTTON}    css:#image-panel-1-0 [data-testid="match-button"]
${VIEWER_01_MATCH_BUTTON}    css:#image-panel-0-1 [data-testid="match-button"]
${VIEWER_11_MATCH_BUTTON}    css:#image-panel-1-1 [data-testid="match-button"]

${VIEWER_10_WCS_BUTTON}    css:#image-panel-1-0 [data-testid="overlay-coordinate-button"]
${VIEWER_10_GRID_BUTTON}    css:#image-panel-1-0 [data-testid="grid-button"]
${VIEWER_10_CANVAS}    css:#image-panel-1-0 .region-stage
${VIEWER_01_CANVAS}    css:#image-panel-0-1 .region-stage
${VIEWER_00_CANVAS}    css:#image-panel-0-0 .region-stage
${VIEWER_11_CANVAS}    css:#image-panel-1-1 .region-stage
${VIEWER_00_ZOOM_TO_FIT_BUTTON}    css:#image-panel-0-0 [data-testid="zoom-to-fit-button"]
${VIEWER_10_ZOOM_TO_FIT_BUTTON}    css:#image-panel-1-0 [data-testid="zoom-to-fit-button"]
${VIEWER_01_ZOOM_TO_FIT_BUTTON}    css:#image-panel-0-1 [data-testid="zoom-to-fit-button"]
# the image in a single panel
${STAGE}    css:.region-stage
${VIEWER_SETTINGS_DIALOG}    data:testid:image-view-header-settings-button
${VIEWER_SETTINGS_DIALOG_CLOSE_BUTTON}    data:testid:image-view-floating-settings-0-header-close-button

${CLIP_BUTTON_90}    data:testid:clip-button-90
${COLORMAP_DROPDOWN}    data:testid:colormap-dropdown

${MULTIPANEL_VIEW_SWITCH}    data:testid:image-view-header-multipanel-view-switch

${ANIMATOR_FIRST_BUTTON}    data:testid:animator-first-button
${ANIMATOR_PREVIOUS_BUTTON}    data:testid:animator-previous-button
${ANIMATOR_PLAY_STOP_BUTTON}    data:testid:animator-play-stop-button
${ANIMATOR_NEXT_BUTTON}    data:testid:animator-next-button
${ANIMATOR_LAST_BUTTON}    data:testid:animator-last-button

${ANIMATOR_SLIDER}    css:[data-testid="animator-slider"] [class*="-slider-track"]
${ANIMATOR_SLIDER_INFO}    data:testid:animator-slider-info
${ANIMATOR_SLIDER_HANDLE}    css:[data-testid="animator-slider"] div span
${ANIMATOR_SPINBOX_UP}    data:testid:animator-control-input-increment-button
${ANIMATOR_SPINBOX_DOWN}    data:testid:animator-control-input-decrement-button
${ANIMATOR_PLAYBACK_MODE_BUTTON}    data:testid:animator-playback-mode-button
${ANIMATOR_RANGE_SLIDER_HANDLE_LEFT}    css:[data-testid="animator-range-slider"] [class*="-slider-handle"][class*="-start"]
${ANIMATOR_RANGE_SLIDER_HANDLE_RIGHT}    css:[data-testid="animator-range-slider"] [class*="-slider-handle"][class*="-end"]
${ANIMATOR_IMAGE_RADIO_BUTTON}    //*[@class="animator-sliders"]//*[contains(text(), "Image")]
${ANIMATOR_CHANNEL_RADIO_BUTTON}    //*[@class="animator-sliders"]//*[contains(text(), "Channel")]
${ANIMATOR_POLARIZATION_RADIO_BUTTON}    //*[@data-testid="animator-polarization-slider"]//*[contains(text(), "Polarization")]
                                         

${X_SPATIAL_PROFILER_TAB}    data:testid:spatial-profiler-0-header-title
${X_SPATIAL_PROFILER_CLOSE_BUTTON}    data:testid:spatial-profiler-0-header-close-button
${Y_SPATIAL_PROFILER_CLOSE_BUTTON}    data:testid:spatial-profiler-1-header-close-button
${IMAGE_LIST_CLOSE_BUTTON}    data:testid:layer-list-0-header-close-button
${ANIMATOR_CLOSE_BUTTON}     data:testid:animator-0-header-close-button
${REGION_LIST_CLOSE_BUTTON}     data:testid:region-list-0-header-close-button
${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    //*[@id="root"]/div/div[16]/div/div[4]/div/div[2]
${CATALOG_WIDGET_DOCK_BUTTON}    data:testid:catalog-overlay-component-0-header-dock-button
${CATALOG_WIDGET_TITLE}    css:[data-testid="catalog-overlay-component-0-header-title"] span
${CATALOG_WIDGET_SYSTEM_DROPDOWN_ACTIVE_CONTEXT}    data:testid:catalog-system-dropdown
${CATALOG_WIDGET_FILTER_BUTTON}    data:testid:catalog-filter-button
${CATALOG_WIDGET_RESET_BUTTON}    data:testid:catalog-reset-button
${CATALOG_WIDGET_CLOSE_BUTTON}    data:testid:catalog-close-button
${CATALOG_WIDGET_PLOT_BUTTON}    data:testid:catalog-plot-button
${CATALOG_WIDGET_TABLE_FILTERING_INFO}    data:testid:catalog-table-filtering-info
${CATALOG_WIDGET_RENDERING_TYPE_DROPDOWN}    data:testid:catalog-rendering-type-dropdown
${CATALOG_WIDGET_RENDERING_COLUMN_X_DROPDOWN}    data:testid:catalog-rendering-column-x-dropdown
${CATALOG_WIDGET_RENDERING_COLUMN_Y_DROPDOWN}    data:testid:catalog-rendering-column-y-dropdown
${CATALOG_WIDGET_FILE_DROPDOWN}    data:testid:catalog-file-dropdown
# the title of the catalog widget if it is floating or docked
${CATALOG_TITLE}    data:testid:catalog-overlay-component-0-header-title
# default colors of the catalog markers and of the selected ones
${SOURCE_COLOR}    0,163,150
${SELECTED_SOURCE_COLOR}    172,47,51
# image of "Load Sky Image": 100 x 80 pixels of 0.001 degrees
&{SKY_IMAGE_HEADER}    CTYPE1='RA---SIN'    CRVAL1=150.0    CRPIX1=51.0    CDELT1=-0.001    CUNIT1='deg'
...    CTYPE2='DEC--SIN'    CRVAL2=2.0    CRPIX2=41.0    CDELT2=0.001    CUNIT2='deg'    RADESYS='ICRS'    BUNIT='Jy/beam'
# the spectral axis of generated cubes: a channel is 1 MHz
&{FREQUENCY_AXIS}    CTYPE3='FREQ'    CRVAL3=1E11    CRPIX3=1.0    CDELT3=1E6    CUNIT3='Hz'    RESTFRQ=1E11    SPECSYS='LSRK'


${RENDER_CONFIG_CLIP_MIN_CUBE}    data:testid:clip-min-input
${RENDER_CONFIG_CLIP_MAX_CUBE}    data:testid:clip-max-input
${RENDER_CONFIG_HISTOGRAM_MODE_DROPDOWN}    data:testid:histogram-mode-dropdown


# a row of the image fitting dialog. Replace LABEL with the start of its label
${FITTING_ROW}    //*[contains(@class, "fitting-dialog")]//*[contains(@class, "bp6-form-group")][label[starts-with(normalize-space(), "LABEL")]]
${FITTING_REGION}    ${{$FITTING_ROW.replace('LABEL', 'Region')}}//select
${IMAGE_FITTING_DIALOG_BUTTON}    data:testid:fitting-dialog-button
${IMAGE_FITTING_DIALOG_CENTER_X}    //input[@placeholder="Center X"]
${IMAGE_FITTING_DIALOG_CENTER_Y}    //input[@placeholder="Center Y"]
${IMAGE_FITTING_DIALOG_AMPLITUDE}    //input[@placeholder="Amplitude"]
${IMAGE_FITTING_DIALOG_FWHM_MAJOR}    //input[@placeholder="Major axis"]
${IMAGE_FITTING_DIALOG_FWHM_MINOR}    //input[@placeholder="Minor axis"]
${IMAGE_FITTING_DIALOG_PA}    //input[@placeholder="Position angle"]
${IMAGE_FITTING_DIALOG_FIT_BUTTON}    data:testid:image-fitting-fit-button
${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    css:[data-testid="image-fitting-result-tab"] .fitting-result-text
${IMAGE_FITTING_DIALOG_FULL_LOG_TAB}    css:[data-testid="image-fitting-full-log-tab"] .log-text
${IMAGE_FITTING_DIALOG_FULL_LOG_TAB_TITLE}     data:testid:image-fitting-full-log-tab-title
${IMAGE_FITTING_DIALOG_COMPONENT_SPINBOX_UP}    data:testid:image-fitting-component-input-increment-button
${IMAGE_FITTING_DIALOG_CLOSE_BUTTON}    data:testid:fitting-dialog-header-close-button
${IMAGE_FITTING_DIALOG_MODEL_TOGGLE}    //*[contains(text(), "Model")]
${IMAGE_FITTING_DIALOG_RESIDUAL_TOGGLE}    //*[contains(text(), "Residual")]
${IMAGE_FITTING_DIALOG_CENTER_X_LOCK}    data:testid:image-fitting-center-x-lock-button
${IMAGE_FITTING_DIALOG_CENTER_Y_LOCK}    data:testid:image-fitting-center-y-lock-button
${IMAGE_FITTING_DIALOG_AMPLITUDE_LOCK}    data:testid:image-fitting-amplitude-lock-button
${IMAGE_FITTING_DIALOG_FWHM_X_LOCK}    data:testid:image-fitting-fwhm-x-lock-button
${IMAGE_FITTING_DIALOG_FWHM_Y_LOCK}    data:testid:image-fitting-fwhm-y-lock-button
${IMAGE_FITTING_DIALOG_PA_LOCK}    data:testid:image-fitting-pa-lock-button
${IMAGE_FITTING_AUTO_TOGGLE}    css:[data-testid="image-fitting-auto-initial-value-toggle"] + span

${STATISTICS_WIDGET_TABLE}    data:testid:statistics-table

${SPECTRAL_PROFILER_SETTINGS_BUTTON}     data:testid:spectral-profiler-0-header-settings-button
${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}     data:testid:spectral-profiler-0-floating-settings-0-header-close-button
${SPECTRAL_PROFILER_PLOT}    data:testid:spectral-profiler-0-plot
${SPECTRAL_PROFILER_CLOSE_BUTTON}    data:testid:spectral-profiler-0-header-close-button
${SPECTRAL_PROFILER_CURSOR_INFO}    data:testid:spectral-profiler-info-0

${PROFILE_FITTING_RESULT_TAB}    css:[data-testid="profile-fitting-result"] .fitting-result-text
${PROFILE_FITTING_FIT_BUTTON}    data:testid:profile-fitting-fit-button
${PROFILE_FITTING_RESET_BUTTON}    data:testid:profile-fitting-reset-button
${PROFILE_FITTING_AUTO_DETECT_BUTTON}    data:testid:profile-fitting-auto-detect-button
${PROFILE_FITTING_BUTTON}    data:testid:profile-fitting-button


${SPECTRAL_LINE_QUERY_FROM_INPUT}    data:testid:spectral-line-query-from-input
${SPECTRAL_LINE_QUERY_TO_INPUT}    data:testid:spectral-line-query-to-input
${SPECTRAL_LINE_QUERY_CENTER_INPUT}    data:testid:spectral-line-query-center-input
${SPECTRAL_LINE_QUERY_WIDTH_INPUT}    data:testid:spectral-line-query-width-input
${SPECTRAL_LINE_QUERY_BUTTON}    //button[contains(., "Query")]
${SPECTRAL_LINE_QUERY_INFO}    data:testid:spectral-line-query-result-info
${SPECTRAL_LINE_QUERY_UNIT_DROPDOWN}    data:testid:spectral-line-query-unit-dropdown
${SPECTRAL_LINE_QUERY_MODE_DROPDOWN}    data:testid:spectral-line-query-mode-dropdown
${SPECTRAL_LINE_QUERY_FILTER_BUTTON}   //*[contains(text(), "Apply filter")]
${SPECTRAL_LINE_QUERY_FREQUENCY_SHIFT_REFERENCE}    data:testid:spectral-line-query-frequency-shift-reference
${SPECTRAL_LINE_QUERY_FREQUENCY_SHIFT_INPUT}    data:testid:spectral-line-query-frequency-shift-input
${SPECTRAL_LINE_QUERY_RESET_BUTTON}    //*[contains(text(), "Reset filter")]
${SPECTRAL_LINE_QUERY_PLOT_BUTTON}    //*[contains(text(), "Plot")]
${SPECTRAL_LINE_QUERY_CLEAR_BUTTON}    //*[contains(text(), "Clear plot")]
${SPECTRAL_LINE_QUERY_LOADING_ICON}    data:testid:spectral-line-query-loading-icon

${SPATIAL_PROFILER_CURSOR_INFO}    data:testid:x-profiler-info
${SPATIAL_PROFILER_CURSOR_INFO_Y}    data:testid:y-profiler-info
${SPATIAL_PROFILER_PLOT}    data:testid:spatial-profiler-0-plot
${SPATIAL_PROFILER_SETTINGS_DIALOG_BUTTON}    data:testid:spatial-profiler-0-header-settings-button
${SPATIAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}    data:testid:spatial-profiler-0-floating-settings-0-header-close-button


${MOMENT_GENERATOR_BUTTON}    data:testid:moment-generator-button
${MOMENT_GENERATOR_GENERATE_BUTTON}    data:testid:moment-generator-generate-button
${MOMENT_GENERATOR_AUTO_MATCHING_TOGGLE}    //*[contains(text(), "Auto spatial matching")]

${FILE_HEADER_DIALOG_BUTTON}    data:testid:file-info-dialog-button
${FILE_HEADER_DIALOG_CLOSE_BUTTON}    data:testid:file-info-dialog-header-close-button

${SPECTRAL_PROFILER_SETTINGS}    //*[@data-testid="spectral-profiler-0-floating-settings-0-content"]
${SPECTRAL_PROFILER_SETTINGS_TITLE}    data:testid:spectral-profiler-0-floating-settings-0-header-title
${MOMENT_TAB}    //*[@data-testid="moment-generator-tab"]
${KEEP_SWITCH}    //*[@data-testid="moment-generator-tab"]//label[contains(., "Keep previous moment image(s)")]
${MOMENT_ITEM}    //*[contains(@class, "bp6-multi-select-popover")]//a[contains(@class, "bp6-menu-item")]
# the tags in the list of the moments
&{MOMENT_TAGS}    average=-1    integrated=0    weighted_coord=1    weighted_dispersion_coord=2    median=3    median_coord=4
...               standard_deviation=5    rms=6    abs_mean_dev=7    maximum=8    maximum_coord=9    minimum=10    minimum_coord=11
${CONTOUR_DIALOG}    //*[contains(@class, "contour-dialog")]
${CONTOUR_CONFIG_DIALOG_BUTTON}    data:testid:contour-dialog-button
${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}    data:testid:contour-config-apply-button
${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}    data:testid:contour-dialog-header-close-button

${PV_WIDGET}    //*[@data-testid="pv-generator-0-content"]
${PV_GENERATOR_GENERATE_BUTTON}    data:testid:pv-generator-generate-button
${PV_GENERATOR_CLOSE_BUTTON}    data:testid:pv-generator-0-header-close-button
${PV_GENERATOR_PV_CUT_REGION_DROPDOWN}    data:testid:pv-generator-pv-cut-region-dropdown

${POINT_REGION_SHORTCUT_BUTTON}    data:testid:point-region-shortcut-button
${LINE_REGION_SHORTCUT_BUTTON}    data:testid:line-region-shortcut-button
${RECTANGLE_REGION_SHORTCUT_BUTTON}    data:testid:rectangle-region-shortcut-button
${ELLIPSE_REGION_SHORTCUT_BUTTON}    data:testid:ellipse-region-shortcut-button
${POLYGON_REGION_SHORTCUT_BUTTON}    data:testid:polygon-region-shortcut-button
${POLYLINE_REGION_SHORTCUT_BUTTON}    data:testid:polyline-region-shortcut-button



${STOKES_TITLE}    data:testid:stokes-0-header-title
${STOKES_SETTINGS_BUTTON}    data:testid:stokes-0-header-settings-button
${STOKES_SETTINGS_TITLE}    data:testid:stokes-0-floating-settings-0-header-title
${STOKES_SETTINGS_CLOSE_BUTTON}    data:testid:stokes-0-floating-settings-0-header-close-button
${STOKES_COORDINATE_DROPDOWN}    data:testid:spectral-profiler-coordinate-dropdown

${VECTOR_FIELD_RENDERING_DIALOG_BUTTON}    data:testid:vector-dialog-button
${VECTOR_FIELD_RENDERING_APPLY_BUTTON}    data:testid:vector-field-apply-button
${VECTOR_FIELD_RENDERING_AVERAGING_TOGGLE}    css:[data-testid="vector-field-averaging-toggle"] + span
${VECTOR_FIELD_RENDERING_AVERAGING_WIDTH_INPUT}    data:testid:vector-field-averaging-width-input
${VECTOR_FIELD_RENDERING_CONFIGURATION_TAB}    data:testid:vector-field-configuration-tab
${VECTOR_FIELD_RENDERING_STYLING_TAB}    data:testid:vector-field-styling-tab
${VECTOR_FIELD_RENDERING_LINE_THICKNESS_INPUT}    data:testid:vector-field-line-input
${VECTOR_FIELD_RENDERING_LINE_LENGTH_MAX_INPUT}     data:testid:vector-field-line-length-max-input
${VECTOR_FIELD_RENDERING_ROTATION_OFFSET_INPUT}    data:testid:vector-field-rotation-offset-input
${VECTOR_FIELD_RENDERING_CLOSE_BUTTON}    data:testid:vector-dialog-header-close-button
${VECTOR_FIELD_RENDERING_THRESHOLD_TOGGLE}    css:[data-testid="vector-field-threshold-toggle"] + span
${VECTOR_FIELD_RENDERING_THRESHOLD_INPUT}    data:testid:vector-field-threshold-input
${VECTOR_FIELD_RENDERING_DEBIASING_TOGGLE}    css:[data-testid="vector-field-debiasing-toggle"] + span
${VECTOR_FIELD_RENDERING_STOKES_Q_ERROR_INPUT}    data:testid:vector-field-stokes-q-error-input
${VECTOR_FIELD_RENDERING_STOKES_U_ERROR_INPUT}    data:testid:vector-field-stokes-u-error-input
${VECTOR_FIELD_RENDERING_CLEAR_BUTTON}    data:testid:vector-field-clear-button
${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN}    data:testid:vector-field-intensity-source-dropdown
${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN_NONE}    data:testid:vector-field-intensity-source-dropdown-none
${VECTOR_FIELD_RENDERING_INTENSITY_SOURCE_DROPDOWN_COMPUTED_PI}    data:testid:vector-field-intensity-source-dropdown-computed-pi
${VECTOR_FIELD_RENDERING_ANGULAR_SOURCE_DROPDOWN}    data:testid:vector-field-angular-source-dropdown
${VECTOR_FIELD_RENDERING_ANGULAR_SOURCE_DROPDOWN_NONE}    data:testid:vector-field-angular-source-dropdown-none
${VECTOR_FIELD_RENDERING_COLOR_MODE_DROPDOWN}    data:testid:vector-field-color-mode-dropdown
${VECTOR_FIELD_RENDERING_COLOR_MODE_DROPDOWN_COLORMAPPED}    data:testid:vector-field-color-mode-dropdown-colormapped
${VECTOR_FIELD_RENDERING_THRESHOLD_OPTION_DROPDOWN}    data:testid:vector-field-threshold-option-dropdown

${CURSOR_INFO_WIDGET_BUTTON}    id:CursorInfoWidgetButton
${CURSOR_INFO_WIDGET_CLOSE_BUTTON}    data:testid:cursor-info-0-header-close-button



${IMAGE_LIST_FIRST_IMAGE_NAME}    data:testid:image-list-0-image-name
${IMAGE_LIST_SECOND_IMAGE_NAME}    data:testid:image-list-1-image-name
${IMAGE_LIST_THIRD_IMAGE_NAME}    data:testid:image-list-2-image-name
${IMAGE_LIST_SECOND_MATCHING_XY}    data:testid:image-list-1-matching-xy
${IMAGE_LIST_THIRD_MATCHING_XY}    data:testid:image-list-2-matching-xy
${IMAGE_LIST_FOURTH_MATCHING_XY}    data:testid:image-list-3-matching-xy


${HISTOGRAM_PLOT_CANVAS}    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[2]/div/div[1]/div/canvas
${HISTOGRAM_PLOT_CURSOR_INFO}    //*[@id="root"]/div/div[17]/div/div/div[2]/div/div/div[3]/div
${HISTOGRAM_AUTO_BOUND_TOGGLE}    //*[@id="bp6-tab-panel_histogramSettingTabs_1"]/div/div[1]/div
${HISTOGRAM_MANUAL_BOUND_MIN_INPUT}    //*[@id="numericInput-9"]
${HISTOGRAM_MANUAL_BOUND_MAX_INPUT}    //*[@id="numericInput-10"]
${HISTOGRAM_AUTO_BINS_TOGGLE}    //*[@id="bp6-tab-panel_histogramSettingTabs_1"]/div/div[4]/div
${HISTOGRAM_MANUAL_MAX_BINS_INPUT}    //*[@id="numericInput-11"]
${HISTOGRAM_MANUAL_BINS_SLIDER}    //*[@id="bp6-tab-panel_histogramSettingTabs_1"]/div/div[5]/div[1]/div
${HISTOGRAM_SETTINGS_DIALOG_CLOSE_BUTTON}    //*[@id="root"]/div/div[17]/div[2]/div/div[1]/div[3]

${FILE_BROWSER_EDIT_PATH_BUTTON}    //*[@id="root"]/div/div[7]/div/div[1]/div[3]/div/div[2]/div/span[2]/a
${FILE_BROWSER_EDIT_PATH_INPUT}    //*[@id="root"]/div/div[7]/div/div[1]/div[3]/div/div[2]/div[2]/input
${FILE_BROWSER_GO_TO_ROOT_BUTTON}    //*[@id="root"]/div/div[7]/div/div[1]/div[3]/div/div[2]/nav/ol/li[1]/a
${FILE_BROWSER_FILTER_MODE_BUTTON}    //*[@id="root"]/div/div[7]/div/div[1]/div[3]/div/div[3]/div[2]/span[2]/span/button








${ONLINE_DATA_QUERY_WCS_DROPDOWN}    //*[@id="bp6-tab-panel_onlineQueryDialogTabs_0"]/div/div[1]/div/div/div[4]/div/div/button



# home folder for "Use Private Preferences", which sets it with Set Test Variable. The default is None
# instead of empty, so that a teardown after a failed setup changes nothing
${PRIVATE_HOME}    ${None}

# folder for "Use Private Download Folder". The default is None for the same reason
${PRIVATE_DOWNLOAD_FOLDER}    ${None}

# folder of the images that a test generates, and whether the file browser is in this folder. "Setup Load Image Test" and
# "Setup Generated Image Test" set them
${TEST_FOLDER}    ${None}
${IS_FOLDER_OPEN}    ${False}

# labels of the checkboxes in Preferences > Statistics
${QUANTILE_CHECKBOX}    Median, Q1, Q3, Quartile (Q3-Q1)
${MAD_CHECKBOX}    MedAbsDevMed


# folder in the home folder where CARTA keeps the preferences, layouts, snippets and workspaces
${CONFIG}    .carta/config
# replace NAME with the text of the item
${MENU_ITEM}    //a[contains(@class, "bp6-menu-item") and .//*[normalize-space(text())="NAME"]]
# replace LABEL with the label of a setting in the preference dialog
${PREFERENCE}    //*[@data-testid="preference-dialog"]//*[contains(@class, "bp6-form-group")][label[normalize-space()="LABEL"]]
${ARITHMETIC_INPUT}    //input[@placeholder="Enter an image arithmetic expression"]
${LAYOUT_DIALOG}    //*[contains(@class, "layout-dialog")]
# replace TYPE with the short name of the data type, such as "(XY, XY, Z)"
${LAYOUT_OF_TYPE}    ${LAYOUT_DIALOG}//tr[td[1][normalize-space()="TYPE"]]


# image comparsion
${IMAGE_COMPARATOR_COMMAND}   /usr/local/bin/convert __REFERENCE__ __TEST__ -metric RMSE -compare -format  "%[distortion]" info:


# image rgba comparsion
${IMAGE_RGBA_COMPARATOR_COMMAND}   ${PYTHON3_EXECUTABLE} utilities/match_png.py __REFERENCE__ __TEST__ __MATCH_RATE__


# image pixel rgba check
${IMAGE_PIXEL_RGBA_CHECK_COMMAND}   ${PYTHON3_EXECUTABLE} utilities/png_rgba_check.py __REFERENCE__ __TEST__

# image two pixels rgba check
${IMAGE_TWO_PIXELS_RGBA_CHECK_COMMAND}    ${PYTHON3_EXECUTABLE} utilities/match_png_rgba.py __REFERENCE__ __TEST__

# image ocr test: see utilities/OcrLibrary.py (runs utilities/ocr.py in-process)



*** Keywords ***
Setup carta_backend And Open Browser To CARTA
    [Documentation]    Start CARTA with a new home folder, so that a test neither depends on nor changes the preferences, layouts and
    ...                workspaces of the user or of the suites that run at the same time. The extra statistics are enabled in it, unless
    ...                the test called "Use Private Preferences" before.
    Set Selenium Speed    0
    IF    '${PACKAGE_TESTING}' == 'False'
    IF    $PRIVATE_HOME is None    Use Private Preferences    is_common=${True}
    Run carta_backend
    ELSE
    Log To Console    Package testing mode. carta_backend should be started manually.
    END
    &{prefs}=    Create Dictionary
    ...    download.default_directory=${DOWNLOAD_FOLDER}
    ...    download.prompt_for_download=${False}
    ...    download.directory_upgrade=${True}
    ...    profile.default_content_setting_values.automatic_downloads=${1}
    ${platform}=    Evaluate    sys.platform    sys
    IF    '${platform}' == 'darwin'
        IF    '${BROWSER}' == 'headlesschrome'
            Open Browser    browser=${BROWSER}    service=executable_path=${CHROMEDRIVER_PATH}    options=add_argument("--use-gl=angle");add_argument("--force-color-profile=srgb");add_argument("--disable-web-security");add_argument("--force-device-scale-factor=1");add_experimental_option("prefs", ${prefs})
            Set Window Size    ${WINDOW_SIZE_X}    ${WINDOW_SIZE_Y}
        END
        IF    '${BROWSER}' == 'chrome'
            Open Browser    browser=${BROWSER}    service=executable_path=${CHROMEDRIVER_PATH}    options=add_argument("--force-color-profile=srgb");add_argument("--disable-web-security");add_experimental_option("prefs", ${prefs})
            Set Window Size    ${WINDOW_SIZE_X}    ${${WINDOW_SIZE_Y}+${WINDOW_SIZE_dY}}
        END
    ELSE
        IF    '${BROWSER}' == 'headlesschrome'
            Open Browser    browser=${BROWSER}    service=executable_path=${CHROMEDRIVER_PATH}    options=add_argument("--use-gl=angle");add_argument("--use-angle=swiftshader");add_argument("--force-color-profile=srgb");add_argument("--disable-web-security");add_argument("--force-device-scale-factor=1");add_experimental_option("prefs", ${prefs});add_argument("--enable-unsafe-swiftshader")
            Set Window Size    ${WINDOW_SIZE_X}    ${WINDOW_SIZE_Y}
        END
        IF    '${BROWSER}' == 'chrome'
            Open Browser    browser=${BROWSER}    service=executable_path=${CHROMEDRIVER_PATH}    options=add_argument("--force-color-profile=srgb");add_argument("--disable-web-security");add_experimental_option("prefs", ${prefs})
            Set Window Size    ${WINDOW_SIZE_X}    ${${WINDOW_SIZE_Y}+${WINDOW_SIZE_dY}}
        END
    END
    #Sleep    1
    Go To    ${LOGIN URL}
    Title Should Be    ${TITLE}
    Wait Until Page Contains    No file selected.
    # check if there is a telemetry prompt and remove it 
    ${PAGE_SOURCE} =    Get Source
    Run Keyword If    'CARTA Usage Data' in '''${PAGE_SOURCE}'''    Click Element    data:testid:telemetry-opt-out-button
    # reset viewer to multi-panel mode
    ${VIEWER_MODE}=    Get Element Attribute    ${MULTIPANEL_VIEW_SWITCH}    title
    IF    '${VIEWER_MODE}' != 'Switch to single panel'
    Click Element    ${MULTIPANEL_VIEW_SWITCH}
    END
    # reset viewer layout to dynamic 2x2
    #Click Element    data:testid:image-view-header-settings-button
    #Click Element    //*[contains(text(), "Global")]
    #Input Text    data:testid:image-view-settings-multi-panel-columns-input    2
    #Input Text    data:testid:image-view-settings-multi-panel-rows-input    2
    #Click Element    data:testid:image-view-settings-multi-panel-columns-input
    #Click Element    data:testid:image-view-floating-settings-0-header-close-button

    Set Selenium Speed    ${DELAY}
    

Kill carta_backend And Close Browser
    Set Selenium Speed    0
    IF    '${PACKAGE_TESTING}' == 'False'
    Close Browser
    Terminate carta_backend
    ELSE
    Close Browser
    END
    [Teardown]    Remove Private Preferences

Go To E2E QA Folder
    Wait Until Page Contains    No file selected.
    Table Should Contain    ${FILE_LIST}    set_QA_e2e_v2
    Scroll Element Into View    ${QA_FOLDER}
    Click Element    ${QA_FOLDER}
    Wait Until Page Contains    No file selected.
    #Sleep    0.5

Load Initial Image 
    [Arguments]    ${IMAGE_TO_LOAD}
    Click Element    ${FILE_BROWSER_FILTER_MODE_BUTTON}
    Click Element    //*[normalize-space(text())='Fuzzy search']
    ${IMAGE_TO_LOAD_XPATH}=    Replace String    //*[contains(text(), "__FILE_NAME__")]    __FILE_NAME__    ${IMAGE_TO_LOAD}
    Input Text    ${FILE_FILTER}    ${IMAGE_TO_LOAD}
    Wait Until Element Contains    ${FILE_LIST}   ${IMAGE_TO_LOAD}
    Wait Until Page Contains Element    ${IMAGE_TO_LOAD_XPATH}
    Sleep    0.1
    #Click Element    ${IMAGE_TO_LOAD_XPATH}
    #Wait Until Element Contains    ${FILE_INFO_TEXT}    Name
    #Wait Until Element Is Enabled    ${LOAD_BUTTON}    timeout=2
    #Click Element    ${LOAD_BUTTON}
    Double Click Element    ${IMAGE_TO_LOAD_XPATH}
    Wait Until Page Does Not Contain    File Browser    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10


Load Image 
    [Arguments]    ${IMAGE_TO_LOAD}
    ${IMAGE_TO_LOAD_XPATH}=    Replace String    //*[contains(text(), "__FILE_NAME__")]    __FILE_NAME__    ${IMAGE_TO_LOAD}
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Open Image")]
    Input Text    ${FILE_FILTER}    ${IMAGE_TO_LOAD}
    Wait Until Element Contains    ${FILE_LIST}   ${IMAGE_TO_LOAD}
    Wait Until Page Contains Element    ${IMAGE_TO_LOAD_XPATH}
    Sleep    0.1
    #Click Element    ${IMAGE_TO_LOAD_XPATH}
    #Wait Until Element Contains    ${FILE_INFO_TEXT}    Name
    #Wait Until Element Is Enabled    ${LOAD_BUTTON}    timeout=2
    #Click Element    ${LOAD_BUTTON}
    Double Click Element    ${IMAGE_TO_LOAD_XPATH}
    Wait Until Page Does Not Contain    File Browser    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10


Append Image
    [Arguments]    ${IMAGE_TO_APPEND}
    ${IMAGE_TO_APPEND_XPATH}=    Replace String    //*[contains(text(), "__FILE_NAME__")]    __FILE_NAME__    ${IMAGE_TO_APPEND}
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Append Image")]
    Input Text    ${FILE_FILTER}    ${IMAGE_TO_APPEND}
    Wait Until Element Contains    ${FILE_LIST}   ${IMAGE_TO_APPEND}
    Wait Until Page Contains Element    ${IMAGE_TO_APPEND_XPATH}
    Sleep    0.1
    #Click Element    ${IMAGE_TO_APPEND_XPATH}
    #Wait Until Element Contains    ${FILE_INFO_TEXT}    Name
    #Wait Until Element Is Enabled    ${APPEND_BUTTON}    timeout=2
    #Click Element    ${APPEND_BUTTON}
    Double Click Element    ${IMAGE_TO_APPEND_XPATH}
    Wait Until Page Does Not Contain    File Browser    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10


Close Image
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Close Image")]


Load Region File
    [Arguments]    ${REGION_TO_LOAD}
    ${REGION_TO_LOAD_XPATH}=    Replace String    //*[contains(text(), "__FILE_NAME__")]    __FILE_NAME__    ${REGION_TO_LOAD}
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Import Regions")]
    Input Text    ${FILE_FILTER}    ${REGION_TO_LOAD}
    #Sleep    0.3
    Wait Until Element Contains    ${FILE_LIST}   ${REGION_TO_LOAD}
    Wait Until Page Contains Element    ${REGION_TO_LOAD_XPATH}
    Sleep    0.2
    Click Element    ${REGION_TO_LOAD_XPATH}
    Click Element    ${LOAD_REGION_BUTTON}
    Wait Until Page Does Not Contain    File Browser    timeout=20

Load Catalog File
    [Arguments]    ${CATALOG_TO_LOAD}
    ${CATALOG_TO_LOAD_XPATH}=    Replace String    //*[contains(text(), "__FILE_NAME__")]    __FILE_NAME__    ${CATALOG_TO_LOAD}
    Click Element    //*[contains(text(), "File")]
    Click Element    //*[contains(text(), "Import Catalog")]
    Input Text    ${FILE_FILTER}    ${CATALOG_TO_LOAD}
    #Sleep    0.3
    Wait Until Element Contains    ${FILE_LIST}   ${CATALOG_TO_LOAD}
    Wait Until Page Contains Element    ${CATALOG_TO_LOAD_XPATH}
    Sleep    0.2
    Click Element    ${CATALOG_TO_LOAD_XPATH}
    Click Element    ${LOAD_CATALOG_BUTTON}
    Wait Until Page Does Not Contain    File Browser    timeout=20

Verify Region List Table Cell Content
    [Arguments]    ${row_index}    ${column_index}    ${expected_content}
    ${cell}    Get WebElement    css:[data-testid="region-list-table-row-${row_index}"] .cell:nth-child(${column_index})
    Element Should Contain    ${cell}    ${expected_content}



Change Raster Colormap
    [Documentation]    The list scrolls to an item when the item gets the focus. If that happens during the click, CARTA can apply
    ...                another item or none. So the item gets the focus first, and the click waits until the list stops scrolling.
    [Arguments]    ${COLORMAP_NAME}
    ${item}=    Set Variable    //*[contains(@class, "colormap-select-popover")]//a[normalize-space()="${COLORMAP_NAME}"]
    Click Element    ${COLORMAP_DROPDOWN}
    Wait Until Element Is Visible    ${item}
    Set Focus To Element    ${item}
    Wait Until Element Stops Moving    ${item}
    ${expected}=    Get Element Attribute    ${item}//*[contains(@class, "colormap-block")]    style
    Click Element    ${item}
    Wait Until Page Does Not Contain Element    //*[contains(@class, "colormap-select-popover")]
    Wait Until Keyword Succeeds    5s    0.1s    Raster Colormap Should Look Like    ${expected}

Raster Colormap Should Look Like
    [Documentation]    Compare the color bar in the button of the colormap list with the style of an item of the list
    [Arguments]    ${expected}
    ${style}=    Get Element Attribute    //*[@data-testid="colormap-dropdown"]//*[contains(@class, "colormap-block")]    style
    Should Be Equal    ${style}    ${expected}    msg=Wrong raster colormap

Wait Until Element Stops Moving
    [Arguments]    ${locator}
    Wait Until Keyword Succeeds    5s    0.1s    Element Should Not Move    ${locator}

Element Should Not Move
    [Arguments]    ${locator}
    ${element}=    Get WebElement    ${locator}
    ${before}=    Execute Javascript    const r = arguments[0].getBoundingClientRect(); return [r.x, r.y]    ARGUMENTS    ${element}
    Sleep    0.2
    ${after}=    Execute Javascript    const r = arguments[0].getBoundingClientRect(); return [r.x, r.y]    ARGUMENTS    ${element}
    Should Be Equal    ${before}    ${after}    msg=The element is still moving

Create Point Region At Coordinates
    [Documentation]    Create a point region like "Click Element At Coordinates", but release the mouse button only after the region is
    ...                drawn. CARTA creates the region when the button is pressed. If the button is released before the region is drawn,
    ...                CARTA takes it as a click on the image and deselects the region.
    [Arguments]    ${locator}    ${x}    ${y}
    Click Element    ${POINT_REGION_SHORTCUT_BUTTON}
    ${element}=    Get WebElement    ${locator}
    ${selenium}=    Get Library Instance    SeleniumLibrary
    ${mouse}=    Evaluate    selenium.webdriver.ActionChains($selenium.driver)    modules=selenium.webdriver
    Evaluate    $mouse.move_to_element_with_offset($element, int($x), int($y)).click_and_hold().perform()
    TRY
        Sleep    0.2
        Execute Async Javascript    const done = arguments[arguments.length - 1]; requestAnimationFrame(() => requestAnimationFrame(() => done()))
    FINALLY
        ${mouse}=    Evaluate    selenium.webdriver.ActionChains($selenium.driver)    modules=selenium.webdriver
        Evaluate    $mouse.release().perform()
    END

Run carta_backend
    # only the backend gets the private home folder. The environment of this robot process stays as it is
    ${home}=    Set Variable If    $PRIVATE_HOME is None    %{HOME}    ${PRIVATE_HOME}
    Start Process    ${CARTA_PROCESS}    shell=yes    alias=carta    env:HOME=${home}
    Process Should Be Running    handle=carta

Terminate carta_backend
    Terminate Process    handle=carta


Run psrecord
    [Arguments]    ${PSRECORD_OUTPUT_PNG_FILENAME}
    Start Process    psrecord $(pgrep carta_backend) --interval 0.02 --plot ${PSRECORD_OUTPUT_PNG_FILENAME}    shell=yes    alias=psrecord
    Process Should Be Running    handle=psrecord
        
    
Terminate psrecord
    Send Signal To Process    SIGINT    handle=psrecord


Compare Images To Be Identical
   [Arguments]      ${Reference_Image_Path}    ${Test_Image_Path}    ${Allowed_Threshold}
   IF    '${PIXEL_TESTING}' == 'True'
   ${TEMP}=         Replace String     ${IMAGE_COMPARATOR_COMMAND}    __REFERENCE__     ${Reference_Image_Path}
   ${COMMAND}=      Replace String     ${TEMP}    __TEST__     ${Test_Image_Path}
   Log              Executing: ${COMMAND}
   ${RC}            ${OUTPUT}=     Run And Return Rc And Output     ${COMMAND}
   Log              Return Code: ${RC}
   Log              Return Output: ${OUTPUT}
   ${RESULT}        Evaluate    ${OUTPUT} < ${Allowed_Threshold}
   Should be True   ${RESULT}
   ELSE
       Leave Out Pixel Check
   END

Compare Images To Be Different
   [Arguments]      ${Reference_Image_Path}    ${Test_Image_Path}    ${Allowed_Threshold}
   IF    '${PIXEL_TESTING}' == 'True'
   ${TEMP}=         Replace String     ${IMAGE_COMPARATOR_COMMAND}    __REFERENCE__     ${Reference_Image_Path}
   ${COMMAND}=      Replace String     ${TEMP}    __TEST__     ${Test_Image_Path}
   Log              Executing: ${COMMAND}
   ${RC}            ${OUTPUT}=     Run And Return Rc And Output     ${COMMAND}
   Log              Return Code: ${RC}
   Log              Return Output: ${OUTPUT}
   ${RESULT}        Evaluate    ${OUTPUT} > ${Allowed_Threshold}
   Should be True   ${RESULT}
   ELSE
       Leave Out Pixel Check
   END

PNG Images Should Be Different
   [Arguments]      ${Reference_Image_Path}    ${Test_Image_Path}    ${Match_Rate}=99.0
   IF    '${PIXEL_TESTING}' == 'True'
   ${TEMP}=         Replace String     ${IMAGE_RGBA_COMPARATOR_COMMAND}    __REFERENCE__     ${Reference_Image_Path}
   ${TEMP}=         Replace String     ${TEMP}    __MATCH_RATE__     ${Match_Rate}
   ${COMMAND}=      Replace String     ${TEMP}    __TEST__     ${Test_Image_Path}
   Log              Executing: ${COMMAND}
   ${RC}            ${OUTPUT}=     Run And Return Rc And Output      ${COMMAND}
   Log              Return Code: ${RC}
   Log              Return Output: ${OUTPUT}       
   # a crashed script exits with non-zero, and its traceback may contain the word "different"
   Should Be Equal As Integers    ${RC}    0    msg=Image comparison script failed: ${OUTPUT}    values=False
   Should Contain   ${OUTPUT}    different
   ELSE
       Leave Out Pixel Check
   END

PNG Images Should Be Identical
   [Arguments]      ${Reference_Image_Path}    ${Test_Image_Path}    ${Match_Rate}=99.0
   IF    '${PIXEL_TESTING}' == 'True'
   ${TEMP}=         Replace String     ${IMAGE_RGBA_COMPARATOR_COMMAND}    __REFERENCE__     ${Reference_Image_Path}
   ${TEMP}=         Replace String     ${TEMP}    __MATCH_RATE__     ${Match_Rate}
   ${COMMAND}=      Replace String     ${TEMP}    __TEST__     ${Test_Image_Path}
   Log              Executing: ${COMMAND}
   ${RC}            ${OUTPUT}=     Run And Return Rc And Output      ${COMMAND}
   Log              Return Code: ${RC}
   Log              Return Output: ${OUTPUT}       
   Should Contain   ${OUTPUT}    identical
   ELSE
       Leave Out Pixel Check
   END

PNG Pixel XY Should Match RGBA
   [Arguments]      ${Reference_Image_Path}    ${Test_XYRGBA}
   IF    '${PIXEL_TESTING}' == 'True'
   ${TEMP}=         Replace String     ${IMAGE_PIXEL_RGBA_CHECK_COMMAND}    __REFERENCE__     ${Reference_Image_Path}
   ${COMMAND}=      Replace String     ${TEMP}    __TEST__     ${Test_XYRGBA}
   Log              Executing: ${COMMAND}
   ${RC}            ${OUTPUT}=     Run And Return Rc And Output      ${COMMAND}
   Log              Return Code: ${RC}
   Log              Return Output: ${OUTPUT}       
   Should Contain   ${OUTPUT}    identical
   ELSE
       Leave Out Pixel Check
   END


PNG Two Pixels Should Have Matched RGBA
   [Arguments]      ${Reference_Image_Path}    ${Test_P1P2RGBA}
   IF    '${PIXEL_TESTING}' == 'True'
   ${TEMP}=         Replace String     ${IMAGE_TWO_PIXELS_RGBA_CHECK_COMMAND}    __REFERENCE__     ${Reference_Image_Path}
   ${COMMAND}=      Replace String     ${TEMP}    __TEST__     ${Test_P1P2RGBA}
   Log              Executing: ${COMMAND}
   ${RC}            ${OUTPUT}=     Run And Return Rc And Output      ${COMMAND}
   Log              Return Code: ${RC}
   Log              Return Output: ${OUTPUT}       
   Should Contain   ${OUTPUT}    identical
   ELSE
       Leave Out Pixel Check
   END

PNG Two Pixels Should Not Have Matched RGBA
   [Arguments]      ${Reference_Image_Path}    ${Test_P1P2RGBA}
   IF    '${PIXEL_TESTING}' == 'True'
   ${TEMP}=         Replace String     ${IMAGE_TWO_PIXELS_RGBA_CHECK_COMMAND}    __REFERENCE__     ${Reference_Image_Path}
   ${COMMAND}=      Replace String     ${TEMP}    __TEST__     ${Test_P1P2RGBA}
   Log              Executing: ${COMMAND}
   ${RC}            ${OUTPUT}=     Run And Return Rc And Output      ${COMMAND}
   Log              Return Code: ${RC}
   Log              Return Output: ${OUTPUT}       
   # a crashed script exits with non-zero, and its traceback may contain the word "different"
   Should Be Equal As Integers    ${RC}    0    msg=Image comparison script failed: ${OUTPUT}    values=False
   Should Contain   ${OUTPUT}    different
   ELSE
       Leave Out Pixel Check
   END

OCR Test
   [Arguments]      ${Reference_Image_Path}    ${Test_Input}
   IF    '${PIXEL_TESTING}' == 'True'
   # runs utilities/ocr.py in-process so the easyocr model is loaded only once per suite
   Log              Executing OCR check: ${Reference_Image_Path} ${Test_Input}
   ${OUTPUT}=       Run OCR Check    ${Reference_Image_Path} ${Test_Input}
   Log              Return Output: ${OUTPUT}
   Should Contain   ${OUTPUT}    Identical
   ELSE
       Leave Out Pixel Check
   END


Clear Input Field
    [Arguments]    ${INPUT_FIELD}
    # select the whole value and delete it with one real key press, so the app sees a normal edit.
    # Focusing this field blurs the previous one, and the app's re-render can put the value back,
    # so retry a few times.
    ${element}=    Get WebElement    ${INPUT_FIELD}
    FOR    ${attempt}    IN RANGE    3
        Execute Javascript    arguments[0].focus(); arguments[0].select();    ARGUMENTS    ${element}
        Press Keys    None    DELETE
        ${value}=    Get Value    ${element}
        IF    not $value    BREAK
    END
    # fall back to the old word-by-word deletion if anything is left
    IF    $value
        FOR    ${i}    IN RANGE    6
            Double Click Element    ${INPUT_FIELD}
            Press Keys    None    DELETE
        END
    END


Dismiss Toast
    [Documentation]    Wait for a toast with the given message, close it via its close button
    ...                instead of waiting out its auto-dismiss timeout (3 s), and wait until it is gone.
    [Arguments]    ${message}    ${appear_timeout}=10
    Wait Until Page Contains    ${message}    timeout=${appear_timeout}
    # the toast may auto-dismiss between locating and clicking the button, so ignore click errors
    Run Keyword And Ignore Error    Click Element    //*[@role="alert" and normalize-space(.)="${message}"]/following-sibling::*//button[@aria-label="Close"]
    Wait Until Page Does Not Contain    ${message}    timeout=10

Test Workspace Snapshot
    [Arguments]    ${tolerance}=99.99
    Click Element At Coordinates    data:testid:online-data-query-dialog-button    30    0
    ${key_workspace}=    Generate Random String    8
    Wait Until Page Is Ready For Screenshot
    Capture Stable Page Screenshot    workspace_before_${key_workspace}.png
    # save the current workspace with a unique name
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Save Workspace']
    Input Text    //input[@placeholder="Enter workspace name"]    tmp_${key_workspace}
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Save']
    Sleep    0.2
    Dismiss Toast    Workspace saved
    # configure layout to default
    Click Element    //*[normalize-space(text())='View']
    Click Element    //*[normalize-space(text())='Layout']
    Mouse Over    //*[normalize-space(text())='Default']
    Click Element    //*[normalize-space(text())='Apply']
    Click Element    data:testid:layout-dialog-header-close-button
    # restore workspace
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Open Workspace']    
    Wait Until Element Contains    //*[@id="root"]/div/div[10]/div/div[1]/div[3]/div/div[2]/div[1]/div[1]/div[2]    tmp_${key_workspace}
    Input Text    //*[@id="root"]/div/div[10]/div/div[1]/div[3]/div/div[2]/div[2]/input    tmp_${key_workspace}
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Open']
    # the progress dialog may not be open yet, so wait for the final message instead
    Dismiss Toast    Workspace loaded    appear_timeout=60
    Click Element At Coordinates    data:testid:online-data-query-dialog-button    30    0
    Wait Until Page Is Ready For Screenshot
    # the last tiles and plots may still be rendered, so give the page some time to look as before
    FOR    ${attempt}    IN RANGE    10
        Capture Page Screenshot    workspace_after_${key_workspace}.png
        ${is_same}=    Run Keyword And Return Status    PNG Images Should Be Identical    workspace_before_${key_workspace}.png    workspace_after_${key_workspace}.png    ${tolerance}
        IF    ${is_same}    BREAK
        Sleep    0.5
    END
    # remove saved workspace
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Open Workspace']
    Input Text    //*[@id="root"]/div/div[10]/div/div[1]/div[3]/div/div[2]/div[2]/input    tmp_${key_workspace}
    # the dialog moves while it opens
    Wait Until Element Stops Moving    //*[normalize-space(text())='tmp_${key_workspace}']
    Click Element    //*[normalize-space(text())='tmp_${key_workspace}']
    Sleep    0.2
    Click Element    //*[@id="root"]/div/div[10]/div/div[1]/div[3]/div/div[3]/div/a[1]
    Wait Until Page Contains    Delete the workspace
    # the alert moves while it opens
    Wait Until Element Stops Moving    //*[normalize-space(text())='OK']
    Click Element    //*[normalize-space(text())='OK']
    # the alert covers the close button until it is gone
    Wait Until Page Does Not Contain Element    css:.bp6-alert
    Click Element    data:testid:workspace-dialog-header-close-button
    PNG Images Should Be Identical    workspace_before_${key_workspace}.png    workspace_after_${key_workspace}.png    ${tolerance}
    Remove Files    workspace_before_${key_workspace}.png    workspace_after_${key_workspace}.png


Wait Until Page Is Ready For Screenshot
    [Documentation]    Wait until the spectral profiles and the image are complete. The title of the spectral profiler shows the progress, such
    ...                as "[63%/100% complete]". The size of the image is shown over the viewer for a while after it changes, and then fades out.
    Wait Until Page Does Not Contain    % complete]    timeout=90
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=30
    Wait Until Keyword Succeeds    10s    0.1s    Image Size Should Be Hidden

Capture Stable Page Screenshot
    [Documentation]    Capture the page until two screenshots in a row are the same, so that nothing is still being rendered.
    [Arguments]    ${name}
    ${path}=    Capture Page Screenshot    ${name}
    FOR    ${attempt}    IN RANGE    10
        ${previous}=    Get Binary File    ${path}
        Sleep    0.3
        Capture Page Screenshot    ${name}
        ${current}=    Get Binary File    ${path}
        IF    $previous == $current    BREAK
    END

Image Size Should Be Hidden
    ${is_hidden}=    Execute Javascript    return [...document.querySelectorAll('.image-ratio-popup')].every(x => getComputedStyle(x).opacity === '0')
    Should Be True    ${is_hidden}


Copy Workspace Snapshot JSON
    [Arguments]    ${key_workspace}
    # copy from snapshot folder to .carta/config/workspaces in the home folder that the backend uses
    ${home}=    Set Variable If    $PRIVATE_HOME is None    %{HOME}    ${PRIVATE_HOME}
    ${snapshot_path}=    Set Variable    ${home}/.carta/config/workspaces/tmp_${key_workspace}
    Copy File    ${SNAPSHOT_FOLDER}/${key_workspace}    ${snapshot_path}


Load Workspace
    [Arguments]    ${key_workspace}
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Open Workspace']
    Wait Until Element Contains    //*[@id="root"]/div/div[10]/div/div[1]/div[3]/div/div[2]/div[1]/div[1]/div[2]    tmp_${key_workspace}
    Input Text    //*[@id="root"]/div/div[10]/div/div[1]/div[3]/div/div[2]/div[2]/input    tmp_${key_workspace}
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Open']
    # the progress dialog may not be open yet, so wait for the final message instead
    Dismiss Toast    Workspace loaded    appear_timeout=60
    Click Element At Coordinates    data:testid:online-data-query-dialog-button    30    0


Delete Workspace
    [Arguments]    ${key_workspace}
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Open Workspace']
    Input Text    //*[@id="root"]/div/div[10]/div/div[1]/div[3]/div/div[2]/div[2]/input    tmp_${key_workspace}
    # the dialog moves while it opens
    Wait Until Element Stops Moving    //*[normalize-space(text())='tmp_${key_workspace}']
    Click Element    //*[normalize-space(text())='tmp_${key_workspace}']
    Sleep    0.2
    Click Element    //*[@id="root"]/div/div[10]/div/div[1]/div[3]/div/div[3]/div/a[1]
    Wait Until Page Contains    Delete the workspace
    # the alert moves while it opens
    Wait Until Element Stops Moving    //*[normalize-space(text())='OK']
    Click Element    //*[normalize-space(text())='OK']
    # the alert covers the close button until it is gone
    Wait Until Page Does Not Contain Element    css:.bp6-alert
    Click Element    data:testid:workspace-dialog-header-close-button


Use Private Preferences
    [Documentation]    Let CARTA use a new home folder. Its preferences are the defaults of CARTA, or with "is_common" the ones that most
    ...                tests expect: all extra statistics are enabled, and the files are sorted by name.
    [Arguments]    ${is_common}=${False}
    Skip If    '${PACKAGE_TESTING}' != 'False'    The backend is started manually, so it uses the shared preferences.
    ${private_home}=    Evaluate    tempfile.mkdtemp(prefix='carta_e2e_home_')    modules=tempfile
    Set Test Variable    ${PRIVATE_HOME}    ${private_home}
    # the types of the extra statistics: 19 Median, 20 MedAbsDevMed, 21 Quartile, 22 Q1, 23 Q3
    ${common}=    Set Variable If    ${is_common}    , "fileSortingString": "+filename", "statistics": [19, 22, 23, 21, 20]    ${EMPTY}
    Create File    ${PRIVATE_HOME}/.carta/config/preferences.json
    ...    {"version": 2, "telemetryConsentShown": true, "telemetryMode": "none"${common}}

Remove Private Preferences
    [Documentation]    "Kill carta_backend And Close Browser" calls this keyword as well. Removing the folder twice does nothing.
    IF    $PRIVATE_HOME    Remove Directory    ${PRIVATE_HOME}    recursive=True

Remove Saved Workspace
    [Documentation]    Remove a workspace of a test with a manually started backend. Otherwise it is in the private home folder.
    [Arguments]    ${key_workspace}
    IF    $PRIVATE_HOME is None    Remove File    %{HOME}/.carta/config/workspaces/tmp_${key_workspace}*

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


Use Private Download Folder
    [Documentation]    Download to a new folder, since several suites and the user can use the shared one at the same time.
    ${folder}=    Evaluate    tempfile.mkdtemp(prefix='carta_e2e_download_')    modules=tempfile
    Set Suite Variable    ${PRIVATE_DOWNLOAD_FOLDER}    ${folder}
    Set Suite Variable    ${DOWNLOAD_FOLDER}    ${folder}

Remove Private Download Folder
    IF    $PRIVATE_DOWNLOAD_FOLDER    Remove Directory    ${PRIVATE_DOWNLOAD_FOLDER}    recursive=True

Number Of Downloads Should Be
    [Arguments]    ${expected}    ${pattern}
    @{files}=    List Files In Directory    ${DOWNLOAD_FOLDER}    pattern=${pattern}
    Length Should Be    ${files}    ${expected}
    RETURN    ${files}

Set Region Properties In Image Coordinate
    [Documentation]    Fill in the open region dialog and close it. Pass each property as "placeholder=value".
    [Arguments]    @{properties}
    ${dialog}=    Set Variable    //*[@data-testid="region-dialog"]
    Click Element    ${dialog}//*[contains(text(), "Image")]
    FOR    ${property}    IN    @{properties}
        ${name}    ${value}=    Split String    ${property}    =
        Press Keys    ${dialog}//input[@placeholder="${name}"]    DELETE
        Input Text    ${dialog}//input[@placeholder="${name}"]    ${value}
    END
    # click the radio button again to apply the last change
    Click Element    ${dialog}//*[contains(text(), "Image")]
    Click Element    data:testid:region-dialog-header-close-button

Move Cursor On Image
    [Documentation]    Move the mouse on the image. The offset is from the center of the viewer in screen pixels.
    [Arguments]    ${x_offset}    ${y_offset}    ${expected_position}
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, ${x_offset}, ${y_offset})
    Wait Until Element Contains    ${VIEWER_CURSOR_INFO_BAR}    ${expected_position}

Double Click Element At Offset
    [Arguments]    ${locator}    ${x_offset}    ${y_offset}
    Perform Mouse Actions    ${locator}    .move_to_element_with_offset($element, ${x_offset}, ${y_offset}).double_click()

Perform Mouse Actions
    [Documentation]    Perform a chain of Selenium actions. The chain can use the element as $element.
    [Arguments]    ${locator}    ${actions}
    ${element}=    Get WebElement    ${locator}
    ${driver}=    Evaluate    $element.parent
    Evaluate    selenium.webdriver.ActionChains($driver)${actions}.perform()    modules=selenium.webdriver

Get Modifier Key
    ${key}=    Evaluate    selenium.webdriver.Keys.COMMAND if sys.platform == 'darwin' else selenium.webdriver.Keys.CONTROL    modules=sys,selenium.webdriver
    RETURN    ${key}

Hover Over Image
    [Documentation]    Move the mouse to an offset from the center of the image in screen pixels.
    [Arguments]    ${x}    ${y}    ${stage}=${STAGE}
    # the last step is short, so that the position is updated
    Perform Mouse Actions    ${stage}    .move_to_element_with_offset($element, ${{${x} - 5}}, ${y}).move_by_offset(5, 0)
    Sleep    0.4

Click Toolbar Button
    [Documentation]    The toolbar is visible when the mouse is over the image.
    [Arguments]    ${id}
    Hover Over Image    0    0
    Click Element    data:testid:${id}
    Sleep    0.3

Create Point Region
    [Arguments]    ${x}    ${y}
    Create Point Region At Coordinates    ${VIEWER_DIV}    0    0
    Double Click Element    ${VIEWER_DIV}
    Set Region Properties In Image Coordinate    X Coordinate=${x}    Y Coordinate=${y}
    Move Mouse Off The Plots

Move Mouse Off The Plots
    [Documentation]    With the mouse on a plot, the widget shows the cursor of the plot instead of the region.
    Mouse Over    data:testid:image-view-header-title

Create Polyline Region
    [Documentation]    Create a polyline region with three points. The offsets are from the center of the viewer in screen pixels.
    [Arguments]    @{offsets}
    Click Element    ${POLYLINE_REGION_SHORTCUT_BUTTON}
    FOR    ${x_offset}    ${y_offset}    IN    @{offsets}
        Click Element At Coordinates    ${VIEWER_DIV}    ${x_offset}    ${y_offset}
    END
    # a double click completes the region
    Double Click Element At Offset    ${VIEWER_DIV}    ${offsets}[-2]    ${offsets}[-1]
    Move Mouse Off The Plots

Create Line Region
    [Documentation]    Create a line region with the given start and end in pixels of the image.
    [Arguments]    ${x_start}    ${y_start}    ${x_end}    ${y_end}
    Click Element    ${LINE_REGION_SHORTCUT_BUTTON}
    # the start is not at the center, where another region can be
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, 60, 90).click_and_hold().move_by_offset(50, 30).move_by_offset(50, 30).release()
    Double Click Element At Offset    ${VIEWER_DIV}    110    120
    Set Line Coordinates    ${x_start}    ${y_start}    ${x_end}    ${y_end}

Set Line Coordinates
    [Documentation]    Fill in the start and the end in the open region dialog of a line, and close it.
    [Arguments]    ${x_start}    ${y_start}    ${x_end}    ${y_end}
    ${dialog}=    Set Variable    //*[@data-testid="region-dialog"]
    Click Element    ${dialog}//*[contains(text(), "Image")]
    FOR    ${name}    ${index}    ${value}    IN
    ...    X    1    ${x_start}    Y    1    ${y_start}    X    2    ${x_end}    Y    2    ${y_end}
        ${field}=    Set Variable    (${dialog}//input[@placeholder="${name} Coordinate"])[${index}]
        Clear Input Field    ${field}
        Press Keys    None    ${value}    TAB
    END
    Click Element    data:testid:region-dialog-header-close-button
    Move Mouse Off The Plots

Open Region Dialog From Region List
    [Arguments]    ${row}
    Click Element    //*[contains(text(), "Region List")]
    Double Click Element    data:testid:region-list-table-row-${row}
    Wait Until Page Contains Element    data:testid:region-dialog-delete-button

Export Spatial Profiles
    [Documentation]    Export the data of the plot. Return the lines of each file with the first line as the key, such as
    ...                "image_IQU.fits X profile".
    [Arguments]    ${widget}=0    ${n_files}=1
    Empty Directory    ${DOWNLOAD_FOLDER}
    # the toolbar shows up when the mouse is on the plot
    Mouse Over    css:[data-testid="spatial-profiler-${widget}-content"] .annotation-stage
    Click Element    css:[data-testid="spatial-profiler-${widget}-content"] .profiler-toolbar [data-icon="th"]
    Mouse Over    data:testid:spatial-profiler-${widget}-header-title
    ${files}=    Wait Until Keyword Succeeds    10s    0.2s    Number Of Downloads Should Be    ${n_files}    *.tsv
    &{profiles}=    Create Dictionary
    FOR    ${file}    IN    @{files}
        ${content}=    Get File    ${DOWNLOAD_FOLDER}/${file}
        @{lines}=    Split To Lines    ${content}
        ${title}=    Evaluate    $lines[0][2:]
        # the file name has the same name and the time
        ${file_name}=    Evaluate    $title.replace(' ', '-')
        Should Match    ${file}    ${file_name}-20??-??-??-??-??-??*.tsv
        Set To Dictionary    ${profiles}    ${title}=${lines}
    END
    Length Should Be    ${profiles}    ${n_files}
    RETURN    ${profiles}

Get Exported Data
    [Documentation]    Return the data of a file as a list of (x, y).
    [Arguments]    ${profiles}    ${title}
    Dictionary Should Contain Key    ${profiles}    ${title}
    ${data}=    Evaluate    [tuple(float(value) for value in line.split('\\t')) for line in $profiles[$title] if not line.startswith('#')]
    RETURN    ${data}

Show Widget
    [Documentation]    The title is replaced when a workspace or a layout is applied, so the click is repeated if that happens in between.
    [Arguments]    ${id}
    Wait Until Keyword Succeeds    5x    0.3s    Click Element    data:testid:${id}-header-title

Create Rectangle Region
    [Arguments]    ${x}    ${y}    ${width}    ${height}
    Click Element    ${RECTANGLE_REGION_SHORTCUT_BUTTON}
    # not at the center, where another region would be selected instead
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, -150, -160).click_and_hold().move_by_offset(30, 20).move_by_offset(30, 20).release()
    Double Click Element At Offset    ${VIEWER_DIV}    -120    -140
    Fill Region Fields    X Coordinate=${x}    Y Coordinate=${y}    Width=${width}    Height=${height}

Fill Region Fields
    [Arguments]    @{fields}
    Set Region Properties In Image Coordinate    @{fields}
    Move Mouse Off The Plots

Select First Image
    [Documentation]    Make the first image active, since a generated image is the active one after it is made.
    Show Widget    layer-list-0
    Click Element    ${IMAGE_LIST_FIRST_IMAGE_NAME}

Select Image In List
    [Documentation]    Make an image active. The index of the first image is 0.
    [Arguments]    ${index}
    Show Widget    layer-list-0
    Click Element    data:testid:image-list-${index}-image-name

Matching Should Be
    [Documentation]    Check the buttons in the image list. An argument is the name of the button and the states of all images, such as
    ...                "XY=reference,matched,-". The states are "reference", "matched", "disabled" and "-".
    [Arguments]    @{expected}
    Show Widget    layer-list-0
    Wait Until Keyword Succeeds    5s    0.2s    Matching Buttons Should Be    @{expected}

Matching Buttons Should Be
    [Arguments]    @{expected}
    FOR    ${item}    IN    @{expected}
        ${button}    ${states}=    Split String    ${item}    =
        ${states}=    Split String    ${states}    ,
        ${elements}=    Get WebElements    css:[data-testid^="image-list-"][data-testid$="-matching-${button.lower()}"]
        @{actual}=    Create List
        FOR    ${element}    IN    @{elements}
            ${class}=    Get Element Attribute    ${element}    class
            # the frame around the button "T" shows the active image, which is no reference
            ${state}=    Evaluate    'disabled' if 'bp6-disabled' in $class else 'matched' if 'bp6-intent-success' in $class else 'reference' if 'outlined' in $class and $button != 'T' else '-'
            Append To List    ${actual}    ${state}
        END
        Should Be Equal    ${actual}    ${states}    msg=The buttons "${button}" are wrong
    END

Click Matching Button
    [Documentation]    Click a button in the image list. The tooltip of another one can cover it, so wait until there is none.
    [Arguments]    ${index}    ${button}
    Show Widget    layer-list-0
    Wait Until Page Does Not Contain Element    css:.bp6-tooltip
    Click Element    data:testid:image-list-${index}-matching-${button.lower()}

Open Cursor Info
    [Documentation]    Show the widget in place of the render configuration. The drag has no effect if a dialog is still closing.
    Wait Until Keyword Succeeds    3x    0.5s    Drag Cursor Info To Render Configuration

Drag Cursor Info To Render Configuration
    Drag And Drop    ${CURSOR_INFO_WIDGET_BUTTON}    data:testid:render-config-0-header-title
    Wait Until Page Contains Element    data:testid:cursor-info-0-header-title    timeout=5

Region Should Be
    [Documentation]    Compare the region of the active image. The length and the angle have a lower precision, since the scale is not
    ...                the same in the whole image.
    [Arguments]    ${x}    ${y}    ${width}    ${height}    ${angle}
    Open Region Dialog From Region List    2
    ${dialog}=    Set Variable    //*[@data-testid="region-dialog"]
    Click Element    ${dialog}//*[contains(text(), "Image")]
    ${actual_x}=    Get Value    (${dialog}//input[@placeholder="X Coordinate"])[1]
    ${actual_y}=    Get Value    (${dialog}//input[@placeholder="Y Coordinate"])[1]
    ${actual_width}=    Get Value    ${dialog}//input[@placeholder="Width"]
    ${actual_height}=    Get Value    ${dialog}//input[@placeholder="Height"]
    ${actual_angle}=    Get Value    ${dialog}//input[@placeholder="P.A."]
    Click Element    data:testid:region-dialog-header-close-button
    Values Should Match    ${{[$actual_x, $actual_y]}}    ${{[$x, $y]}}    0.01
    Values Should Match    ${{[$actual_width, $actual_height, $actual_angle]}}    ${{[$width, $height, $angle]}}    0.1

Setup Load Image Test
    [Documentation]    The file browser remembers its folder and filter type in the home folder, so the tests use their own one.
    Use Private Preferences
    ${folder}=    Evaluate    os.path.realpath(tempfile.mkdtemp(prefix='carta_e2e_images_'))    modules=tempfile,os
    Set Test Variable    ${TEST_FOLDER}    ${folder}
    Setup carta_backend And Open Browser To CARTA

Teardown Load Image Test
    Kill carta_backend And Close Browser
    IF    $TEST_FOLDER    Remove Directory    ${TEST_FOLDER}    recursive=True
    Remove Private Preferences

Open File Browser
    [Documentation]    The menu item is "Open Image" or "Append Image".
    [Arguments]    ${item}
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='${item}']
    Wait Until Page Contains Element    ${FILE_LIST}
    Sleep    0.5

Go To Folder In File Browser
    [Documentation]    Enter the path of a folder.
    [Arguments]    ${folder}
    Click Element    css:.file-browser-dialog .edit-path-button
    ${input}=    Set Variable    css:.file-browser-dialog .directory-path-input input
    Clear Input Field    ${input}
    Press Keys    None    ${folder}    RETURN
    Wait Until Page Does Not Contain Element    ${input}
    Sleep    0.5

Folder In File Browser Should Be
    [Arguments]    ${folder}
    ${breadcrumbs}=    Set Variable    css:.file-browser-dialog .path-breadcrumbs
    Wait Until Element Contains    ${breadcrumbs}    ${{os.path.basename($folder)}}
    Click Element    css:.file-browser-dialog .edit-path-button
    ${path}=    Get Element Attribute    css:.file-browser-dialog .directory-path-input input    value
    Click Element    css:.file-browser-dialog .edit-path-button
    Should Be Equal    ${path}    ${folder}

Select Files
    [Documentation]    Filter the file list, and select files. The key is held for all files after the first one: MODIFIER is the command key
    ...                on macOS or the control key.
    [Arguments]    ${filter}    @{names}    ${key}=MODIFIER
    ${modifier}=    Evaluate    ('COMMAND' if sys.platform == 'darwin' else 'CTRL') if $key == 'MODIFIER' else $key    modules=sys
    Filter Files    ${filter}
    # the filter is applied after 0.5 seconds
    Sleep    0.8
    FOR    ${index}    ${name}    IN ENUMERATE    @{names}
        Click Element    ${{$FILE_LIST_ENTRY.replace('NAME', $name)}}    modifier=${{$modifier if $index else False}}
    END
    Sleep    0.5

Filter Files
    [Arguments]    ${filter}    ${input}=${FILE_FILTER}
    # letters can get lost if the file browser is drawn again at the same time
    Wait Until Keyword Succeeds    5x    0.2s    Fill File Filter    ${input}    ${filter}

Fill File Filter
    [Arguments]    ${input}    ${filter}
    Clear Input Field    ${input}
    Input Text    ${input}    ${filter}
    ${value}=    Get Value    ${input}
    Should Be Equal    ${value}    ${filter}

File Browser Buttons Should Be
    [Documentation]    Check the buttons that load the selected files. "(off)" follows the text of a disabled button.
    [Arguments]    @{expected}
    Wait Until Keyword Succeeds    5s    0.2s    File Browser Buttons Should Be Now    @{expected}

File Browser Buttons Should Be Now
    [Arguments]    @{expected}
    ${buttons}=    Get WebElements    css:.file-browser-dialog .bp6-dialog-footer a
    ${actual}=    Evaluate    [button.text + (' (off)' if 'bp6-disabled' in button.get_attribute('class') else '') for button in $buttons]
    Should Be Equal    ${actual}    ${expected}

Click File Browser Button
    [Documentation]    Load the selected files, and wait until the file browser is closed.
    [Arguments]    ${text}
    Wait Until Page Contains Element    //*[contains(@class, "file-browser-dialog")]//a[normalize-space()="${text}" and not(contains(@class, "bp6-disabled"))]
    Click Element    //*[contains(@class, "file-browser-dialog")]//a[normalize-space()="${text}"]
    Wait Until File Browser Is Closed

Wait Until File Browser Is Closed
    Wait Until Page Does Not Contain Element    css:.file-browser-dialog    timeout=20
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=20

Save Image
    [Documentation]    Save the image with the settings in the open file browser.
    [Arguments]    ${name}
    Fill Name Of File    ${name}
    Click Element    ${SAVE_BUTTON}
    Dismiss Toast    ${name} saved.
    Wait Until File Browser Is Closed

Fill Name Of File
    [Arguments]    ${name}
    Clear Input Field    ${NAME_OF_FILE}
    Input Text    ${NAME_OF_FILE}    ${name}

Images Should Be
    [Documentation]    Check the names in the image list, and which image is active.
    [Arguments]    @{names}    ${active}
    Wait Until Keyword Succeeds    10s    0.2s    Images Should Be Now    ${names}
    Wait Until Keyword Succeeds    5s    0.2s    Element Text Should Be    ${VIEWER_TAB_TITLE}    ${active}

Images Should Be Now
    [Arguments]    ${names}
    Show Widget    layer-list-0
    ${elements}=    Get WebElements    css:[data-testid^="image-list-"][data-testid$="-image-name"]
    ${actual}=    Evaluate    [element.text for element in $elements]
    Should Be Equal    ${actual}    ${names}

Get Cursor Values
    [Documentation]    Move the mouse to three places on the active image. Return their positions in the image and the values. The image
    ...                viewer only shows this image then, so that the positions are the same for all images of the same size.
    ${mode}=    Get Element Attribute    ${MULTIPANEL_VIEW_SWITCH}    title
    IF    $mode == 'Switch to single panel'
        Click Element    ${MULTIPANEL_VIEW_SWITCH}
        Sleep    0.5
    END
    @{positions}=    Create List
    @{values}=    Create List
    # as fractions of the size of the image panel, from its center
    FOR    ${x}    ${y}    IN    0.07    0.03    -0.09    0.13    0.16    0.08
        ${position}    ${value}=    Wait Until Keyword Succeeds    10s    0.2s    Get Cursor Value    ${x}    ${y}    ${positions}
        Append To List    ${positions}    ${position}
        Append To List    ${values}    ${value}
    END
    RETURN    ${positions}    ${values}

Get Cursor Value
    [Documentation]    Move the mouse, and return the position and the value that are shown. The keyword fails if they are not updated yet:
    ...                "*" follows an old value, and an old position is in the list of the previous ones.
    [Arguments]    ${x}    ${y}    ${previous}
    # the last step is short, so that the position is updated
    Perform Mouse Actions    css:#image-panel-0-0 .region-stage
    ...    .move_to_element_with_offset($element, int(${x} * $element.size['width']) - 5, int(${y} * $element.size['height'])).move_by_offset(5, 0)
    Sleep    0.3
    ${text}=    Get Text    ${VIEWER_CURSOR_INFO_BAR}
    ${groups}=    Evaluate    re.search(r'Image: \\((\\d+), (\\d+)\\);\\s*(?:Value:\\s*)?(\\S+)(?=\\s|$)', $text).groups()    modules=re
    Should Not Contain    ${groups}[2]    *
    ${position}=    Evaluate    (int($groups[0]), int($groups[1]))
    Should Not Contain    ${previous}    ${position}
    RETURN    ${position}    ${{float($groups[2])}}

Cursor Values Should Be
    [Documentation]    Compare the values of the active image with a numpy expression, such as "a[0] + b" with the files "a=cube.fits" and
    ...                "b=image.fits[1]". See the keyword "Get Values At Positions" of FitsLibrary.py, which the suite has to import.
    [Arguments]    ${expression}    ${folder}=${INITIAL_IMAGE_FOLDER}    ${tolerance}=1e-5    &{files}
    ${files}=    Evaluate    {name: $folder + '/' + file for name, file in $files.items()}
    ${positions}    ${values}=    Get Cursor Values
    ${expected}=    Get Values At Positions    ${positions}    ${expression}    &{files}
    Numbers Should Be Close    ${values}    ${expected}    ${tolerance}

Alert Should Be
    [Documentation]    Wait for an alert that contains the message, and close it.
    [Arguments]    ${message}
    ${alert}=    Set Variable    css:.bp6-alert .bp6-alert-contents
    Wait Until Element Contains    ${alert}    ${message}
    Click Element    css:.bp6-alert .bp6-alert-footer button
    Wait Until Page Does Not Contain Element    ${alert}

Go To Next Polarization
    [Documentation]    Make the cube active, and click the next button of the animator.
    [Arguments]    ${clicks}
    Select First Image
    Show Widget    animator-0
    Click Element    ${ANIMATOR_POLARIZATION_RADIO_BUTTON}
    Repeat Keyword    ${clicks}    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10

Get Expected Values
    [Arguments]    ${file}    ${expression}    ${folder}=${INITIAL_IMAGE_FOLDER}
    ${values}=    Get Values In Image    ${folder}/${file}    ${expression}
    RETURN    ${values}

Fill Input Field
    [Arguments]    ${input}    ${value}
    Scroll Element Into View    ${input}
    Clear Input Field    ${input}
    Press Keys    None    ${value}    TAB

Get Profile Of Active Image
    [Documentation]    Export the "X" or "Y" profile of the selected point region, and return the values.
    [Arguments]    ${axis}
    ${name}=    Get Text    ${VIEWER_TAB_TITLE}
    ${profiles}=    Export Spatial Profiles    widget=${{{'X': 0, 'Y': 1}[$axis]}}
    ${data}=    Get Exported Data    ${profiles}    ${name} ${axis} profile
    Should Be Equal    ${{[x for x, y in $data]}}    ${{[float(i) for i in range(len($data))]}}
    RETURN    ${{[y for x, y in $data]}}

Profile Of Active Image Should Be
    [Arguments]    ${axis}    ${expected}    ${tolerance}
    ${values}=    Get Profile Of Active Image    ${axis}
    Values Should Match    ${values}    ${expected}    ${tolerance}

Get Header Of Active Image
    [Documentation]    Return the header of the active image as a dictionary.
    Click Element    ${FILE_HEADER_DIALOG_BUTTON}
    Wait Until Element Contains    ${FILE_INFO_TEXT}    NAXIS1
    # only the visible part of the list is in the page
    ${list}=    Get WebElement    ${FILE_INFO_TEXT}
    &{header}=    Create Dictionary
    FOR    ${page}    IN RANGE    5
        Execute Javascript    arguments[0].scrollTop = ${page} * 0.8 * arguments[0].clientHeight    ARGUMENTS    ${list}
        Sleep    0.2
        ${text}=    Get Text    ${list}
        ${entries}=    Evaluate    {line.split(' = ')[0].strip(): line.split(' = ')[1].split(' / ')[0].strip() for line in $text.splitlines() if ' = ' in line}
        Set To Dictionary    ${header}    &{entries}
    END
    Click Element    ${FILE_HEADER_DIALOG_CLOSE_BUTTON}
    RETURN    ${header}

Header Of Active Image Should Be
    [Documentation]    Check the entries that are given as "name=value".
    [Arguments]    &{expected}
    ${header}=    Get Header Of Active Image
    FOR    ${name}    ${value}    IN    &{expected}
        Dictionary Should Contain Key    ${header}    ${name}
        ${is_number}=    Evaluate    str($value).lstrip('-')[:1].isdigit()
        IF    ${is_number}
            Should Be True    math.isclose(float($header[$name]), float($value), rel_tol=1e-6, abs_tol=1e-9)    msg=${name} is ${header}[${name}] instead of ${value}
        ELSE
            Should Be Equal    ${header}[${name}]    ${value}    msg=${name} is wrong
        END
    END

Setup Generated Image Test
    [Documentation]    The images that the test generates are in the private folder TEST_FOLDER.
    Setup Load Image Test
    Set Test Variable    ${IS_FOLDER_OPEN}    ${False}

Load Generated Image
    [Documentation]    Load an image from the private folder.
    [Arguments]    ${name}    ${item}=Open Image    ${button}=Load
    ${is_open}=    Run Keyword And Return Status    Page Should Contain Element    ${FILE_LIST}
    IF    not ${is_open}    Open File Browser    ${item}
    # the file browser remembers the folder
    IF    not ${IS_FOLDER_OPEN}    Go To Folder In File Browser    ${TEST_FOLDER}
    Set Test Variable    ${IS_FOLDER_OPEN}    ${True}
    Select Files    ${name}    ${name}
    Click File Browser Button    ${button}
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    ${name}

Open Spectral Profiler
    [Documentation]    Open a spectral profiler and its settings. The widget shows the profile at the cursor, so the mouse is moved to the image
    ...                first. The statistic of a region, such as "fluxdensity", is selected before the settings cover it.
    [Arguments]    ${statistic}=${None}
    Move Cursor To Edge Of Image
    Click Element    id:SpectralProfilerButton
    Wait Until Page Contains Element    ${SPECTRAL_PROFILER_PLOT}
    IF    $statistic
        Click Element    data:testid:spectral-profiler-statistic-dropdown
        Click Element    data:testid:spectral-profiler-statistic-dropdown-${statistic}
    END
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Wait Until Page Contains Element    data:testid:spectral-profiler-coordinate-dropdown
    # the image has to stay free for "Move Cursor To Edge Of Image"
    Drag And Drop By Offset    data:testid:spectral-profiler-0-floating-settings-0-header-title    560    0

Move Dialog To Height
    [Documentation]    Drag a dialog by its title, so that the title is at the height y in the window. The place where a dialog opens
    ...                depends on its size and the size of the window.
    [Arguments]    ${title}    ${y}    ${x_offset}=0
    ${current}=    Get Vertical Position    ${title}
    Drag And Drop By Offset    ${title}    ${x_offset}    ${{int($y) - int($current)}}

Move Cursor To Edge Of Image
    [Documentation]    Move the mouse to the upper edge of the image, which is not covered by a spectral profiler, until its value is shown.
    Wait Until Keyword Succeeds    10s    0.2s    Cursor Should Be At Edge Of Image

Cursor Should Be At Edge Of Image
    # the position is updated after a small step
    Perform Mouse Actions    ${VIEWER_DIV}    .move_to_element_with_offset($element, -10, -184).move_by_offset(5, 0)
    Sleep    0.3
    Element Should Not Contain    ${VIEWER_CURSOR_INFO_BAR}    NaN

Export Spectral Profile
    [Documentation]    Export the only profile in the first spectral profiler. Return its x and y values, and the labels of the axes. The suite
    ...                has to use a private download folder.
    Empty Directory    ${DOWNLOAD_FOLDER}
    # the settings can cover a part of the plot, so bring the profiler to the front. The toolbar shows up when the mouse is on the plot
    Click Element    data:testid:spectral-profiler-0-header-title
    Perform Mouse Actions    css:[data-testid="spectral-profiler-0-content"] .annotation-stage    .move_to_element_with_offset($element, 280, 0)
    Click Element    css:[data-testid="spectral-profiler-0-content"] .profiler-toolbar [data-icon="th"]
    Mouse Over    ${SPECTRAL_PROFILER_CLOSE_BUTTON}
    ${files}=    Wait Until Keyword Succeeds    5s    0.2s    Number Of Downloads Should Be    1    *.tsv
    ${content}=    Get File    ${DOWNLOAD_FOLDER}/${files}[0]
    ${data}=    Evaluate    [[float(value) for value in line.split('\\t')] for line in $content.splitlines() if not line.startswith('#')]
    ${labels}=    Evaluate    [re.search(rf'# {axis}Label: (.*)', $content).group(1) for axis in 'xy']    modules=re
    RETURN    ${{[row[0] for row in $data]}}    ${{[row[1] for row in $data]}}    ${labels}

Spectral Profile Should Be
    [Documentation]    Wait until the exported profile has the expected values, and the labels of the axes contain the texts.
    [Arguments]    ${x}=${None}    ${y}=${None}    ${x_label}=${EMPTY}    ${y_label}=${EMPTY}    ${tolerance}=1e-6
    Wait Until Keyword Succeeds    8s    0.3s    Spectral Profile Should Be Now    ${x}    ${y}    ${x_label}    ${y_label}    ${tolerance}

Spectral Profile Should Be Now
    [Arguments]    ${x}    ${y}    ${x_label}    ${y_label}    ${tolerance}
    ${actual_x}    ${actual_y}    ${labels}=    Export Spectral Profile
    Should Contain    ${labels}[0]    ${x_label}
    Should Contain    ${labels}[1]    ${y_label}
    IF    $x is not None    Numbers Should Be Close    ${actual_x}    ${x}    ${tolerance}
    IF    $y is not None    Numbers Should Be Close    ${actual_y}    ${y}    ${tolerance}

Load Sky Image
    [Documentation]    Create and load an empty image, on which "Sources Should Be At" can find the sources of catalogs.
    [Arguments]    ${name}=sky.fits    ${item}=Open Image    ${button}=Load    &{header}
    Create FITS File    ${TEST_FOLDER}/${name}    -32    0 * x    100    80    &{SKY_IMAGE_HEADER}    &{header}
    Load Generated Image    ${name}    ${item}    ${button}

Load Generated Catalog
    [Documentation]    Load a catalog from the private folder, which the file browser remembers from the image.
    [Arguments]    ${name}
    Open File Browser    Import Catalog
    Select Files    ${name}    ${name}
    Click File Browser Button    Load catalog
    Wait Until Element Contains    ${CATALOG_TITLE}    ${name}

Load Sky Catalog
    [Documentation]    Create and load a catalog with sources at positions of the image, in pixels. The other fields, such as "flux float",
    ...    are in the columns after ra and dec, and each item of rows has their values.
    [Arguments]    ${name}    ${positions}    ${fields}=${{[]}}    ${rows}=${{[[]] * len($positions)}}
    ${sky}=    Get Sky Positions    ${TEST_FOLDER}/sky.fits    ${positions}
    Create VOTable    ${TEST_FOLDER}/${name}    ${{['ra double deg', 'dec double deg', *$fields]}}    ${{[[*a, *b] for a, b in zip($sky, $rows)]}}
    Load Generated Catalog    ${name}

Dock Catalog Widget
    [Documentation]    Dock the widget next to the image, so that it does not cover the image. The size of the image can change.
    Drag And Drop    ${CATALOG_WIDGET_DOCK_BUTTON}    ${X_SPATIAL_PROFILER_TAB}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${ANIMATOR_CLOSE_BUTTON}
    Click Element    ${REGION_LIST_CLOSE_BUTTON}
    Sleep    0.5

Zoom Image To Fit
    Mouse Over    ${STAGE}
    Click Element    data:testid:zoom-to-fit-button

Plot Catalog
    [Documentation]    Click "Plot" or "Update plot".
    Wait Until Page Contains Element    css:[data-testid="catalog-plot-button"]:not(.bp6-disabled)
    Click Element    ${CATALOG_WIDGET_PLOT_BUTTON}

Select In Dropdown
    [Documentation]    The dropdown is a data-testid.
    [Arguments]    ${dropdown}    ${item}
    ${entry}=    Set Variable    //a[contains(@class, "bp6-menu-item") and normalize-space()="${item}"]
    Click Element    data:testid:${dropdown}
    Wait Until Element Is Visible    ${entry}
    Click Element    ${entry}
    Wait Until Page Does Not Contain Element    ${entry}

Show Catalog Column
    [Documentation]    Scroll the catalog table to a column, because the table only has the elements of visible columns. Return its index.
    [Arguments]    ${column}
    ${index}=    Execute Async Javascript
    ...    const [column, done] = arguments;
    ...    (async () => {
    ...        const find = () => [...document.querySelectorAll('[data-testid^="filterable-table-header-"]')].find(element => element.innerText.trim() === column);
    ...        const table = document.querySelector('[data-testid^="filterable-table-header-"]').closest('.bp6-table-container');
    ...        const scroller = table.querySelector('.bp6-table-quadrant-main .bp6-table-quadrant-scroll-container');
    ...        for (let left = 0; !find() && left < scroller.scrollWidth; left += 100) {
    ...            scroller.scrollLeft = left;
    ...            await new Promise(resolve => setTimeout(resolve, 100));
    ...        }
    ...        done(find()?.dataset.testid.split('-').pop());
    ...    })();
    ...    ARGUMENTS    ${column}
    IF    $index is None    Fail    The table has no column ${column}
    RETURN    ${index}

Get Catalog Column
    [Documentation]    Return the texts of the visible rows of a column in the catalog table.
    [Arguments]    ${column}
    ${index}=    Show Catalog Column    ${column}
    ${texts}=    Execute Javascript
    ...    const index = arguments[0];
    ...    const cell = row => document.querySelector(`[data-testid="filterable-table-\${row}-\${index}"]`);
    ...    const texts = [];
    ...    while (cell(texts.length)) texts.push(cell(texts.length).innerText);
    ...    return texts;
    ...    ARGUMENTS    ${index}
    RETURN    ${texts}

Catalog Column Should Be
    [Documentation]    Compare the visible rows of a column with the first values, at least three. Numbers are compared as numbers.
    [Arguments]    ${column}    @{values}
    Wait Until Keyword Succeeds    10x    0.5s    Check Catalog Column    ${column}    ${values}

Check Catalog Column
    [Arguments]    ${column}    ${values}
    ${texts}=    Get Catalog Column    ${column}
    ${number}=    Evaluate    max(min(len($texts), len($values)), 3)
    ${texts}=    Evaluate    $texts[:${number}]
    ${values}=    Evaluate    $values[:${number}]
    IF    all(isinstance(value, (int, float)) for value in $values)
        Numbers Should Be Close    ${texts}    ${values}    1e-6
    ELSE
        Lists Should Be Equal    ${texts}    ${values}
    END

Catalog Info Should Be
    [Documentation]    Check the text below the catalog table.
    [Arguments]    ${text}
    Wait Until Keyword Succeeds    10x    0.5s    Element Text Should Be    ${CATALOG_WIDGET_TABLE_FILTERING_INFO}    ${text}

Sources Should Be At
    [Documentation]    Check the positions of all markers with the color, in pixels of the image of "Load Sky Image". The sizes are the widths
    ...    and heights in pixels of the screen. A size that is None is not checked.
    [Arguments]    ${positions}    ${sizes}=${None}    ${color}=${SOURCE_COLOR}    ${stage}=${STAGE}    ${tolerance}=1.5    ${minimum_size}=3
    Wait Until Keyword Succeeds    6x    0.5s    Check Sources    ${positions}    ${sizes}    ${color}    ${stage}    ${tolerance}    ${minimum_size}

Get Screen Positions
    [Documentation]    Return the positions in a screenshot of the image for positions in pixels of the image of "Load Sky Image", and the size
    ...    of an image pixel. The whole image must be visible, as after zooming to fit.
    [Arguments]    ${positions}    ${stage}=${STAGE}
    ${width}    ${height}=    Get Element Size    ${stage}
    ${zoom}=    Evaluate    min(${width} / 100, ${height} / 80)
    ${positions}=    Evaluate    [(${width} / 2 + (x - 49.5) * ${zoom} - 0.5, ${height} / 2 - (y - 39.5) * ${zoom} - 0.5) for x, y in $positions]
    RETURN    ${positions}    ${zoom}

Check Sources
    [Arguments]    ${positions}    ${sizes}    ${color}    ${stage}    ${tolerance}    ${minimum_size}
    # the toolbar of the image is only visible if the mouse is on the image
    Mouse Over    data:testid:image-view-header-title
    ${boxes}    ${zoom}=    Get Screen Positions    ${positions}    ${stage}
    IF    $sizes
        ${boxes}=    Evaluate    [box if size is None else (*box, size, size) for box, size in zip($boxes, $sizes)]
    END
    Capture Element Screenshot    ${stage}    ${TEST_FOLDER}/sources.png
    Boxes Of Color Should Be    ${TEST_FOLDER}/sources.png    ${color}    ${boxes}    tolerance=${tolerance}    minimum_size=${minimum_size}

Load ASKAP Image
    [Documentation]    Load an image from the folder with the ASKAP data. The names are long, so the filter is only a part of the name.
    [Arguments]    ${filter}    ${name}
    Load Image From Folder    ${ASKAP_FOLDER}    ${filter}    ${name}

Load Image From Folder
    [Documentation]    Load an image from a folder. The file browser remembers this folder, and "Load Generated Image" goes back to the private one.
    [Arguments]    ${folder}    ${filter}    ${name}    ${item}=Open Image    ${button}=Load
    ${is_open}=    Run Keyword And Return Status    Page Should Contain Element    ${FILE_LIST}
    IF    not ${is_open}    Open File Browser    ${item}
    Wait Until Page Contains Element    ${FILE_LIST}
    Go To Folder In File Browser    ${folder}
    Set Test Variable    ${IS_FOLDER_OPEN}    ${False}
    Select Files    ${filter}    ${name}
    Click File Browser Button    ${button}
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    ${name}    timeout=20

Load Generated Images
    [Documentation]    Load several images from the private folder together.
    [Arguments]    ${filter}    @{names}
    Open File Browser    Open Image
    IF    not ${IS_FOLDER_OPEN}    Go To Folder In File Browser    ${TEST_FOLDER}
    Set Test Variable    ${IS_FOLDER_OPEN}    ${True}
    Select Files    ${filter}    @{names}
    Click File Browser Button    Load selected

Save Workspace And Reload Page
    [Arguments]    ${name}
    Click Element    //*[normalize-space(text())='File']
    Click Element    //*[normalize-space(text())='Save Workspace']
    Input Text    //input[@placeholder="Enter workspace name"]    ${name}
    Sleep    0.2
    Click Element    //*[normalize-space(text())='Save']
    Dismiss Toast    Workspace saved
    Reload Page
    Set Test Variable    ${IS_FOLDER_OPEN}    ${False}
    Wait Until Page Contains    No file selected.    timeout=20

Setup Region Test
    [Documentation]    Load an empty image of 100 x 80 pixels, and make the region list wide enough to show all columns. A pixel is 3.6 arcsec.
    [Arguments]    &{header}
    Setup Generated Image Test
    Load Sky Image    &{header}
    Enlarge Region List

Enlarge Region List
    Click Element    ${X_SPATIAL_PROFILER_CLOSE_BUTTON}
    Click Element    ${Y_SPATIAL_PROFILER_CLOSE_BUTTON}
    Show Widget    region-list-0
    Drag And Drop By Offset    ${DEFAULT_LAYOUT_MIDDLE_VERTICAL_LAYOUT_RESIZER}    -200    0
    Sleep    0.5

Import Region File
    [Documentation]    Import a region file from the private folder, which the file browser remembers from the image.
    [Arguments]    ${name}
    Open File Browser    Import Regions
    Select Files    ${name}    ${name}
    Click File Browser Button    Load region

Import Regions
    [Documentation]    Delete all regions, then create a region file with the lines and import it. See "Create Region File" for the lines.
    [Arguments]    ${name}    @{lines}
    Delete All Regions
    Create Region File    ${TEST_FOLDER}/${name}    @{lines}    image=${TEST_FOLDER}/sky.fits
    Import Region File    ${name}

Import Of Regions Should Fail
    [Documentation]    Try to import a region file with the lines. CARTA shows the message, and keeps the file browser open.
    [Arguments]    ${name}    ${message}    @{lines}
    Create Region File    ${TEST_FOLDER}/${name}    @{lines}
    Open File Browser    Import Regions
    Select Files    ${name}    ${name}
    Click Element    ${LOAD_REGION_BUTTON}
    Dismiss Toast    ${message}
    Click Element    data:testid:file-browser-dialog-header-close-button
    Wait Until File Browser Is Closed

Delete All Regions
    ${rows}=    Get Region List
    IF    not $rows    RETURN
    ${modifier}=    Evaluate    'COMMAND' if sys.platform == 'darwin' else 'CTRL'    modules=sys
    Click Element    data:testid:region-list-table-row-2
    Press Keys    None    ${modifier}+a
    Press Keys    None    DELETE
    Wait Until Page Does Not Contain Element    data:testid:region-list-table-row-2

Export Region File
    [Documentation]    Export all regions to the private folder. The coordinates are "World" or "Pixel", and the extension gives the file type.
    [Arguments]    ${name}    ${coordinates}
    ${dialog}=    Set Variable    //*[contains(@class, "file-browser-dialog")]
    Open File Browser    Export Regions
    ${is_current}=    Run Keyword And Return Status    Page Should Contain Element    ${dialog}//button[normalize-space()="${coordinates}"]
    IF    not ${is_current}
        Click Element    ${dialog}//button[normalize-space()="World" or normalize-space()="Pixel"]
        Click Element    //*[normalize-space(text())="${coordinates} coordinates"]
    END
    Click Element    data:testid:export-region-file-type-dropdown
    Click Element    //*[normalize-space(text())="${{'CRTF' if $name.endswith('.crtf') else 'DS9'}} region file"]
    Input Text    //input[@placeholder="Enter file name"]    ${name}
    Click File Browser Button    Export regions
    Wait Until Created    ${TEST_FOLDER}/${name}

Get Region List
    [Documentation]    Return the name, type, center, size and angle of all rows except the one of the cursor.
    ${rows}=    Execute Javascript
    ...    return [...document.querySelectorAll('[data-testid^="region-list-table-row-"]')].filter(row => /row-\\d+$/.test(row.dataset.testid))
    ...    .sort((a, b) => a.dataset.testid.split('-').pop() - b.dataset.testid.split('-').pop())
    ...    .map(row => [...row.children].slice(-5).map(cell => cell.innerText)).filter(row => row[0] != 'Cursor')
    RETURN    ${rows}

Regions Should Be
    [Documentation]    Check all rows of the region list, such as "Ellipse 50 40 10 5 300". See "Regions Should Be" of the library.
    [Arguments]    @{expected}    ${image}=sky.fits    ${tolerance}=0.03    ${scale}=3.6
    Wait Until Keyword Succeeds    8x    0.5s    Check Regions    ${expected}    ${image}    ${tolerance}    ${scale}

Check Regions
    [Arguments]    ${expected}    ${image}    ${tolerance}    ${scale}
    ${rows}=    Get Region List
    RegionLibrary.Regions Should Be    ${rows}    ${TEST_FOLDER}/${image}    ${expected}    ${tolerance}    ${scale}

Region Names Should Be
    [Arguments]    @{expected}
    Wait Until Keyword Succeeds    8x    0.5s    Check Region Names    ${expected}

Check Region Names
    [Arguments]    ${expected}
    ${rows}=    Get Region List
    Should Be Equal    ${{[row[0] for row in $rows]}}    ${expected}

Number Of Regions Should Be
    [Arguments]    ${number}
    Wait Until Keyword Succeeds    8x    0.5s    Check Number Of Regions    ${number}

Check Number Of Regions
    [Arguments]    ${number}
    ${rows}=    Get Region List
    Length Should Be    ${rows}    ${number}

Open Region Dialog
    [Documentation]    Open the dialog of a region. The number of the first region in the list is 1.
    [Arguments]    ${number}    ${coordinates}=Image
    Double Click Element    data:testid:region-list-table-row-${{int($number) + 1}}
    Wait Until Page Contains Element    data:testid:region-dialog-delete-button
    # the dialog remembers the last tab
    Click Element    data:testid:region-dialog-config-tab-title
    ${radio}=    Set Variable    //*[@data-testid="region-dialog"]//label[normalize-space()="${coordinates}"]
    Click Element    ${radio}

Close Region Dialog
    Click Element    data:testid:region-dialog-header-close-button
    Wait Until Page Does Not Contain Element    data:testid:region-dialog-header-close-button

Get Region Fields
    [Documentation]    Return the values in the open region dialog. The names are the placeholders or the labels, and with a number if there are
    ...    several, such as "X Coordinate 2".
    ${fields}=    Execute Javascript
    ...    const fields = {}, dialog = document.querySelector('[data-testid="region-dialog"]');
    ...    const add = (name, value) => { let key = name; for (let i = 2; key in fields; i++) key = `\${name} \${i}`; fields[key] = value; };
    ...    dialog.querySelectorAll('input[placeholder], textarea').forEach(input => add(input.placeholder, input.value));
    ...    dialog.querySelectorAll('.bp6-form-group').forEach(group => { const select = group.querySelector('select');
    ...    if (select) add(group.querySelector('label').innerText.trim(), select.selectedOptions[0].text); });
    ...    dialog.querySelectorAll('.color-swatch-button div').forEach(swatch => add('Color', getComputedStyle(swatch).backgroundColor));
    ...    return fields;
    RETURN    ${fields}

Region Fields Should Be
    [Documentation]    Check fields in the dialog of a region, such as "Width=20".
    [Arguments]    ${number}    @{expected}    ${coordinates}=Image    ${tolerance}=0.02
    Open Region Dialog    ${number}    ${coordinates}
    ${fields}=    Get Region Fields
    Close Region Dialog
    Fields Should Be    ${fields}    @{expected}    tolerance=${tolerance}

Fill Region Field
    [Documentation]    Fill in a field of the open region dialog. The index is the one among the fields with the same placeholder.
    [Arguments]    ${name}    ${value}    ${index}=1
    IF    $name == 'Dash length' or $name.startswith(('Font', 'Line w', 'Length px', 'Width px', 'Number'))    Click Element    data:testid:region-dialog-styling-tab-title
    ${name}=    Remove String    ${name}    ${SPACE}px
    Fill Input Field    xpath:(//*[@data-testid="region-dialog"]//*[self::input or self::textarea][@placeholder="${name}"])[${index}]    ${value}
    Sleep    0.3

Capture Regions
    [Documentation]    Take a screenshot of the image with no region selected.
    [Arguments]    ${name}    ${stage}=${STAGE}
    Mouse Over    ${stage}
    Press Keys    None    ESCAPE
    # the toolbar of the image is only visible if the mouse is on the image
    Mouse Over    data:testid:image-view-header-title
    Sleep    0.7
    Capture Element Screenshot    ${stage}    ${TEST_FOLDER}/${name}

Get Offset From Image Center
    [Documentation]    Return the offset of the mouse from the center of the image viewer, for a position in pixels of the image.
    [Arguments]    ${x}    ${y}
    ${positions}    ${zoom}=    Get Screen Positions    ${{[(float($x), float($y))]}}
    ${width}    ${height}=    Get Element Size    ${STAGE}
    ${offset}=    Evaluate    [round($positions[0][0] + 0.5 - ${width} // 2), round($positions[0][1] + 0.5 - ${height} // 2)]
    RETURN    ${offset}

Drag On Image
    [Documentation]    Drag the mouse between two positions in pixels of the image, while the keys of Selenium such as SHIFT are held.
    [Arguments]    ${start}    ${end}    @{keys}
    ${start}=    Get Offset From Image Center    @{start}
    ${end}=    Get Offset From Image Center    @{end}
    ${down}    ${up}=    Evaluate    [''.join(f'.key_{direction}(selenium.webdriver.Keys.{key})' for key in $keys) for direction in ('down', 'up')]
    ${half}=    Evaluate    [($end[index] - $start[index]) // 2 for index in range(2)]
    ${rest}=    Evaluate    [$end[index] - $start[index] - $half[index] for index in range(2)]
    Perform Mouse Actions    ${STAGE}    ${down}.move_to_element_with_offset($element, *${start}).click_and_hold().move_by_offset(*${half}).move_by_offset(*${rest}).release()${up}
    Sleep    0.5

Double Click On Image
    [Arguments]    ${x}    ${y}
    ${offset}=    Get Offset From Image Center    ${x}    ${y}
    Double Click Element At Offset    ${STAGE}    @{offset}
    Sleep    0.5

Click Region On Image
    [Documentation]    Click a position in pixels of the image, while the keys of Selenium such as COMMAND are held.
    [Arguments]    ${x}    ${y}    @{keys}
    ${offset}=    Get Offset From Image Center    ${x}    ${y}
    ${down}    ${up}=    Evaluate    [''.join(f'.key_{direction}(selenium.webdriver.Keys.{key})' for key in $keys) for direction in ('down', 'up')]
    Perform Mouse Actions    ${STAGE}    ${down}.move_to_element_with_offset($element, *${offset}).click()${up}
    Sleep    0.5

Selected Regions Should Be
    [Documentation]    Check the names of the highlighted rows in the region list.
    [Arguments]    @{expected}
    Wait Until Keyword Succeeds    8x    0.5s    Check Selected Regions    ${expected}

Check Selected Regions
    [Arguments]    ${expected}
    ${names}=    Execute Javascript
    ...    return [...document.querySelectorAll('[data-testid="region-list-table"] .row.active, [data-testid="region-list-table"] .row.selected')]
    ...    .map(row => row.children[row.children.length - 5].innerText).filter(name => name != 'Cursor').sort()
    Should Be Equal    ${names}    ${expected}

Region Icons Should Be
    [Documentation]    Check the icons of all regions in the column "lock" or "visibility" of the region list.
    [Arguments]    ${column}    @{expected}
    Wait Until Keyword Succeeds    8x    0.5s    Check Region Icons    ${column}    ${expected}

Check Region Icons
    [Arguments]    ${column}    ${expected}
    ${icons}=    Execute Javascript
    ...    return [...document.querySelectorAll('[data-testid^="region-list-table-row-"][data-testid$="-${column}-cell"]')]
    ...    .sort((a, b) => a.dataset.testid.split('-')[4] - b.dataset.testid.split('-')[4]).map(cell => cell.querySelector('[data-icon]').dataset.icon)
    Should Be Equal    ${icons}    ${expected}

Answer Queries Of Spectral Lines
    [Documentation]    Let the browser return the lines instead of sending a query to Splatalogue. A line has the species, the quantum numbers and the
    ...                frequency in MHz, and optionally a dictionary with other fields of the answer. The queries are in window.lineQueries.
    [Arguments]    ${lines}
    ${answer}=    Evaluate    json.dumps([{'species_id': 1, 'name': name, 'resolved_QNs': numbers, 'orderedFreq': f'{frequency} (0.1)', **dict(*others)} for name, numbers, frequency, *others in $lines])    modules=json
    Set Answer To Line Queries    data:application/json,${{urllib.parse.quote($answer)}}

Set Answer To Line Queries
    [Documentation]    Get the URL instead of sending the query, and keep the query.
    [Arguments]    ${url}
    Execute Javascript
    ...    const prototype = XMLHttpRequest.prototype;
    ...    window.lineQueryAnswer = arguments[0];
    ...    if (!window.lineQueries) {
    ...        window.lineQueries = [];
    ...        const {open, send} = prototype;
    ...        prototype.open = function(method, url, ...others) {
    ...            this.isLineQuery = url.includes('splatalogue');
    ...            return this.isLineQuery ? open.call(this, 'GET', window.lineQueryAnswer, ...others) : open.call(this, method, url, ...others);
    ...        };
    ...        prototype.send = function(body) {
    ...            if (this.isLineQuery) window.lineQueries.push(body);
    ...            return send.call(this, body);
    ...        };
    ...    }
    ...    ARGUMENTS    ${url}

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

Open Preferences
    [Documentation]    Open a tab of the preference dialog.
    [Arguments]    ${tab}
    Click Element    data:testid:preference-dialog-button
    Click Element    //*[@data-testid="preference-dialog"]//*[@role="tab" and normalize-space()="${tab}"]

Turn On Preference
    [Documentation]    Click a switch that is off in the preference dialog.
    [Arguments]    ${tab}    ${label}
    Open Preferences    ${tab}
    Checkbox Should Not Be Selected    ${PREFERENCE.replace('LABEL', '${label}')}//input
    Click Element    ${PREFERENCE.replace('LABEL', '${label}')}//*[contains(@class, "bp6-control-indicator")]
    Checkbox Should Be Selected    ${PREFERENCE.replace('LABEL', '${label}')}//input
    Click Element    data:testid:preference-dialog-header-close-button

Turn Off Preference
    [Documentation]    Click a switch that is on in the preference dialog.
    [Arguments]    ${tab}    ${label}
    Open Preferences    ${tab}
    Checkbox Should Be Selected    ${PREFERENCE.replace('LABEL', '${label}')}//input
    Click Element    ${PREFERENCE.replace('LABEL', '${label}')}//*[contains(@class, "bp6-control-indicator")]
    Checkbox Should Not Be Selected    ${PREFERENCE.replace('LABEL', '${label}')}//input
    Click Element    data:testid:preference-dialog-header-close-button

Select Preference
    [Documentation]    Select an item of a list in the preference dialog.
    [Arguments]    ${tab}    ${label}    ${item}
    Open Preferences    ${tab}
    Select From List By Label    ${PREFERENCE.replace('LABEL', '${label}')}//select    ${item}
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

Select Color
    [Documentation]    Set a color as a hexadecimal number in the color picker which the button opens.
    [Arguments]    ${button}    ${color}
    Click Element    ${button}
    ${input}=    Set Variable    (//*[contains(@class, "color-picker-popup")]//input)[1]
    Wait Until Element Is Visible    ${input}
    Click Element    ${input}
    ${element}=    Get WebElement    ${input}
    Execute Javascript    arguments[0].select();    ARGUMENTS    ${element}
    Press Keys    None    ${color}    TAB
    Press Keys    None    ESCAPE
    Wait Until Page Does Not Contain Element    //*[contains(@class, "color-picker-popup")]

Get Cursor Position
    [Documentation]    Return the position in the image from the cursor information widget. The offset is from the center in screen pixels.
    [Arguments]    ${x}    ${y}
    Hover Over Image    ${x}    ${y}
    ${text}=    Get Text    data:testid:simple-table-0-4
    RETURN    ${{[float(value) for value in $text.split()]}}

Get View
    [Documentation]    Return the zoom of the x and the y axis, and the position in the center. They are calculated from two positions,
    ...                which the cursor information widget must show.
    [Arguments]    ${x_offset}=100    ${y_offset}=60
    ${start}=    Get Cursor Position    -${x_offset}    -${y_offset}
    ${end}=    Get Cursor Position    ${x_offset}    ${y_offset}
    RETURN    ${{[2 * ${x_offset} / ($end[0] - $start[0]), 2 * ${y_offset} / ($start[1] - $end[1]), ($start[0] + $end[0]) / 2, ($start[1] + $end[1]) / 2]}}

View Should Be
    [Arguments]    ${x_zoom}    ${y_zoom}    ${x}    ${y}    ${x_offset}=100    ${y_offset}=60
    ${view}=    Get View    ${x_offset}    ${y_offset}
    Numbers Should Be Close    ${view}[:2]    ${{[$x_zoom, $y_zoom]}}    0.003
    # the center can be at a half of a screen pixel
    Values Should Match    ${view}[2:3]    ${{[$x]}}    ${{0.51 / float($x_zoom) + 0.01}}
    Values Should Match    ${view}[3:]    ${{[$y]}}    ${{0.51 / float($y_zoom) + 0.01}}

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
    [Arguments]    @{expected}    ${widget}=stats-0    ${tolerance}=1e-7
    Wait Until Keyword Succeeds    10s    0.2s    Statistics Should Match    ${widget}    @{expected}    tolerance=${tolerance}

Statistics Should Match
    [Arguments]    ${widget}    @{expected}    ${tolerance}=1e-7
    ${statistics}=    Get Statistics    ${widget}
    FOR    ${item}    IN    @{expected}
        ${name}    ${expected_text}=    Split String    ${item}    =    max_split=1
        Dictionary Should Contain Key    ${statistics}    ${name}
        ${value}    ${unit}=    Evaluate    ($statistics[$name] + ' ').split(' ', 1)
        ${expected_value}    ${expected_unit}=    Evaluate    ($expected_text + ' ').split(' ', 1)
        ${is_close}=    Evaluate    $value == $expected_value or math.isclose(float($value), float($expected_value), rel_tol=${tolerance})    modules=math
        Should Be True    ${is_close}    msg=${name} is ${statistics}[${name}] instead of ${expected_text}
        Should Be Equal    ${unit.strip()}    ${expected_unit.strip()}    msg=Wrong unit of ${name}
    END

Statistics Should Have Numbers
    [Documentation]    The same as "Statistics Should Be" without the units, for pixels that CARTA calculates from 32-bit numbers.
    [Arguments]    @{expected}
    Wait Until Keyword Succeeds    10s    0.2s    Statistics Should Match Numbers    ${expected}

Statistics Should Match Numbers
    [Arguments]    ${expected}
    ${statistics}=    Get Statistics
    ${actual}=    Evaluate    [$statistics[item.split('=')[0]].split(' ')[0] for item in $expected]
    Numbers Should Be Close    ${actual}    ${{[item.split('=')[1].split(' ')[0] for item in $expected]}}    1e-5

Load Expression
    [Documentation]    Load the result of image arithmetic with files in the private folder.
    [Arguments]    ${expression}
    ${is_open}=    Run Keyword And Return Status    Page Should Contain Element    ${FILE_LIST}
    IF    not ${is_open}    Open File Browser    Open Image
    # the file browser can be in another folder
    Go To Folder In File Browser    ${TEST_FOLDER}
    Set Test Variable    ${IS_FOLDER_OPEN}    ${True}
    Switch To Image Arithmetic
    Input Text    ${ARITHMETIC_INPUT}    ${expression}
    Click File Browser Button    Load expression
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    ${expression}

Switch To Image Arithmetic
    Click Element    //*[contains(@class, "file-browser-dialog")]//button[normalize-space()="Filter"]
    Click Element    //*[normalize-space(text())='Image arithmetic']
    Wait Until Page Contains Element    ${ARITHMETIC_INPUT}

Open URL
    [Documentation]    Open the page, and wait until its widgets are there.
    [Arguments]    ${url}
    Go To    ${url}
    Wait Until Page Contains Element    data:testid:layer-list-0-header-title    timeout=20

Open Moment Generator
    [Documentation]    Open the dialog for the first image. The active image is another one after an image is generated.
    Show Widget    spectral-profiler-0
    Click Element    ${MOMENT_GENERATOR_BUTTON}
    Wait Until Page Contains Element    ${MOMENT_TAB}
    Move Moment Dialog To Top
    Select From List By Index    ${MOMENT_TAB}//*[@data-testid="moment-generator-image-dropdown"]    1

Close Moment Generator
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_DIALOG_CLOSE_BUTTON}
    Wait Until Page Does Not Contain Element    ${MOMENT_TAB}
    Move Mouse Off The Plots

Move Moment Dialog To Top
    [Documentation]    The position where the dialog opens varies. Move it up, so that the button "Generate" is in the window.
    ${title}=    Set Variable    data:testid:spectral-profiler-0-floating-settings-0-header-title
    Move Dialog To Height    ${title}    60

Generate Moments
    [Documentation]    Generate the images with the settings in the dialog, and close it.
    Wait Until Keyword Succeeds    5s    0.2s    Generate Button Should Be Enabled    ${True}
    Click Element    ${MOMENT_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Does Not Contain    Generating moments    timeout=60
    Close Moment Generator

Generate Button Should Be Enabled
    [Arguments]    ${expected}
    Wait Until Keyword Succeeds    3s    0.2s    Generate Button Should Have State    ${expected}

Generate Button Should Have State
    [Arguments]    ${expected}
    ${is_disabled}=    Get Element Attribute    ${MOMENT_GENERATOR_GENERATE_BUTTON}    aria-disabled
    Should Be Equal    ${{$is_disabled != 'true'}}    ${expected}    msg=The state of the button "Generate" is wrong

Set Moment Range
    [Documentation]    Fill in the range. The type is "spectral" or "mask".
    [Arguments]    ${type}    ${from}    ${to}
    Fill Input Field    ${MOMENT_TAB}//input[@data-testid="moment-generator-${type}-range-from-input"]    ${from}
    Fill Input Field    ${MOMENT_TAB}//input[@data-testid="moment-generator-${type}-range-to-input"]    ${to}

Open List Of Moments
    Click Element    ${MOMENT_TAB}//input[contains(@class, "bp6-input-ghost")]
    Wait Until Element Is Visible    ${MOMENT_ITEM}

Select Moments
    [Documentation]    Select the moments by their names in the file names, instead of the ones that are selected.
    [Arguments]    @{moments}
    # a tooltip can cover the button while an input or a button above it has the focus
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-title
    Click Element    data:testid:moment-generator-clear-select-button
    IF    $moments
        Open List Of Moments
        FOR    ${moment}    IN    @{moments}
            Click Element    ${MOMENT_ITEM}\[starts-with(normalize-space(), "${MOMENT_TAGS}[${moment}]: ")]
        END
    END
    # close the list
    Click Element    data:testid:spectral-profiler-0-floating-settings-0-header-title

Show Contours
    [Documentation]    Draw one contour of the active image.
    [Arguments]    ${level}    ${color}=${None}
    Click Element    ${CONTOUR_CONFIG_DIALOG_BUTTON}
    Input Text    css:[data-testid="contour-config-level-input-form"] input    ${level}
    Press Keys    None    RETURN
    IF    $color
        Click Element    data:testid:contour-dailog-styling-tab-title
        Select Color    ${CONTOUR_DIALOG}//button[contains(@class, "color-swatch-button")]    ${color}
    END
    Click Element    ${CONTOUR_CONFIG_DIALOG_APPLY_BUTTON}
    Click Element    ${CONTOUR_CONFIG_DIALOG_CLOSE_BUTTON}

Open Spectral Profiler Settings Beside Plot
    [Documentation]    Open a tab of the settings dialog. The dialog covers the right part of the plot, but not its center. It is moved up,
    ...                so that the buttons at its bottom are in the window.
    [Arguments]    ${tab}
    Click Element    ${SPECTRAL_PROFILER_SETTINGS_BUTTON}
    Move Dialog To Height    ${SPECTRAL_PROFILER_SETTINGS_TITLE}    60    x_offset=560
    Click Element    ${SPECTRAL_PROFILER_SETTINGS}//*[@role="tab" and normalize-space()="${tab}"]

Enter Initial Guess
    [Arguments]    ${center}    ${amplitude}    ${fwhm}
    FOR    ${parameter}    ${value}    IN    center    ${center}    amplitude    ${amplitude}    fwhm    ${fwhm}
        Clear Input Field    data:testid:profile-fitting-${parameter}-input
        Press Keys    None    ${value}    TAB
    END
    Initial Guess Should Be    ${center}    ${amplitude}    ${fwhm}

Initial Guess Should Be
    [Arguments]    ${center}    ${amplitude}    ${fwhm}
    FOR    ${parameter}    ${expected}    IN    center    ${center}    amplitude    ${amplitude}    fwhm    ${fwhm}
        ${value}=    Get Value    data:testid:profile-fitting-${parameter}-input
        ${is_close}=    Evaluate    math.isclose(float($value), float($expected), rel_tol=1e-7)    modules=math
        Should Be True    ${is_close}    msg=The ${parameter} is ${value} instead of ${expected}
    END

Fitted Component Should Be
    [Documentation]    Check values in the fitting result with a single component. Pass each one as "name=value". The default
    ...                tolerance covers the 6 decimals of the result.
    [Arguments]    &{expected}
    Wait Until Keyword Succeeds    5s    0.2s    Fitted Component Should Match    &{expected}

Fitted Component Should Match
    [Arguments]    &{expected}
    ${rel_tol}=    Pop From Dictionary    ${expected}    rel_tol    2e-5
    ${text}=    Get Text    ${PROFILE_FITTING_RESULT_TAB}
    ${result}=    Evaluate    dict(re.findall(r'^([\\w ]+?) ~?= (\\S+)', $text, re.M))    modules=re
    FOR    ${name}    ${value}    IN    &{expected}
        Dictionary Should Contain Key    ${result}    ${name}
        ${is_close}=    Evaluate    math.isclose(float($result[$name]), float($value), rel_tol=float($rel_tol))    modules=math
        Should Be True    ${is_close}    msg=${name} is ${result}[${name}] instead of ${value}
    END

Select In Statistics Widget
    [Documentation]    Select an option by its label. The dropdown is "image", "region" or "polarization".
    [Arguments]    ${dropdown}    ${label}    ${widget}=stats-0
    Select From List By Label    css:[data-testid="${widget}-content"] [data-testid="${dropdown}-dropdown"]    ${label}

Open Image Fitting
    [Documentation]    Open the dialog to fit the whole image. Turn off the images of the model and the residual if they are not needed.
    [Arguments]    ${images}=${False}
    Click Element    ${IMAGE_FITTING_DIALOG_BUTTON}
    Wait Until Element Is Visible    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    Select From List By Label    ${FITTING_REGION}    Image
    IF    not ${images}
        FOR    ${label}    IN    Model    Residual
            Click Element    //*[contains(@class, "fitting-dialog")]//label[normalize-space()="${label}"]
        END
    END

Fill Start Values
    [Documentation]    Enter the values of the selected component.
    [Arguments]    ${x}    ${y}    ${amplitude}    ${major}    ${minor}    ${angle}
    FOR    ${name}    ${value}    IN    Center X    ${x}    Center Y    ${y}    Amplitude    ${amplitude}    Major axis    ${major}    Minor axis    ${minor}    Position angle    ${angle}
        Fill Fitting Field    ${name}    ${value}
    END

Fill Fitting Field
    [Arguments]    ${name}    ${value}
    Fill Input Field    //*[contains(@class, "fitting-dialog")]//input[@placeholder="${name}"]    ${value}
    Sleep    0.2

Select Component
    [Documentation]    Move the slider to the component with the arrow keys.
    [Arguments]    ${number}
    ${slider}=    Set Variable    css:.fitting-dialog .components-slider [role="slider"]
    ${current}=    Get Element Attribute    ${slider}    aria-valuenow
    Click Element    ${slider}
    ${steps}=    Evaluate    ${number} - ${current}
    Repeat Keyword    ${{abs(${steps})}}    Press Keys    None    ${{'ARROW_RIGHT' if ${steps} > 0 else 'ARROW_LEFT'}}
    Sleep    0.3
    ${current}=    Get Element Attribute    ${slider}    aria-valuenow
    Should Be Equal As Integers    ${current}    ${number}

Fit Image
    [Documentation]    Fit the image, and return the text of the result.
    Fit Button Should Be    enabled
    ${previous}=    Get Text    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}
    Click Element    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}
    # CARTA removes the previous result when the fit starts
    IF    $previous    Run Keyword And Ignore Error    Wait Until Element Does Not Contain    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background    timeout=0.5
    Wait Until Element Contains    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}    Background    timeout=20
    Wait Until Page Does Not Contain    Image fitting processing    timeout=20
    # the dialog of the progress still covers the page while it fades out
    Wait Until Page Does Not Contain Element    css:.bp6-overlay-backdrop:not(.minimal-dialog-backdrop)
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=20
    ${result}=    Get Text    ${IMAGE_FITTING_DIALOG_FITTING_RESULT_TAB}
    RETURN    ${result}

Fit Button Should Be
    [Arguments]    ${state}
    Sleep    0.2
    ${classes}=    Get Element Attribute    ${IMAGE_FITTING_DIALOG_FIT_BUTTON}    class
    Should Be Equal    ${{'disabled' if 'bp6-disabled' in $classes else 'enabled'}}    ${state}    msg=Fit button

Select PV Cut
    [Arguments]    ${label}    ${widget}=0
    Show Widget    pv-generator-${widget}
    Select From List By Label    //*[@data-testid="pv-generator-${widget}-content"]//*[@data-testid="pv-generator-pv-cut-region-dropdown"]    ${label}

Set Average Width
    [Arguments]    ${width}    ${widget}=0
    ${input}=    Set Variable    //*[@data-testid="pv-generator-${widget}-content"]//label[starts-with(normalize-space(), "Average width")]/following-sibling::div//input
    Fill PV Input    ${input}    ${width}
    Textfield Value Should Be    ${input}    ${width}

Generate PV Image
    [Arguments]    ${expected_name}
    Show Widget    pv-generator-0
    Click Element    ${PV_GENERATOR_GENERATE_BUTTON}
    Wait Until Page Does Not Contain    Generating PV    timeout=30
    Wait Until Element Contains    ${VIEWER_TAB_TITLE}    ${expected_name}    timeout=10

PV Image Should Be
    [Documentation]    Compare one row and one column of the active PV image with the ones in "expression". It gives the expected PV
    ...                image from the pixels in the file.
    [Arguments]    ${file}    ${expression}    ${x}    ${y}    ${tolerance}=1e-5    ${folder}=${INITIAL_IMAGE_FOLDER}
    Create Point Region    ${x}    ${y}
    ${row}=    Get Expected Values    ${file}    (${expression})[${y}]    ${folder}
    ${column}=    Get Expected Values    ${file}    (${expression})[:, ${x}]    ${folder}
    Wait Until Keyword Succeeds    8s    0.5s    Profile Of Active Image Should Be    X    ${row}    ${tolerance}
    Wait Until Keyword Succeeds    8s    0.5s    Profile Of Active Image Should Be    Y    ${column}    ${tolerance}

PV Header Should Be
    [Arguments]    &{expected}
    Header Of Active Image Should Be    &{expected}

Fill PV Input
    [Arguments]    ${input}    ${value}
    Fill Input Field    ${input}    ${value}

Export Data Of Stokes Plot
    [Arguments]    ${plot}
    # the toolbar of a plot shows up when the mouse is on the plot
    Mouse Over    css:[data-testid="stokes-0-content"] .profile-plot-${plot} .annotation-stage
    Click Element    css:[data-testid="stokes-0-content"] .profile-plot-${plot} .profiler-toolbar [data-icon="th"]

Set Matching Reference
    [Arguments]    ${index}    ${item}
    Show Widget    layer-list-0
    Open Context Menu    data:testid:image-list-${index}-matching-xy
    Click Element    //a[contains(@class, "bp6-menu-item") and normalize-space()="${item}"]
    # the menu fades out, and it covers the buttons until then
    Wait Until Page Does Not Contain Element    //a[contains(@class, "bp6-menu-item") and normalize-space()="${item}"]

Go To Channel
    [Documentation]    Go from the first channel to another one.
    [Arguments]    ${channel}
    Show Widget    animator-0
    Repeat Keyword    ${channel}    Click Element    ${ANIMATOR_NEXT_BUTTON}
    Wait Until Element Is Not Visible    ${PROGRESS_CLOUD}    timeout=10
