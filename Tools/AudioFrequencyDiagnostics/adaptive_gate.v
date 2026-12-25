// One 1024-frame record: start, sorted Q11.16 crossings, finish.
// Separate cycles for start/valid/finish. Keep configuration stable through finish.
// Selects estimator only. Buffer input samples upstream for subsequent estimation.
module adaptive_gate(
 input wire clk, rst, start, valid, finish,
 input wire [26:0] z,
 input wire [9:0] lo, hi,
 input wire [41:0] var_max,
 output reg done, use_fft);
 reg [9:0] count;
 reg [26:0] prev, sum;
 reg [53:0] sum_sq;
 wire [26:0] gap = z - prev;
 wire [9:0] n = count - 1'b1;
 wire [63:0] scatter = n * sum_sq - sum * sum;
 wire [63:0] limit = n * (n - 1'b1) * var_max;
 wire bad_count = count < 3 || count < lo || count > hi;
 always @(posedge clk) begin
   if (rst || start) begin
     count <= 0; prev <= 0; sum <= 0; sum_sq <= 0;
     use_fft <= 0; done <= 0;
   end else begin
     done <= finish;
     if (valid) begin
       if (count != 0) begin
         sum <= sum + gap;
         sum_sq <= sum_sq + gap * gap;
       end
       prev <= z;
       count <= count + 1'b1;
     end
     if (finish) use_fft <= bad_count || (scatter > limit);
   end
 end
endmodule
