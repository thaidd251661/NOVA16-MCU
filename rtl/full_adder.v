`timescale 1ns/1ps
`default_nettype none
module full_adder(input wire a,b,cin,output wire sum,cout);
 wire p=a^b;
 assign sum=p^cin;
 assign cout=(a&b)|(p&cin);
endmodule
`default_nettype wire
