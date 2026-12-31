add_library(usermod_kanti INTERFACE)
set(KANTI ${CMAKE_CURRENT_LIST_DIR})
target_sources(usermod_kanti INTERFACE ${KANTI}/modkanti.c ${KANTI}/src/voice.c
  ${KANTI}/src/kanti.c ${KANTI}/src/engine/g2p.c ${KANTI}/src/rv.S)
# MicroPython needs the internal RAM of the S3, so use the compact profile there too.
if(IDF_TARGET STREQUAL "esp32s3")
  target_compile_definitions(usermod_kanti INTERFACE KANTI_COMPACT=1)
endif()
target_include_directories(usermod_kanti INTERFACE ${KANTI}/src)
set_source_files_properties(${KANTI}/src/voice.c PROPERTIES COMPILE_OPTIONS "-fno-fast-math;-ffp-contract=off;-fwrapv;-fno-strict-aliasing")
set_source_files_properties(${KANTI}/src/kanti.c ${KANTI}/src/engine/g2p.c PROPERTIES COMPILE_OPTIONS "-Wno-unterminated-string-initialization")
target_link_libraries(usermod INTERFACE usermod_kanti)
