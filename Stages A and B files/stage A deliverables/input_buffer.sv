module input_buffer #(
	parameter int WIDTH = 16
  ) (
	input  logic             clk,
	input  logic             rst_n,

	// push side
	input  logic             in_valid,
	input  logic [WIDTH-1:0] in_data,
	output logic             in_ready,

	// pop side
	output logic             out_valid,
	output logic [WIDTH-1:0] out_data,
	input  logic             pop
  );

	logic full;
	logic [WIDTH-1:0] mem;

	always_ff @(posedge clk) begin
	  if (!rst_n) begin
		full <= 1'b0;
		mem  <= '0;
	  end else begin
		// push
		if (in_valid && in_ready) begin
		  mem  <= in_data;
		  full <= 1'b1;
		end

		// pop
		if (pop) begin
		  full <= 1'b0;
		end
	  end
	end

	always_comb begin
	  in_ready  = ~full;
	  out_valid = full;
	  out_data  = mem;
	end

  endmodule
