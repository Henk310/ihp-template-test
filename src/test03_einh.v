`default_nettype none

module test03_einh (
  input  wire        tkt,
  input  wire        rs_n,
  input  wire [6:0]  adr,
  input  wire [15:0] dat,
  input  wire        schr,
  input  wire        abgeh,
  output reg  [15:0] antw,
  input  wire [7:0]  ans,
  output wire [7:0]  peg,
  output wire [7:0]  getr,
  output reg         lfd,
  output wire [1:0]  fehl
);

  localparam A_LFD   = 7'd64;
  localparam A_VTL   = 7'd65;
  localparam A_ANS   = 7'd66;
  localparam A_TEILN = 7'd67;
  localparam A_STAT  = 7'd68;
  localparam A_DAT   = 7'd69;
  localparam A_KENN  = 7'd70;
  localparam KENN    = 16'h7B08;

  reg  [10:0] prg_sp [0:63];
  reg  [11:0] vtl;
  reg  [7:0]  offd;
  reg  [7:0]  erl;
  reg         teiln;
  reg  [6:0]  eig_adr;

  wire        an;
  wire [5:0]  prg_adr;
  wire [10:0] prg_wort;
  wire [7:0]  aus;

  wire        entn;
  wire [7:0]  rn_b;
  wire [2:0]  anz_ein;

  wire        abl;
  wire [7:0]  abl_b;
  wire [7:0]  vorn;
  wire [4:0]  anz_aus;

  assign an       = rs_n && lfd;
  assign prg_wort = prg_sp[lfd ? prg_adr : adr[5:0]];
  assign peg      = aus & ~offd;

  test03_rw rw (
    .tkt      (tkt),
    .rs_n     (an),
    .vtl      (vtl),
    .offd     (offd),
    .erl      (erl),
    .teiln    (teiln),
    .eig_adr  (eig_adr),
    .prg_adr  (prg_adr),
    .prg_wort (prg_wort),
    .rn_da    (anz_ein != 3'd0),
    .rn_b     (rn_b),
    .entn     (entn),
    .rn_voll  (anz_aus == 5'd16),
    .abl      (abl),
    .abl_b    (abl_b),
    .ans      (ans),
    .aus      (aus),
    .getr     (getr),
    .fehl     (fehl)
  );

  test03_ws #(.ABR(2)) ws_ein (
    .tkt   (tkt),
    .rs_n  (an),
    .abl   (schr && adr == A_DAT),
    .abl_b (dat[7:0]),
    .entn  (entn),
    .vorn  (rn_b),
    .anz   (anz_ein)
  );

  test03_ws #(.ABR(4)) ws_aus (
    .tkt   (tkt),
    .rs_n  (an),
    .abl   (abl),
    .abl_b (abl_b),
    .entn  (abgeh && adr == A_DAT),
    .vorn  (vorn),
    .anz   (anz_aus)
  );

  always @* begin
    case (adr)
      A_LFD:   antw = {15'd0, lfd};
      A_VTL:   antw = {4'd0, vtl};
      A_ANS:   antw = {offd, erl};
      A_TEILN: antw = {8'd0, teiln, eig_adr};
      A_STAT:  antw = {3'd0, anz_aus, 1'b0, 3'd4 - anz_ein, 1'b0, lfd, fehl};
      A_DAT:   antw = (anz_aus != 5'd0) ? {8'd1, vorn} : 16'd0;
      A_KENN:  antw = KENN;
      default: antw = adr[6] ? 16'd0 : {5'd0, prg_wort};
    endcase
  end

  always @(posedge tkt) begin
    if (rs_n && schr && !lfd && !adr[6]) begin
      prg_sp[adr[5:0]] <= dat[10:0];
    end

    if (!rs_n) begin
      lfd     <= 1'b0;
      vtl     <= 12'd0;
      offd    <= 8'd0;
      erl     <= 8'd0;
      teiln   <= 1'b0;
      eig_adr <= 7'd0;
    end else if (schr) begin
      if (adr == A_LFD) begin
        lfd <= dat[0];
      end

      if (!lfd) begin
        if (adr == A_VTL) begin
          vtl <= dat[11:0];
        end

        if (adr == A_ANS) begin
          offd <= dat[15:8];
          erl  <= dat[7:0];
        end

        if (adr == A_TEILN) begin
          teiln   <= dat[7];
          eig_adr <= dat[6:0];
        end
      end
    end
  end

endmodule

`default_nettype wire
