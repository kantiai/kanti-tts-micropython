add_library(usermod_kanti INTERFACE)
set(KANTI ${CMAKE_CURRENT_LIST_DIR})
target_sources(usermod_kanti INTERFACE ${KANTI}/modkanti.c ${KANTI}/src/voice.c
  ${KANTI}/src/kanti.c ${KANTI}/src/engine/g2p.c ${KANTI}/src/rv.S)
target_include_directories(usermod_kanti INTERFACE ${KANTI}/src)
set_source_files_properties(${KANTI}/src/voice.c PROPERTIES COMPILE_OPTIONS "-fno-fast-math;-ffp-contract=off;-fwrapv;-fno-strict-aliasing")
set_source_files_properties(${KANTI}/src/kanti.c ${KANTI}/src/engine/g2p.c PROPERTIES COMPILE_OPTIONS "-Wno-error")
target_link_libraries(usermod INTERFACE usermod_kanti)
