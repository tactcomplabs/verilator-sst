// test/nvdla NVDLA.sv
// Copyright (C) 2017-2026 Tactical Computing Laboratories, LLC
// All Rights Reserved
// contact@tactcomplabs.com
// See LICENSE in the top level directory for licensing details
//
// Thin wrapper around the NVDLA nv_small top level (NV_nvdla) from
// https://github.com/nvdla/hw. The NVDLA RTL itself is not stored in
// this repository; it is fetched and generated at configure time by
// fetch_nvdla.sh when ENABLE_NVDLA_TEST=ON.
//
// The wrapper adapts NV_nvdla to the verilator-sst test flow:
//  - a single clock port (clk) drives both dla_core_clk and dla_csb_clk
//  - a single active-low reset (rstn) drives dla_reset_rstn and direct_reset_
//  - only the CSB register interface and the interrupt are exposed
//  - test/power/clock-gating controls are tied off as in upstream's
//    verif/verilator/nvdla.cpp
//  - the AXI DBB memory interface is tied idle (always ready, never
//    returns responses); the CSB smoke test does not issue DMA traffic
//

module NVDLA (
  input  logic        clk,
  input  logic        rstn,

  // CSB (configuration space bus) register interface
  input  logic        csb2nvdla_valid,
  output logic        csb2nvdla_ready,
  input  logic [15:0] csb2nvdla_addr,     // word address (byte address >> 2)
  input  logic [31:0] csb2nvdla_wdat,
  input  logic        csb2nvdla_write,
  input  logic        csb2nvdla_nposted,
  output logic        nvdla2csb_valid,
  output logic [31:0] nvdla2csb_data,
  output logic        nvdla2csb_wr_complete,

  // Interrupt
  output logic        dla_intr
);

  /* verilator lint_off PINCONNECTEMPTY */
  NV_nvdla u_nvdla (
    .dla_core_clk                  (clk),
    .dla_csb_clk                   (clk),
    .global_clk_ovr_on             (1'b0),
    .tmc2slcg_disable_clock_gating (1'b0),
    .dla_reset_rstn                (rstn),
    .direct_reset_                 (rstn),
    .test_mode                     (1'b0),

    .csb2nvdla_valid               (csb2nvdla_valid),
    .csb2nvdla_ready               (csb2nvdla_ready),
    .csb2nvdla_addr                (csb2nvdla_addr),
    .csb2nvdla_wdat                (csb2nvdla_wdat),
    .csb2nvdla_write               (csb2nvdla_write),
    .csb2nvdla_nposted             (csb2nvdla_nposted),
    .nvdla2csb_valid               (nvdla2csb_valid),
    .nvdla2csb_data                (nvdla2csb_data),
    .nvdla2csb_wr_complete         (nvdla2csb_wr_complete),

    // AXI DBB write address/data/response: always ready, no responses
    .nvdla_core2dbb_aw_awvalid     (),
    .nvdla_core2dbb_aw_awready     (1'b1),
    .nvdla_core2dbb_aw_awid        (),
    .nvdla_core2dbb_aw_awlen       (),
    .nvdla_core2dbb_aw_awaddr      (),
    .nvdla_core2dbb_w_wvalid       (),
    .nvdla_core2dbb_w_wready       (1'b1),
    .nvdla_core2dbb_w_wdata        (),
    .nvdla_core2dbb_w_wstrb        (),
    .nvdla_core2dbb_w_wlast        (),
    .nvdla_core2dbb_b_bvalid       (1'b0),
    .nvdla_core2dbb_b_bready       (),
    .nvdla_core2dbb_b_bid          (8'h0),

    // AXI DBB read address/data: always ready, no responses
    .nvdla_core2dbb_ar_arvalid     (),
    .nvdla_core2dbb_ar_arready     (1'b1),
    .nvdla_core2dbb_ar_arid        (),
    .nvdla_core2dbb_ar_arlen       (),
    .nvdla_core2dbb_ar_araddr      (),
    .nvdla_core2dbb_r_rvalid       (1'b0),
    .nvdla_core2dbb_r_rready       (),
    .nvdla_core2dbb_r_rid          (8'h0),
    .nvdla_core2dbb_r_rlast        (1'b0),
    .nvdla_core2dbb_r_rdata        (64'h0),

    .dla_intr                      (dla_intr),

    // RAM power-down controls: all RAMs powered up
    .nvdla_pwrbus_ram_c_pd         (32'h0),
    .nvdla_pwrbus_ram_ma_pd        (32'h0),
    .nvdla_pwrbus_ram_mb_pd        (32'h0),
    .nvdla_pwrbus_ram_p_pd         (32'h0),
    .nvdla_pwrbus_ram_o_pd         (32'h0),
    .nvdla_pwrbus_ram_a_pd         (32'h0)
  );
  /* verilator lint_on PINCONNECTEMPTY */

endmodule
