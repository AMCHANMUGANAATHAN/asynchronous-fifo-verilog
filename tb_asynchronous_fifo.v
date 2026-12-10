`timescale 1ns/1ps

module tb_asynchronous_fifo;
    localparam DATA_WIDTH = 8;
    localparam ADDR_WIDTH = 2; // Depth = 4 for this test.

    reg wr_clk = 0, rd_clk = 0, rst_n = 0;
    reg wr_en = 0, rd_en = 0;
    reg [DATA_WIDTH-1:0] din = 0;
    wire [DATA_WIDTH-1:0] dout;
    wire full, empty;
    integer errors = 0;

    asynchronous_fifo #(.DATA_WIDTH(DATA_WIDTH), .ADDR_WIDTH(ADDR_WIDTH)) dut (
        .wr_clk(wr_clk), .rd_clk(rd_clk), .rst_n(rst_n),
        .wr_en(wr_en), .rd_en(rd_en), .din(din), .dout(dout),
        .full(full), .empty(empty)
    );

    always #5 wr_clk = ~wr_clk;  // 100 MHz
    always #7 rd_clk = ~rd_clk;  // approximately 71.4 MHz

    task write_byte(input [7:0] value);
        begin
            @(negedge wr_clk);
            if (full) begin
                $display("ERROR: FIFO unexpectedly full before write %0d", value);
                errors = errors + 1;
            end else begin
                din = value;
                wr_en = 1;
                @(negedge wr_clk);
                wr_en = 0;
            end
        end
    endtask

    task read_byte(input [7:0] expected);
        begin
            wait (!empty);
            @(negedge rd_clk);
            rd_en = 1;
            @(posedge rd_clk);
            #1;
            if (dout !== expected) begin
                $display("ERROR: expected %0h, received %0h at %0t", expected, dout, $time);
                errors = errors + 1;
            end else begin
                $display("PASS: read %0h at %0t", dout, $time);
            end
            @(negedge rd_clk);
            rd_en = 0;
        end
    endtask

    initial begin
        $dumpfile("fifo.vcd");
        $dumpvars(0, tb_asynchronous_fifo);

        repeat (3) @(negedge wr_clk);
        rst_n = 1;
        repeat (2) @(negedge wr_clk);

        write_byte(8'h11);
        write_byte(8'h22);
        write_byte(8'h33);
        write_byte(8'h44);

        // Allow pointer synchronization, then read in FIFO order.
        read_byte(8'h11);
        read_byte(8'h22);
        read_byte(8'h33);
        read_byte(8'h44);

        repeat (4) @(negedge rd_clk);
        if (!empty) begin
            $display("ERROR: FIFO should be empty after all reads");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED: %0d error(s)", errors);
        $finish;
    end
endmodule
