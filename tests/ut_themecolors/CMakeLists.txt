add_executable(ut_themecolors main.cpp)
target_compile_definitions(ut_themecolors PRIVATE QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}")
target_link_libraries(ut_themecolors Qt6::Gui Qt6::Qml Qt6::QuickTest)

add_test(NAME ut_themecolors COMMAND ut_themecolors)
set_tests_properties(ut_themecolors PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
