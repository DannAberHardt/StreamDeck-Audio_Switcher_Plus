set(CMAKE_CXX_STANDARD 20)

set(
  SOURCES
  audio_json.cpp
  AudioSwitcherStreamDeckPlugin.cpp
  ButtonSettings.cpp
  DeviceIcons.cpp
  DialSettings.cpp
  main.cpp
  SettingsMigration.cpp
  stb_impl.cpp
)

if(WIN32)
  configure_file(
    "${CMAKE_CURRENT_SOURCE_DIR}/version.rc.in"
    "${CMAKE_CURRENT_BINARY_DIR}/version.rc"
    @ONLY
  )
  list(APPEND SOURCES "${CMAKE_CURRENT_BINARY_DIR}/version.rc")
endif()

add_executable(
  audiodeviceswitcher
  ${SOURCES}
)
target_link_libraries(audiodeviceswitcher AudioDeviceLib StreamDeckSDK)
sign_target(audiodeviceswitcher)
install(TARGETS audiodeviceswitcher DESTINATION ${CMAKE_INSTALL_PREFIX})

if(WIN32)
  install(FILES "$<TARGET_PDB_FILE:audiodeviceswitcher>" DESTINATION ${CMAKE_INSTALL_PREFIX})
endif()
