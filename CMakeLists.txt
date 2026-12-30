cmake_minimum_required(VERSION 3.16)

project(glacier-mail
	VERSION 0.0.1
	DESCRIPTION "The Glacier mail")

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

set(CMAKE_INCLUDE_CURRENT_DIR ON)

include(FeatureSummary)
include(GNUInstallDirs)

find_package(Qt6 COMPONENTS Gui Qml Quick LinguistTools REQUIRED)
find_package(Glacier 1.3.0 COMPONENTS App REQUIRED)

add_subdirectory(src)
add_subdirectory(emailnotificationd)

option(BUILD_TESTS "Build the tests" OFF)
if(BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()

# Translations
file(GLOB TS_FILES translations/*.ts)
qt6_add_translation(QM_FILES ${TS_FILES})
add_custom_target(translations DEPENDS ${QM_FILES})
add_dependencies(glacier-mail translations)

install(FILES ${QM_FILES}
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-mail/translations)

install(FILES glacier-mail.desktop
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/applications)
install(FILES src/icon/glacier-mail.png
        DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-mail)

install(FILES accounts/providers/email/email.qml
	DESTINATION ${CMAKE_INSTALL_DATAROOTDIR}/glacier-settings/plugins/accounts/providers/email)
