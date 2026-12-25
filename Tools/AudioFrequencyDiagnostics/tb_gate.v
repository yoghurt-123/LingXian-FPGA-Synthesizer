module tb;
reg clk=0,rst=1,start=0,valid=0,finish=0;
reg [26:0] z;
reg [9:0] lo,hi;
reg [41:0] var_max;
wire done,use_fft;
adaptive_gate dut(clk,rst,start,valid,finish,z,lo,hi,var_max,done,use_fft);
integer f,k,rc,snr,c,expected,total,err,ns[0:40],ff[0:40],bad[0:40];
task tick;begin #5 clk=1;#5 clk=0;end endtask
initial begin
 tick;rst=0;total=0;err=0;
 for(k=0;k<=40;k=k+1)begin ns[k]=0;ff[k]=0;bad[k]=0;end
 f=$fopen("vectors.txt","r");
 if(!f) begin $display("NO INPUT");$finish;end
 while(total<19200)begin
 rc=$fscanf(f,"%d %d %d %d %d %d",snr,lo,hi,var_max,c,expected);
 if(rc!=6)begin $display("bad header");$finish;end
 start=1;tick;start=0;valid=1;
 for(k=0;k<c;k=k+1)begin
 rc=$fscanf(f,"%d",z);if(rc!=1)begin $display("bad position");$finish;end
 tick;
 end
 valid=0;finish=1;tick;finish=0;
 total=total+1;ns[snr]=ns[snr]+1;
 if(use_fft)ff[snr]=ff[snr]+1;
 if(done!==1 || use_fft!==expected[0])begin err=err+1;bad[snr]=bad[snr]+1;end
 end
 for(k=20;k<=40;k=k+5)$display("SNR=%0d windows=%0d fft=%0d mismatches=%0d",k,ns[k],ff[k],bad[k]);
 $display("total=%0d mismatches=%0d",total,err);
 $finish;
end
endmodule
