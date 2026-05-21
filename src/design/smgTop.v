//数码管模块
//主模块：smgTop


module smgDriver(
    input clk,
    input reset_n,
    
    input [7:0] dig0,
    input [7:0] dig1,
    input [7:0] dig2,
    input [7:0] dig3,
    
    output reg [3:0] an,    //位
    output reg [7:0] seg    //段
);

    // 扫描计时器
    reg [16:0] scan_cnt;
    always @(posedge clk or posedge reset_n) begin
        if (reset_n) begin
            scan_cnt <= 0;
        end else begin
            scan_cnt <= scan_cnt + 1;
        end
    end

    // 信号分发
    wire [1:0] scan_sel = scan_cnt[16:15];
    always @(*) begin
        case(scan_sel)
            2'b00: begin 
                an  = 4'b1110;
                seg = dig0;
            end
            2'b01: begin 
                an  = 4'b1101;
                seg = dig1; 
            end
            2'b10: begin 
                an  = 4'b1011;
                seg = dig2; 
            end
            2'b11: begin 
                an  = 4'b0111;
                seg = dig3; 
            end
            default: begin 
                an  = 4'b1111;
                seg = 8'hFF;    // 全灭
            end
        endcase
    end
endmodule



module smgEngine(

    input [5:0] char_idx3,
    input [5:0] char_idx2,
    input [5:0] char_idx1,
    input [5:0] char_idx0,
    
    
    output reg [7:0] dig3,
    output reg [7:0] dig2,
    output reg [7:0] dig1,
    output reg [7:0] dig0
);

    //字符解码 段低有效
    function [7:0] decode_char;
        input [5:0] index;
        case(index)
            // 0-9
            6'd0:  decode_char = 8'b11000000; // 0
            6'd1:  decode_char = 8'b11111001; // 1
            6'd2:  decode_char = 8'b10100100; // 2
            6'd3:  decode_char = 8'b10110000; // 3
            6'd4:  decode_char = 8'b10011001; // 4
            6'd5:  decode_char = 8'b10010010; // 5
            6'd6:  decode_char = 8'b10000010; // 6
            6'd7:  decode_char = 8'b11111000; // 7
            6'd8:  decode_char = 8'b10000000; // 8
            6'd9:  decode_char = 8'b10010000; // 9
            
            // a-z (10-35) 
            6'd10: decode_char = 8'b10001000; // A
            6'd11: decode_char = 8'b10000011; // B
            6'd12: decode_char = 8'b11000110; // C
            6'd13: decode_char = 8'b10100001; // D
            6'd14: decode_char = 8'b10000110; // E
            6'd15: decode_char = 8'b10001110; // F
            6'd16: decode_char = 8'b11000010; // G
            6'd17: decode_char = 8'b10001011; // H
            6'd18: decode_char = 8'b11001111; // I
            6'd19: decode_char = 8'b11110001; // J
            6'd20: decode_char = 8'b10001010; // K
            6'd21: decode_char = 8'b11000111; // L
            6'd22: decode_char = 8'b11001000; // M
            6'd23: decode_char = 8'b10101011; // N
            6'd24: decode_char = 8'b10100011; // O
            6'd25: decode_char = 8'b10001100; // P
            6'd26: decode_char = 8'b10011000; // Q
            6'd27: decode_char = 8'b10101111; // R
            6'd28: decode_char = 8'b10011011; // S
            6'd29: decode_char = 8'b10000111; // T
            6'd30: decode_char = 8'b11000001; // U
            6'd31: decode_char = 8'b11110011; // V
            6'd32: decode_char = 8'b10000001; // W
            6'd33: decode_char = 8'b10001001; // X
            6'd34: decode_char = 8'b10010001; // Y
            6'd35: decode_char = 8'b10101101; // Z

            // 符号 (36-42)
            6'd36: decode_char = 8'b10001111; // +
            6'd37: decode_char = 8'b10111111; // -
            6'd38: decode_char = 8'b11011011; // %
            6'd39: decode_char = 8'b01111111; // .
            6'd40: decode_char = 8'b01111101; // !
            6'd41: decode_char = 8'b11111111; // 空格 " "
            6'd42: decode_char = 8'b10011100; // "°"

            default: decode_char = 8'b11111111; // 全灭
        endcase
    endfunction


    always @(*) begin
        dig3 = decode_char(char_idx3);
        dig2 = decode_char(char_idx2);
        dig1 = decode_char(char_idx1);
        dig0 = decode_char(char_idx0);
    end

