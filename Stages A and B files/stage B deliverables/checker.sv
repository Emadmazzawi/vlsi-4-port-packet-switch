`ifndef CHECKER_SV
`define CHECKER_SV

import packet_pkg::*;


// 1. SWITCH COVERAGE CLASS
class switch_coverage;
  packet pkt;
  
  bit [1:0] src_id;
  bit [1:0] dst_id;

  covergroup cg_matrix;
	option.per_instance = 1;
	option.name = "cg_matrix";
	cp_src: coverpoint src_id { bins src[] = {0, 1, 2, 3}; }
	cp_dst: coverpoint dst_id { bins dst[] = {0, 1, 2, 3}; }
	cross cp_src, cp_dst;
  endgroup

  covergroup cg_types with function sample(packet p);
	option.per_instance = 1;
	cp_src: coverpoint p.source {
	   bins p0 = {4'b0001}; bins p1 = {4'b0010}; bins p2 = {4'b0100}; bins p3 = {4'b1000};
	}
	cp_type: coverpoint p.target {
	   bins unicast   = {[1:15]} with ($countones(item) == 1);
	   bins multicast = {[1:15]} with ($countones(item) > 1 && item != 4'b1111);
	   bins broadcast = {4'b1111};
	}
	cross cp_src, cp_type;
  endgroup

  function new();
	cg_matrix = new();
	cg_types  = new();
  endfunction

  function void sample(packet p);
	this.pkt = p;
	cg_types.sample(p);
	
	case (p.source)
	  4'b0001: src_id = 0;
	  4'b0010: src_id = 1;
	  4'b0100: src_id = 2;
	  4'b1000: src_id = 3;
	endcase

	for (int i=0; i<4; i++) begin
	  if (p.target[i]) begin 
		dst_id = i;
		cg_matrix.sample(); 
	  end
	end
  endfunction
endclass


// 2. PACKET CHECKER (SCOREBOARD)
class packet_checker;
  
  packet exp_queues[4][$];
  int matched   = 0;
  int mismatches = 0;
  switch_coverage cov;
  bit stop_requested = 0;
  string name;

  function new(string name = "checker");
	this.name = name;
	cov = new();
  endfunction

  function void add_expected(packet p);
	packet p_copy;
	for (int i = 0; i < 4; i++) begin
	  if (p.target[i]) begin
		p_copy = new p; 
		exp_queues[i].push_back(p_copy);
	  end
	end
  endfunction

  // [FIX] Updated to Search for Match (OutOfOrder Support)
  function void add_actual(int port_idx, packet p);
	int match_idx = -1;
	packet exp_p;
	
	// 1. Search the expected queue for a matching packet (Same Source & Data)
	foreach (exp_queues[port_idx][i]) begin
	  if (exp_queues[port_idx][i].source == p.source && 
		  exp_queues[port_idx][i].data   == p.data) begin
		  match_idx = i;
		  break; // Found the first matching packet (preserves order per source)
	  end
	end

	// 2. Evaluate Match
	if (match_idx == -1) begin
	  // No match found in the entire queue
	  $display("[%0t] ERROR: Unexpected/Mismatch packet on Output %0d!", $time, port_idx);
	  $display("    Actual: Src=%b Data=0x%h", p.source, p.data);
	  if (exp_queues[port_idx].size() > 0) begin
		 packet head = exp_queues[port_idx][0];
		 $display("    Head of Queue was: Src=%b Data=0x%h", head.source, head.data);
	  end else begin
		 $display("    Expected Queue was EMPTY.");
	  end
	  mismatches++;
	end else begin
	  // Match Found! Remove it from the queue.
	  exp_p = exp_queues[port_idx][match_idx];
	  exp_queues[port_idx].delete(match_idx);
	  
	  matched++;
	  cov.sample(exp_p); 
	end
  endfunction

  function int pending_expected();
	int total = 0;
	for (int i=0; i<4; i++) begin
	  total += exp_queues[i].size();
	end
	return total;
  endfunction

  function void request_stop();
	stop_requested = 1;
  endfunction
  
  task run();
	wait(stop_requested);
  endtask

  function void report();
	int pending = pending_expected();
	
	$display("\n---------------------------------------------------");
	$display("CHECKER REPORT: %s", name);
	$display("  Total Matched:    %0d", matched);
	$display("  Total Mismatches: %0d", mismatches);
	$display("  Pending Packets:  %0d", pending);
	
	if (pending > 0) begin
	  $display("  [!] FAIL: Packets still pending in queues:");
	  for (int i=0; i<4; i++) begin
		if (exp_queues[i].size() > 0) 
		  $display("      OUT%0d Queue Size: %0d", i, exp_queues[i].size());
	  end
	end

	if (mismatches == 0 && pending == 0 && matched > 0) begin
	  $display("  RESULT: TEST PASSED");
	end else begin
	  $display("  RESULT: TEST FAILED");
	end
	$display("---------------------------------------------------\n");
  endfunction

endclass

`endif
