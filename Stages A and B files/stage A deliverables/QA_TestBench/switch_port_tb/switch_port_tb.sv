`timescale 1ns / 1ps

module switch_port_tb;
	
	//Inputs
	logic        clk;
	logic        rst_n;
	logic        valid_in;
	logic [3:0]  source_in;
	logic [3:0]  target_in;
	logic [7:0]  data_in;
	logic [3:0]  grant_from_targets;
	
	//Outputs
	logic [3:0]  source_out;
	logic [3:0]  target_out;
	logic [7:0]  data_out;
	logic [3:0]  request_to_targets;
	
	//Instantiate the UUT
	switch_port uut(
		.clk(clk),
		.rst_n(rst_n),
		.valid_in(valid_in),
		.source_in(source_in),
		.target_in(target_in),
		.data_in(data_in),
		.grant_from_targets(grant_from_targets),
		
		//Outputs
		.source_out(source_out),
		.target_out(target_out),
		.data_out(data_out),
		.request_to_targets(request_to_targets)
	);
	
	//clock signal
	initial clk = 0;
	always #5 clk = ~clk;
	
	//Setting time limit
	initial begin
		#5000; 
		$display("Forcing simulation stop to prevent zombie job.");
		$finish; 
	end
	
	initial begin
		clk = 0;
		rst_n = 1;
		valid_in = 0;
		source_in = 0;
		target_in = 0;
		data_in = 0;
		grant_from_targets = 0;
		
		//Reset
		#50;
		rst_n = 0;
		#50;
		rst_n = 1;
		
		//Wait for a negative edge to start cleanly
		@(negedge clk);
		
		//Test 1 - handling individual packets
		//packet 1
		valid_in = 1;
		source_in = 4'b0001;
		target_in = 4'b0010;
		data_in = 8'hA3;
		@(negedge clk);
		valid_in = 0;
		
		//delay, then grant
		repeat(2) @(negedge clk);
		grant_from_targets = 4'b0010;
		@(negedge clk);
		grant_from_targets = 0;
		
		
		//packet 2
		repeat(2) @(negedge clk); //short gap
		
		valid_in = 1;
		source_in = 4'b0100;
		target_in = 4'b1000;
		data_in = 8'h5C;
		@(negedge clk);
		valid_in = 0;
		
		repeat(2) @(negedge clk); 
		
		grant_from_targets = 4'b1000;
		@(negedge clk);
		grant_from_targets = 0;
		
		
		//packet 3
		repeat(2) @(negedge clk);
		
		valid_in = 1;
		source_in = 4'b0010;
		target_in = 4'b0100;
		data_in = 8'hFF;
		@(negedge clk);
		valid_in = 0;
		
		repeat(2) @(negedge clk);
		
		grant_from_targets = 4'b0100;
		@(negedge clk);
		grant_from_targets = 0;
		
		
		//packet 4
		repeat(2) @(negedge clk);
		
		valid_in = 1;
		source_in = 4'b1000;
		target_in = 4'b0001;
		data_in = 8'h19;
		@(negedge clk);
		valid_in = 0;
		
		repeat(2) @(negedge clk);
		
		grant_from_targets = 4'b0001;
		@(negedge clk);
		grant_from_targets = 0;
		
		
		//Test 2 - giving 4 sequential grants
		repeat(5) @(negedge clk);
		
		//grant 1
		grant_from_targets = 4'b0001;
		@(negedge clk);
		grant_from_targets = 0;
		
		// Gap
		@(negedge clk); 
		
		//grant 2
		grant_from_targets = 4'b0100;
		@(negedge clk);
		grant_from_targets = 0;
		
		// Gap
		@(negedge clk);
		
		//grant 3
		grant_from_targets = 4'b1000;
		@(negedge clk);
		grant_from_targets = 0;
		
		// Gap
		@(negedge clk);
		
		//grant 4
		grant_from_targets = 4'b0010;
		@(negedge clk);
		grant_from_targets = 0;
		
		
		//Test 3 - Filling the fifo, sending 6 packets
		#100;
		@(negedge clk);
		
		//packet 1
		valid_in = 1; source_in = 4'b0001; target_in = 4'b0010; data_in = 8'hA3;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//packet 2
		valid_in = 1; source_in = 4'b0100; target_in = 4'b1000; data_in = 8'h5C;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//packet 3
		valid_in = 1; source_in = 4'b0010; target_in = 4'b1110; data_in = 8'hFF;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//packet 4
		valid_in = 1; source_in = 4'b1000; target_in = 4'b0100; data_in = 8'h19;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//packet 5
		valid_in = 1; source_in = 4'b0010; target_in = 4'b1100; data_in = 8'h7E;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//packet 6
		valid_in = 1; source_in = 4'b0100; target_in = 4'b1001; data_in = 8'h00;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		
		//GRANTS FOR FIFO TEST
		#100;
		@(negedge clk);
		
		grant_from_targets = 4'b0010;
		@(negedge clk);
		grant_from_targets = 0;
		@(negedge clk);
		
		grant_from_targets = 4'b1000;
		@(negedge clk);
		grant_from_targets = 0;
		@(negedge clk);
		
		grant_from_targets = 4'b1110;
		@(negedge clk);
		grant_from_targets = 0;
		@(negedge clk);
		
		grant_from_targets = 4'b0100;
		@(negedge clk);
		grant_from_targets = 0;
		@(negedge clk);
		
		grant_from_targets = 4'b1100;
		@(negedge clk);
		grant_from_targets = 0;
		@(negedge clk);
		
		grant_from_targets = 4'b1001;
		@(negedge clk);
		grant_from_targets = 0;
		@(negedge clk);
		
		
		
		//Test 4 - Same test but now granting on slower rate
		repeat(3) @(negedge clk);
		rst_n = 0;
		@(negedge clk);
		rst_n = 1;
		
		@(negedge clk);
		
		//packet 1
		valid_in = 1; source_in = 4'b0001; target_in = 4'b0010; data_in = 8'hA3;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//packet 2
		valid_in = 1; source_in = 4'b0100; target_in = 4'b1000; data_in = 8'h5C;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//packet 3
		valid_in = 1; source_in = 4'b0010; target_in = 4'b1110; data_in = 8'hFF;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//packet 4
		valid_in = 1; source_in = 4'b1000; target_in = 4'b0100; data_in = 8'h19;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//packet 5
		valid_in = 1; source_in = 4'b0010; target_in = 4'b1100; data_in = 8'h7E;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//packet 6
		valid_in = 1; source_in = 4'b0100; target_in = 4'b1001; data_in = 8'h00;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		
		//GRANTS FOR FIFO TEST
		#100;
		@(negedge clk);
		
		grant_from_targets = 4'b0010;
		@(negedge clk);
		grant_from_targets = 0;
		repeat(3) @(negedge clk);
		
		grant_from_targets = 4'b1000;
		@(negedge clk);
		grant_from_targets = 0;
		repeat(3) @(negedge clk);
		
		grant_from_targets = 4'b1110;
		@(negedge clk);
		grant_from_targets = 0;
		repeat(3) @(negedge clk);
		
		grant_from_targets = 4'b0100;
		@(negedge clk);
		grant_from_targets = 0;
		repeat(3) @(negedge clk);
		
		grant_from_targets = 4'b1100;
		@(negedge clk);
		grant_from_targets = 0;
		repeat(3) @(negedge clk);
		
		grant_from_targets = 4'b1001;
		@(negedge clk);
		grant_from_targets = 0;
		repeat(3) @(negedge clk);
		
		
		//Test 5 - MULTICAST PACKET TEST
		#100;
		@(negedge clk);
		valid_in = 1; source_in = 4'b0010; target_in = 4'b1101; data_in = 8'h7E;
		@(negedge clk); valid_in = 0;
		repeat(3) @(negedge clk);
		
		grant_from_targets = 4'b0001;
		@(negedge clk);
		grant_from_targets = 0;
		repeat(3) @(negedge clk);
		
		grant_from_targets = 4'b0100;
		@(negedge clk);
		grant_from_targets = 0;
		repeat(3) @(negedge clk);
		
		grant_from_targets = 4'b1000;
		@(negedge clk);
		grant_from_targets = 0;
		repeat(3) @(negedge clk);
		
		
		//Test 6 - PACKET LEGALITY
		#100;
		@(negedge clk);
		
		//packet 1 legal
		valid_in = 1; source_in = 4'b0001; target_in = 4'b0010; data_in = 8'hA3;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//packet 2 illegal source, shouldn't be latched
		valid_in = 1; source_in = 4'b0101; target_in = 4'b1000; data_in = 8'h5C;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//packet 3 illegal target (self loop), shouldn't be latched
		valid_in = 1; source_in = 4'b0010; target_in = 4'b1110; data_in = 8'hFF;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//packet 4 illegal target (zero), shouldn't be latched
		valid_in = 1; source_in = 4'b1000; target_in = 4'b0000; data_in = 8'hFA;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//packet 5 legal
		valid_in = 1; source_in = 4'b0100; target_in = 4'b0001; data_in = 8'h4F;
		@(negedge clk); valid_in = 0;
		@(negedge clk);
		
		//GRANTS FOR TEST 6
		grant_from_targets = 4'b0010;
		@(negedge clk);
		grant_from_targets = 0;
		repeat(3) @(negedge clk);
		
		grant_from_targets = 4'b1000;
		@(negedge clk);
		grant_from_targets = 0;
		repeat(3) @(negedge clk);
		
		grant_from_targets = 4'b1110;
		@(negedge clk);
		grant_from_targets = 0;
		repeat(3) @(negedge clk);
		
		grant_from_targets = 4'b0000;
		@(negedge clk);
		grant_from_targets = 0;
		repeat(3) @(negedge clk);
		
		grant_from_targets = 4'b0001;
		@(negedge clk);
		grant_from_targets = 0;
		repeat(3) @(negedge clk);

	end
	
endmodule