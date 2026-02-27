class monitor extends component_base;

	virtual port_if      vif;
	int                  port_id = 0;
	packet_checker       chk;

	function new(string n, component_base p=null);
	  super.new(n, p);
	endfunction

	function void configure(virtual port_if vif, int port_id, packet_checker chk=null);
	  this.vif      = vif;
	  this.port_id  = port_id;
	  this.chk      = chk;
	endfunction

	task run();
	  packet p;

	  if (vif == null) begin
		$fatal(1, "%s: vif not configured", pathname());
	  end

	  $display("[%0t] %s starting monitor on OUT%0d", $time, pathname(), port_id);

	  forever begin
		// IMPORTANT: collect_packet must use valid_out/source_out/target_out/data_out
		vif.collect_packet(p);

		$display("[%0t] %s observed packet on OUT%0d: src=%b tgt=%b data=0x%0h",
				 $time, pathname(), port_id, p.source, p.target, p.data);

		if (chk != null) chk.add_actual(port_id, p);
	  end
	endtask

  endclass
