# GNU Makefile

#------------------------------------------------------------------------------
# RUN CONTAINER
#------------------------------------------------------------------------------
.PHONY: test-docker-r

ENGINE := podman
IMG := rstan:2.32.5

test-docker-r:
	$(ENGINE) run --rm --user=root \
	-it -v $(shell pwd):/home/dockeruser $(IMG) bash

RUN_CMD := \
	$(ENGINE) run --rm --user=root \
	-i -v $(shell pwd):/home/dockeruser $(IMG) Rscript

#------------------------------------------------------------------------------
# LOCAL VARS: CODE
#------------------------------------------------------------------------------

CODE_DIR := code/results-mixture-st
UTILS_DIR := $(CODE_DIR)/utils
TARGET_DATA_DIR := results-mixture-st

DATA_SOURCE := results-mdl/task-recognition_standata.rds

RUN_STANMODEL := $(CODE_DIR)/src/run_stanmodel.r
RUN_STANFIT := $(CODE_DIR)/src/run_stanfit.r
RUN_SUMMARY = $(CODE_DIR)/src/run_summary.r

#------------------------------------------------------------------------------
# TARGETS MODALITY AGNOSTIC FILES
#------------------------------------------------------------------------------

DESC = $(TARGET_DATA_DIR)/dataset_description.json
CHANGELOG = $(TARGET_DATA_DIR)/CHANGES
README = $(TARGET_DATA_DIR)/README.md

$(DESC): \
	$(CODE_DIR)/src/generate_dataset_description.r \
	$(CODE_DIR)/sidecars/dataset_description.r 
	$(RUN_CMD) $^ $@

$(CHANGELOG): \
	$(CODE_DIR)/src/generate_changelog.r \
	$(CODE_DIR)/sidecars/changelog.r 
	$(RUN_CMD) $^ $@

$(README): \
	$(CODE_DIR)/src/generate_readme.r \
	$(CODE_DIR)/sidecars/readme.r 
	$(RUN_CMD) $^ $@

#------------------------------------------------------------------------------
# DATA
#------------------------------------------------------------------------------

DATA := $(TARGET_DATA_DIR)/task-recognition_standata.rds

$(DATA): \
	$(CODE_DIR)/src/run_data.r \
	$(DATA_SOURCE) \
	$(CODE_DIR)/utils/get_data.r 
	$(RUN_CMD) $^ $@

STANFILE := $(CODE_DIR)/stan/2HT_mixture_posterior.stan
STANMODEL := $(TARGET_DATA_DIR)/task-recognition_desc-2HT_stanmodel.rds

$(STANMODEL): \
	$(RUN_STANMODEL) \
	$(STANFILE)
	$(RUN_CMD) $^ $@

#------------------------------------------------------------------------------
# TARGETS
#------------------------------------------------------------------------------

# to specify 
# make LARGE=yes
ifeq ($(LARGE),yes)
SAMPLES := posterior_large
SAMPLES_TYPE := LARGE
else
SAMPLES := posterior
SAMPLES_TYPE := POSTERIOR
endif

STS := 2 3 4
N := $(words $(STS))

STANFITS := $(foreach sts,$(STS),$(TARGET_DATA_DIR)/task-recognition_desc-2HT_$(sts)_$(SAMPLES)_stanfit.rds)
STANFITS_SMRY := $(foreach sts,$(STS),$(TARGET_DATA_DIR)/task-recognition_desc-2HT_$(sts)_$(SAMPLES)_stanfit.txt)
PARNAMES := $(UTILS_DIR)/select_parnames_2HT.r
PARNAMES_SMRY := $(UTILS_DIR)/select_summary_parnames_2HT.r


# for stanfit
ifeq ($(LARGE),yes)

define fit_mdls_large
$(1): \
	$(RUN_STANFIT) \
	$(STANMODEL) \
	$(DATA) \
	$(PARNAMES)
	$(RUN_CMD) $$^ $(2) LARGE $$@ 
endef

$(foreach i,\
$(shell seq 1 $(N)),\
$(eval \
$(call fit_mdls_large,\
$(word $(i),$(STANFITS)),\
$(word $(i),$(STS))\
)\
)\
)

else 

define fit_mdls
$(1): \
	$(RUN_STANFIT) \
	$(STANMODEL) \
	$(DATA) \
	$(PARNAMES)
	$(RUN_CMD) $$^ $(2) POSTERIOR $$@ 
endef
$(foreach i,\
$(shell seq 1 $(N)),\
$(eval \
$(call fit_mdls,\
$(word $(i),$(STANFITS)),\
$(word $(i),$(STS))\
)\
)\
)

endif


# for stanfit summary
define run_mdls_smry
$(1): \
	$(RUN_SUMMARY) \
	$(2) \
	$(PARNAMES_SMRY)
	$(RUN_CMD) $$^ $$@
endef

$(foreach i,\
$(shell seq 1 $(N)),\
$(eval \
$(call run_mdls_smry,\
$(word $(i),$(STANFITS_SMRY)),\
$(word $(i),$(STANFITS)),\
)\
)\
)

#------------------------------------------------------------------------------
# PARAMETERS
#------------------------------------------------------------------------------

PARS_STAB := $(TARGET_DATA_DIR)/task-recognition_desc-2HT_$(SAMPLES)_pars_stab.rds

$(PARS_STAB): \
	$(CODE_DIR)/src/run_extract_pars_stability.r \
	$(STANFITS) \
	code/utils/QIofMCMC.r
	$(RUN_CMD) $^ $@

#------------------------------------------------------------------------------
# PLOT
#------------------------------------------------------------------------------

PLOT := $(TARGET_DATA_DIR)/task-recognition_desc-2HT_$(SAMPLES)_pars_stab.pdf

$(PLOT): \
	$(CODE_DIR)/src/run_plot.r \
	$(PARS_STAB)
	$(RUN_CMD) $^ $@

#------------------------------------------------------------------------------
# TARGETS ALL
#------------------------------------------------------------------------------
.PHONY: directories all large

directories:
	mkdir -p $(TARGET_DATA_DIR)

all: directories \
	$(DESC) \
	$(CHANGELOG) \
	$(README) \
	$(DATA) \
	$(STANMODEL) \
	$(STANFITS) \
	$(STANFITS_SMRY) \
	$(PARS_STAB) \
	$(PLOT)