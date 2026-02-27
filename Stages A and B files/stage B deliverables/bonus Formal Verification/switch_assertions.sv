module switch_assertions (
    input logic clk,
    input logic rst_n,
    input logic push_en,
    input logic pop_en,
    input logic full,
    input logic empty
);

    // PROPERTY 1: NO PACKET LOSS
    property p_no_overflow;
        @(posedge clk) disable iff (!rst_n)
        (push_en) |-> (!full);
    endproperty

    assert_no_overflow: assert property (p_no_overflow)
        else $error("[SVA FAIL] FIFO Overflow detected! Packet Lost.");
    
    // PROPERTY 2: NO DATA CORRUPTION 
    property p_no_underflow;
        @(posedge clk) disable iff (!rst_n)
        (pop_en) |-> (!empty);
    endproperty

    assert_no_underflow: assert property (p_no_underflow)
        else $error("[SVA FAIL] FIFO Underflow detected! Reading Invalid Data.");

endmodule