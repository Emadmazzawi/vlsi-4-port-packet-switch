module tb_switch_stageA_QA;
import packet_pkg::*;

// Clock / Reset
bit clk = 0;
always #5 clk = ~clk;
bit rst_n;

// Interfaces
port_if p0 (clk, rst_n);
port_if p1 (clk, rst_n);
port_if p2 (clk, rst_n);
port_if p3 (clk, rst_n);


// DUT
switch_4port dut (
  .p0(p0),
  .p1(p1),
  .p2(p2),
  .p3(p3)
);

// Helpers
function automatic packet mk_pkt(
  string name,
  logic [3:0] src,
  logic [3:0] tgt,
  logic [7:0] dat
);
  packet p;
  begin
	p = new(name);
	p.source = src;
	p.target = tgt;
	p.data   = dat;
	return p;
  end
endfunction

task automatic init_inputs();
  p0.valid_in = 0; p0.source_in = '0; p0.target_in = '0; p0.data_in = '0;
  p1.valid_in = 0; p1.source_in = '0; p1.target_in = '0; p1.data_in = '0;
  p2.valid_in = 0; p2.source_in = '0; p2.target_in = '0; p2.data_in = '0;
  p3.valid_in = 0; p3.source_in = '0; p3.target_in = '0; p3.data_in = '0;
endtask

task automatic apply_reset();
  rst_n = 0;
  repeat (3) @(posedge clk);
  rst_n = 1;
  @(posedge clk);
endtask

task automatic check_reset_outputs();
  if (p0.valid_out || p1.valid_out || p2.valid_out || p3.valid_out)
	$fatal(1, "[RESET] FAIL: valid_out not zero");

  if ((p0.data_out != 8'h00) ||
		  (p1.data_out != 8'h00) ||
		  (p2.data_out != 8'h00) ||
		  (p3.data_out != 8'h00))
		$fatal(1, "[RESET] FAIL: data_out not zero");


  $display("[RESET] PASS");
endtask

// TEST 1: Single Unicast
task automatic test_single_unicast();
  packet tx, rx;

  $display("\n[TEST] Single Unicast (p0 -> p1)");

  tx = mk_pkt("uni", 4'h0, 4'b0010, 8'hA5);

  fork
	p0.drive_packet(tx);
	p1.collect_packet(rx);
  join

  if (rx.source !== tx.source ||
	  rx.target !== tx.target ||
	  rx.data   !== tx.data)
	$fatal(1, "[UNICAST] FAIL");

  $display("[UNICAST] PASS");
endtask

// TEST 2: Independent Unicasts
task automatic test_multi_unicast();
  packet a, b, rx1, rx3;

  $display("\n[TEST] Multiple Independent Unicasts");

  a = mk_pkt("a", 4'h0, 4'b0010, 8'h11); // p0 -> p1
  b = mk_pkt("b", 4'h2, 4'b1000, 8'h22); // p2 -> p3

  fork
	p0.drive_packet(a);
	p2.drive_packet(b);
	p1.collect_packet(rx1);
	p3.collect_packet(rx3);
  join

  if (rx1.data !== a.data || rx3.data !== b.data)
	$fatal(1, "[MULTI-UNICAST] FAIL");

  $display("[MULTI-UNICAST] PASS");
endtask

// TEST 3: Contention (RR sanity)
task automatic test_contention();
  packet a, b, r1, r2;
  bit seen0, seen1;

  $display("\n[TEST] Contention on One Output");

  a = mk_pkt("a", 4'h0, 4'b0100, 8'h30);
  b = mk_pkt("b", 4'h1, 4'b0100, 8'h31);

  fork
	p0.drive_packet(a);
	p1.drive_packet(b);
  join

  p2.collect_packet(r1);
  p2.collect_packet(r2);

  seen0 = (r1.source == 4'h0) || (r2.source == 4'h0);
  seen1 = (r1.source == 4'h1) || (r2.source == 4'h1);

  if (!(seen0 && seen1))
	$fatal(1, "[CONTENTION] FAIL");

  $display("[CONTENTION] PASS");
endtask

// Main
initial begin
  init_inputs();

  $display("  Stage A ? Switch QA Testbench");

  apply_reset();
  check_reset_outputs();

  test_single_unicast();

  apply_reset();
  check_reset_outputs();

  test_multi_unicast();

  apply_reset();
  check_reset_outputs();

  test_contention();

  $display("  ALL STAGE A QA TESTS PASSED");

  #20 $finish;
end

endmodule
