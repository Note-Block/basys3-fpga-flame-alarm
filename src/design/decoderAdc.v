// ADC0832 数据解码模块
// 输入：CH0 (0-255)、CH1 (0-255)
// 输出：温度十位BCD、温度个位BCD、烟雾百分比十位BCD、烟雾百分比个位BCD
module decoderAdc (
    input wire [7:0] ch0_data,      //CH0 (0-255)
    input wire [7:0] ch1_data,      //CH1 (0-255)
    
    output reg [3:0] temp_10,     //温 十位 -BCD-
    output reg [3:0] temp_1,     //温 个位 -
    output reg [3:0] smoke_10,    //烟 百分比 十位 -
    output reg [3:0] smoke_1     //烟 百分比 个位 -
);


    reg [23:0] temp_temp;
    reg [15:0] smoke_temp;
    
    reg [6:0] temp_final;           // 最终的温度二进制数值
    reg [6:0] smoke_final;          // 最终的烟雾百分比二进制数值


    always @(*) begin

        //温 Y = -177*X + 48291) / 1024
        if ((177 * ch0_data) > 48291) begin
            temp_final = 7'd0;//防越界
        end else begin
            temp_temp  = (48291 - (177 * ch0_data)) >> 10; // 右移10位 = 除1024
            temp_final = temp_temp[6:0];
        end

        //烟 X * 100 / 255 ->  X * 20 / 51
        smoke_temp  = (ch1_data * 20) / 51;
        smoke_final = (smoke_temp > 99) ? 7'd99 : smoke_temp[6:0]; // 限幅最大 99%

        //二进制转BCD
        temp_10  = temp_final / 10;
        temp_1  = temp_final % 10;
        
        smoke_10 = smoke_final / 10;
        smoke_1 = smoke_final % 10;
    end

endmodule