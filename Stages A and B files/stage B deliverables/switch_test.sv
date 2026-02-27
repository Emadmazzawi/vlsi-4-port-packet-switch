module switch_test;
import packet_pkg::*;

// 1. CLOCK & RESET
bit clk = 0;
always #5 clk = ~clk;

bit rst_n;
// 2. INTERFACES & DUT
port_if port0 (clk, rst_n),
		port1 (clk, rst_n),
		port2 (clk, rst_n),
		port3 (clk, rst_n);

switch_4port dut (
  .p0(port0), .p1(port1), .p2(port2), .p3(port3)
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

endmodule