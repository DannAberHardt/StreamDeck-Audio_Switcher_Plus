configure_file(
  manifest.json.cmake
  manifest.json
  NEWLINE_STYLE UNIX
)
file(GLOB STATIC_FILES *.png)
install(
  FILES
  ${STATIC_FILES}
  ${CMAKE_CURRENT_BINARY_DIR}/manifest.json
  .sdignore
  DESTINATION
  ${CMAKE_INSTALL_PREFIX}
)
# The icons, property inspector and dial layouts kept in shared/.
install(
  DIRECTORY
  ../../shared/propertyinspector
  ../../shared/AudioDevicesIcons
  ../../shared/SettingsIcons
  ../../shared/layouts
  DESTINATION
  ${CMAKE_INSTALL_PREFIX}
)
