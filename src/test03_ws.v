`default_nettype none

module test03_ws #(
  parameter ABR = 2
) (
  input  wire         tkt,
  input  wire         rs_n,
  input  wire         abl,
  input  wire [7:0]   abl_b,
  input  wire         entn,
  output wire [7:0]   vorn,
  output reg  [ABR:0] anz
);

  reg  [7:0]     sp [0:(1<<ABR)-1];
  reg  [ABR-1:0] anf;

  wire [ABR-1:0] frei;
  wire           abl_ok;
  wire           entn_ok;

  assign vorn    = sp[anf];
  assign frei    = anf + anz[ABR-1:0];
  assign abl_ok  = abl && !anz[ABR];
  assign entn_ok = entn && anz != 0;

  always @(posedge tkt) begin
    if (abl_ok) begin
      sp[frei] <= abl_b;
    end

    if (!rs_n) begin
      anf <= 0;
      anz <= 0;
    end else begin
      if (entn_ok) begin
        anf <= anf + 1'b1;
      end

      if (abl_ok && !entn_ok) begin
        anz <= anz + 1'b1;
      end

      if (entn_ok && !abl_ok) begin
        anz <= anz - 1'b1;
      end
    end
  end

endmodule

`default_nettype wire
