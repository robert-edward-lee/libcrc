STATIC_LIB = $(BUILD_DIR)/$(PROJECT_NAME).lib
SHARED_LIB = $(BUILD_DIR)/$(PROJECT_NAME).dll

AR = tlib
ARFLAGS =
LD = ilink32
LDFLAGS = -q

INC_FLAGS = $(addprefix -I,$(INCLUDE_DIRS))
DEF_FLAGS = $(addprefix -D,$(DEFINES))
ifeq ($(OPT_LEVEL),0)
OPT_FLAGS = -Od
else ifeq ($(OPT_LEVEL),1)
OPT_FLAGS = -O1
else ifeq ($(OPT_LEVEL),2)
OPT_FLAGS = -O2
else ifeq ($(OPT_LEVEL),3)
OPT_FLAGS = -O2 -Oi -Ov
else
OPT_FLAGS =
endif
STDC_FLAGS = -A
WARN_FLAGS = -w-
DEPEND_FLAGS =

EXTRA_FLAGS += -vu

$(STATIC_LIB): $(OBJECTS)
	@echo '  AR      ' $@
	@cd $(BUILD_DIR) && $(AR) $(ARFLAGS) $(notdir $(STATIC_LIB)) $(addprefix -+,$(notdir $(OBJECTS)))

$(SHARED_LIB): $(OBJECTS)
	@echo '  LD      ' $@
	@cd $(BUILD_DIR) && $(LD) $(LDFLAGS) -Tpd c0d32.obj $(notdir $(OBJECTS)), $(notdir $(SHARED_LIB)), $(PROJECT_NAME).map, import32.lib cw32.lib

$(BUILD_DIR)/%.o: %.c
	@echo '  CC      ' $@
	@$(CC) -q -c $(CFLAGS) -o $@ $<

test: version $(BUILD_DIR) $(STATIC_LIB)
	@echo '  CC      ' $(BUILD_DIR)/crc_test.obj
	@$(CC) -q -c $(CFLAGS) $(TEST_CFLAGS) -o $(BUILD_DIR)/crc_test.obj test/crc_test.c
	@echo '  LD      ' $(BUILD_DIR)/$@.exe
	@cd $(BUILD_DIR) && $(LD) $(LDFLAGS) -Tpe c0x32.obj crc_test.obj, test.exe, test.map, $(notdir $(STATIC_LIB)) import32.lib cw32.lib
	@$(BUILD_DIR)/$@.exe

print: $(BUILD_DIR) $(STATIC_LIB)
	@echo '  CC      ' $(BUILD_DIR)/crc_print.obj
	@$(CC) -q -c $(CFLAGS) -DCRC_NAME=$(CRC_NAME) -o $(BUILD_DIR)/crc_print.obj test/crc_print.c
	@echo '  LD      ' $(BUILD_DIR)/$@.exe
	@cd $(BUILD_DIR) && $(LD) $(LDFLAGS) -Tpe c0x32.obj crc_print.obj, print.exe, print.map, $(notdir $(STATIC_LIB)) import32.lib cw32.lib
	@$(BUILD_DIR)/$@.exe
