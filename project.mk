################################################################################
# Project object files configuration
################################################################################

# Add project source files
OBJS += $(OUT_PATH)/main.o 
OBJS += $(OUT_PATH)/sound/sound_wtn6170.o

# Detect OS for mkdir command
ifeq ($(OS),Windows_NT)
    MKDIR_CMD = if not exist "$(subst /,\,$(dir $@))" mkdir "$(subst /,\,$(dir $@))"
else
    MKDIR_CMD = mkdir -p $(dir $@)
endif

# Build rules for .c files
$(OUT_PATH)/%.o: ./%.c
	@echo 'Building file: $<'
	@$(MKDIR_CMD)
	@tc32-elf-gcc $(GCC_FLAGS) $(INCLUDE_PATHS) -c -o"$@" "$<"

$(OUT_PATH)/sound/%.o: ./sound/%.c
	@echo 'Building file: $<'
	@$(MKDIR_CMD)
	@tc32-elf-gcc $(GCC_FLAGS) $(INCLUDE_PATHS) -c -o"$@" "$<"

