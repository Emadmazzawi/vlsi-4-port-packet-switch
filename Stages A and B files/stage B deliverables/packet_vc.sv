class packet_vc extends component_base;

	agent   agt;
	packet_checker chk;

	function new(string n, component_base p=null);
	  super.new(n, p);
	  agt = new("agt", this);
	endfunction

	function void configure(virtual port_if vif, int id, packet_checker chk_h);
	  chk = chk_h;
	  agt.configure(vif, id, chk_h);
	endfunction

	// Start the agent
	task run(int num_pkts);
	  agt.run(num_pkts);
	endtask

  endclass
