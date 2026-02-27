class sequencer extends component_base;

	mailbox #(packet) gen2drv;
	int port_id;

	function new(string n, component_base p=null);
	  super.new(n,p);
	endfunction

	task run(int num_pkts);
	  packet p;

	  for (int i = 0; i < num_pkts; i++) begin
		p = new($sformatf("pkt_in%0d_%0d", port_id, i));
		if (!p.randomize() with { source == (1 << port_id); }) begin
		  $error("%s: packet randomize failed", pathname());
		end
		gen2drv.put(p);
	  end

	  // SENTINEL: tell driver there are no more packets
	  gen2drv.put(null);
	endtask

  endclass
