# Scripted UI test: libglacierapp runs the steps of glacier-mail.steps in the app and saves the screenshots in
# build/screenshots. The app runs in a new home folder whose mail store prepare-mail fills.
find_package(PkgConfig REQUIRED)
pkg_check_modules(QMFCLIENT QmfClient-qt6 REQUIRED IMPORTED_TARGET)

add_executable(prepare-mail prepare-mail.cpp)
target_link_libraries(prepare-mail Qt6::Core PkgConfig::QMFCLIENT)

set(HOME ${CMAKE_CURRENT_BINARY_DIR}/home)
set(HOME_ENVIRONMENT HOME=${HOME} XDG_DATA_HOME=${HOME}/.local/share XDG_CONFIG_HOME=${HOME}/.config
    XDG_CACHE_HOME=${HOME}/.cache)

add_test(NAME ui_steps_home COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/prepare-home.sh ${HOME}
    $<TARGET_FILE:prepare-mail>)
set_tests_properties(ui_steps_home PROPERTIES
    FIXTURES_SETUP ui_steps_home
    ENVIRONMENT "${HOME_ENVIRONMENT}")

add_test(NAME ui_steps COMMAND glacier-mail)
set_tests_properties(ui_steps PROPERTIES
    FIXTURES_REQUIRED ui_steps_home
    TIMEOUT 300
    ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_FORCE_STDERR_LOGGING=1;\
GLACIER_TEST_STEPS=${CMAKE_CURRENT_SOURCE_DIR}/glacier-mail.steps;\
GLACIER_TEST_DIR=${CMAKE_BINARY_DIR}/screenshots;${HOME_ENVIRONMENT}")
