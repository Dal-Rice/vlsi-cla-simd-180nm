// tb for the 4-bit cla: all 512 inputs combinational, then registered with a 2-edge latency check
`include "cla4_top.v"
`include "cla4_beh.v"
`timescale 1ns/1ps
module tb_cla4;
  // part 1: combinational
  reg  [3:0] a, b;
  reg        cin;
  wire [3:0] s_b3, s_eq, s_ref;
  wire       c_b3, c_eq, c_ref;

  cla4_b3  dut_b3  (.a(a), .a_b(~a), .b(b), .b_b(~b), .cin_b(~cin), .s(s_b3), .c4(c_b3));
  cla4_eq  dut_eq  (.a(a), .b(b), .cin(cin), .s(s_eq), .cout(c_eq));
  cla4_beh ref_beh (.a(a), .b(b), .cin(cin), .s(s_ref), .cout(c_ref));

  // part 2: registered
  reg        clk;
  reg  [3:0] ra, rb;
  reg        rcin;
  wire [3:0] rs;
  wire       rcout;
  cla4_top dut_top (.clk(clk), .a(ra), .b(rb), .cin(rcin), .s(rs), .cout(rcout));

  localparam NDIR = 8;
  localparam NV   = NDIR + 512;
  reg  [8:0] vec [0:NV-1];          
  reg  [4:0] exp_out;               
  reg  [4:0] early_out;             
  reg  [8*12:1] phase;             
  integer i, err_b3, err_eq, err_reg, err_lat, nlat, nchk;

  initial clk = 1'b0;
  always #5 clk = ~clk;             
  initial begin
    $dumpfile("tb_cla4.vcd");
    $dumpvars(0, tb_cla4);
    err_b3 = 0; err_eq = 0; err_reg = 0; err_lat = 0; nlat = 0; nchk = 0;

    // part 1: all 512 inputs, 1 ns each
    phase = "EXHAUSTIVE";
    for (i = 0; i < 512; i = i + 1) begin
      {cin, b, a} = i[8:0];
      #1;
      if ({c_b3, s_b3} !== {c_ref, s_ref}) begin
        err_b3 = err_b3 + 1;
        $display("B3 MISMATCH a=%b b=%b cin=%b : cla4_b3 cout=%b s=%b, expected cout=%b s=%b",
                 a, b, cin, c_b3, s_b3, c_ref, s_ref);
      end
      if ({c_eq, s_eq} !== {c_ref, s_ref}) begin
        err_eq = err_eq + 1;
        $display("EQ MISMATCH a=%b b=%b cin=%b : cla4_eq cout=%b s=%b, expected cout=%b s=%b",
                 a, b, cin, c_eq, s_eq, c_ref, s_ref);
      end
    end
    $display("Part 1 combinational, 512 cases: cla4_b3 errors = %0d, cla4_eq errors = %0d", err_b3, err_eq);

    // part 2: q9 + worst a/b vectors, then all 512 through the flops
    vec[0] = {1'b0, 4'b0000, 4'b1111};   
    vec[1] = {1'b1, 4'b0000, 4'b1111};   
    vec[2] = {1'b0, 4'b0000, 4'b1111};   
    vec[3] = {1'b1, 4'b0000, 4'b1111};   
    vec[4] = {1'b1, 4'b1101, 4'b0000};   
    vec[5] = {1'b0, 4'b1110, 4'b0010};   
    vec[6] = {1'b0, 4'b1111, 4'b1111};   
    vec[7] = {1'b0, 4'b0000, 4'b0000};
    for (i = 0; i < 512; i = i + 1)
      vec[NDIR + i] = i[8:0];

    ra = 4'b0; rb = 4'b0; rcin = 1'b0;
    // vector i goes in before edge i, its sum is checked after edge i+1
    for (i = 0; i <= NV; i = i + 1) begin
      @(negedge clk);
      phase = (i < 4) ? "Q9" : (i < 6) ? "WORST_AB" : (i < NDIR) ? "DIRECTED" : "ALL512_REG";
      if (i < NV) {rcin, rb, ra} = vec[i];
      @(posedge clk);
      #1;
      if (i >= 1) begin
        exp_out = vec[i-1][3:0] + vec[i-1][7:4] + vec[i-1][8];
        nchk = nchk + 1;
        if ({rcout, rs} !== exp_out) begin
          err_reg = err_reg + 1;
          $display("REG MISMATCH at %0t ns: inputs a=%b b=%b cin=%b (applied before the previous edge) -> cout=%b s=%b, expected %b %b",
                   $time, vec[i-1][3:0], vec[i-1][7:4], vec[i-1][8], rcout, rs, exp_out[4], exp_out[3:0]);
        end
        // the newer vector must not show yet
        if (i < NV) begin
          early_out = vec[i][3:0] + vec[i][7:4] + vec[i][8];
          if (early_out !== exp_out) begin
            nlat = nlat + 1;
            if ({rcout, rs} === early_out) err_lat = err_lat + 1;
          end
        end
      end
    end
    $display("Part 2 registered, %0d checked cycles (8 directed + 512): output errors = %0d; latency checks = %0d, outputs one edge early = %0d",
             nchk, err_reg, nlat, err_lat);

    if (err_b3 == 0 && err_eq == 0 && err_reg == 0 && err_lat == 0)
      $display("PASS: 0 errors (512/512 combinational on cla4_b3 and cla4_eq, %0d/%0d registered, latency = 2 rising edges)", nchk, nchk);
    else
      $display("FAIL: %0d errors (cla4_b3 %0d, cla4_eq %0d, registered %0d, latency %0d)",
               err_b3 + err_eq + err_reg + err_lat, err_b3, err_eq, err_reg, err_lat);
    $finish;
  end
endmodule
