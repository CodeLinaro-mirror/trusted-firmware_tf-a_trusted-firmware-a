#
# Copyright (c) 2017-2025, Arm Limited and Contributors. All rights reserved.
# Copyright (c) 2018-2021, The Linux Foundation. All rights reserved.
#
# SPDX-License-Identifier: BSD-3-Clause
#

# Make for IPQ96xx QTI platform.

QTI_PLAT_PATH		:=	plat/qti
CHIPSET			:=	${PLAT}

# Define platform-specific macro - default to enabled if not specified
ENABLE_LLCC_CFG			?= 1
ifeq (${ENABLE_LLCC_CFG},1)
$(eval $(call add_define,ENABLE_LLCC_CFG))
endif

# Turn On Separate code & data.
SEPARATE_CODE_AND_RODATA	:=	1
USE_COHERENT_MEM		:=	0
WARMBOOT_ENABLE_DCACHE_EARLY	:=	1
HW_ASSISTED_COHERENCY		:=	1

#Enable errata configs for cortex_a78 and cortex_a55
ERRATA_A55_1530923 		:=	1
ERRATA_A78_1941498 		:=	1
ERRATA_A78_1951500 		:=	1

# Only the A78 gold core implements FEAT_SPE;
# A55 boot core doesn't disable SPE for the whole cluster.
ENABLE_SPE_FOR_NS		:=	3

# Disable the PSCI platform compatibility layer
ENABLE_PLAT_COMPAT		:=	0

# Enable PSCI v1.0 extended state ID format
PSCI_EXTENDED_STATE_ID	:=  1
ARM_RECOM_STATE_ID_ENC  :=  1
PSCI_OS_INIT_MODE	:=  1

COLD_BOOT_SINGLE_CPU		:=	1
PROGRAMMABLE_RESET_ADDRESS	:=	1

RESET_TO_BL31			:=	0

INIT_UNUSED_NS_EL2		:=	1

QTI_SDI_BUILD			:=	1

$(eval $(call assert_boolean,QTI_SDI_BUILD))
$(eval $(call add_define,QTI_SDI_BUILD))

# Disable memory assign service for platforms without coreboot
DISABLE_QTI_MEM_ASSIGN := 1
$(eval $(call assert_boolean,DISABLE_QTI_MEM_ASSIGN))
$(eval $(call add_define,DISABLE_QTI_MEM_ASSIGN))

# AArch32 register context configuration for IPQ96xx
# Default: 0 for 64-bit kernel/U-Boot (includes A78 gold cores)
# Set to 1 or remove override for 32-bit kernel/U-Boot (A55 silver cores only)
override CTX_INCLUDE_AARCH32_REGS	:=	0
WORKAROUND_CVE_2017_5715		:=      0
DYNAMIC_WORKAROUND_CVE_2018_3639	:=      1

ENABLE_STACK_PROTECTOR := strong

# Enable platform-specific linker script for IMEM region
PLAT_EXTRA_LD_SCRIPT := 1
$(eval $(call add_define,PLAT_EXTRA_LD_SCRIPT))

QTI_EXTERNAL_INCLUDES	:=	-I${QTI_PLAT_PATH}/${CHIPSET}/inc			\
				-I${QTI_PLAT_PATH}/common/inc				\
				-I${QTI_PLAT_PATH}/common/inc/$(ARCH)			\
				-I${QTI_PLAT_PATH}/qtiseclib/inc			\
				-I${QTI_PLAT_PATH}/qtiseclib/inc/${CHIPSET}		\

QTI_BL31_SOURCES	:=	$(QTI_PLAT_PATH)/common/src/$(ARCH)/qti_kryo6_silver.S	\
				$(QTI_PLAT_PATH)/common/src/$(ARCH)/qti_kryo6_gold.S	\
				$(QTI_PLAT_PATH)/common/src/$(ARCH)/qti_helpers.S	\
				$(QTI_PLAT_PATH)/common/src/$(ARCH)/qti_uart_console.S	\
				$(QTI_PLAT_PATH)/common/src/qti_stack_protector.c	\
				$(QTI_PLAT_PATH)/${CHIPSET}/src/qti_rng.c		\
				$(QTI_PLAT_PATH)/common/src/qti_common.c		\
				$(QTI_PLAT_PATH)/common/src/qti_interrupt_svc.c		\
				$(QTI_PLAT_PATH)/common/src/qti_pm.c			\
				$(QTI_PLAT_PATH)/ipq-common/src/pm_ps_hold.c		\
				$(QTI_PLAT_PATH)/common/src/qti_topology.c		\
				$(QTI_PLAT_PATH)/common/src/qti_bl31_setup.c		\
				$(QTI_PLAT_PATH)/common/src/qti_gic_v3.c		\
				$(QTI_PLAT_PATH)/common/src/qti_syscall.c		\
				$(QTI_PLAT_PATH)/qtiseclib/src/qtiseclib_cb_interface.c	\
				$(QTI_PLAT_PATH)/ipq-common/src/plat_setup.c		\

