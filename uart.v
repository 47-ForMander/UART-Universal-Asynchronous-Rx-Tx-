`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 21.01.2026 14:37:31
// Design Name: 
// Module Name: uart
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module uart(
    input clk,                                                          ///clk rate
    input start,                                                        ///start bit
    input [7:0] txin,                                                   ///8-bit transmission data
    output reg tx,                                                      ///serial i/p transmission pin for transmitting data
    input rx,                                                           ///serial o/p receiving pin for received data
    output [7:0] rxout,                                                 ///8-bit received data
    output rxdone, txdone                                               ///flags to update when transmission or receiving of data is complete
    );
    
 parameter clk_value = 100_000;                                         ///clk rate value
 parameter baud = 9600;                                                 ///desired baud rate
 
 parameter wait_count = clk_value / baud;                               ///wait count or wait period
 
 reg bitDone = 0;                                                       ///to trigger for 1-bit operation when count = wait count    
 integer count = 0;                                                     ///number of clock ticks elapsed
 parameter idle = 0, send = 1, check = 2;                               ///different state parameter
 reg [1:0] state = idle;                                                
 
///////////////////Generate Trigger for Baud Rate
 always@(posedge clk)
 begin
  if(state == idle)
    begin 
    count <= 0;                                                         ///to keep zero count as no bit operation is been done
    end
  else begin
    if(count == wait_count)
       begin
        bitDone <= 1'b1;                                                ///generating trigger for 1-bit operation
        count   <= 0;                                                   ///reseting count
       end
    else
       begin
       count   <= count + 1;
       bitDone <= 1'b0;  
      end    
  end
 
 end
 
 ///////////////////////TX Logic
 reg [9:0] txData;                                                     ///stop+ 8-bit data+ start register
 integer bitIndex = 0;                                                 ///to keep count of number of bits of 8-bit data is been transmitted
 reg [9:0] shifttx = 0;
 
 
 always@(posedge clk)
 begin
 case(state)
 idle : 
     begin
           tx       <= 1'b1;
           txData   <= 0;
           bitIndex <= 0;
           shifttx  <= 0;
           
            if(start == 1'b1)
              begin
                txData <= {1'b1,txin,1'b0};                            ///Logic 1 stop+ 8-bit data+ Logic 0 start bit
                state  <= send;                                        ///jump to send state
              end
            else
              begin           
               state <= idle;
              end
     end
 
  send: begin
           tx       <= txData[bitIndex];                               ///LSB of the 10-bit register
           state    <= check;                                          ///jump to check state
           shifttx  <= {txData[bitIndex], shifttx[9:1]};
  end 
  
  check: 
  begin
       
           
               if(bitIndex <= 9)                                      ///check if all bits of 10-bit register are transmitted
                  begin
                    if(bitDone == 1'b1)                               ///wait for trigger for 1-bit operation
                     begin
                     state <= send;
                     bitIndex <= bitIndex + 1;
                     end
                 end
                else
                begin
                state <= idle;                                        ///if all bits of 10-bit register are transmitted, set all in idle case
                bitIndex <= 0;
                end
            end
 
 default: state <= idle;
 
 endcase
 
 end
 
assign txdone = (bitIndex == 9 && bitDone == 1'b1) ? 1'b1 : 1'b0;     ///update flag of transmitter accordingly
 
 
 ////////////////////////////////RX Logic
 integer rcount = 0;                                                  ///number of clock tick elapsed
 integer rindex = 0;                                                  ///keeps count of bits received so far
 parameter ridle = 0, rwait = 1, recv = 2, rcheck = 3;                ///different state parameter
 reg [1:0] rstate;
 reg [9:0] rxdata;                                                    ///reg to receive the 10-bit data for transmitter side
 always@(posedge clk)
 begin
 case(rstate)
 ridle : 
     begin
      rxdata <= 0;
      rindex <= 0;
      rcount <= 0;
        
         if(rx == 1'b0)                                               ///start of transmission due to logic 0 start
          begin
           rstate <= rwait;                                           ///jump to rwait state
          end
         else
           begin
           rstate <= ridle;
           end
     end
     
rwait : 
begin
      if(rcount < wait_count / 2)                                    ///sample the transmitted data when at the middle of bit duration
         begin
          rcount <= rcount + 1;
          rstate <= rwait;
         end
     else
       begin
          rcount <= 0;
          rstate <= recv;                                            ///jump to recv state and reset rcount
          rxdata <= {rx,rxdata[9:1]};                                ///performs right and rx enters MSB
       end
end
 
 
recv : 
begin
     if(rindex <= 9)                                                ///check if all 10-bits are received
      begin
      if(bitDone == 1'b1)                                           ///wait for trigger
        begin
        rindex <= rindex + 1;
        rstate <= rwait;
        end
      end
      else
        begin
        rstate <= ridle;
        rindex <= 0;
        end
end
 
 
default : rstate <= ridle;
 
 
 endcase
 end
 
 
assign rxout = rxdata[8:1];                                          ///sample only the 8-bit data
assign rxdone = (rindex == 9 && bitDone == 1'b1) ? 1'b1 : 1'b0;      ///update flag of receiver accordingly
 
 
 endmodule