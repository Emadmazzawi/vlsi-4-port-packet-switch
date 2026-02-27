module packet_parser (
	input  logic [15:0] packet_in,
	output logic [3:0]  source,
	output logic [3:0]  target,
	output logic [7:0]  data
  );
	always_comb begin
	  data   = packet_in[15:8];
	  target = packet_in[7:4];
	  source = packet_in[3:0];
	end
  endmodule