endmodule



module smgTop (
    
    input  clk,
    input  btnC,             //高复位
    
    input [3:0] temp_10,   //温 十位 BCD
    input [3:0] temp_1,   //温 个位 BCD
    input [3:0] smoke_10,  //烟百分比 十位 BCD
    input [3:0] smoke_1,  //烟百分比 个位 BCD
    
    //状态控制: 00:无值NULL, 01:正常OKAY, 10:预警WARN, 11:报警ALRM
    input [1:0] status_code, 
    
    //显示选择: 00:全灭, 01:温度, 10:烟雾, 11:状态
    input [1:0] sel_mode,    

    //
    output [3:0] an,
    output [7:0] seg
);

    
    reg  [5:0] r_idx3, r_idx2, r_idx1, r_idx0;
    wire [7:0] w_d3, w_d2, w_d1, w_d0;

    
    always @(*) begin
        case(sel_mode)
            2'b00: begin // 模式00:
                r_idx3 = 6'd41; //空格 " "
                r_idx2 = 6'd41;
                r_idx1 = 6'd41;
                r_idx0 = 6'd41;
            end
            2'b01: begin // 模式 01: 温度静态显示 (xx°C)
                r_idx3 = {2'b00, temp_10}; // 自动补全为 6 位宽索引
                r_idx2 = {2'b00, temp_1}; 
                r_idx1 = 6'd42;              // '°' 字符
                r_idx0 = 6'd12;              // 'C' 字符
            end
            2'b10: begin // 模式 10: 烟雾静态显示 (xx %")
                r_idx3 = {2'b00, smoke_10};
                r_idx2 = {2'b00, smoke_1};
                r_idx1 = 6'd41;              // 空格 " "
                r_idx0 = 6'd38;              // '%' 字符
            end
            2'b11: begin // 模式 11: 4 字符状态机码静态显示
                case(status_code)
                    2'b00: begin //NULL
                        r_idx3 = 6'd23; // N
                        r_idx2 = 6'd30; // U
                        r_idx1 = 6'd21; // L
                        r_idx0 = 6'd21; // L
                    end
                    2'b01: begin //OKAY
                        r_idx3 = 6'd24; // O
                        r_idx2 = 6'd20; // K
                        r_idx1 = 6'd10; // A
                        r_idx0 = 6'd34; // Y
                    end
                    2'b10: begin //WARN
                        r_idx3 = 6'd32; // W
                        r_idx2 = 6'd10; // A
                        r_idx1 = 6'd27; // R
                        r_idx0 = 6'd23; // N
                    end
                    2'b11: begin //ALRM
                        r_idx3 = 6'd10; // A
                        r_idx2 = 6'd21; // L
                        r_idx1 = 6'd27; // R
                        r_idx0 = 6'd22; // M
                    end
                    default: begin
                        r_idx3 = 6'd41; r_idx2 = 6'd41; r_idx1 = 6'd41; r_idx0 = 6'd41;
                    end
                endcase
            end
            default: begin
                r_idx3 = 6'd41; r_idx2 = 6'd41; r_idx1 = 6'd41; r_idx0 = 6'd41;
            end
        endcase
    end


    smgEngine u_engine (
        .char_idx3(r_idx3),
        .char_idx2(r_idx2),
        .char_idx1(r_idx1),
        .char_idx0(r_idx0),
        .dig3(w_d3), 
        .dig2(w_d2), 
        .dig1(w_d1), 
        .dig0(w_d0)
    );


    smgDriver u_driver (
        .clk(clk),
        .reset_n(btnC),
        .dig3(w_d3), 
        .dig2(w_d2), 
        .dig1(w_d1), 
        .dig0(w_d0),
        .an(an),
        .seg(seg)
    );

endmodule