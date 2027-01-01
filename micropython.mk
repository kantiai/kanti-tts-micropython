KANTI_DIR := $(USERMOD_DIR)
SRC_USERMOD_C += $(KANTI_DIR)/modkanti.c
SRC_USERMOD_LIB_C += $(KANTI_DIR)/src/kanti.c $(KANTI_DIR)/src/voice.c $(KANTI_DIR)/src/engine/g2p.c
CFLAGS_USERMOD += -I$(KANTI_DIR)/src -fwrapv -fno-strict-aliasing -ffp-contract=off -fno-fast-math -Wno-unknown-warning-option -Wno-unterminated-string-initialization
