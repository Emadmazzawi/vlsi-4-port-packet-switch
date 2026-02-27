class driver extends component_base;

	virtual port_if     vif;
	mailbox #(packet)   gen2drv;
	int                 port_id;
	packet_checker      chk;

	event done_e;

	function new(string n, component_base p=null);
	  super.new(n,p);
	endfunction

	task run();
	  packet p;

	  if (vif == null) $fatal(1, "%s: vif not configured", pathname());
	  if (gen2drv == null) $fatal(1, "%s: gen2drv not configured", pathname());

	  forever begin
		gen2drv.get(p);

		if (p == null) begin
		  -> done_e;
		  break;
		end

		$display("[%0t] %s driving packet on port %0d: src=%b tgt=%b data=0x%0h",
				 $time, pathname(), port_id, p.source, p.target, p.data);

		if (chk != null) chk.add_expected(p);

		vif.drive_packet(p);
	  end
	endtask

  endclass
