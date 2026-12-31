include(boards/mpconfigboard_esp32s3_common.cmake)

list(APPEND SDKCONFIG_DEFAULTS
    boards/sdkconfig.flash_qio_80m
    boards/sdkconfig.csi
    ${CMAKE_BINARY_DIR}/kanti.sdkconfig
)
# The voice needs a larger app partition than the 1.94 MB of the generic board.
file(WRITE ${CMAKE_BINARY_DIR}/kanti.sdkconfig
    "CONFIG_PARTITION_TABLE_CUSTOM_FILENAME=\"${CMAKE_CURRENT_LIST_DIR}/../partitions.csv\"
")
