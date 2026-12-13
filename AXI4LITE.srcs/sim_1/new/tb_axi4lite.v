// =====================================================================
// tb_axi4lite.v
// Testbench for AXI4LITE slave: drives a write then a read, checks
// the read data matches what was written. Also demonstrates that
// reg3 (address 0xC) reflects reg3_in directly.
// =====================================================================

`timescale 1ns / 1ps

module tb_axi4lite;

    // ---------------- DUT connections ----------------
    reg  S_AXI_ACLK    = 0;
    reg  S_AXI_ARESETN = 0;

    reg  [3:0]  S_AXI_AWADDR  = 0;
    reg  [2:0]  S_AXI_AWPROT  = 0;
    reg         S_AXI_AWVALID = 0;
    wire        S_AXI_AWREADY;

    reg  [31:0] S_AXI_WDATA   = 0;
    reg  [3:0]  S_AXI_WSTRB   = 0;
    reg         S_AXI_WVALID  = 0;
    wire        S_AXI_WREADY;

    wire [1:0]  S_AXI_BRESP;
    wire        S_AXI_BVALID;
    reg         S_AXI_BREADY  = 0;

    reg  [3:0]  S_AXI_ARADDR  = 0;
    reg  [2:0]  S_AXI_ARPROT  = 0;
    reg         S_AXI_ARVALID = 0;
    wire        S_AXI_ARREADY;

    wire [31:0] S_AXI_RDATA;
    wire [1:0]  S_AXI_RRESP;
    wire        S_AXI_RVALID;
    reg         S_AXI_RREADY  = 0;

    reg  [31:0] reg3_in = 32'hCAFEBABE;   // fixed "status" value for this test

    // ---------------- Instantiate the DUT ----------------
    AXI4LITE dut (
        .S_AXI_ACLK    (S_AXI_ACLK),
        .S_AXI_ARESETN (S_AXI_ARESETN),
        .S_AXI_AWADDR  (S_AXI_AWADDR),
        .S_AXI_AWPROT  (S_AXI_AWPROT),
        .S_AXI_AWVALID (S_AXI_AWVALID),
        .S_AXI_AWREADY (S_AXI_AWREADY),
        .S_AXI_WDATA   (S_AXI_WDATA),
        .S_AXI_WSTRB   (S_AXI_WSTRB),
        .S_AXI_WVALID  (S_AXI_WVALID),
        .S_AXI_WREADY  (S_AXI_WREADY),
        .S_AXI_BRESP   (S_AXI_BRESP),
        .S_AXI_BVALID  (S_AXI_BVALID),
        .S_AXI_BREADY  (S_AXI_BREADY),
        .S_AXI_ARADDR  (S_AXI_ARADDR),
        .S_AXI_ARPROT  (S_AXI_ARPROT),
        .S_AXI_ARVALID (S_AXI_ARVALID),
        .S_AXI_ARREADY (S_AXI_ARREADY),
        .S_AXI_RDATA   (S_AXI_RDATA),
        .S_AXI_RRESP   (S_AXI_RRESP),
        .S_AXI_RVALID  (S_AXI_RVALID),
        .S_AXI_RREADY  (S_AXI_RREADY),
        .reg3_in       (reg3_in)
    );

    // ---------------- Clock: 10ns period ----------------
    always #5 S_AXI_ACLK = ~S_AXI_ACLK;

    // ---------------- Write task ----------------
    task axi_write(input [3:0] addr, input [31:0] data, input [3:0] strb);
        begin
            @(posedge S_AXI_ACLK);
            S_AXI_AWADDR  <= addr;
            S_AXI_AWVALID <= 1;
            S_AXI_WDATA   <= data;
            S_AXI_WSTRB   <= strb;
            S_AXI_WVALID  <= 1;

            // wait until slave accepts both address and data
            wait (S_AXI_AWREADY && S_AXI_WREADY);
            @(posedge S_AXI_ACLK);
            S_AXI_AWVALID <= 0;
            S_AXI_WVALID  <= 0;

            // wait for write response
            S_AXI_BREADY <= 1;
            wait (S_AXI_BVALID);
            @(posedge S_AXI_ACLK);
            S_AXI_BREADY <= 0;

            $display("[%0t] WROTE addr=0x%0h data=0x%0h strb=%b", $time, addr, data, strb);
        end
    endtask

    // ---------------- Read task ----------------
    task axi_read(input [3:0] addr, output [31:0] data);
        begin
            @(posedge S_AXI_ACLK);
            S_AXI_ARADDR  <= addr;
            S_AXI_ARVALID <= 1;

            wait (S_AXI_ARREADY);
            @(posedge S_AXI_ACLK);
            S_AXI_ARVALID <= 0;

            S_AXI_RREADY <= 1;
            wait (S_AXI_RVALID);
            data = S_AXI_RDATA;       // capture before it disappears
            @(posedge S_AXI_ACLK);
            S_AXI_RREADY <= 0;

            $display("[%0t] READ  addr=0x%0h data=0x%0h", $time, addr, data);
        end
    endtask

    // ---------------- Test sequence ----------------
    reg [31:0] read_val;

    initial begin
        // reset pulse
        S_AXI_ARESETN = 0;
        repeat (4) @(posedge S_AXI_ACLK);
        S_AXI_ARESETN = 1;
        @(posedge S_AXI_ACLK);

        // write 0xDEADBEEF to reg0 (addr 0x0), all bytes enabled
        axi_write(4'h0, 32'hDEADBEEF, 4'b1111);

        // write 0x12345678 to reg1 (addr 0x4)
        axi_write(4'h4, 32'h12345678, 4'b1111);

        // read back reg0 - should be 0xDEADBEEF
        axi_read(4'h0, read_val);
        if (read_val === 32'hDEADBEEF)
            $display("PASS: reg0 read matches write");
        else
            $display("FAIL: reg0 expected 0xDEADBEEF got 0x%0h", read_val);

        // read back reg1 - should be 0x12345678
        axi_read(4'h4, read_val);
        if (read_val === 32'h12345678)
            $display("PASS: reg1 read matches write");
        else
            $display("FAIL: reg1 expected 0x12345678 got 0x%0h", read_val);

        // read reg3 (addr 0xC) - should reflect reg3_in directly (0xCAFEBABE)
        axi_read(4'hC, read_val);
        if (read_val === reg3_in)
            $display("PASS: reg3 reflects reg3_in");
        else
            $display("FAIL: reg3 expected 0x%0h got 0x%0h", reg3_in, read_val);

        repeat (5) @(posedge S_AXI_ACLK);
        $display("Simulation finished.");
        $finish;
    end

endmodule