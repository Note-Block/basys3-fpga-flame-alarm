// 按钮消抖模块
module buttonClear (
    input wire clk,

    //输入
    input wire btnL_in,    
    input wire btnC_in,  
    input wire btnR_in,  
    input wire btnU_in,   
    input wire btnD_in,    
    input wire sw0_in,    
    input wire sw1_in,    
    input wire sw2_in,     

    //消抖后输出
    output reg btnL_out, 
    output reg btnC_out,  
    output reg btnR_out,  
    output reg btnU_out,
    output reg btnD_out,  
    output reg sw0_out,   
    output reg sw1_out,   
    output reg sw2_out  
);


    reg [22:0] timer_cnt;

    always @(posedge clk) begin
        if (timer_cnt >= 23'd4_999_999) begin
            timer_cnt <= 23'd0;
            // 50ms 刷新状态
            btnL_out <= btnL_in;
            btnC_out <= btnC_in;
            btnR_out <= btnR_in;
            btnU_out <= btnU_in;
            btnD_out <= btnD_in;
            sw0_out  <= sw0_in;
            sw1_out  <= sw1_in;
            sw2_out  <= sw2_in;
        end else begin
            timer_cnt <= timer_cnt + 1'b1;
        end
    end

endmodule