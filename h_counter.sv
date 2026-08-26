module h_counter
    import vga_timing_pkg::*;
(
    input  logic        clk_pix,
    input  logic        rst_n,
    output logic [11:0] h_count,
    output logic        h_max
);
    always_ff @(posedge clk_pix or negedge rst_n) begin
        if (!rst_n)
            h_count <= '0;
        else if (h_count == H_TOTAL - 1)
            h_count <= '0;
        else
            h_count <= h_count + 1'b1;
    end

    assign h_max = (h_count == H_TOTAL - 1);
endmodule
