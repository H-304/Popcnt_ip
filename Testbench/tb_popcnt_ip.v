`timescale 1ns / 1ps

module tb_popcnt_ip;

    reg clk = 0;
    reg resetn = 0;

    reg [3:0] awaddr = 0;
    reg awvalid = 0;
    wire awready;

    reg [31:0] wdata = 0;
    reg [3:0] wstrb = 4'b1111;
    reg wvalid = 0;
    wire wready;

    wire [1:0] bresp;
    wire bvalid;
    reg bready = 0;

    reg [3:0] araddr = 0;
    reg arvalid = 0;
    wire arready;

    wire [31:0] rdata;
    wire [1:0] rresp;
    wire rvalid;
    reg rready = 0;

    reg [31:0] popcnt;
    reg [31:0] clz;
    reg [31:0] ctz;

    integer pass = 0;
    integer fail = 0;

    always #5 clk = ~clk;

    popcnt_ip dut (
        .s_axi_aclk(clk),
        .s_axi_aresetn(resetn),

        .s_axi_awaddr(awaddr),
        .s_axi_awprot(3'b000),
        .s_axi_awvalid(awvalid),
        .s_axi_awready(awready),

        .s_axi_wdata(wdata),
        .s_axi_wstrb(wstrb),
        .s_axi_wvalid(wvalid),
        .s_axi_wready(wready),

        .s_axi_bresp(bresp),
        .s_axi_bvalid(bvalid),
        .s_axi_bready(bready),

        .s_axi_araddr(araddr),
        .s_axi_arprot(3'b000),
        .s_axi_arvalid(arvalid),
        .s_axi_arready(arready),

        .s_axi_rdata(rdata),
        .s_axi_rresp(rresp),
        .s_axi_rvalid(rvalid),
        .s_axi_rready(rready)
    );

    task axi_write;
        input [3:0] addr;
        input [31:0] data;
        begin
            @(negedge clk);
            awaddr = addr;
            wdata = data;
            awvalid = 1;
            wvalid = 1;
            bready = 1;

            fork
                begin
                    @(posedge clk);
                    while (!awready)
                        @(posedge clk);
                    @(negedge clk);
                    awvalid = 0;
                end

                begin
                    @(posedge clk);
                    while (!wready)
                        @(posedge clk);
                    @(negedge clk);
                    wvalid = 0;
                end
            join

            @(posedge clk);
            while (!bvalid)
                @(posedge clk);

            if (bresp != 2'b00)
                $fatal(1, "AXI write error");

            @(negedge clk);
            bready = 0;
        end
    endtask

    task axi_read;
        input [3:0] addr;
        output [31:0] data;
        begin
            @(negedge clk);
            araddr = addr;
            arvalid = 1;
            rready = 0;

            @(posedge clk);
            while (!arready)
                @(posedge clk);

            @(negedge clk);
            arvalid = 0;
            rready = 1;

            @(posedge clk);
            while (!rvalid)
                @(posedge clk);

            data = rdata;

            if (rresp != 2'b00)
                $fatal(1, "AXI read error");

            @(negedge clk);
            rready = 0;
        end
    endtask

    task check_result;
        input [31:0] data;
        input [31:0] exp_popcnt;
        input [31:0] exp_clz;
        input [31:0] exp_ctz;
        begin
            axi_write(4'h0, data);

            repeat (2) @(posedge clk);

            axi_read(4'h4, popcnt);
            axi_read(4'h8, clz);
            axi_read(4'hC, ctz);

            if (popcnt == exp_popcnt &&
                clz == exp_clz &&
                ctz == exp_ctz)
            begin
                pass = pass + 1;

                $display(
                    "%08h    %2d    %2d    %2d    PASS",
                    data, popcnt, clz, ctz
                );
            end
            else
            begin
                fail = fail + 1;

                $display(
                    "%08h    %2d    %2d    %2d    FAIL",
                    data, popcnt, clz, ctz
                );
            end

            #20;
        end
    endtask

    initial begin

        resetn = 0;
        repeat (10) @(negedge clk);
        resetn = 1;

        $display("========== POPCNT_IP TEST ==========");
        $display("DATA_IN     POPCNT CLZ   CTZ   RESULT");

        check_result(32'h00000000, 0, 32, 32);
        check_result(32'hFFFFFFFF, 32, 0, 0);
        check_result(32'h00000001, 1, 31, 0);
        check_result(32'h80000000, 1, 0, 31);
        check_result(32'h00000058, 3, 25, 3);
        check_result(32'hAAAAAAAA, 16, 0, 1);
        check_result(32'h55555555, 16, 1, 0);
        check_result(32'h80000001, 2, 0, 0);
        check_result(32'h12345678, 13, 3, 3);
        check_result(32'h0000FFFF, 16, 16, 0);

        $display("====================================");
        $display("TOTAL: %0d", pass + fail);
        $display("PASS : %0d", pass);
        $display("FAIL : %0d", fail);
        $display("====================================");

        $finish;
    end

    initial begin
        #100000;
        $fatal(1, "Simulation timeout");
    end

endmodule