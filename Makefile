################################################################################
#                              НАСТРОЙКА ПРОЕКТА                               #
################################################################################
PROJECT_NAME = crc
PROJECT_VERSION_MAJOR = 2
PROJECT_VERSION_MINOR = 2
PROJECT_VERSION_PATCH = 2
PROJECT_VERSION = $(PROJECT_VERSION_MAJOR).$(PROJECT_VERSION_MINOR).$(PROJECT_VERSION_PATCH)

################################################################################
#                              ОПРЕДЕЛЕНИЯ ПАПОК                               #
################################################################################
BUILD_DIR = build/$(TOOLCHAIN_PREFIX)$(CC)
PICOBENCH_HEADER = picobench/include/picobench/picobench.hpp
SOURCE_DIRS = src
INCLUDE_DIRS = include src
TEST_DIR = test

WORK_DIRS = $(sort . src $(TEST_DIR) \
			$(dir $(wildcard build/*/)) \
			$(dir $(wildcard include/crc/*/)) \
			$(dir $(wildcard include/crc/*/*/)))

VPATH = $(TEST_DIR):$(BUILD_DIR):$(subst $() $(),:,$(SOURCE_DIRS)):$(subst $() $(),:,$(INCLUDE_DIRS))
SOURCES = $(wildcard $(SOURCE_DIRS)/*.c)
OBJECTS = $(addprefix $(BUILD_DIR)/,$(notdir $(patsubst %.c,%.o,$(SOURCES))))
DEPENDS = $(patsubst %.o,%.d,$(OBJECTS))
-include $(DEPENDS)

################################################################################
#                              НАСТРОЙКА ТУЛЧЕЙНА                              #
################################################################################
TOOLCHAIN_PREFIX =
CC = gcc
CFLAGS = \
	$(INC_FLAGS) \
	$(DEF_FLAGS) \
	$(OPT_FLAGS) \
	$(WARN_FLAGS) \
	$(STDC_FLAGS) \
	$(EXTRA_FLAGS) \
	$(DEPEND_FLAGS)
CXXFLAGS = \
	$(INC_FLAGS) \
	$(DEF_FLAGS) \
	$(OPT_FLAGS) \
	$(WARN_FLAGS) \
	$(STDCXX_FLAGS) \
	$(EXTRA_FLAGS) \
	$(DEPEND_FLAGS)

DEFINES = CRC_USE_HEAP=
OPT_LEVEL = 3

ifeq ($(CC),gcc)
include platforms/gcc.mk
else ifeq ($(CC),clang)
include platforms/clang.mk
else ifeq ($(CC),cl)
include platforms/msvc.mk
else ifeq ($(CC),armcc)
include platforms/armcc.mk
else ifeq ($(CC),armclang)
include platforms/armclang.mk
else ifeq ($(CC),iccarm)
include platforms/iccarm.mk
else ifeq ($(CC),bcc32)
include platforms/bcc.mk
else
$(error Unknown compiler!)
endif

################################################################################
#                                  ОБЩИЕ ЦЕЛИ                                  #
################################################################################
.DEFAULT_GOAL = all
all: version static shared

static: $(BUILD_DIR) $(STATIC_LIB)

shared: $(BUILD_DIR) $(SHARED_LIB)

ifeq ($(shell echo $${0+posix}),posix)
define mk_dir
	mkdir -p $(1)
endef
define rm_dir
	rm -rf $(1)
endef
define rm_files
	$(RM) $(1) 2>/dev/null
endef
DEV_NULL = /dev/null
else
define mk_dir
	cmd /E:ON /C if not exist $(subst /,\,$(1)) mkdir $(subst /,\,$(1))
endef
define rm_dir
	cmd /E:ON /C if exist $(subst /,\,$(1)) rmdir /q /s $(subst /,\,$(1))
endef
define rm_files
	cmd /E:ON /C del /q /f $(subst /,\,$(1)) >NUL 2>&1
endef
DEV_NULL = NUL
endif

$(BUILD_DIR):
	@$(call mk_dir,$@)

$(PICOBENCH_HEADER):
	@echo "picobench not found: git clone --depth 1 https://github.com/iboB/picobench.git" >&2
	@exit 1

dox:
	@$(call mk_dir,doc)
	@doxygen doxyfile

clean:
	@-$(call rm_files,$(foreach dir,$(WORK_DIRS),$(addsuffix /*.a,$(dir))) \
		$(foreach dir,$(WORK_DIRS),$(addsuffix /*.d,$(dir))) \
		$(foreach dir,$(WORK_DIRS),$(addsuffix /*.dll,$(dir))) \
		$(foreach dir,$(WORK_DIRS),$(addsuffix /*.exe,$(dir))) \
		$(foreach dir,$(WORK_DIRS),$(addsuffix /*.lib,$(dir))) \
		$(foreach dir,$(WORK_DIRS),$(addsuffix /*.o,$(dir))) \
		$(foreach dir,$(WORK_DIRS),$(addsuffix /*.obj,$(dir))) \
		$(foreach dir,$(WORK_DIRS),$(addsuffix /*.so,$(dir))) \
		$(foreach dir,$(WORK_DIRS),$(addsuffix /*.tds,$(dir))))
	@-$(call rm_dir,build)
	@-$(call rm_dir,doc)

format:
	@-clang-format -style=file:./.clang-format -i \
		$(foreach dir,$(WORK_DIRS),$(addsuffix /*.c,$(dir))) \
		$(foreach dir,$(WORK_DIRS),$(addsuffix /*.h,$(dir))) \
		2> $(DEV_NULL)

.PHONY: test version

define VERSION_CONTENT
#ifndef H_CRC_VERSION
#define H_CRC_VERSION

#define CRC_VERSION_MAJOR $(PROJECT_VERSION_MAJOR)
#define CRC_VERSION_MINOR $(PROJECT_VERSION_MINOR)
#define CRC_VERSION_PATCH $(PROJECT_VERSION_PATCH)
#define CRC_VERSION_STRING "$(PROJECT_VERSION)"

#endif /* H_CRC_VERSION */
endef

version:
	@$(file >include/crc/version.h,$(VERSION_CONTENT))
