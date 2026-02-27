typedef enum {UNICAST, MULTICAST, BROADCAST} pkt_type_e;

class packet;
  rand bit [3:0] source;
  rand bit [3:0] target;
  rand bit [7:0] data;
  
  rand pkt_type_e pkt_type; 

  string name;

  function new(string name = "packet", int port_idx = -1);
    this.name = name;
    if (port_idx != -1) begin
      this.source = (1 << port_idx);
      this.source.rand_mode(0);
    end
  endfunction

  // Constraints
  constraint source_onehot { $countones(source) == 1; }
  constraint valid_target  { target != 4'b0000; }
  
  // Sync enum type with target field
  constraint type_consistency {
    (pkt_type == UNICAST)   -> ($countones(target) == 1);
    (pkt_type == BROADCAST) -> (target == 4'b1111);
    (pkt_type == MULTICAST) -> ($countones(target) > 1 && target != 4'b1111);
  }

  // Prevent self-loop (except broadcast)
  constraint no_self_loop {
    if (pkt_type != BROADCAST) {
      (target & source) == 4'b0000;
    }
  }

  function void post_randomize();
    // Optional: Determine type if not randomized
  endfunction

  function void print();
    $display("PACKET %s [%s]: src=%b tgt=%b data=0x%h", 
             name, pkt_type.name(), source, target, data);
  endfunction
endclass