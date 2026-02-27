class agent extends component_base;

    sequencer        seq;
    driver           drv;
    monitor          mon;

    mailbox #(packet) gen2drv;
    virtual port_if   vif;
    int               port_id;
    packet_checker    chk;

    function new(string n, component_base p=null);
      super.new(n, p);
      seq     = new("seq", this);
      drv     = new("drv", this);
      mon     = new("mon", this); 
      gen2drv = new();
    endfunction

    function void configure(virtual port_if vif, int port_id, packet_checker chk_h);
      this.vif     = vif;
      this.port_id = port_id;
      this.chk     = chk_h;
      
      // Driver Configuration
      drv.vif     = vif;
      drv.gen2drv = gen2drv;
      drv.port_id = port_id;
      drv.chk     = chk_h;

      // Sequencer Configuration
      seq.port_id = port_id;
      seq.gen2drv = gen2drv;

      // Monitor Configuration
      mon.configure(vif, port_id, chk_h);
    endfunction

    task run(int num_pkts);
      fork
        drv.run();
        mon.run(); 
      join_none

      // Run sequencer (blocking until all packets generated)
      seq.run(num_pkts);

      // Wait for driver to finish sending everything
      @drv.done_e;
    endtask

  endclass