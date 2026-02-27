module router (
	input  logic        in_has_packet [4],
	input  logic [3:0]  in_req_mask    [4],   // per input: req_to_outputs
	output logic [3:0]  req_to_out     [4]    // per output: one bit per input
  );

	always_comb begin
	  for (int o = 0; o < 4; o++) begin
		req_to_out[o] = 4'b0000;
		for (int i = 0; i < 4; i++) begin
		  req_to_out[o][i] = in_has_packet[i] & in_req_mask[i][o];
		end
	  end
	end

  endmodule