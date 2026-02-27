module switch_4port (
	// 1. NEW TOP-LEVEL PORTS (Required for Synthesis)
	input logic clk,
	input logic rst_n,

	// Interface ports
	port_if p0,
	port_if p1,
	port_if p2,
	port_if p3
  );

	logic [3:0]  in_req_mask   [4];    
	logic        in_has_packet [4];    
	logic [3:0]  in_src        [4];
	logic [3:0]  in_tgt        [4];
	logic [7:0]  in_dat        [4];
	logic [15:0] in_packet     [4];    // {data,target,source} for mux

	logic [3:0] req_to_out [4];        // per output: which inputs request me

	logic [3:0] grant_oh [4];          // per output: granted input onehot
	logic        grant_v  [4];         // per output: grant valid

	logic [3:0] grant_to_in [4];       // per input: which outputs granted me this cycle

	logic [15:0] out_pkt [4];
	logic [3:0]  o_src    [4];
	logic [3:0]  o_tgt    [4];
	logic [7:0]  o_dat    [4];
	
	// 4x Switch Ports (Updated to use global 'clk' and 'rst_n')

	switch_port #(.DEPTH(256), .DATA_WIDTH(16)) u_p0 (
	  .clk               (clk),      
	  .rst_n             (rst_n),    
	  .valid_in          (p0.valid_in),
	  .source_in         (p0.source_in),
	  .target_in         (p0.target_in),
	  .data_in           (p0.data_in),
	  .grant_from_targets(grant_to_in[0]),
	  .source_out        (in_src[0]),
	  .target_out        (in_tgt[0]),
	  .data_out          (in_dat[0]),
	  .request_to_targets(in_req_mask[0])
	);

	switch_port #(.DEPTH(256), .DATA_WIDTH(16)) u_p1 (
	  .clk               (clk),      
	  .rst_n             (rst_n),    
	  .valid_in          (p1.valid_in),
	  .source_in         (p1.source_in),
	  .target_in         (p1.target_in),
	  .data_in           (p1.data_in),
	  .grant_from_targets(grant_to_in[1]),
	  .source_out        (in_src[1]),
	  .target_out        (in_tgt[1]),
	  .data_out          (in_dat[1]),
	  .request_to_targets(in_req_mask[1])
	);

	switch_port #(.DEPTH(256), .DATA_WIDTH(16)) u_p2 (
	  .clk               (clk),     
	  .rst_n             (rst_n),    
	  .valid_in          (p2.valid_in),
	  .source_in         (p2.source_in),
	  .target_in         (p2.target_in),
	  .data_in           (p2.data_in),
	  .grant_from_targets(grant_to_in[2]),
	  .source_out        (in_src[2]),
	  .target_out        (in_tgt[2]),
	  .data_out          (in_dat[2]),
	  .request_to_targets(in_req_mask[2])
	);

	switch_port #(.DEPTH(256), .DATA_WIDTH(16)) u_p3 (
	  .clk               (clk),     
	  .rst_n             (rst_n),    
	  .valid_in          (p3.valid_in),
	  .source_in         (p3.source_in),
	  .target_in         (p3.target_in),
	  .data_in           (p3.data_in),
	  .grant_from_targets(grant_to_in[3]),
	  .source_out        (in_src[3]),
	  .target_out        (in_tgt[3]),
	  .data_out          (in_dat[3]),
	  .request_to_targets(in_req_mask[3])
	);

	// Derive "has_packet" from request mask since switch_port no longer exports it
	always_comb begin
	  for (int i = 0; i < 4; i++) begin
		in_has_packet[i] = |in_req_mask[i];
	  end
	end

	// Canonical packets for muxing
	always_comb begin
	  for (int i = 0; i < 4; i++) begin
		in_packet[i] = {in_dat[i], in_tgt[i], in_src[i]};
	  end
	end

	// Router: build per-output request vectors
	router u_router (
	  .in_has_packet(in_has_packet),
	  .in_req_mask  (in_req_mask),
	  .req_to_out   (req_to_out)
	);

	// 4x Arbiters (Updated to use global 'clk' and 'rst_n')

	arbiter_rr #(.N(4)) u_arb0 (.clk(clk), .rst_n(rst_n), .req(req_to_out[0]), .grant(grant_oh[0]), .grant_valid(grant_v[0]));
	arbiter_rr #(.N(4)) u_arb1 (.clk(clk), .rst_n(rst_n), .req(req_to_out[1]), .grant(grant_oh[1]), .grant_valid(grant_v[1]));
	arbiter_rr #(.N(4)) u_arb2 (.clk(clk), .rst_n(rst_n), .req(req_to_out[2]), .grant(grant_oh[2]), .grant_valid(grant_v[2]));
	arbiter_rr #(.N(4)) u_arb3 (.clk(clk), .rst_n(rst_n), .req(req_to_out[3]), .grant(grant_oh[3]), .grant_valid(grant_v[3]));

	// Transpose grants: grant_to_in[i][o] = grant_oh[o][i] 
	always_comb begin
	  for (int i = 0; i < 4; i++) begin
		grant_to_in[i] = 4'b0000;
		for (int o = 0; o < 4; o++) begin
		  grant_to_in[i][o] = grant_oh[o][i] & grant_v[o];
		end
	  end
	end

	// 4x output muxes, one per output
	output_mux u_mux0 (.in_packets(in_packet), .grant_onehot(grant_oh[0]), .out_packet(out_pkt[0]));
	output_mux u_mux1 (.in_packets(in_packet), .grant_onehot(grant_oh[1]), .out_packet(out_pkt[1]));
	output_mux u_mux2 (.in_packets(in_packet), .grant_onehot(grant_oh[2]), .out_packet(out_pkt[2]));
	output_mux u_mux3 (.in_packets(in_packet), .grant_onehot(grant_oh[3]), .out_packet(out_pkt[3]));

	// Parse selected output packets back to fields
	for (genvar g = 0; g < 4; g++) begin : GEN_PARSE_OUT
	  always_comb begin
		o_dat[g] = out_pkt[g][15:8];
		o_tgt[g] = out_pkt[g][7:4];
		o_src[g] = out_pkt[g][3:0];
	  end
	end

	// Drive outputs to port_if (Output0->p0, ...)
	always_comb begin
	  // defaults
	  p0.valid_out  = 1'b0; p0.source_out = '0; p0.target_out = '0; p0.data_out = '0;
	  p1.valid_out  = 1'b0; p1.source_out = '0; p1.target_out = '0; p1.data_out = '0;
	  p2.valid_out  = 1'b0; p2.source_out = '0; p2.target_out = '0; p2.data_out = '0;
	  p3.valid_out  = 1'b0; p3.source_out = '0; p3.target_out = '0; p3.data_out = '0;

	  // output 0 -> p0
	  p0.valid_out  = grant_v[0];
	  p0.source_out = o_src[0];
	  p0.target_out = o_tgt[0];
	  p0.data_out   = o_dat[0];

	  // output 1 -> p1
	  p1.valid_out  = grant_v[1];
	  p1.source_out = o_src[1];
	  p1.target_out = o_tgt[1];
	  p1.data_out   = o_dat[1];

	  // output 2 -> p2
	  p2.valid_out  = grant_v[2];
	  p2.source_out = o_src[2];
	  p2.target_out = o_tgt[2];
	  p2.data_out   = o_dat[2];

	  // output 3 -> p3
	  p3.valid_out  = grant_v[3];
	  p3.source_out = o_src[3];
	  p3.target_out = o_tgt[3];
	  p3.data_out   = o_dat[3];
	end

  endmodule

