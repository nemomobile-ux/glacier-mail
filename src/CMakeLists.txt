set(SRC 
    main.cpp
)

qt_add_resources(RESOURCES qml/glacier-mail.qrc)

add_executable(glacier-mail ${SRC} ${RESOURCES})

target_link_libraries(glacier-mail
	Qt6::Gui
	Qt6::Qml
	Qt6::Quick
	Glacier::App)

install(TARGETS glacier-mail RUNTIME
	DESTINATION ${CMAKE_INSTALL_BINDIR})
