module switch_port #(
	parameter int DEPTH = 4,
	parameter int DATA_WIDTH = 16
  )(
  input  logic        clk,
  input  logic        rst_n,
  input  logic        valid_in,
  input  logic [3:0]  source_in,
  input  logic [3:0]  target_in,
  input  logic [7:0]  data_in,
  
  input  logic [3:0]  grant_from_targets,

  output logic [3:0]  source_out,
  output logic [3:0]  target_out,
  output logic [7:0]  data_out,
  
  output logic [3:0]  request_to_targets
);
	
	function automatic int calc_log2;
		input int x;
		int res;
		int val;
		begin
			res = 0;
			val = 1;
			while (val < x) begin
				val = val << 1;
				res++;
			end
			calc_log2 = res;
		end
	endfunction
	
	//checking if an incoming packet is legal
	function logic is_packet_legal(input [3:0] source, input [3:0] target);
		logic is_broadcast;
		logic is_target_not_zero;
		logic is_self_loop;
		logic target_legal, source_legal;
		
		is_broadcast = (target == 4'b1111);
		is_target_not_zero = (target != 4'b0000);
		is_self_loop = |(source & target);
		
		source_legal = ($countones(source) == 1);
		target_legal = is_broadcast || (is_target_not_zero && ~is_self_loop);
		
		return source_legal && target_legal;
	endfunction

	localparam int IDX_WIDTH = calc_log2(DEPTH);
	
	logic push_en;
	logic pop_en;
	logic fifo_full;
	logic fifo_empty;
	
	fifo_unit #(
		.DEPTH(DEPTH),
		.DATA_WIDTH(DATA_WIDTH),
		.IDX_WIDTH(IDX_WIDTH)
	) fifo(
		.clk(clk),
		.rst_n(rst_n),
		.source_in(source_in),
		.target_in(target_in),
		.data_in(data_in),
		.push_en(push_en),
		.pop_en(pop_en),
		
		.source_out(source_out),
		.target_out(target_out),
		.data_out(data_out),
		.full(fifo_full),
		.empty(fifo_empty)
	);
	
	//FSM
	typedef enum logic[1:0]{
		IDLE =		 2'd0,  
		LATCH =		 2'd1,
		WAIT_GRANT = 2'd2, 
		POP =		 2'd3  
	} state_t;
	
	state_t state, next_state;
	logic [3:0] remaining_targets, remaining_targets_next;
	
	always_ff @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
		  state <= IDLE;
		  remaining_targets <= 4'b0000;
		end else begin
		  state <= next_state;
		  remaining_targets <= remaining_targets_next;
		end
	  end
	
	//Handle incoming packets regardless of state
	always_comb begin
		push_en = valid_in && !fifo_full && is_packet_legal(source_in, target_in);
	end
	
	
	//Output Handling
	always_comb begin
		pop_en = 1'b0;
		request_to_targets = 4'b0000;
		next_state = state;	
		remaining_targets_next = remaining_targets;
		
		
		unique case (state)
			IDLE: begin
				remaining_targets_next = 4'b0000;
				if (!fifo_empty) begin
					next_state = LATCH;
				end
			end
			
			LATCH: begin
				remaining_targets_next = target_out;
				next_state = WAIT_GRANT;
			end
			
			WAIT_GRANT: begin
				request_to_targets = remaining_targets;
				
				// Clear any granted bits (supports multiple outputs granted same cycle)
				if (|grant_from_targets) begin
					remaining_targets_next = remaining_targets & ~grant_from_targets;
				end
				
				// If all targets were handled, pop the packet
				if (remaining_targets_next == 4'b0000) begin
					next_state = POP;
				end
			end
			
			POP: begin
				pop_en = 1'b1;
				next_state = IDLE;
				remaining_targets_next = 4'b0000;
			end
			
			default: begin
				next_state = IDLE;
				remaining_targets_next = 4'b0000;
			end
		endcase
		
		// Safety: if FIFO becomes empty unexpectedly, force idle-like outputs
		if (fifo_empty) begin
		  request_to_targets = 4'b0000;
		  if (state != IDLE) begin
			next_state = IDLE;
			remaining_targets_next = 4'b0000;
			pop_en = 1'b0;
		  end
		end
	end

endmodule

