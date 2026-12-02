// tb for the simd adder: all 2^18 (a, b, cin, mode) on the core, all 2^17 on the baseline,
// then the registered tops: 16 directed + 4000 random vectors (random mode), 2-edge latency check
// waveform dump: directed part + first 200 random cycles
`include "simd8_top.v"
`include "simd8_beh.v"
`timescale 1ns/1ps
module tb_simd8;
  // part 1: combinational
  reg  [7:0] a, b;
  reg        cin, mode;
  wire [7:0] s_g, s_bs, s_ref, s_ref0;
  wire       cl_g, ch_g, cl_bs, ch_bs, cl_ref, ch_ref, cl_ref0, ch_ref0;

  simd8_core #(.GATED(1)) dut_g  (.a(a), .a_b(~a), .b(b), .b_b(~b), .cin_b(~cin), .mode_b(~mode),
                                  .s(s_g), .c4_lo(cl_g), .c4_hi(ch_g));
  simd8_core #(.GATED(0)) dut_bs (.a(a), .a_b(~a), .b(b), .b_b(~b), .cin_b(~cin), .mode_b(1'b1),
                                  .s(s_bs), .c4_lo(cl_bs), .c4_hi(ch_bs));
  simd8_beh ref_m  (.a(a), .b(b), .cin(cin), .simd_mode(mode), .s(s_ref), .cout_lo(cl_ref), .cout(ch_ref));
  simd8_beh ref_m0 (.a(a), .b(b), .cin(cin), .simd_mode(1'b0), .s(s_ref0), .cout_lo(cl_ref0), .cout(ch_ref0));

  // part 2: registered
  reg        clk;
  reg  [7:0] ra, rb;
  reg        rcin, rmode;
  wire [7:0] rs, rs_bs;
  wire       rcl, rch, rcl_bs, rch_bs;
  simd8_top #(.GATED(1)) dut_top (.clk(clk), .a(ra), .b(rb), .cin(rcin), .simd_mode(rmode),
                                  .s(rs), .cout_lo(rcl), .cout(rch));
  simd8_top #(.GATED(0)) dut_base (.clk(clk), .a(ra), .b(rb), .cin(rcin), .simd_mode(1'b0),
                                   .s(rs_bs), .cout_lo(rcl_bs), .cout(rch_bs));

  localparam NDIR = 16;
  localparam NRND = 4000;
  localparam NV   = NDIR + NRND;
  reg  [17:0] vec [0:NV-1];         
  reg  [17:0] vec_cur, vec_prev;
  reg  [9:0]  exp_out, exp_base, early_out;   
  reg  [8*12:1] phase;              
  integer i, seed, err_g, err_bs, err_reg, err_base, err_lat, nlat, nchk, nchk_base, nm0, nm1;

  // expected {cout, cout_lo, s}
  function [9:0] add_ref (input [17:0] v, input simd);
    reg [4:0] lo, hi;
    begin
      lo = v[3:0] + v[11:8] + v[16];
      hi = v[7:4] + v[15:12] + (simd ? 1'b0 : lo[4]);
      add_ref = {hi[4], lo[4], hi[3:0], lo[3:0]};
    end
  endfunction

  initial clk = 1'b0;
  always #5 clk = ~clk;            

  initial begin
    err_g = 0; err_bs = 0; err_reg = 0; err_base = 0; err_lat = 0; nlat = 0; nchk = 0; nchk_base = 0;
    nm0 = 0; nm1 = 0;

    // part 1: exhaustive, 1 ns per case
    phase = "EXHAUSTIVE";
    for (i = 0; i < (1 << 18); i = i + 1) begin
      {mode, cin, b, a} = i[17:0];
      #1;
      if ({ch_g, cl_g, s_g} !== {ch_ref, cl_ref, s_ref}) begin
        err_g = err_g + 1;
        if (err_g <= 10)
          $display("GATED MISMATCH mode=%b a=%h b=%h cin=%b : cout=%b cout_lo=%b s=%h, expected %b %b %h",
                   mode, a, b, cin, ch_g, cl_g, s_g, ch_ref, cl_ref, s_ref);
      end
      if (!mode && {ch_bs, cl_bs, s_bs} !== {ch_ref0, cl_ref0, s_ref0}) begin
        err_bs = err_bs + 1;
        if (err_bs <= 10)
          $display("BASE MISMATCH a=%h b=%h cin=%b : cout=%b cout_lo=%b s=%h, expected %b %b %h",
                   a, b, cin, ch_bs, cl_bs, s_bs, ch_ref0, cl_ref0, s_ref0);
      end
    end
    $display("Part 1 combinational: gated core %0d cases (both modes), errors = %0d; baseline %0d cases, errors = %0d",
             1 << 18, err_g, 1 << 17, err_bs);

    // part 2: directed, then random
    //            mode  cin   b          a
    vec[0]  = {1'b0, 1'b0, 8'h00, 8'hFF};   
    vec[1]  = {1'b0, 1'b1, 8'h00, 8'hFF};  
    vec[2]  = {1'b0, 1'b0, 8'h00, 8'hFF};   
    vec[3]  = {1'b0, 1'b1, 8'h00, 8'hFF};   
    vec[4]  = {1'b1, 1'b1, 8'h00, 8'hFF};   
    vec[5]  = {1'b1, 1'b0, 8'h00, 8'hFF};   
    vec[6]  = {1'b1, 1'b1, 8'h00, 8'hFF};  
    vec[7]  = {1'b0, 1'b1, 8'h00, 8'hFF};   
    vec[8]  = {1'b0, 1'b0, 8'h01, 8'h0F};   
    vec[9]  = {1'b1, 1'b0, 8'h01, 8'h0F};   
    vec[10] = {1'b0, 1'b1, 8'hFF, 8'hFF};   
    vec[11] = {1'b1, 1'b1, 8'hFF, 8'hFF};   
    vec[12] = {1'b1, 1'b0, 8'h87, 8'h78};   
    vec[13] = {1'b0, 1'b0, 8'h87, 8'h78};   
    vec[14] = {1'b0, 1'b1, 8'h87, 8'h78};   
    vec[15] = {1'b0, 1'b0, 8'h00, 8'h00};
    seed = 2026;
    for (i = 0; i < NRND; i = i + 1)
      vec[NDIR + i] = $random(seed);

    $dumpfile("tb_simd8.vcd");
    $dumpvars(0, tb_simd8);

    ra = 8'b0; rb = 8'b0; rcin = 1'b0; rmode = 1'b0; vec_cur = 18'b0; vec_prev = 18'b0;
    // vector i goes in before edge i, its result is checked after edge i+1
    for (i = 0; i <= NV; i = i + 1) begin
      @(negedge clk);
      phase = (i < 4) ? "SPEC_FF_00" : (i < 8) ? "MODE1_GATE" : (i < NDIR) ? "DIRECTED" : "RANDOM";
      if (i == NDIR + 200) $dumpoff;
      vec_prev = vec_cur;
      if (i < NV) begin
        vec_cur = vec[i];
        {rmode, rcin, rb, ra} = vec[i];
      end
      @(posedge clk);
      #1;
      if (i >= 1) begin
        exp_out  = add_ref(vec_prev, vec_prev[17]);
        exp_base = add_ref(vec_prev, 1'b0);
        nchk = nchk + 1;
        if (vec_prev[17]) nm1 = nm1 + 1; else nm0 = nm0 + 1;
        if ({rch, rcl, rs} !== exp_out) begin
          err_reg = err_reg + 1;
          if (err_reg <= 10)
            $display("REG MISMATCH at %0t ns: mode=%b a=%h b=%h cin=%b -> cout=%b cout_lo=%b s=%h, expected %b %b %h",
                     $time, vec_prev[17], vec_prev[7:0], vec_prev[15:8], vec_prev[16], rch, rcl, rs,
                     exp_out[9], exp_out[8], exp_out[7:0]);
        end
        nchk_base = nchk_base + 1;
        if ({rch_bs, rcl_bs, rs_bs} !== exp_base) begin
          err_base = err_base + 1;
          if (err_base <= 10)
            $display("BASE REG MISMATCH at %0t ns: a=%h b=%h cin=%b -> cout=%b cout_lo=%b s=%h, expected %b %b %h",
                     $time, vec_prev[7:0], vec_prev[15:8], vec_prev[16], rch_bs, rcl_bs, rs_bs,
                     exp_base[9], exp_base[8], exp_base[7:0]);
        end
        // the newer vector must not show yet
        if (i < NV) begin
          early_out = add_ref(vec_cur, vec_cur[17]);
          if (early_out !== exp_out) begin
            nlat = nlat + 1;
            if ({rch, rcl, rs} === early_out) err_lat = err_lat + 1;
          end
        end
      end
    end
    $display("Part 2 registered, %0d checked cycles (%0d directed + %0d random; mode 0: %0d, mode 1: %0d): SIMD errors = %0d, baseline errors = %0d; latency checks = %0d, outputs one edge early = %0d",
             nchk, NDIR, NRND, nm0, nm1, err_reg, err_base, nlat, err_lat);

    if (err_g == 0 && err_bs == 0 && err_reg == 0 && err_base == 0 && err_lat == 0)
      $display("PASS: 0 errors (%0d/%0d combinational gated, %0d/%0d baseline, %0d/%0d registered SIMD and baseline, latency = 2 rising edges)",
               1 << 18, 1 << 18, 1 << 17, 1 << 17, nchk, nchk);
    else
      $display("FAIL: %0d errors (gated %0d, baseline %0d, registered %0d, baseline registered %0d, latency %0d)",
               err_g + err_bs + err_reg + err_base + err_lat, err_g, err_bs, err_reg, err_base, err_lat);
    $finish;
  end
endmodule
