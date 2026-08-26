module v_counter
    import vga_timing_pkg::*;
(
    input  logic        clk_pix,
    input  logic        rst_n,
    input  logic        h_max,
    output logic [10:0] v_count,
    output logic        v_max
);
    always_ff @(posedge clk_pix or negedge rst_n) begin
        if (!rst_n)
            v_count <= '0;
        else if (h_max) begin
            if (v_count == V_TOTAL - 1)
                v_count <= '0;
            else
                v_count <= v_count + 1'b1;
        end
    end

    assign v_max = (v_count == V_TOTAL - 1) && h_max;
endmodule
