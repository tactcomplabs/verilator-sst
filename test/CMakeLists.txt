# test/ CMakeLists.txt
# Copyright (C) 2017-2026 Tactical Computing Laboratories, LLC
# All Rights Reserved
# contact@tactcomplabs.com
# See LICENSE in the top level directory for licensing details
#
# ------------------------------------------------ #
# Build the test components
# ------------------------------------------------ #
generate_verilator_component(
  "Counter"
  "${CMAKE_CURRENT_SOURCE_DIR}/counter/Counter.v"
  "${CMAKE_CURRENT_SOURCE_DIR}/counter"
  ""
  "Counter"
  "Direct"
  "clk"
)

generate_verilator_component(
  "Counter"
  "${CMAKE_CURRENT_SOURCE_DIR}/counter/Counter.v"
  "${CMAKE_CURRENT_SOURCE_DIR}/counter"
  ""
  "Counter"
  "Links"
  "clk"
)

generate_verilator_component(
  "Accum"
  "${CMAKE_CURRENT_SOURCE_DIR}/accum/Accum.sv"
  "${CMAKE_CURRENT_SOURCE_DIR}/accum"
  ""
  "Accum"
  "Direct"
  "clk"
)

generate_verilator_component(
  "Accum"
  "${CMAKE_CURRENT_SOURCE_DIR}/accum/Accum.sv"
  "${CMAKE_CURRENT_SOURCE_DIR}/accum"
  ""
  "Accum"
  "Links"
  "clk"
)

generate_verilator_component(
  "Accum1D"
  "${CMAKE_CURRENT_SOURCE_DIR}/accum1D/Accum1D.sv"
  "${CMAKE_CURRENT_SOURCE_DIR}/accum1D"
  ""
  "Accum1D"
  "Direct"
  "clk"
)

generate_verilator_component(
  "Accum1D"
  "${CMAKE_CURRENT_SOURCE_DIR}/accum1D/Accum1D.sv"
  "${CMAKE_CURRENT_SOURCE_DIR}/accum1D"
  ""
  "Accum1D"
  "Links"
  "clk"
)

generate_verilator_component(
  "Scratchpad"
  "${CMAKE_CURRENT_SOURCE_DIR}/scratchpad/Scratchpad.sv"
  "${CMAKE_CURRENT_SOURCE_DIR}/scratchpad"
  ""
  "Scratchpad"
  "Direct"
  "clk"
)

generate_verilator_component(
  "Scratchpad"
  "${CMAKE_CURRENT_SOURCE_DIR}/scratchpad/Scratchpad.sv"
  "${CMAKE_CURRENT_SOURCE_DIR}/scratchpad"
  ""
  "Scratchpad"
  "Links"
  "clk"
)

generate_verilator_component(
  "UART"
  "${CMAKE_CURRENT_SOURCE_DIR}/uart_mem/*.sv"
  "${CMAKE_CURRENT_SOURCE_DIR}/uart_mem"
  ""
  "UART"
  "Direct"
  "clk"
)

generate_verilator_component(
  "UART"
  "${CMAKE_CURRENT_SOURCE_DIR}/uart_mem/*.sv"
  "${CMAKE_CURRENT_SOURCE_DIR}/uart_mem"
  ""
  "UART"
  "Links"
  "clk"
)

if( ENABLE_INOUT_HANDLING )
  generate_verilator_component(
    "Pin"
    "${CMAKE_CURRENT_SOURCE_DIR}/pin/Pin.sv"
    "${CMAKE_CURRENT_SOURCE_DIR}/pin"
    ""
    "Pin"
    "Links"
    "clk"
  )
  generate_verilator_component(
    "Pin"
    "${CMAKE_CURRENT_SOURCE_DIR}/pin/*.sv"
    "${CMAKE_CURRENT_SOURCE_DIR}/pin"
    ""
    "Pin"
    "Direct"
    "clk"
  )
endif()

generate_verilator_component(
  "picorv32"
  "${CMAKE_CURRENT_SOURCE_DIR}/pico/picorv32.v"
  "${CMAKE_CURRENT_SOURCE_DIR}/pico"
  ""
  "PicoRV"
  "Links"
  "clk"
)

generate_verilator_component(
  "picorv32"
  "${CMAKE_CURRENT_SOURCE_DIR}/pico/picorv32.v"
  "${CMAKE_CURRENT_SOURCE_DIR}/pico"
  ""
  "PicoRV"
  "Direct"
  "clk"
)

