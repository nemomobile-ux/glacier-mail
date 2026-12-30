find_package(PkgConfig REQUIRED)
pkg_check_modules(QMFCLIENT REQUIRED QmfClient-qt6 IMPORTED_TARGET)

set(SRC
    main.cpp
    model/asyncmailmessagelistmodel.cpp
)

qt_add_resources(RESOURCES qml/glacier-mail.qrc)

add_executable(glacier-mail ${SRC} ${RESOURCES})

target_include_directories(glacier-mail PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/model)

target_link_libraries(glacier-mail
	Qt6::Gui
	Qt6::Qml
	Qt6::Quick
	Glacier::App
	PkgConfig::QMFCLIENT)

install(TARGETS glacier-mail RUNTIME
	DESTINATION ${CMAKE_INSTALL_BINDIR})
