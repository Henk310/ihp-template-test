`default_nettype none

module test03_tor (
  input  wire [7:0] trb,
  input  wire [7:0] aus,
  input  wire [7:0] offd,
  input  wire [7:0] erl,
  input  wire       halt,
  output wire [7:0] getr
);

  assign getr = halt ? 8'h00 : (trb & erl & ~(offd & aus));

`ifdef FORMAL
  always @* begin
    assert ((getr & ~erl) == 8'h00);
    assert ((getr & offd & aus) == 8'h00);

    if (halt) begin
      assert (getr == 8'h00);
    end
  end
`endif

endmodule

`default_nettype wire
