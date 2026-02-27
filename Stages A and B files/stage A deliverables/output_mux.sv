module output_mux (
	input  logic [15:0] in_packets [4],
	input  logic [3:0]  grant_onehot,
	output logic [15:0] out_packet
  );

	always_comb begin
	  out_packet = 16'h0000;
	  unique case (1'b1)
		grant_onehot[0]: out_packet = in_packets[0];
		grant_onehot[1]: out_packet = in_packets[1];
		grant_onehot[2]: out_packet = in_packets[2];
		grant_onehot[3]: out_packet = in_packets[3];
		default:         out_packet = 16'h0000;
	  endcase
	end

  endmodule
