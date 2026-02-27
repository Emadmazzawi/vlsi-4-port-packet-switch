module switch_test;
import packet_pkg::*;

// 1. CLOCK & RESET
bit clk = 0;
always begin
	#1000;      // <--- THIS IS THE KEY!
	clk = ~clk;
end
bit rst_n;
// 2. INTERFACES & DUT
port_if port0 (clk, rst_n),
		port1 (clk, rst_n),
		port2 (clk, rst_n),
		port3 (clk, rst_n);
    
// NEW FLATTENED INSTANTIATION FOR GLS
switch_4port dut (
  // Global Clock & Reset
  .clk(clk),
  .rst_n(rst_n),

  // PORT 0 CONNECTIONS
  .p0_clk(clk),            // Connect global clk to interface clk
  .p0_rst_n(rst_n),        // Connect global rst to interface rst
  .p0_valid_in(port0.valid_in),
  .p0_source_in(port0.source_in),
  .p0_target_in(port0.target_in),
  .p0_data_in(port0.data_in),
  .p0_valid_out(port0.valid_out),
  .p0_source_out(port0.source_out),
  .p0_target_out(port0.target_out),
  .p0_data_out(port0.data_out),

  // PORT 1 CONNECTIONS
  .p1_clk(clk),
  .p1_rst_n(rst_n),
  .p1_valid_in(port1.valid_in),
  .p1_source_in(port1.source_in),
  .p1_target_in(port1.target_in),
  .p1_data_in(port1.data_in),
  .p1_valid_out(port1.valid_out),
  .p1_source_out(port1.source_out),
  .p1_target_out(port1.target_out),
  .p1_data_out(port1.data_out),

  // PORT 2 CONNECTIONS
  .p2_clk(clk),
  .p2_rst_n(rst_n),
  .p2_valid_in(port2.valid_in),
  .p2_source_in(port2.source_in),
  .p2_target_in(port2.target_in),
  .p2_data_in(port2.data_in),
  .p2_valid_out(port2.valid_out),
  .p2_source_out(port2.source_out),
  .p2_target_out(port2.target_out),
  .p2_data_out(port2.data_out),

  // PORT 3 CONNECTIONS
  .p3_clk(clk),
  .p3_rst_n(rst_n),
  .p3_valid_in(port3.valid_in),
  .p3_source_in(port3.source_in),
  .p3_target_in(port3.target_in),
  .p3_data_in(port3.data_in),
  .p3_valid_out(port3.valid_out),
  .p3_source_out(port3.source_out),
  .p3_target_out(port3.target_out),
  .p3_data_out(port3.data_out)
);

// 3. VERIFICATION COMPONENTS
packet_vc vc0, vc1, vc2, vc3;
packet_checker chk;
event     chk_done_e;

// 4. TEST PARAMETERS
localparam int NUM_PKTS = 200; 
localparam int unsigned DRAIN_TIMEOUT_CYCLES = 50000;

// 5. WAVEFORM DUMPING
initial begin
  $fsdbDumpfile("novas.fsdb");
  $fsdbDumpvars(0, switch_test);
end

// 6. MAIN TEST SCENARIO
initial begin
  int unsigned cycles;

  $display("---------------------------------------------------");
  $display(" STARTING TEST: NUM_PKTS=%0d | SEED=%0d", NUM_PKTS, $get_initial_random_seed());
  $display("---------------------------------------------------");

  // --- Reset Phase ---
  rst_n = 0;
  repeat (10) @(posedge clk);
  rst_n = 1;
  @(posedge clk); 

  // --- Component Initialization ---
  chk = new("checker");
  fork
	begin
	  chk.run();
	  -> chk_done_e;
	end
  join_none

  // Configure VCs (This now internally configures Agents -> Monitors)
  vc0 = new("vc0", null); vc0.configure(port0, 0, chk);
  vc1 = new("vc1", null); vc1.configure(port1, 1, chk);
  vc2 = new("vc2", null); vc2.configure(port2, 2, chk);
  vc3 = new("vc3", null); vc3.configure(port3, 3, chk);

  // --- Run Traffic ---
  // Note: vcX.run() calls agent.run(), which now starts the monitor automatically!
  $display("[%0t] Starting Traffic Injection...", $time);
  fork
	vc0.run(NUM_PKTS);
	vc1.run(NUM_PKTS);
	vc2.run(NUM_PKTS);
	vc3.run(NUM_PKTS);
  join

  $display("[%0t] All VCs finished injecting. Draining...", $time);

  // --- Drain Phase ---
  cycles = 0;
  while ((chk.pending_expected() != 0) && (cycles < DRAIN_TIMEOUT_CYCLES)) begin
	@(posedge clk);
	cycles++;
	if ((cycles % 1000) == 0) begin
	  $display("[%0t] Drain progress: pending=%0d cycles=%0d", 
			   $time, chk.pending_expected(), cycles);
	end
  end

  // --- Final Reporting ---
  if (chk.pending_expected() == 0) begin
	$display("[%0t] SUCCESS: Drain complete after %0d cycles.", $time, cycles);
  end else begin
	$display("[%0t] ERROR: Drain TIMEOUT! Pending=%0d", $time, chk.pending_expected());
  end

  chk.request_stop();
  @chk_done_e;
  
  $display("---------------------------------------------------");
  chk.report();
  $display("---------------------------------------------------");
  $finish;
end
// Bind the assertions to every instance of 'fifo_unit'
//bind fifo_unit switch_assertions u_sva_fifo (
//	.clk(clk),
//	.rst_n(rst_n),
//	.push_en(push_en),
//	.pop_en(pop_en),
//	.full(full),
//	.empty(empty)
//);
endmodule