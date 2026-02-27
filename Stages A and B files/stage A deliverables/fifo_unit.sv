`timescale 1ns / 1ps

module fifo_unit #(
	parameter int DEPTH,
	parameter int DATA_WIDTH,
	parameter int IDX_WIDTH
	)(
	input  logic        clk,
	input  logic        rst_n,
	input  logic [3:0]  source_in,
	input  logic [3:0]  target_in,
	input  logic [7:0]  data_in,
	input  logic        push_en,
	input  logic        pop_en,
	
	output logic [3:0]  source_out,
	output logic [3:0]  target_out,
	output logic [7:0]  data_out,
	output logic        full,
	output logic        empty
	);
	 
	 
	 //Initializing queue
	 logic [DATA_WIDTH-1:0] mem [0:DEPTH-1]; //Array of DATA_WIDTH width and of DEPTH entries
	 logic [IDX_WIDTH - 1:0] push_ptr;
	 logic [IDX_WIDTH - 1:0] pop_ptr;
	 logic [IDX_WIDTH:0] count;
	 
	 //Flatten packets for easy storage
	 logic [DATA_WIDTH-1:0] packet_in_flat;
	 
	 assign packet_in_flat = {data_in, target_in, source_in};
	 
	 //Push logic
	 always_ff @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			push_ptr <= '0;
		end else if (push_en && !full) begin
			mem[push_ptr] <= packet_in_flat;
			push_ptr <= (push_ptr == (DEPTH-1)) ? '0 : (push_ptr + 1'b1);
		end
	 end
	 
	 //Pop logic
	 always_ff @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			pop_ptr <= '0;
		end else if (pop_en && !empty) begin
			pop_ptr <= (pop_ptr == (DEPTH-1)) ? '0 : (pop_ptr + 1'b1);
		end
	 end
	 
	 assign {data_out, target_out, source_out} = mem[pop_ptr]; //expose the head of the queue to be ready to send
	 
	 //Full or empty logic
	 always_ff @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			count <= '0;
		end else begin
			case ({push_en && !full, pop_en && !empty})
				2'b01: count <= count - 1'b1;
				2'b10: count <= count + 1'b1;
				default: count <= count; //cases 00 and 11 are negligible
			endcase
		end
	 end
	 
	 assign full = (count == DEPTH)? 1'b1: 1'b0;
	 assign empty = (count == 0)? 1'b1: 1'b0;

endmodule