# Conditionally include LLCC-specific assembly file
ifeq (${ENABLE_LLCC_CFG},1)
QTI_BL31_SOURCES	+=	$(QTI_PLAT_PATH)/ipq-common/$(ARCH)/plat_helpers.S
endif

# Enable DIAG LOG Console
DIAG_LOG			:=	1
$(eval $(call add_define,DIAG_LOG))

# Enable the Performance Measurement Framework (PMF) and Runtime
# Instrumentation. Both are set explicitly here because the top-level Makefile
# derives ENABLE_PMF from ENABLE_RUNTIME_INSTRUMENTATION before this platform
# makefile is included, so setting only one flag would not propagate.
ENABLE_RUNTIME_INSTRUMENTATION	:=	1
ENABLE_PMF			:=	1

# bl31.mk adds pmf_main.c and the vendor EL3 service (which calls
# pmf_smc_handler), but the PMF SMC handler itself lives in pmf_smc.c, which
# each platform is expected to add. Without it BL31 fails to link.
ifeq (${ENABLE_PMF}, 1)
BL31_SOURCES		+=	lib/pmf/pmf_smc.c
endif

# Include common QTI makefile for conditional compilation
include $(QTI_PLAT_PATH)/common/qti_common.mk

PLAT_INCLUDES		:=	-Iinclude/plat/common/					\

PLAT_INCLUDES		+=	${QTI_EXTERNAL_INCLUDES}

include lib/xlat_tables_v2/xlat_tables.mk
PLAT_BL_COMMON_SOURCES	+=	${XLAT_TABLES_LIB_SRCS}					\
				plat/common/aarch64/crash_console_helpers.S		\
				common/desc_image_load.c				\
				lib/bl_aux_params/bl_aux_params.c			\

#PSCI Sources.
PSCI_SOURCES		:=	plat/common/plat_psci_common.c				\

# GIC driver version used by the platform
QTI_USE_GIC_DRIVER	:=	3
$(eval $(call add_define,QTI_USE_GIC_DRIVER))
# GIC-600 configuration
GICV3_SUPPORT_GIC600	:=	1
# Include GICv3 driver files
include drivers/arm/gic/v3/gicv3.mk

#Timer sources
TIMER_SOURCES		:=	drivers/delay_timer/generic_delay_timer.c	\
				drivers/delay_timer/delay_timer.c		\

#GIC sources.
GIC_SOURCES		:=	plat/common/plat_gicv3.c			\
				${GICV3_SOURCES}				\

CPU_SOURCES		:=	lib/cpus/aarch64/cortex_a78.S			\
				lib/cpus/aarch64/cortex_a55.S			\

# xPU Configuration
XPU_VERSION := v4

# Base xPU support define
ENABLE_XPU	:=	1
$(eval $(call add_define,ENABLE_XPU))

# Include xPU driver
ifeq (${ENABLE_XPU},1)
include drivers/qti/accesscontrol/xpu/xpu.mk
endif

BL31_SOURCES		+=	${QTI_BL31_SOURCES}				\
				${PSCI_SOURCES}					\
				${GIC_SOURCES}					\
				${TIMER_SOURCES}				\
				${CPU_SOURCES}					\

LIB_QTI_PATH	:=	${QTI_PLAT_PATH}/qtiseclib/lib/${CHIPSET}


# Override this on the command line to point to the qtiseclib library which
# will be available in coreboot.org
QTISECLIB_PATH ?=

ifeq ($(QTISECLIB_PATH),)
# if No lib then use stub implementation for qtiseclib interface
$(warning QTISECLIB_PATH is not provided while building, using stub implementation. \
		Please refer docs/plat/qti.rst for more details \
		THIS FIRMWARE WILL NOT BOOT!)
BL31_SOURCES	+=	plat/qti/qtiseclib/src/qtiseclib_interface_stub.c
else
# use library provided by QTISECLIB_PATH
LDFLAGS += -L $(dir $(QTISECLIB_PATH))
LDLIBS += -l$(patsubst lib%.a,%,$(notdir $(QTISECLIB_PATH)))
endif

# Enable NOC error decode for IPQ96xx
ENABLE_NOC_DECODE := 1
# Define feature flag to enable NOC error decode (optional, enabled by default for IPQ96xx)
$(eval $(call add_define,ENABLE_NOC_DECODE))

# Enable NOC for IPQ96xx
ENABLE_ICB := 1
# Define feature flag to enable ICB error handler
$(eval $(call add_define,ENABLE_ICB))

ifeq (${ENABLE_ICB},1)
include drivers/qti/icb/common/icb.mk
endif
