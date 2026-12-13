module AXI4LITE #( 
                  parameter C_S_AXI_DATA_WIDTH=32,
                  parameter C_S_AXI_ADDR_WIDTH=4)
                  ( input S_AXI_ACLK, S_AXI_ARESETN, input [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_AWADDR, 
                 input [2:0] S_AXI_AWPROT, input S_AXI_AWVALID, output reg S_AXI_AWREADY,
                 input [C_S_AXI_DATA_WIDTH-1:0] S_AXI_WDATA, input [(C_S_AXI_DATA_WIDTH/8)-1:0] S_AXI_WSTRB, 
                 input S_AXI_WVALID, output reg S_AXI_WREADY, output reg [1:0] S_AXI_BRESP, output reg  S_AXI_BVALID,
                 input S_AXI_BREADY, input [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_ARADDR, input [2:0] S_AXI_ARPROT,
                 input S_AXI_ARVALID, output reg S_AXI_ARREADY, output reg [C_S_AXI_DATA_WIDTH-1:0] S_AXI_RDATA,
                 output reg [1:0] S_AXI_RRESP, output reg S_AXI_RVALID, input S_AXI_RREADY, input [31:0] reg3_in);
                 
reg [C_S_AXI_ADDR_WIDTH-1:0] axi_awaddr;
reg aw_en;

always@(posedge S_AXI_ACLK) begin
         if(~S_AXI_ARESETN) begin
             S_AXI_AWREADY <= 0;
             axi_awaddr <= 0;
             aw_en <= 1;
         end
         else if(~S_AXI_AWREADY && S_AXI_AWVALID && S_AXI_WVALID && aw_en) begin
            S_AXI_AWREADY<=1;
            axi_awaddr<=S_AXI_AWADDR;
            aw_en<=0;
         end
         else if(S_AXI_BVALID && S_AXI_BREADY) begin
             aw_en<=1;
             S_AXI_AWREADY<=0;
         end
         else
            S_AXI_AWREADY<=0;
end


always@(posedge S_AXI_ACLK) begin
       if(~S_AXI_ARESETN) 
            S_AXI_WREADY<=0;
       else if(~S_AXI_WREADY && S_AXI_WVALID && S_AXI_AWVALID && aw_en)
            S_AXI_WREADY<=1;
       else
            S_AXI_WREADY<=0;
end

wire slv_reg_wren = S_AXI_WREADY && S_AXI_WVALID && S_AXI_AWREADY && S_AXI_AWVALID;
reg [31:0] slv_reg0, slv_reg1, slv_reg2;

always@(posedge  S_AXI_ACLK) begin
      if(~S_AXI_ARESETN) begin
            slv_reg0<=0;
            slv_reg1<=0;
            slv_reg2<=0;
      end
      else if (slv_reg_wren)
            case(axi_awaddr[3:2])
                2'b00:  begin
                          if(S_AXI_WSTRB[0])
                             slv_reg0[7:0]<=S_AXI_WDATA[7:0];
                          if (S_AXI_WSTRB[1])
                             slv_reg0[15:8]<=S_AXI_WDATA[15:8];
                          if(S_AXI_WSTRB[2])
                             slv_reg0[23:16]<=S_AXI_WDATA[23:16];
                          if(S_AXI_WSTRB[3])
                             slv_reg0[31:24]<=S_AXI_WDATA[31:24];
                        end
                2'b01:  begin
                          if(S_AXI_WSTRB[0])
                             slv_reg1[7:0]<=S_AXI_WDATA[7:0];
                          if (S_AXI_WSTRB[1])
                             slv_reg1[15:8]<=S_AXI_WDATA[15:8];
                          if(S_AXI_WSTRB[2])
                             slv_reg1[23:16]<=S_AXI_WDATA[23:16];
                          if(S_AXI_WSTRB[3])
                             slv_reg1[31:24]<=S_AXI_WDATA[31:24];
                        end
                2'b10:  begin
                          if(S_AXI_WSTRB[0])
                             slv_reg2[7:0]<=S_AXI_WDATA[7:0];
                          if (S_AXI_WSTRB[1])
                             slv_reg2[15:8]<=S_AXI_WDATA[15:8];
                          if(S_AXI_WSTRB[2])
                             slv_reg2[23:16]<=S_AXI_WDATA[23:16];
                          if(S_AXI_WSTRB[3])
                             slv_reg2[31:24]<=S_AXI_WDATA[31:24];
                        end
               
             endcase    
end            

always@(posedge S_AXI_ACLK) begin
            if(~S_AXI_ARESETN) begin
                 S_AXI_BVALID<=0;
                 S_AXI_BRESP<=2'b00;
            end
            else begin
            if( S_AXI_AWREADY && S_AXI_AWVALID && S_AXI_WREADY && S_AXI_WVALID && ~S_AXI_BVALID) begin
                 S_AXI_BVALID<=1;
                 S_AXI_BRESP<=2'b00;
            end
            else if ( S_AXI_BVALID && S_AXI_BREADY) begin
                 S_AXI_BVALID<=0;
                 S_AXI_BRESP<=2'b00;
            end
            end
end     
               
reg [C_S_AXI_ADDR_WIDTH-1:0] axi_araddr;

always@(posedge S_AXI_ACLK) begin
            if(~S_AXI_ARESETN) begin
                 S_AXI_ARREADY<=0;
                 axi_araddr<=0;
            end
            else begin
                 if( ~S_AXI_ARREADY && S_AXI_ARVALID) begin
                      axi_araddr<=S_AXI_ARADDR;
                      S_AXI_ARREADY<=1;
                 end
                 else begin
                     S_AXI_ARREADY<=0;
                     axi_araddr<=axi_araddr;
                 end
            end
end


reg [31:0] reg_data_out;


always@(*) begin 
    case(axi_araddr[3:2]) 
      2'b00: reg_data_out=slv_reg0;
      2'b01: reg_data_out=slv_reg1;
      2'b10: reg_data_out=slv_reg2;
      2'b11: reg_data_out=reg3_in;
      default: reg_data_out=32'b0;
    endcase
end

always@(posedge S_AXI_ACLK) begin
           if(~S_AXI_ARESETN) begin
                S_AXI_RVALID<=0;
                S_AXI_RRESP<=0;
           end
           else begin
                if(S_AXI_ARREADY && S_AXI_ARVALID && ~S_AXI_RVALID) begin
                         S_AXI_RVALID<=1;
                         S_AXI_RRESP<=2'b00;
                         S_AXI_RDATA<=reg_data_out;
                end
                else if(S_AXI_RVALID && S_AXI_RREADY) begin
                         S_AXI_RVALID<=0;
                         S_AXI_RRESP<=2'b00;
                         S_AXI_RDATA<=S_AXI_RDATA;
                end
          end
end


endmodule
            
            