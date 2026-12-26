`default_nettype none

module tt_um_test03 (
  input  wire [7:0] ui_in,
  output wire [7:0] uo_out,
  input  wire [7:0] uio_in,
  output wire [7:0] uio_out,
  output wire [7:0] uio_oe,
  input  wire       ena,
  input  wire       clk,
  input  wire       rst_n
);

  reg  [7:0]  ans_a;
  reg  [7:0]  ans_b;

  wire        s_aus;
  wire        ausw;
  wire        schr;
  wire        abgeh;
  wire [6:0]  adr;
  wire [15:0] dat;

  wire [15:0] antw0;
  wire [15:0] antw1;
  wire [7:0]  peg0;
  wire [7:0]  peg1;
  wire [7:0]  getr0;
  wire [7:0]  getr1;
  wire [1:0]  fehl0;
  wire [1:0]  fehl1;
  wire        lfd0;
  wire        lfd1;

  always @(posedge clk) begin
    ans_a <= uio_in;
    ans_b <= ans_a;
  end

  test03_vbd vbd (
    .tkt      (clk),
    .rs_n     (rst_n),
    .s_tkt    (ui_in[0]),
    .s_ausw_n (ui_in[1]),
    .s_ein    (ui_in[2]),
    .s_aus    (s_aus),
    .ausw     (ausw),
    .adr      (adr),
    .dat      (dat),
    .schr     (schr),
    .abgeh    (abgeh),
    .antw     (ausw ? antw1 : antw0)
  );

  test03_einh einh0 (
    .tkt   (clk),
    .rs_n  (rst_n),
    .adr   (adr),
    .dat   (dat),
    .schr  (schr && !ausw),
    .abgeh (abgeh && !ausw),
    .antw  (antw0),
    .ans   (ans_b),
    .peg   (peg0),
    .getr  (getr0),
    .lfd   (lfd0),
    .fehl  (fehl0)
  );

  test03_einh einh1 (
    .tkt   (clk),
    .rs_n  (rst_n),
    .adr   (adr),
    .dat   (dat),
    .schr  (schr && ausw),
    .abgeh (abgeh && ausw),
    .antw  (antw1),
    .ans   (ans_b),
    .peg   (peg1),
    .getr  (getr1),
    .lfd   (lfd1),
    .fehl  (fehl1)
  );

  assign uio_oe  = getr0 | getr1;
  assign uio_out = (getr0 & peg0) | (getr1 & peg1);
  assign uo_out  = {3'b000, fehl1 != 2'd0, fehl0 != 2'd0, lfd1, lfd0, s_aus};

  wire _unused = &{ena, ui_in[7:3], 1'b0};

endmodule

`default_nettype wire
