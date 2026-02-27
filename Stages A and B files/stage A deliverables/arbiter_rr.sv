module arbiter_rr #(
	parameter int N = 4
  )(
	input  logic         clk,
	input  logic         rst_n,
	input  logic [N-1:0] req,
	output logic [N-1:0] grant,
	output logic         grant_valid
  );

	logic [$clog2(N)-1:0] ptr_q, ptr_d;
	int cand;
	function automatic logic [N-1:0] onehot(input int idx);
	  logic [N-1:0] tmp;
	  begin
		tmp = '0;
		if (idx >= 0 && idx < N) tmp[idx] = 1'b1;
		return tmp;
	  end
	endfunction

	always_comb begin
		grant       = '0;
		grant_valid = 1'b0;
		ptr_d       = ptr_q;


		if (req != '0) begin
		  for (int k = 0; k < N; k++) begin
			cand = (ptr_q + k) % N;
			if (req[cand]) begin
			  grant       = onehot(cand);
			  grant_valid = 1'b1;
			  ptr_d       = logic'((cand + 1) % N);
			  break;
			end
		  end
		end
	  end


	always_ff @(posedge clk or negedge rst_n) begin
	  if (!rst_n) begin
		ptr_q <= '0;
	  end else if (grant_valid) begin
		ptr_q <= ptr_d;
	  end
	end

  endmodule