# ---------------------------------------------------------------------- #
# NVDLA (nv_small) from https://github.com/nvdla/hw
# - Opt-in: fetches the upstream repository and generates its RTL at
#   configure time, then verilates the full design (slow)
# - The RTL is cloned into the build tree, never the source tree
# ---------------------------------------------------------------------- #
option(ENABLE_NVDLA_TEST "Fetch, generate and test the NVDLA nv_small design" OFF)
set(NVDLA_HW_GIT_REF "771f20cc9e69759d7277978eb41e8d47f1547374" CACHE STRING
    "nvdla/hw commit (nv_small branch) used by the NVDLA test")

if( ENABLE_NVDLA_TEST )
  set(NVDLA_HW_DIR "${CMAKE_BINARY_DIR}/nvdla-hw")
  message(STATUS "[NVDLA] Fetching and generating nvdla/hw@${NVDLA_HW_GIT_REF} in ${NVDLA_HW_DIR}")
  execute_process(COMMAND ${CMAKE_CURRENT_SOURCE_DIR}/nvdla/fetch_nvdla.sh
                    ${NVDLA_HW_DIR} ${NVDLA_HW_GIT_REF}
                  RESULT_VARIABLE NVDLA_FETCH_FAIL)
  if(NVDLA_FETCH_FAIL)
    message(FATAL_ERROR "[NVDLA] fetch_nvdla.sh failed; see the messages above")
  endif()
  set(NVDLA_VERILATOR_OPTIONS "-f ${NVDLA_HW_DIR}/verilator_sst_nv_small.f --output-split 20000")

  generate_verilator_component(
    "NVDLA"
    "${CMAKE_CURRENT_SOURCE_DIR}/nvdla/NVDLA.sv"
    "${CMAKE_CURRENT_SOURCE_DIR}/nvdla"
    "${NVDLA_VERILATOR_OPTIONS}"
    "NVDLA"
    "Links"
    "clk"
  )

  generate_verilator_component(
    "NVDLA"
    "${CMAKE_CURRENT_SOURCE_DIR}/nvdla/NVDLA.sv"
    "${CMAKE_CURRENT_SOURCE_DIR}/nvdla"
    "${NVDLA_VERILATOR_OPTIONS}"
    "NVDLA"
    "Direct"
    "clk"
  )
endif()

# ---------------------------------------------------------------------- #
# Add the subdirectory containing the standalone elements used to test
# the generated ones
# ---------------------------------------------------------------------- #
add_subdirectory(test_elements)

# ---------------------------------------------------------------------- #
# Add the test commands to CTest
# ---------------------------------------------------------------------- #
# - One test will run the link based, SST interface
# - One test will run the direct interface which does not use SST::Link
#---------------------- ------------------------------------------------ #
function(add_verilatorsst_test SUBDIRECTORY CYCLE_LIMIT)

  # Set the VTOP variable based on the subdirectory name passed as an argument
  set(VTOP ${SUBDIRECTORY})

  add_test(NAME VerilatorTestLink_${SUBDIRECTORY}
    COMMAND sst ${CMAKE_CURRENT_SOURCE_DIR}/test_elements/verilator-test-component.py -- -m ${VTOP} -i "links" -c ${CYCLE_LIMIT})
  add_test(NAME VerilatorTestDirect_${SUBDIRECTORY}
    COMMAND sst ${CMAKE_CURRENT_SOURCE_DIR}/test_elements/verilator-test-component.py -- -m ${VTOP} -i "direct" -c ${CYCLE_LIMIT})
  # NOTE: the VPI interface currently does not allow inout ports, so the VPI tests aren't added for the Pin example
  if(NOT "${SUBDIRECTORY}" STREQUAL "Pin")
    add_test(NAME VerilatorTestLink_${SUBDIRECTORY}_VPI
      COMMAND sst ${CMAKE_CURRENT_SOURCE_DIR}/test_elements/verilator-test-component.py -- -m ${VTOP} -i "links" -c ${CYCLE_LIMIT} -a "vpi")
    add_test(NAME VerilatorTestDirect_${SUBDIRECTORY}_VPI
      COMMAND sst ${CMAKE_CURRENT_SOURCE_DIR}/test_elements/verilator-test-component.py -- -m ${VTOP} -i "direct" -c ${CYCLE_LIMIT} -a "vpi")
  endif()
endfunction()

add_verilatorsst_test(Counter 50)
add_verilatorsst_test(Accum 50)
add_verilatorsst_test(Accum1D 50)
add_verilatorsst_test(Scratchpad 50)
add_verilatorsst_test(UART 512)
if(ENABLE_INOUT_HANDLING)
add_verilatorsst_test(Pin 50)
endif()
add_verilatorsst_test(PicoRV 200)
if(ENABLE_NVDLA_TEST)
add_verilatorsst_test(NVDLA 200)
endif()
# EOF
