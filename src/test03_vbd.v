`default_nettype none

module test03_vbd (
  input  wire        tkt,
  input  wire        rs_n,
  input  wire        s_tkt,
  input  wire        s_ausw_n,
  input  wire        s_ein,
  output wire        s_aus,
  output wire        ausw,
  output wire [6:0]  adr,
  output wire [15:0] dat,
  output wire        schr,
  output wire        abgeh,
  input  wire [15:0] antw
);

  localparam ANZ_KOPF = 6'd9;
  localparam ANZ_ANTW = 6'd16;
  localparam ANZ_VOLL = 6'd32;
  localparam ANZ_MAX  = 6'd33;

  reg  [2:0]  s_tkt_r;
  reg  [1:0]  s_ausw_r;
  reg  [1:0]  s_ein_r;
  reg  [5:0]  anz;
  reg  [15:0] schb;
  reg  [8:0]  kopf;
  reg         neu;
  reg         b8;

  wire        flk;
  wire        fert;

  assign flk   = s_tkt_r[1] && !s_tkt_r[2] && !s_ausw_r[1];
  assign fert  = s_ausw_r[1] && anz == ANZ_VOLL;

  assign ausw  = kopf[7];
  assign adr   = kopf[6:0];
  assign dat   = schb;
  assign schr  = fert && kopf[8];
  assign abgeh = fert && !kopf[8] && b8;
  assign s_aus = (anz >= ANZ_ANTW) && schb[15];

  always @(posedge tkt) begin
    if (!rs_n) begin
      s_tkt_r  <= 3'b000;
      s_ausw_r <= 2'b11;
      s_ein_r  <= 2'b00;
      anz      <= 6'd0;
      schb     <= 16'd0;
      kopf     <= 9'd0;
      neu      <= 1'b0;
      b8       <= 1'b0;
    end else begin
      s_tkt_r  <= {s_tkt_r[1:0], s_tkt};
      s_ausw_r <= {s_ausw_r[0], s_ausw_n};
      s_ein_r  <= {s_ein_r[0], s_ein};
      neu      <= flk;

      if (s_ausw_r[1]) begin
        anz <= 6'd0;
      end else if (flk && anz != ANZ_MAX) begin
        anz <= anz + 6'd1;
      end

      if (flk) begin
        schb <= {schb[14:0], s_ein_r[1]};
      end

      if (neu && anz == ANZ_KOPF) begin
        kopf <= schb[8:0];
      end

      if (neu && anz == ANZ_ANTW) begin
        schb <= kopf[8] ? 16'd0 : antw;
        b8   <= antw[8];
      end
    end
  end

endmodule

`default_nettype wire
