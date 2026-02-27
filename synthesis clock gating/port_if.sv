interface port_if (input bit clk, input bit rst_n);

// 1. Hardware Signals (Keep these for Synthesis)
=

// Input side (TB -> DUT)
logic        valid_in;
logic [3:0]  source_in;
logic [3:0]  target_in;
logic [7:0]  data_in;

// Output side (DUT -> TB)
logic        valid_out;
logic [3:0]  source_out;
logic [3:0]  target_out;
logic [7:0]  data_out;

// Modports
modport dut_mp (
  input   clk, rst_n,
  input   valid_in, source_in, target_in, data_in,
  output  valid_out, source_out, target_out, data_out
);

modport tb_mp (
  input   clk, rst_n,
  output  valid_in, source_in, target_in, data_in,
  input   valid_out, source_out, target_out, data_out
);


// 2. Verification Tasks (HIDE these from Synthesis)

`ifndef SYNTHESIS

  // Drive packet INTO the DUT
  task drive_packet(input packet_pkg::packet p);
	@(posedge clk);
	valid_in  <= 1'b1;
	source_in <= p.source;
	target_in <= p.target;
	data_in   <= p.data;

	@(posedge clk);
	valid_in  <= 1'b0;
  endtask

  // Collect packet FROM the DUT
  task collect_packet(output packet_pkg::packet p);
	do begin
	  @(posedge clk);
	end while (valid_out !== 1'b1);

	// Capture the data immediately
	p = new("mon_pkt");
	p.source = source_out;
	p.target = target_out;
	p.data   = data_out;
  endtask

`endif

endinterface