`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.01.2026 12:08:39
// Design Name: 
// Module Name: tb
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


module tb(
 );
 
    reg clk = 0;
    reg start = 0;
    reg [7:0] txin;
    wire [7:0] rxout;
    wire rxdone, txdone;
 
   wire txrx;
   
 uart dut (clk, start, txin, txrx,txrx, rxout, rxdone, txdone );  ///since transmission and receiving of data is done through one wire hence both Tx and Rx pin need to same
 integer i = 0;
 
 initial 
 begin
 start = 1;
 for(i = 0; i < 10; i = i + 1) begin
 txin = $urandom_range(10 , 200);                              ///to generate random data between range 10 and 200
 @(posedge rxdone);
 @(posedge txdone);                                            ///wait for positive edge of the flags before another stimuli
 end
 $stop; 
 end
 
 always #5 clk = ~clk;
 
 endmodule
 

