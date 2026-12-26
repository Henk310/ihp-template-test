`default_nettype none

module test03_rw (
  input  wire        tkt,
  input  wire        rs_n,
  input  wire [11:0] vtl,
  input  wire [7:0]  offd,
  input  wire [7:0]  erl,
  input  wire        teiln,
  input  wire [6:0]  eig_adr,
  output wire [5:0]  prg_adr,
  input  wire [10:0] prg_wort,
  input  wire        rn_da,
  input  wire [7:0]  rn_b,
  output reg         entn,
  input  wire        rn_voll,
  output reg         abl,
  output wire [7:0]  abl_b,
  input  wire [7:0]  ans,
  output reg  [7:0]  aus,
  output wire [7:0]  getr,
  output reg  [1:0]  fehl
);

  localparam B_SETZ  = 3'd0;
  localparam B_AUSG  = 3'd1;
  localparam B_EING  = 3'd2;
  localparam B_WART  = 3'd3;
  localparam B_BIS   = 3'd4;
  localparam B_HOL   = 3'd5;
  localparam B_SOND  = 3'd6;
  localparam B_SPR   = 3'd7;

  localparam S_IMM   = 2'd0;
  localparam S_MEHR  = 2'd1;
  localparam S_BIT   = 2'd2;
  localparam S_RN    = 2'd3;

  localparam F_KEIN  = 2'd0;
  localparam F_ABL   = 2'd1;
  localparam F_SPAET = 2'd2;
  localparam F_VOLL  = 2'd3;

  localparam ZT_MAX  = 16'hFFFF;

  reg  [5:0]  bz;
  reg  [7:0]  dr;
  reg  [7:0]  trb;
  reg         lbit;
  reg  [2:0]  bitz;
  reg  [15:0] zt;
  reg  [1:0]  vorh;

  reg  [5:0]  bz_f;
  reg  [7:0]  dr_f;
  reg  [7:0]  trb_f;
  reg  [7:0]  aus_f;
  reg         lbit_f;
  reg  [2:0]  bitz_f;
  reg  [15:0] zt_f;
  reg  [1:0]  fehl_f;

  wire [2:0]  bef;
  wire [2:0]  nr;
  wire        wrt;
  wire        ewig;
  wire [3:0]  fak;
  wire [5:0]  zl;
  wire        peg;
  wire [15:0] soll;
  wire [2:0]  bitz_p;
  wire [5:0]  bz_p;
  wire        st_sp;

  assign bef     = prg_wort[10:8];
  assign nr      = prg_wort[4:2];
  assign wrt     = prg_wort[1];
  assign ewig    = prg_wort[0];
  assign fak     = prg_wort[3:0];
  assign zl      = prg_wort[5:0];

  assign peg     = ans[nr];
  assign soll    = {12'd0, fak} * {4'd0, vtl};
  assign bitz_p  = bitz + 3'd1;
  assign bz_p    = bz + 6'd1;
  assign st_sp   = teiln && vorh[1] && ans[1] && (vorh[0] != ans[0]);

  assign prg_adr = bz;
  assign abl_b   = dr;

  test03_tor tor (
    .trb  (trb),
    .aus  (aus),
    .offd (offd),
    .erl  (erl),
    .halt (fehl != F_KEIN || !rs_n),
    .getr (getr)
  );

  always @* begin
    bz_f   = bz;
    dr_f   = dr;
    trb_f  = trb;
    aus_f  = aus;
    lbit_f = lbit;
    bitz_f = bitz;
    zt_f   = (zt == ZT_MAX) ? zt : zt + 16'd1;
    fehl_f = fehl;
    entn   = 1'b0;
    abl    = 1'b0;

    if (fehl != F_KEIN) begin
      zt_f = zt;
    end else if (st_sp) begin
      bz_f   = {5'd0, vorh[0]};
      bitz_f = 3'd0;
      zt_f   = 16'd1;
      trb_f  = 8'h00;
    end else begin
      case (bef)
        B_SETZ: begin
          trb_f[nr] = 1'b1;
          aus_f[nr] = wrt;
          bz_f      = bz_p;
        end

        B_AUSG: begin
          trb_f[nr] = 1'b1;
          aus_f[nr] = dr[7];
          bz_f      = bz_p;
        end

        B_EING: begin
          dr_f   = {dr[6:0], peg};
          lbit_f = peg;
          bz_f   = bz_p;
        end

        B_WART: begin
          if (zt > soll) begin
            fehl_f = F_SPAET;
            zt_f   = zt;
          end else if (zt == soll) begin
            bz_f = bz_p;
            zt_f = 16'd1;
          end
        end

        B_BIS: begin
          if (peg == wrt) begin
            bz_f = bz_p;
            zt_f = 16'd1;
          end else if (!ewig && zt == ZT_MAX) begin
            fehl_f = F_ABL;
            zt_f   = zt;
          end
        end

        B_HOL: begin
          if (rn_da) begin
            entn = 1'b1;
            dr_f = rn_b;
            bz_f = bz_p;
            zt_f = 16'd1;
          end
        end

        B_SOND: begin
          if (prg_wort[7]) begin
            bz_f = dr[7] ? zl : bz_p;
          end else if (prg_wort[6]) begin
            if (dr[7:1] == eig_adr) begin
              bz_f = bz_p;
            end
          end else if (rn_voll) begin
            fehl_f = F_VOLL;
            zt_f   = zt;
          end else begin
            abl  = 1'b1;
            bz_f = bz_p;
          end
        end

        B_SPR: begin
          bz_f = bz_p;

          case (prg_wort[7:6])
            S_IMM: begin
              bz_f = zl;
            end

            S_MEHR: begin
              bitz_f = bitz_p;
              if (bitz_p != 3'd0) begin
                bz_f = zl;
              end
            end

            S_BIT: begin
              if (lbit) begin
                bz_f = zl;
              end
            end

            S_RN: begin
              if (rn_da) begin
                bz_f = zl;
              end
            end
          endcase
        end

        default: ;
      endcase
    end
  end

  always @(posedge tkt) begin
    if (!rs_n) begin
      bz   <= 6'd0;
      dr   <= 8'd0;
      trb  <= 8'd0;
      aus  <= 8'd0;
      lbit <= 1'b0;
      bitz <= 3'd0;
      zt   <= 16'd0;
      fehl <= F_KEIN;
      vorh <= 2'b00;
    end else begin
      bz   <= bz_f;
      dr   <= dr_f;
      trb  <= trb_f;
      aus  <= aus_f;
      lbit <= lbit_f;
      bitz <= bitz_f;
      zt   <= zt_f;
      fehl <= fehl_f;

      if (teiln && fehl == F_KEIN) begin
        vorh <= ans[1:0];
      end
    end
  end

endmodule

`default_nettype wire
